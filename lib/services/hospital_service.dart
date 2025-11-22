import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/hospital_model.dart';

class HospitalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all hospitals from Firestore
  Future<List<HospitalModel>> getAllHospitals() async {
    try {
      final snapshot = await _firestore.collection('hospitals').get();
      return snapshot.docs
          .map((doc) => HospitalModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error fetching hospitals: $e');
      return [];
    }
  }

  /// Get hospitals stream (real-time updates)
  Stream<List<HospitalModel>> getHospitalsStream() {
    return _firestore
        .collection('hospitals')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => HospitalModel.fromFirestore(doc))
              .toList(),
        );
  }

  /// Get user's current location
  Future<Position?> getCurrentLocation() async {
    try {
      // Check location permission
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        final requested = await Geolocator.requestPermission();
        if (requested == LocationPermission.denied ||
            requested == LocationPermission.deniedForever) {
          print('❌ Location permission denied');
          return null;
        }
      }

      // Check if location service is enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('❌ Location services are disabled');
        return null;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      print('✅ Current location: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('❌ Error getting location: $e');
      return null;
    }
  }

  /// Calculate distance between two coordinates (in kilometers)
  double calculateDistance({
    required double userLat,
    required double userLon,
    required double hospitalLat,
    required double hospitalLon,
  }) {
    final distanceInMeters = Geolocator.distanceBetween(
      userLat,
      userLon,
      hospitalLat,
      hospitalLon,
    );
    return distanceInMeters / 1000; // Convert to kilometers
  }

  /// Get nearest hospitals sorted by distance
  Future<List<HospitalModel>> getNearestHospitals(Position userPosition) async {
    final hospitals = await getAllHospitals();

    // Calculate distance for each hospital
    final hospitalsWithDistance = hospitals.map((hospital) {
      final distance = calculateDistance(
        userLat: userPosition.latitude,
        userLon: userPosition.longitude,
        hospitalLat: hospital.latitude,
        hospitalLon: hospital.longitude,
      );
      return hospital.copyWith(distanceInKm: distance);
    }).toList();

    // Sort by distance (nearest first)
    hospitalsWithDistance.sort(
      (a, b) => a.distanceInKm!.compareTo(b.distanceInKm!),
    );

    return hospitalsWithDistance;
  }

  /// Seed sample hospitals for testing
  Future<void> seedSampleHospitals() async {
    final sampleHospitals = [
      {
        'name': 'City General Hospital',
        'phone': '+1 555-0101',
        'address': '123 Main Street, Downtown',
        'latitude': 37.7749,
        'longitude': -122.4194,
      },
      {
        'name': 'St. Mary\'s Medical Center',
        'phone': '+1 555-0102',
        'address': '456 Oak Avenue, Westside',
        'latitude': 37.7849,
        'longitude': -122.4094,
      },
      {
        'name': 'Emergency Care Hospital',
        'phone': '+1 555-0103',
        'address': '789 Pine Road, North District',
        'latitude': 37.7649,
        'longitude': -122.4294,
      },
      {
        'name': 'Children\'s Hospital',
        'phone': '+1 555-0104',
        'address': '321 Elm Street, East Side',
        'latitude': 37.7949,
        'longitude': -122.3994,
      },
      {
        'name': 'University Medical Center',
        'phone': '+1 555-0105',
        'address': '654 Maple Drive, South District',
        'latitude': 37.7549,
        'longitude': -122.4394,
      },
    ];

    print('🔄 Seeding ${sampleHospitals.length} sample hospitals...');

    int successCount = 0;
    for (var hospitalData in sampleHospitals) {
      try {
        await _firestore.collection('hospitals').add(hospitalData);
        successCount++;
        print('✅ Added: ${hospitalData['name']}');
      } catch (e) {
        print('❌ Failed to add ${hospitalData['name']}: $e');
      }
    }

    print('🎉 Successfully seeded $successCount hospitals!');
  }

  /// Check if hospitals exist, seed if empty
  Future<void> checkAndSeedHospitals() async {
    try {
      final snapshot = await _firestore.collection('hospitals').limit(1).get();
      if (snapshot.docs.isEmpty) {
        print('📋 No hospitals found. Auto-seeding...');
        await seedSampleHospitals();
      } else {
        print('✅ Hospitals already exist');
      }
    } catch (e) {
      print('❌ Error checking hospitals: $e');
    }
  }
}
