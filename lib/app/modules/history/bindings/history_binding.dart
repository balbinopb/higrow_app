import 'package:get/get.dart';
import 'package:higrow/app/modules/profile/controllers/profile_controller.dart';

import '../controllers/history_controller.dart';

class HistoryBinding extends Bindings {
  @override
  void dependencies() {
    // The history list shows the username from the profile.
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<HistoryController>(() => HistoryController());
  }
}
