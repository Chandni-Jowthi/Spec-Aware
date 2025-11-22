import 'package:cloud_firestore/cloud_firestore.dart';

class ScreeningModel {
  final String? id;
  final String userId;
  final DateTime timestamp;
  final List<ScreeningAnswer> answers;
  final int score;
  final String riskLevel;
  final String? advice;
  final String? childName;
  final int? childAgeMonths;
  final String? notes;

  ScreeningModel({
    this.id,
    required this.userId,
    required this.timestamp,
    required this.answers,
    required this.score,
    required this.riskLevel,
    this.advice,
    this.childName,
    this.childAgeMonths,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'timestamp': Timestamp.fromDate(timestamp),
      'answers': answers.map((answer) => answer.toMap()).toList(),
      'score': score,
      'riskLevel': riskLevel,
      'advice': advice,
      'childName': childName,
      'childAgeMonths': childAgeMonths,
      'notes': notes,
    };
  }

  factory ScreeningModel.fromMap(Map<String, dynamic> map, String id) {
    return ScreeningModel(
      id: id,
      userId: map['userId'] ?? '',
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      answers: List<ScreeningAnswer>.from(
        (map['answers'] as List).map(
          (answer) => ScreeningAnswer.fromMap(answer),
        ),
      ),
      score: map['score'] ?? 0,
      riskLevel: map['riskLevel'] ?? 'LOW',
      advice: map['advice'],
      childName: map['childName'],
      childAgeMonths: map['childAgeMonths'],
      notes: map['notes'],
    );
  }

  factory ScreeningModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ScreeningModel.fromMap(data, doc.id);
  }

  String get riskLevelText {
    switch (riskLevel) {
      case 'LOW':
        return 'Low Risk';
      case 'MEDIUM':
        return 'Medium Risk';
      case 'HIGH':
        return 'High Risk';
      default:
        return 'Unknown';
    }
  }

  String get adviceText {
    if (advice != null && advice!.isNotEmpty) return advice!;

    switch (riskLevel) {
      case 'LOW':
        return 'Great! Continue monitoring your child\'s development. Keep up the good work with daily routines.';
      case 'MEDIUM':
        return 'Some areas may need attention. Consider consulting with a specialist for further evaluation.';
      case 'HIGH':
        return 'We recommend scheduling an appointment with a specialist as soon as possible for comprehensive evaluation.';
      default:
        return '';
    }
  }
}

class ScreeningAnswer {
  final String questionId;
  final String question;
  final String answer;
  final int points;

  ScreeningAnswer({
    required this.questionId,
    required this.question,
    required this.answer,
    required this.points,
  });

  Map<String, dynamic> toMap() {
    return {
      'questionId': questionId,
      'question': question,
      'answer': answer,
      'points': points,
    };
  }

  factory ScreeningAnswer.fromMap(Map<String, dynamic> map) {
    return ScreeningAnswer(
      questionId: map['questionId'] ?? '',
      question: map['question'] ?? '',
      answer: map['answer'] ?? '',
      points: map['points'] ?? 0,
    );
  }
}

class ScreeningQuestion {
  final String id;
  final String question;
  final String category;
  final int? ageRangeMin;
  final int? ageRangeMax;
  final Map<String, int> options;

  ScreeningQuestion({
    required this.id,
    required this.question,
    required this.category,
    this.ageRangeMin,
    this.ageRangeMax,
    required this.options,
  });

  factory ScreeningQuestion.fromMap(Map<String, dynamic> map, String id) {
    return ScreeningQuestion(
      id: id,
      question: map['question'] ?? '',
      category: map['category'] ?? '',
      ageRangeMin: map['ageRangeMin'] ?? 0,
      ageRangeMax: map['ageRangeMax'] ?? 999,
      options: Map<String, int>.from(map['options'] ?? {}),
    );
  }

  bool isApplicableForAge(int ageInMonths) {
    if (ageRangeMin == null || ageRangeMax == null) return true;
    return ageInMonths >= ageRangeMin! && ageInMonths <= ageRangeMax!;
  }
}
