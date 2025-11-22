import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a new booking
  Future<String?> createBooking(BookingModel booking) async {
    try {
      final docRef = await _firestore
          .collection('bookings')
          .add(booking.toMap());
      print('✅ Booking created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('❌ Error creating booking: $e');
      return null;
    }
  }

  /// Get all bookings for a user
  Stream<List<BookingModel>> getUserBookings(String userId) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList();
          // Sort in memory instead of using orderBy to avoid index
          bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return bookings;
        });
  }

  /// Get a single booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      if (doc.exists) {
        return BookingModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting booking: $e');
      return null;
    }
  }

  /// Update booking status
  Future<bool> updateBookingStatus(String bookingId, String status) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': status,
      });
      print('✅ Booking status updated to: $status');
      return true;
    } catch (e) {
      print('❌ Error updating booking status: $e');
      return false;
    }
  }

  /// Cancel a booking
  Future<bool> cancelBooking(String bookingId) async {
    return await updateBookingStatus(bookingId, 'cancelled');
  }

  /// Delete a booking
  Future<bool> deleteBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).delete();
      print('✅ Booking deleted');
      return true;
    } catch (e) {
      print('❌ Error deleting booking: $e');
      return false;
    }
  }

  /// Get bookings by status
  Stream<List<BookingModel>> getBookingsByStatus(String userId, String status) {
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList();
          // Sort in memory
          bookings.sort((a, b) => a.date.compareTo(b.date));
          return bookings;
        });
  }

  /// Get upcoming bookings
  Stream<List<BookingModel>> getUpcomingBookings(String userId) {
    final now = DateTime.now();
    return _firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(now))
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => BookingModel.fromFirestore(doc))
              .toList();
          // Filter by status and sort in memory
          final filtered = bookings
              .where((b) => b.status == 'pending' || b.status == 'confirmed')
              .toList();
          filtered.sort((a, b) => a.date.compareTo(b.date));
          return filtered;
        });
  }
}
