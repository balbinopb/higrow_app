import 'package:get/get.dart';
import 'package:higrow/app/data/models/height_record.dart';
import 'package:higrow/app/modules/history/controllers/history_controller.dart';
import 'package:higrow/app/modules/profile/controllers/profile_controller.dart';
import 'package:higrow/app/routes/app_pages.dart';

class DashboardController extends GetxController {
  static const int recentLimit = 5;

  HistoryController get history => Get.find<HistoryController>();
  ProfileController get profile => Get.find<ProfileController>();

  /// The latest complete measurements. Uses the unfiltered list so a search on
  /// the History tab does not affect the dashboard.
  List<HeightRecord> get recentMeasurements =>
      history.measurements
          .where((m) => m.isComplete)
          .take(recentLimit)
          .toList();

  Future<void> refreshMeasurements() => history.fetchMeasurements();

  Future<void> startMeasurement() async {
    final result = await Get.toNamed(Routes.CAMERA);
    if (result == true) await refreshMeasurements();
  }
}
