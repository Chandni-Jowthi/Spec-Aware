import 'package:cloud_firestore/cloud_firestore.dart';

class TaskModel {
  final String? id;
  final String userId;
  final String title;
  final String description;
  final String category;
  final String timeOfDay;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final int reminderHour;
  final int reminderMinute;
  final bool isRecurring;

  TaskModel({
    this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.category,
    required this.timeOfDay,
    this.isCompleted = false,
    this.completedAt,
    required this.createdAt,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.isRecurring = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'description': description,
      'category': category,
      'timeOfDay': timeOfDay,
      'isCompleted': isCompleted,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'isRecurring': isRecurring,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String id) {
    return TaskModel(
      id: id,
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      timeOfDay: map['timeOfDay'] ?? '',
      isCompleted: map['isCompleted'] ?? false,
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      reminderHour: map['reminderHour'] ?? 9,
      reminderMinute: map['reminderMinute'] ?? 0,
      isRecurring: map['isRecurring'] ?? true,
    );
  }

  factory TaskModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TaskModel.fromMap(data, doc.id);
  }

  TaskModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? category,
    String? timeOfDay,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? createdAt,
    int? reminderHour,
    int? reminderMinute,
    bool? isRecurring,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      timeOfDay: timeOfDay ?? this.timeOfDay,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt ?? this.createdAt,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }
}
