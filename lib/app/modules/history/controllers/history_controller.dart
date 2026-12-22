import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:higrow/app/core/utils/logger.dart';
import 'package:higrow/app/data/models/height_record.dart';
import 'package:higrow/app/data/services/api_client.dart';
import 'package:higrow/app/data/services/height_services.dart';
import 'package:intl/intl.dart';

/// Loads the user's measurements and filters them by day of the month.
///
/// Shared by the History and Dashboard screens.
class HistoryController extends GetxController {
  HistoryController({HeightServices? service})
    : _service = service ?? HeightServices();

  final HeightServices _service;
  static final DateFormat _dayFormat = DateFormat('dd');

  final isLoading = true.obs;
  final errorMessage = RxnString();
  final measurements = <HeightRecord>[].obs;
  final filteredMeasurements = <HeightRecord>[].obs;
  final searchController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchMeasurements();
  }

  Future<void> fetchMeasurements() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      final records = await _service.fetchRecords();
      measurements.assignAll(records);
      // Re-apply the current search so a refresh does not reset the filter.
      filterMeasurements(searchController.text);
    } on ApiException catch (e) {
      logger.w('Failed to load measurements: ${e.message}');
      errorMessage.value = e.message;
    } catch (e, stackTrace) {
      logger.e('Failed to load measurements', error: e, stackTrace: stackTrace);
      errorMessage.value = 'Failed to load measurements.';
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  /// Keeps the measurements whose day of the month (e.g. "05", "15")
  /// contains [keyword].
  void filterMeasurements(String keyword) {
    final query = keyword.trim();
    if (query.isEmpty) {
      filteredMeasurements.assignAll(measurements);
      return;
    }
    filteredMeasurements.assignAll(
      measurements.where((record) {
        final createdAt = record.createdAt;
        return createdAt != null &&
            _dayFormat.format(createdAt).contains(query);
      }),
    );
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
