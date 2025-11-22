import 'package:cloud_firestore/cloud_firestore.dart';

class AlertModel {
  final String? id;
  final String userId;
  final String type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? screeningId;
  final Map<String, dynamic>? metadata;

  AlertModel({
    this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.screeningId,
    this.metadata,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'title': title,
      'message': message,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'screeningId': screeningId,
      'metadata': metadata,
    };
  }

  factory AlertModel.fromMap(Map<String, dynamic> map, String id) {
    return AlertModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: map['isRead'] ?? false,
      screeningId: map['screeningId'],
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  factory AlertModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AlertModel.fromMap(data, doc.id);
  }

  AlertModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? message,
    DateTime? createdAt,
    bool? isRead,
    String? screeningId,
    Map<String, dynamic>? metadata,
  }) {
    return AlertModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      screeningId: screeningId ?? this.screeningId,
      metadata: metadata ?? this.metadata,
    );
  }
}

class TherapyResource {
  final String? id;
  final String title;
  final String category;
  final String content;
  final String? imageUrl;
  final String? videoUrl;
  final String? author;
  final DateTime publishedAt;
  final List<String>? tags;
  final int readTime;

  TherapyResource({
    this.id,
    required this.title,
    required this.category,
    required this.content,
    this.imageUrl,
    this.videoUrl,
    this.author,
    required this.publishedAt,
    this.tags,
    this.readTime = 5,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'category': category,
      'content': content,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'author': author,
      'publishedAt': Timestamp.fromDate(publishedAt),
      'tags': tags,
      'readTime': readTime,
    };
  }

  factory TherapyResource.fromMap(Map<String, dynamic> map, String id) {
    return TherapyResource(
      id: id,
      title: map['title'] ?? '',
      category: map['category'] ?? '',
      content: map['content'] ?? '',
      imageUrl: map['imageUrl'],
      videoUrl: map['videoUrl'],
      author: map['author'],
      publishedAt:
          (map['publishedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tags: map['tags'] != null ? List<String>.from(map['tags']) : null,
      readTime: map['readTime'] ?? 5,
    );
  }

  factory TherapyResource.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TherapyResource.fromMap(data, doc.id);
  }
}
