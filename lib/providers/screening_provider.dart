import 'package:flutter/foundation.dart';
import '../models/screening_model.dart';
import '../services/firestore_service.dart';
import '../constants/app_constants.dart';

class ScreeningProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ScreeningModel> _screenings = [];
  ScreeningModel? _currentScreening;
  List<ScreeningQuestion> _questions = [];
  List<ScreeningAnswer> _answers = [];
  int _currentQuestionIndex = 0;
  bool _isLoading = false;
  String? _error;

  List<ScreeningModel> get screenings => _screenings;
  ScreeningModel? get currentScreening => _currentScreening;
  List<ScreeningQuestion> get questions => _questions;
  List<ScreeningAnswer> get answers => _answers;
  int get currentQuestionIndex => _currentQuestionIndex;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMoreQuestions => _currentQuestionIndex < _questions.length;
  double get progress =>
      _questions.isEmpty ? 0 : (_currentQuestionIndex / _questions.length);
  ScreeningQuestion? get currentQuestion =>
      _currentQuestionIndex < _questions.length
      ? _questions[_currentQuestionIndex]
      : null;

  // Load user screenings
  void loadUserScreenings(String userId) {
    _firestoreService
        .getUserScreenings(userId)
        .listen(
          (screenings) {
            _screenings = screenings;
            notifyListeners();
          },
          onError: (error) {
            _error = error.toString();
            notifyListeners();
          },
        );
  }

  // Start new screening
  Future<void> startScreening({int? childAge}) async {
    _isLoading = true;
    _error = null;
    _answers = [];
    _currentQuestionIndex = 0;
    notifyListeners();

    try {
      // Hardcoded autism screening questions
      _questions = [
        ScreeningQuestion(
          id: 'q1',
          question:
              'Does your child make eye contact with you when you talk or play with them?',
          category: 'Social Interaction',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q2',
          question: 'Does your child smile back when you smile at them?',
          category: 'Social Interaction',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q3',
          question:
              'Does your child point to show interest in something (like "look at that!")?',
          category: 'Communication',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q4',
          question: 'Does your child respond when you call their name?',
          category: 'Communication',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q5',
          question:
              'Does your child enjoy playing with other children or prefer to play alone most of the time?',
          category: 'Social Interaction',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q6',
          question:
              'Does your child use simple gestures (like waving goodbye or nodding yes)?',
          category: 'Communication',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q7',
          question:
              'Does your child show interest in pretending or make-believe play (like feeding a doll or talking on a toy phone)?',
          category: 'Play & Imagination',
          options: {'Yes': 2, 'Sometimes': 1, 'No': 0},
        ),
        ScreeningQuestion(
          id: 'q8',
          question:
              'Does your child get upset easily when there\'s a small change in routine (like a different route home or new toy arrangement)?',
          category: 'Behavior',
          options: {'Yes': 0, 'Sometimes': 1, 'No': 2},
        ),
        ScreeningQuestion(
          id: 'q9',
          question:
              'Does your child repeat certain actions, words, or movements again and again (like hand-flapping or repeating phrases)?',
          category: 'Behavior',
          options: {'Yes': 0, 'Sometimes': 1, 'No': 2},
        ),
        ScreeningQuestion(
          id: 'q10',
          question:
              'Does your child seem sensitive to certain sounds, lights, or textures (like covering ears or avoiding touch)?',
          category: 'Sensory',
          options: {'Yes': 0, 'Sometimes': 1, 'No': 2},
        ),
      ];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Answer current question
  void answerQuestion(String answer, int points) {
    if (_currentQuestionIndex < _questions.length) {
      final question = _questions[_currentQuestionIndex];

      _answers.add(
        ScreeningAnswer(
          questionId: question.id,
          question: question.question,
          answer: answer,
          points: points,
        ),
      );

      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  // Go to previous question
  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      if (_answers.isNotEmpty) {
        _answers.removeLast();
      }
      notifyListeners();
    }
  }

  // Calculate score and risk level
  Map<String, dynamic> calculateResult() {
    final int totalScore = _answers.fold(
      0,
      (sum, answer) => sum + answer.points,
    );

    // Total possible score is 20 (10 questions × 2 points max)
    String riskLevel;
    String advice;

    if (totalScore >= 16) {
      riskLevel = AppConstants.riskLow;
      advice =
          'LOW RISK: Your child shows typical developmental signs. Continue regular developmental check-ups.';
    } else if (totalScore >= 10) {
      riskLevel = AppConstants.riskMedium;
      advice =
          'MEDIUM RISK: Some concerns noted. Consider consulting a developmental specialist for evaluation.';
    } else {
      riskLevel = AppConstants.riskHigh;
      advice =
          'HIGH RISK: Multiple concerns identified. We strongly recommend scheduling an evaluation with a specialist as soon as possible.';
    }

    return {'score': totalScore, 'riskLevel': riskLevel, 'advice': advice};
  }

  // Save screening
  Future<String?> saveScreening({
    required String userId,
    String? childName,
    int? childAgeMonths,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = calculateResult();

      final screening = ScreeningModel(
        userId: userId,
        timestamp: DateTime.now(),
        answers: _answers,
        score: result['score'],
        riskLevel: result['riskLevel'],
        advice: result['advice'],
        childName: childName,
        childAgeMonths: childAgeMonths,
        notes: notes,
      );

      final screeningId = await _firestoreService.createScreening(screening);
      _currentScreening = screening;

      // Reset state
      _answers = [];
      _currentQuestionIndex = 0;
      _isLoading = false;
      notifyListeners();

      return screeningId;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Delete screening
  Future<bool> deleteScreening(String id) async {
    try {
      await _firestoreService.deleteScreening(id);
      _screenings.removeWhere((s) => s.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Reset screening
  void resetScreening() {
    _currentScreening = null;
    _questions = [];
    _answers = [];
    _currentQuestionIndex = 0;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
