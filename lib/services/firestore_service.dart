import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/screening_model.dart';
import '../models/task_model.dart';
import '../models/doctor_model.dart';
import '../models/appointment_model.dart';
import '../models/alert_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ========== SCREENINGS ==========

  // Create a new screening
  Future<String> createScreening(ScreeningModel screening) async {
    try {
      final docRef = await _firestore
          .collection('screenings')
          .add(screening.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create screening: $e');
    }
  }

  // Get screenings for a user
  Stream<List<ScreeningModel>> getUserScreenings(String userId) {
    return _firestore
        .collection('screenings')
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ScreeningModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Get a specific screening
  Future<ScreeningModel?> getScreening(String id) async {
    try {
      final doc = await _firestore.collection('screenings').doc(id).get();
      if (doc.exists) {
        return ScreeningModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get screening: $e');
    }
  }

  // Delete a screening
  Future<void> deleteScreening(String id) async {
    try {
      await _firestore.collection('screenings').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete screening: $e');
    }
  }

  // ========== TASKS ==========

  // Create a new task
  Future<String> createTask(TaskModel task) async {
    try {
      final docRef = await _firestore.collection('tasks').add(task.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create task: $e');
    }
  }

  // Get tasks for a user
  Stream<List<TaskModel>> getUserTasks(String userId) {
    return _firestore
        .collection('tasks')
        .where('userId', isEqualTo: userId)
        .orderBy('timeOfDay')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  // Update task
  Future<void> updateTask(String id, Map<String, dynamic> updates) async {
    try {
      await _firestore.collection('tasks').doc(id).update(updates);
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  // Toggle task completion
  Future<void> toggleTaskCompletion(String id, bool isCompleted) async {
    try {
      await _firestore.collection('tasks').doc(id).update({
        'isCompleted': isCompleted,
        'completedAt': isCompleted ? FieldValue.serverTimestamp() : null,
      });
    } catch (e) {
      throw Exception('Failed to toggle task: $e');
    }
  }

  // Delete task
  Future<void> deleteTask(String id) async {
    try {
      await _firestore.collection('tasks').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  // ========== DOCTORS ==========

  // Get all doctors
  Stream<List<DoctorModel>> getDoctors({String? specialty}) {
    Query query = _firestore
        .collection('doctors')
        .where('isAvailable', isEqualTo: true);

    if (specialty != null && specialty.isNotEmpty) {
      query = query.where('specialty', isEqualTo: specialty);
    }

    return query.snapshots().map(
      (snapshot) =>
          snapshot.docs.map((doc) => DoctorModel.fromFirestore(doc)).toList(),
    );
  }

  // Get a specific doctor
  Future<DoctorModel?> getDoctor(String id) async {
    try {
      final doc = await _firestore.collection('doctors').doc(id).get();
      if (doc.exists) {
        return DoctorModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get doctor: $e');
    }
  }

  // ========== APPOINTMENTS ==========

  // Create a new appointment
  Future<String> createAppointment(AppointmentModel appointment) async {
    try {
      final docRef = await _firestore
          .collection('appointments')
          .add(appointment.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create appointment: $e');
    }
  }

  // Get appointments for a user
  Stream<List<AppointmentModel>> getUserAppointments(String userId) {
    return _firestore
        .collection('appointments')
        .where('userId', isEqualTo: userId)
        .orderBy('dateTime', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AppointmentModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Update appointment status
  Future<void> updateAppointmentStatus(String id, String status) async {
    try {
      await _firestore.collection('appointments').doc(id).update({
        'status': status,
      });
    } catch (e) {
      throw Exception('Failed to update appointment: $e');
    }
  }

  // Cancel appointment
  Future<void> cancelAppointment(String id) async {
    try {
      await updateAppointmentStatus(id, 'CANCELLED');
    } catch (e) {
      throw Exception('Failed to cancel appointment: $e');
    }
  }

  // ========== ALERTS ==========

  // Create a new alert
  Future<String> createAlert(AlertModel alert) async {
    try {
      final docRef = await _firestore.collection('alerts').add(alert.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create alert: $e');
    }
  }

  // Get alerts for a user
  Stream<List<AlertModel>> getUserAlerts(String userId) {
    return _firestore
        .collection('alerts')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => AlertModel.fromFirestore(doc))
              .toList(),
        );
  }

  // Mark alert as read
  Future<void> markAlertAsRead(String id) async {
    try {
      await _firestore.collection('alerts').doc(id).update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark alert as read: $e');
    }
  }

  // Delete alert
  Future<void> deleteAlert(String id) async {
    try {
      await _firestore.collection('alerts').doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete alert: $e');
    }
  }

  // ========== THERAPY RESOURCES ==========

  // Get therapy resources
  Stream<List<TherapyResource>> getTherapyResources({String? category}) {
    Query query = _firestore
        .collection('resources')
        .orderBy('publishedAt', descending: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    return query
        .limit(20)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => TherapyResource.fromFirestore(doc))
              .toList(),
        );
  }

  // Get a specific resource
  Future<TherapyResource?> getResource(String id) async {
    try {
      final doc = await _firestore.collection('resources').doc(id).get();
      if (doc.exists) {
        return TherapyResource.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get resource: $e');
    }
  }

  // ========== SCREENING QUESTIONS ==========

  // Get screening questions
  Future<List<ScreeningQuestion>> getScreeningQuestions({int? childAge}) async {
    try {
      Query query = _firestore.collection('screening_questions');

      final snapshot = await query.get();
      final questions = snapshot.docs
          .map(
            (doc) => ScreeningQuestion.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            ),
          )
          .toList();

      // Filter by age if provided
      if (childAge != null) {
        return questions.where((q) => q.isApplicableForAge(childAge)).toList();
      }

      return questions;
    } catch (e) {
      throw Exception('Failed to get screening questions: $e');
    }
  }
}
