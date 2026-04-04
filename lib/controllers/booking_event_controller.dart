import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BookingEventController extends GetxController {
  final RxString selectedEventType = ''.obs;
  final TextEditingController customEventController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    customEventController.addListener(() {
      if (customEventController.text.isNotEmpty) {
        selectedEventType.value = 'custom';
      }
    });
  }

  @override
  void onClose() {
    customEventController.dispose();
    super.onClose();
  }

  void selectEventType(String type) {
    selectedEventType.value = type;
    if (type != 'custom') {
      customEventController.clear();
    }
  }

  String get finalEventType {
    if (selectedEventType.value == 'custom') {
      return customEventController.text;
    }
    return selectedEventType.value;
  }

  bool get isEventSelected => selectedEventType.value.isNotEmpty;
}
