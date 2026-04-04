import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ServiceTypeController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final RxString selectedServiceType = ''.obs;

  late AnimationController animationController;
  late Animation<double> fadeAnimation;

  @override
  void onInit() {
    super.onInit();
    animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeIn),
    );

    animationController.forward();
  }

  @override
  void onClose() {
    animationController.dispose();
    super.onClose();
  }

  void selectServiceType(String typeId) {
    selectedServiceType.value = typeId;
  }

  bool get isServiceSelected => selectedServiceType.value.isNotEmpty;
}
