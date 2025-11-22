import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final String role;
  final String? fcmToken;
  final DateTime createdAt;
  final DateTime? lastLoginDate;
  final List<ChildInfo>? children;

  UserModel({
    required this.uid,
    required this.email,
    required this.name,
    this.photoUrl,
    this.role = 'caregiver',
    this.fcmToken,
    required this.createdAt,
    this.lastLoginDate,
    this.children,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'photoUrl': photoUrl,
      'role': role,
      'fcmToken': fcmToken,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginDate': lastLoginDate != null
          ? Timestamp.fromDate(lastLoginDate!)
          : null,
      'children': children?.map((child) => child.toMap()).toList(),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      photoUrl: map['photoUrl'],
      role: map['role'] ?? 'caregiver',
      fcmToken: map['fcmToken'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginDate: (map['lastLoginDate'] as Timestamp?)?.toDate(),
      children: map['children'] != null
          ? List<ChildInfo>.from(
              (map['children'] as List).map(
                (child) => ChildInfo.fromMap(child),
              ),
            )
          : null,
    );
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? name,
    String? photoUrl,
    String? role,
    String? fcmToken,
    DateTime? createdAt,
    DateTime? lastLoginDate,
    List<ChildInfo>? children,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      fcmToken: fcmToken ?? this.fcmToken,
      createdAt: createdAt ?? this.createdAt,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      children: children ?? this.children,
    );
  }
}

class ChildInfo {
  final String name;
  final DateTime dateOfBirth;
  final String? gender;
  final String? diagnosis;
  final String? notes;

  ChildInfo({
    required this.name,
    required this.dateOfBirth,
    this.gender,
    this.diagnosis,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'gender': gender,
      'diagnosis': diagnosis,
      'notes': notes,
    };
  }

  factory ChildInfo.fromMap(Map<String, dynamic> map) {
    return ChildInfo(
      name: map['name'] ?? '',
      dateOfBirth: (map['dateOfBirth'] as Timestamp).toDate(),
      gender: map['gender'],
      diagnosis: map['diagnosis'],
      notes: map['notes'],
    );
  }

  int get ageInMonths {
    final now = DateTime.now();
    final difference = now.difference(dateOfBirth);
    return (difference.inDays / 30).round();
  }
}
