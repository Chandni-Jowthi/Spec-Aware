import 'package:cloud_firestore/cloud_firestore.dart';

class DoctorModel {
  final String? id;
  final String name;
  final String specialization;
  final String? specialty; // Alias for specialization
  final int experience; // Years of experience
  final double rating;
  final String hospital;
  final String? address;
  final double feeMin;
  final double feeMax;
  final List<String> availableDays;
  final List<String> timeSlots;
  final String? imageUrl;
  final String? photoUrl; // Alias for imageUrl
  final String? description;
  final int reviewsCount;
  final String location;
  final String? phone;
  final String? email;
  final List<String>? languages;
  final bool isAvailable;

  DoctorModel({
    this.id,
    required this.name,
    String? specialization,
    String? specialty,
    this.experience = 0,
    this.rating = 0.0,
    String? hospital,
    this.address,
    double? feeMin,
    double? feeMax,
    List<String>? availableDays,
    List<String>? timeSlots,
    this.imageUrl,
    this.photoUrl,
    this.description,
    this.reviewsCount = 0,
    String? location,
    this.phone,
    this.email,
    this.languages,
    this.isAvailable = true,
  }) : specialization = specialization ?? specialty ?? '',
       specialty = specialty ?? specialization ?? '',
       hospital = hospital ?? location ?? '',
       location = location ?? hospital ?? '',
       feeMin = feeMin ?? 0,
       feeMax = feeMax ?? 0,
       availableDays = availableDays ?? [],
       timeSlots = timeSlots ?? [];

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'specialization': specialization,
      'specialty': specialty,
      'experience': experience,
      'rating': rating,
      'hospital': hospital,
      'address': address,
      'feeMin': feeMin,
      'feeMax': feeMax,
      'fee_min': feeMin, // Alias
      'fee_max': feeMax, // Alias
      'availableDays': availableDays,
      'timeSlots': timeSlots,
      'imageUrl': imageUrl ?? photoUrl,
      'photoUrl': photoUrl ?? imageUrl,
      'description': description,
      'reviewsCount': reviewsCount,
      'location': location,
      'phone': phone,
      'email': email,
      'languages': languages,
      'isAvailable': isAvailable,
    };
  }

  factory DoctorModel.fromMap(Map<String, dynamic> map, String id) {
    return DoctorModel(
      id: id,
      name: map['name'] ?? '',
      specialization: map['specialization'] ?? map['specialty'],
      specialty: map['specialty'] ?? map['specialization'],
      experience: map['experience'] ?? 0,
      rating: (map['rating'] ?? 0).toDouble(),
      hospital: map['hospital'] ?? map['location'],
      address: map['address'],
      feeMin: (map['feeMin'] ?? map['fee_min'] ?? 0).toDouble(),
      feeMax: (map['feeMax'] ?? map['fee_max'] ?? 0).toDouble(),
      availableDays: List<String>.from(map['availableDays'] ?? []),
      timeSlots: List<String>.from(map['timeSlots'] ?? []),
      imageUrl: map['imageUrl'] ?? map['photoUrl'],
      photoUrl: map['photoUrl'] ?? map['imageUrl'],
      description: map['description'],
      reviewsCount: map['reviewsCount'] ?? 0,
      location: map['location'] ?? map['hospital'],
      phone: map['phone'],
      email: map['email'],
      languages: map['languages'] != null
          ? List<String>.from(map['languages'])
          : null,
      isAvailable: map['isAvailable'] ?? true,
    );
  }

  factory DoctorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DoctorModel.fromMap(data, doc.id);
  }

  String get feeFormatted => feeMin > 0 && feeMax > 0
      ? '\$${feeMin.toStringAsFixed(0)} - \$${feeMax.toStringAsFixed(0)}'
      : '\$${feeMin.toStringAsFixed(0)}';

  String get ratingFormatted => rating.toStringAsFixed(1);

  String get experienceText => '$experience years exp.';

  // Get display photo URL
  String? get displayPhotoUrl => imageUrl ?? photoUrl;
}
