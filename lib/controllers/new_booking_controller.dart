import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/booking.dart';
import '../services/firebase_service.dart';
import '../services/email_service.dart';

class NewBookingController extends GetxController {
  // Text controllers
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController guestCountController = TextEditingController();

  // Reactive text mirrors (so Obx can track them)
  final RxString fullName = ''.obs;
  final RxString email = ''.obs;
  final RxString mobile = ''.obs;
  final RxString address = ''.obs;
  final RxString pincode = ''.obs;
  final RxString guestCount = ''.obs;

  // Reactive variables
  final RxString selectedEventType = ''.obs;
  final RxString selectedServiceType = ''.obs;
  final RxString selectedMealType = ''.obs;
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final RxBool isSubmitting = false.obs;

  // Form key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // Display-friendly names for event types
  static const Map<String, String> eventTypeNames = {
    'marriage': 'Marriage',
    'reception': 'Reception',
    'birthday': 'Birthday',
    'ringCeremony': 'Ring Ceremony',
    'annaprashan': 'Annaprashan',
    'saadh': 'Saadh Vokkhon',
    'adyashraddha': 'Adyashraddha',
    'batsorik': 'Batsorik',
    'corporateEvents': 'Corporate Events',
    'otherEvent': 'Other Event',
  };

  // Display-friendly names for service types
  static const Map<String, String> serviceTypeNames = {
    'allContract': 'All Contract',
    'cookAndServe': 'Cook & Serve',
    'onlyCook': 'Only Cook',
    'onlyServe': 'Only Serve',
    'onlyStarter': 'Only Starter',
    'mocktail': 'Mocktail Service',
  };

  // Display-friendly names for meal types
  static const Map<String, String> mealTypeNames = {
    'breakfast': 'Breakfast',
    'lunch': 'Lunch',
    'dinner': 'Dinner',
  };

  @override
  void onInit() {
    super.onInit();
    // Sync TextEditingControllers → RxString observables
    fullNameController.addListener(() {
      fullName.value = fullNameController.text;
    });
    emailController.addListener(() {
      email.value = emailController.text;
    });
    mobileController.addListener(() {
      mobile.value = mobileController.text;
    });
    addressController.addListener(() {
      address.value = addressController.text;
    });
    pincodeController.addListener(() {
      pincode.value = pincodeController.text;
    });
    guestCountController.addListener(() {
      guestCount.value = guestCountController.text;
    });
  }

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    mobileController.dispose();
    addressController.dispose();
    pincodeController.dispose();
    guestCountController.dispose();
    super.onClose();
  }

  void selectEventType(String type) {
    selectedEventType.value = type;
  }

  void selectServiceType(String type) {
    selectedServiceType.value = type;
  }

  void selectMealType(String type) {
    selectedMealType.value = type;
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  // Now reads ONLY .obs variables, so Obx can track it
  bool get isFormValid {
    return fullName.value.isNotEmpty &&
        email.value.isNotEmpty &&
        mobile.value.isNotEmpty &&
        address.value.isNotEmpty &&
        pincode.value.isNotEmpty &&
        guestCount.value.isNotEmpty &&
        selectedEventType.value.isNotEmpty &&
        selectedServiceType.value.isNotEmpty &&
        selectedMealType.value.isNotEmpty &&
        selectedDate.value != null;
  }

  String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your full name';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!GetUtils.isEmail(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validateMobile(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your mobile number';
    }
    if (value.trim().length < 10) {
      return 'Please enter a valid mobile number';
    }
    return null;
  }

  Future<void> submitBooking() async {
    if (!(formKey.currentState?.validate() ?? false)) return;

    if (!isFormValid) {
      Get.snackbar(
        'Incomplete',
        'Please fill in all fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.withOpacity(0.9),
        colorText: Colors.white,
      );
      return;
    }

    isSubmitting.value = true;

    try {
      final emailValue = emailController.text.trim();
      final dateValue = selectedDate.value!;
      final mealNameVal = selectedMealType.value;

      final firebaseService = FirebaseService();
      final exists = await firebaseService.checkExistingBooking(
        email: emailValue,
        date: dateValue,
        mealCategory: mealNameVal,
      );

      if (exists) {
        Get.snackbar(
          'Already Booked',
          'You already have a booking on this day for ${mealTypeNames[mealNameVal] ?? mealNameVal}.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.error_outline, color: Colors.white),
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
        );
        isSubmitting.value = false;
        return;
      }

      final eventName =
          eventTypeNames[selectedEventType.value] ?? selectedEventType.value;
      final serviceName =
          serviceTypeNames[selectedServiceType.value] ?? selectedServiceType.value;
      final mealName = 
          mealTypeNames[selectedMealType.value] ?? selectedMealType.value;
      final dateFormatted =
          DateFormat('dd MMMM, yyyy').format(selectedDate.value!);

      // Save to Firebase
      try {
        final booking = Booking(
          id: const Uuid().v4(),
          eventType: selectedEventType.value,
          serviceType: selectedServiceType.value,
          selectedMenuItems: {},
          guestCount: int.tryParse(guestCountController.text.trim()) ?? 0,
          eventDate: dateValue,
          mealCategory: mealNameVal,
          venueAddress: addressController.text.trim(),
          pincode: pincodeController.text.trim(),
          createdAt: DateTime.now(),
          status: 'pending',
          customerName: fullNameController.text.trim(),
          customerPhone: mobileController.text.trim(),
          customerEmail: emailValue,
        );
        await firebaseService.createBooking(booking);
      } catch (e) {
        print('Error saving to firebase from new booking: $e');
      }

      // Send emails
      final emailSent = await EmailService.sendBookingEmails(
        customerName: fullNameController.text.trim(),
        customerEmail: emailController.text.trim(),
        mobile: mobileController.text.trim(),
        eventType: eventName,
        serviceType: serviceName,
        eventDate: dateFormatted,
        mealType: mealName,
        venueAddress: addressController.text.trim(),
        pincode: pincodeController.text.trim(),
        guestCount: guestCountController.text.trim(),
      );

      if (emailSent) {
        Get.snackbar(
          '✅ Booking Submitted!',
          'Confirmation emails sent to you and our team.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade600,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.check_circle, color: Colors.white),
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
        );
      } else {
        Get.snackbar(
          '⚠️ Booking Saved',
          'Booking recorded but emails could not be sent. We will contact you.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade700,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
          icon: const Icon(Icons.warning_amber, color: Colors.white),
          margin: const EdgeInsets.all(12),
          borderRadius: 10,
        );
      }
    } catch (e) {
      print('❌ Submit error: $e');
      Get.snackbar(
        '❌ Error',
        'Something went wrong. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
        icon: const Icon(Icons.error_outline, color: Colors.white),
        margin: const EdgeInsets.all(12),
        borderRadius: 10,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void resetForm() {
    fullNameController.clear();
    emailController.clear();
    mobileController.clear();
    selectedEventType.value = '';
    selectedServiceType.value = '';
    selectedDate.value = null;
  }
}
