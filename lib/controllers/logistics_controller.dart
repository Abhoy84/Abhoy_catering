import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class LogisticsController extends GetxController {
  final RxInt guestCount = 50.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxString selectedMealCategory = 'Lunch'.obs;

  final TextEditingController venueController = TextEditingController();
  final TextEditingController pincodeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController guestCountInputController = TextEditingController(
    text: '50',
  );

  @override
  void onInit() {
    super.onInit();

    // Pre-fill user info if available from AuthController
    try {
      final authController = Get.find<AuthController>();
      if (authController.isSignedIn) {
        nameController.text = authController.userName ?? '';
        emailController.text = authController.userEmail ?? '';
      }
    } catch (e) {
      debugPrint('AuthController not found or not initialized yet');
    }

    // Keep internal controllers in sync
    guestCountInputController.addListener(() {
      final val = int.tryParse(guestCountInputController.text);
      if (val != null && val != guestCount.value) {
        guestCount.value = val;
      }
    });
  }

  @override
  void onClose() {
    venueController.dispose();
    pincodeController.dispose();
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    guestCountInputController.dispose();
    super.onClose();
  }

  void updateGuestCount(int newCount) {
    if (newCount >= 20) {
      guestCount.value = newCount;
      guestCountInputController.text = newCount.toString();
    }
  }

  void updateDate(DateTime date) {
    selectedDate.value = date;
  }

  void updateMealCategory(String category) {
    selectedMealCategory.value = category;
  }
}
