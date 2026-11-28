import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/booking.dart';
import '../models/menu_item.dart';

/// Thrown when a customer already has a booking for the same day and meal.
class DuplicateBookingException implements Exception {
  const DuplicateBookingException();

  @override
  String toString() => 'A booking already exists for this day and meal.';
}

class FirebaseService {
  FirebaseService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get bookingsCollection =>
      _firestore.collection('bookings');

  /// One document per (email, day, meal). Its existence is the lock that
  /// prevents two concurrent submissions from both being accepted.
  CollectionReference<Map<String, dynamic>> get bookingSlotsCollection =>
      _firestore.collection('booking_slots');

  CollectionReference<Map<String, dynamic>> get menuItemsCollection =>
      _firestore.collection('menu_items');

  /// Deterministic slot id for a customer/day/meal combination.
  static String slotId({
    required String email,
    required DateTime date,
    required String mealCategory,
  }) {
    final day =
        '${date.year.toString().padLeft(4, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}';
    final safeEmail = email.trim().toLowerCase().replaceAll('/', '_');
    return '${safeEmail}_${day}_${mealCategory.toLowerCase()}';
  }

  /// Creates a booking whose Firestore document id equals [Booking.id].
  ///
  /// When the booking has an email, a slot document is written in the same
  /// transaction; if the slot already exists a [DuplicateBookingException] is
  /// thrown and nothing is written.
  Future<String> createBooking(Booking booking) async {
    final bookingRef = bookingsCollection.doc(booking.id);
    final email = booking.customerEmail?.trim() ?? '';

    if (email.isEmpty) {
      await bookingRef.set(booking.toMap());
      return booking.id;
    }

    final slotRef = bookingSlotsCollection.doc(
      slotId(
        email: email,
        date: booking.eventDate,
        mealCategory: booking.mealCategory,
      ),
    );

    await _firestore.runTransaction((tx) async {
      final slot = await tx.get(slotRef);
      if (slot.exists) throw const DuplicateBookingException();
      tx.set(slotRef, {
        'bookingId': booking.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.set(bookingRef, booking.toMap());
    });
    return booking.id;
  }

  Future<Booking?> getBooking(String bookingId) async {
    final doc = await bookingsCollection.doc(bookingId).get();
    final data = doc.data();
    return data == null ? null : Booking.fromMap(data, doc.id);
  }

  /// Bookings made before slot documents existed have no lock, so they are
  /// checked by querying. Errors are logged and treated as "no booking" because
  /// the slot transaction in [createBooking] is the authoritative check.
  Future<bool> checkExistingBooking({
    required String email,
    required DateTime date,
    required String mealCategory,
  }) async {
    try {
      final snapshot = await bookingsCollection
          .where('customerEmail', isEqualTo: email)
          .get();
      return snapshot.docs.any((doc) {
        final data = doc.data();
        final stamp = data['eventDate'];
        if (data['mealCategory']?.toString() != mealCategory ||
            stamp is! Timestamp) {
          return false;
        }
        return isSameDay(stamp.toDate(), date);
      });
    } catch (e) {
      debugPrint('Legacy duplicate-booking check failed: $e');
      return false;
    }
  }

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Stream<List<Booking>> getBookingsByPhone(String phoneNumber) =>
      _bookingsWhere('customerPhone', phoneNumber);

  Stream<List<Booking>> getBookingsByEmail(String email) =>
      _bookingsWhere('customerEmail', email);

  // No orderBy, to avoid needing a composite index; sorted locally instead.
  Stream<List<Booking>> _bookingsWhere(String field, String value) {
    return bookingsCollection
        .where(field, isEqualTo: value)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs
          .map((doc) => Booking.fromMap(doc.data(), doc.id))
          .toList();
      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return bookings;
    });
  }

  Stream<List<MenuItem>> getMenuItems() {
    return menuItemsCollection.orderBy('nameEn').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => MenuItem.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<MenuItem>> getMenuItemsByCategory(String category) {
    return menuItemsCollection
        .where('category', isEqualTo: category)
        .orderBy('nameEn')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MenuItem.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
