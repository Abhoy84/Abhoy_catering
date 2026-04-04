import 'package:get/get.dart';
import '../models/menu_item.dart';
import '../services/firebase_service.dart';

class MenuController extends GetxController {
  final FirebaseService _firebaseService = FirebaseService();

  // Reactive list of menu items
  final RxList<MenuItem> menuItems = <MenuItem>[].obs;
  final RxList<MenuItem> vegItems = <MenuItem>[].obs;
  final RxList<MenuItem> nonVegItems = <MenuItem>[].obs;

  final RxBool isLoading = true.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // Bind the stream to the reactive list
    menuItems.bindStream(_firebaseService.getMenuItems());

    // Listen to changes in menuItems to update filtered lists
    ever(menuItems, (_) {
      vegItems.value = menuItems
          .where((item) => item.category == 'VEG')
          .toList();
      nonVegItems.value = menuItems
          .where((item) => item.category == 'NON-VEG')
          .toList();
      isLoading.value = false;
    });
  }
}
