import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/booking.dart';
import '../models/menu_item.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection reference
  CollectionReference get bookingsCollection =>
      _firestore.collection('bookings');

  CollectionReference get menuItemsCollection =>
      _firestore.collection('menu_items');

  // Create a new booking
  Future<String> createBooking(Booking booking) async {
    try {
      DocumentReference docRef = await bookingsCollection.add(booking.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create booking: $e');
    }
  }

  // Get a single booking by ID
  Future<Booking?> getBooking(String bookingId) async {
    try {
      DocumentSnapshot doc = await bookingsCollection.doc(bookingId).get();
      if (doc.exists) {
        return Booking.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get booking: $e');
    }
  }

  // Get bookings by phone number (for customer to view their bookings)
  Stream<List<Booking>> getBookingsByPhone(String phoneNumber) {
    // We remove .orderBy to avoid needing a Firebase Composite Index
    return bookingsCollection
        .where('customerPhone', isEqualTo: phoneNumber)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map((doc) {
        return Booking.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      // Sort locally
      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return bookings;
    });
  }

  // Check if a booking already exists for the same email, date, and meal category
  Future<bool> checkExistingBooking({
    required String email,
    required DateTime date,
    required String mealCategory,
  }) async {
    try {
      // Create start and end of the day for date comparison
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      // We only query by email to avoid needing a complex composite index.
      // Filtering happens locally in Dart.
      final querySnapshot = await bookingsCollection
          .where('customerEmail', isEqualTo: email)
          .get();

      for (var doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        final String? docMeal = data['mealCategory']?.toString();
        final Timestamp? docDateStamp = data['eventDate'] as Timestamp?;
        
        if (docMeal == mealCategory && docDateStamp != null) {
          final docDate = docDateStamp.toDate();
          if (docDate.isAfter(startOfDay.subtract(const Duration(seconds: 1))) && 
              docDate.isBefore(endOfDay.add(const Duration(seconds: 1)))) {
            return true;
          }
        }
      }
      return false;
    } catch (e) {
      print('Error checking existing booking: $e');
      return false; // Fail open or closed based on preference, here failing open mostly
    }
  }

  // Get bookings by email (for customer to view their bookings)
  Stream<List<Booking>> getBookingsByEmail(String email) {
    // We remove .orderBy to avoid needing a Firebase Composite Index
    return bookingsCollection
        .where('customerEmail', isEqualTo: email)
        .snapshots()
        .map((snapshot) {
      final bookings = snapshot.docs.map((doc) {
        return Booking.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
      // Sort locally
      bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return bookings;
    });
  }

  // MARK: - Storage
  /*
  Future<String> uploadImage(dynamic file, String path) async {
    try {
      Reference ref = _storage.ref().child(path);
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
  */

  // MARK: - Menu Items

  // Get all menu items
  Stream<List<MenuItem>> getMenuItems() {
    return menuItemsCollection.orderBy('nameEn').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return MenuItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Get menu items by category
  Stream<List<MenuItem>> getMenuItemsByCategory(String category) {
    return menuItemsCollection
        .where('category', isEqualTo: category)
        .orderBy('nameEn')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return MenuItem.fromMap(doc.id, doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }
}
