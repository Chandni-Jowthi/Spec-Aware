import 'package:cloud_firestore/cloud_firestore.dart';

class HospitalModel {
  final String id;
  final String name;
  final String phone;
  final String address;
  final double latitude;
  final double longitude;
  double? distanceInKm; // Calculated distance from user

  HospitalModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.distanceInKm,
  });

  /// Create from Firestore document
  factory HospitalModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HospitalModel(
      id: doc.id,
      name: data['name'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      latitude: (data['latitude'] ?? 0.0).toDouble(),
      longitude: (data['longitude'] ?? 0.0).toDouble(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  /// Get formatted distance string
  String get distanceText {
    if (distanceInKm == null) return '';
    if (distanceInKm! < 1) {
      return '${(distanceInKm! * 1000).toStringAsFixed(0)} m away';
    }
    return '${distanceInKm!.toStringAsFixed(1)} km away';
  }

  /// Get Google Maps URL for navigation
  String get googleMapsUrl {
    return 'https://www.google.com/maps/dir/?api=1&destination=$latitude,$longitude';
  }

  /// Copy with new distance
  HospitalModel copyWith({double? distanceInKm}) {
    return HospitalModel(
      id: id,
      name: name,
      phone: phone,
      address: address,
      latitude: latitude,
      longitude: longitude,
      distanceInKm: distanceInKm ?? this.distanceInKm,
    );
  }
}
