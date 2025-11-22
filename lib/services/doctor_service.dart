import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/doctor_model.dart';

class DoctorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add sample doctors to Firestore database
  Future<void> seedSampleDoctors() async {
    final sampleDoctors = [
      {
        'name': 'Dr. Sarah Johnson',
        'specialization': 'Speech Therapy',
        'experience': 8,
        'rating': 4.8,
        'hospital': 'Children\'s Therapy Center',
        'address': '123 Main Street, Downtown',
        'feeMin': 80,
        'feeMax': 150,
        'availableDays': ['Monday', 'Wednesday', 'Friday'],
        'timeSlots': ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM'],
        'imageUrl': 'https://i.pravatar.cc/300?img=1',
        'description':
            'Specialized in speech and language development for children with autism spectrum disorder. Over 8 years of experience helping children improve communication skills.',
        'phone': '+1 234-567-8901',
        'email': 'sarah.johnson@therapy.com',
        'isAvailable': true,
        'reviewsCount': 124,
      },
      {
        'name': 'Dr. Michael Chen',
        'specialization': 'Occupational Therapy',
        'experience': 12,
        'rating': 4.9,
        'hospital': 'Bright Futures Clinic',
        'address': '456 Oak Avenue, Medical District',
        'feeMin': 100,
        'feeMax': 200,
        'availableDays': ['Tuesday', 'Thursday', 'Saturday'],
        'timeSlots': ['10:00 AM', '12:00 PM', '03:00 PM', '05:00 PM'],
        'imageUrl': 'https://i.pravatar.cc/300?img=12',
        'description':
            'Expert in sensory integration therapy and fine motor skills development. Helps children develop independence in daily activities.',
        'phone': '+1 234-567-8902',
        'email': 'michael.chen@therapy.com',
        'isAvailable': true,
        'reviewsCount': 98,
      },
      {
        'name': 'Dr. Emily Rodriguez',
        'specialization': 'Autism Spectrum',
        'experience': 10,
        'rating': 4.7,
        'hospital': 'Spectrum Care Institute',
        'address': '789 Pine Road, Healthcare Plaza',
        'feeMin': 120,
        'feeMax': 180,
        'availableDays': ['Monday', 'Tuesday', 'Thursday'],
        'timeSlots': ['09:30 AM', '11:30 AM', '02:30 PM', '04:30 PM'],
        'imageUrl': 'https://i.pravatar.cc/300?img=5',
        'description':
            'Board-certified in autism spectrum disorder diagnosis and treatment. Specializes in early intervention and behavioral therapy.',
        'phone': '+1 234-567-8903',
        'email': 'emily.rodriguez@spectrum.com',
        'isAvailable': true,
        'reviewsCount': 156,
      },
      {
        'name': 'Dr. James Wilson',
        'specialization': 'Speech Therapy',
        'experience': 6,
        'rating': 4.6,
        'hospital': 'Kids First Medical Center',
        'address': '321 Elm Street, North Side',
        'feeMin': 75,
        'feeMax': 130,
        'availableDays': ['Wednesday', 'Thursday', 'Friday'],
        'timeSlots': ['08:00 AM', '10:00 AM', '01:00 PM', '03:00 PM'],
        'imageUrl': 'https://i.pravatar.cc/300?img=14',
        'description':
            'Focuses on articulation disorders and language delays in young children. Patient-centered approach with proven results.',
        'phone': '+1 234-567-8904',
        'email': 'james.wilson@kidsfirst.com',
        'isAvailable': true,
        'reviewsCount': 87,
      },
      {
        'name': 'Dr. Lisa Anderson',
        'specialization': 'Occupational Therapy',
        'experience': 15,
        'rating': 5.0,
        'hospital': 'Hope & Healing Center',
        'address': '654 Maple Drive, Westside',
        'feeMin': 110,
        'feeMax': 190,
        'availableDays': ['Monday', 'Wednesday', 'Friday', 'Saturday'],
        'timeSlots': [
          '09:00 AM',
          '11:00 AM',
          '02:00 PM',
          '04:00 PM',
          '06:00 PM',
        ],
        'imageUrl': 'https://i.pravatar.cc/300?img=9',
        'description':
            'Senior occupational therapist with expertise in sensory processing and adaptive equipment. Compassionate care for over 15 years.',
        'phone': '+1 234-567-8905',
        'email': 'lisa.anderson@hope.com',
        'isAvailable': true,
        'reviewsCount': 203,
      },
      {
        'name': 'Dr. Robert Taylor',
        'specialization': 'Autism Spectrum',
        'experience': 9,
        'rating': 4.8,
        'hospital': 'Developmental Health Associates',
        'address': '987 Cedar Lane, East District',
        'feeMin': 95,
        'feeMax': 160,
        'availableDays': ['Tuesday', 'Wednesday', 'Thursday'],
        'timeSlots': ['10:00 AM', '12:00 PM', '02:00 PM', '04:00 PM'],
        'imageUrl': 'https://i.pravatar.cc/300?img=13',
        'description':
            'Specialized in applied behavior analysis (ABA) and social skills training for children on the autism spectrum.',
        'phone': '+1 234-567-8906',
        'email': 'robert.taylor@devhealth.com',
        'isAvailable': true,
        'reviewsCount': 142,
      },
    ];

    print('🔄 Starting to seed ${sampleDoctors.length} sample doctors...');

    int successCount = 0;
    for (var doctorData in sampleDoctors) {
      try {
        await _firestore.collection('doctors').add(doctorData);
        successCount++;
        print('✅ Added: ${doctorData['name']}');
      } catch (e) {
        print('❌ Failed to add ${doctorData['name']}: $e');
      }
    }

    print(
      '🎉 Successfully added $successCount out of ${sampleDoctors.length} doctors!',
    );
  }

  /// Get all doctors
  Stream<List<DoctorModel>> getAllDoctors() {
    return _firestore
        .collection('doctors')
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get doctors by specialization
  Stream<List<DoctorModel>> getDoctorsBySpecialization(String specialization) {
    return _firestore
        .collection('doctors')
        .where('specialization', isEqualTo: specialization)
        .where('isAvailable', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => DoctorModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get single doctor by ID
  Future<DoctorModel?> getDoctorById(String doctorId) async {
    try {
      final doc = await _firestore.collection('doctors').doc(doctorId).get();
      if (doc.exists) {
        return DoctorModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting doctor: $e');
      return null;
    }
  }

  /// Delete all doctors (use with caution)
  Future<void> clearAllDoctors() async {
    final snapshot = await _firestore.collection('doctors').get();
    for (var doc in snapshot.docs) {
      await doc.reference.delete();
    }
    print('🗑️ All doctors deleted');
  }
}
