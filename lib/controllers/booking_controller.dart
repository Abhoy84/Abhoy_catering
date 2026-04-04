import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';
import '../services/email_service.dart';
import 'auth_controller.dart';

class BookingController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService();
  final AuthController _authController = Get.find<AuthController>();

  // Reactive variables
  final RxBool isSubmitting = false.obs;
  final RxString errorMessage = ''.obs;
  final Rx<Booking?> currentBooking = Rx<Booking?>(null);

  @override
  void onInit() {
    // Initialize streams if needed
  }

  // Submit booking
  Future<bool> submitBooking({
    required String eventType,
    required String serviceType,
    required Map<String, int> selectedMenuItems,
    required int guestCount,
    required DateTime eventDate,
    required String mealCategory,
    required String venueAddress,
    required String pincode,
    required String customerName,
    required String customerPhone,
    required String customerEmail,
  }) async {
    try {
      isSubmitting.value = true;
      errorMessage.value = '';

      // Check if Firebase is initialized
      try {
        Firebase.app();
      } catch (e) {
        throw Exception('Firebase is not initialized. Please restart the app.');
      }

      if (customerEmail.isNotEmpty) {
        final exists = await _firebaseService.checkExistingBooking(
          email: customerEmail,
          date: eventDate,
          mealCategory: mealCategory,
        );

        if (exists) {
          Get.snackbar(
            'Already Booked',
            'A booking already exists for $customerEmail on this day for $mealCategory.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.shade700,
            colorText: Colors.white,
            duration: const Duration(seconds: 4),
          );
          isSubmitting.value = false;
          return false;
        }
      }

      // Generate unique booking ID
      const uuid = Uuid();
      final bookingId = uuid.v4();

      // Create booking object with user info
      final booking = Booking(
        id: bookingId,
        eventType: eventType,
        serviceType: serviceType,
        selectedMenuItems: selectedMenuItems,
        guestCount: guestCount,
        eventDate: eventDate,
        mealCategory: mealCategory,
        venueAddress: venueAddress,
        pincode: pincode,
        createdAt: DateTime.now(),
        status: 'pending',
        customerName: customerName,
        customerPhone: customerPhone,
        customerEmail: customerEmail,
      );

      print('📝 Creating booking: $bookingId for $customerName');

      // Save to Firebase
      await _firebaseService.createBooking(booking);

      print('✅ Booking saved successfully!');

      // Store current booking
      currentBooking.value = booking;

      // 📧 Send Emails
      final dateFormatted = DateFormat('dd MMMM, yyyy').format(eventDate);
      final emailSent = await EmailService.sendBookingEmails(
        customerName: customerName,
        customerEmail: customerEmail,
        mobile: customerPhone,
        eventType: eventType,
        serviceType: serviceType,
        eventDate: dateFormatted,
        mealType: mealCategory,
        venueAddress: venueAddress,
        pincode: pincode,
        guestCount: guestCount.toString(),
      );

      // Show success message
      if (emailSent) {
        Get.snackbar(
          '✅ Success',
          'Booking saved and confirmation emails sent!',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          '⚠️ Booking Saved',
          'Booking recorded but emails could not be sent.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      }

      return true;
    } catch (e) {
      print('❌ Error saving booking: $e');
      errorMessage.value = e.toString();

      // Show error message
      Get.snackbar(
        'Error',
        'Error: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 5),
      );

      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  // Get logged-in user's bookings (by email)
  Stream<List<Booking>> getUserBookings() {
    if (_authController.userEmail != null) {
      return _firebaseService.getBookingsByEmail(_authController.userEmail!);
    }
    return Stream.value([]);
  }

  // Get bookings by phone number search
  Stream<List<Booking>> getBookingsByPhoneNumber(String phoneNumber) {
    return _firebaseService.getBookingsByPhone(phoneNumber);
  }

  void clearCurrentBooking() {
    currentBooking.value = null;
  }
}
