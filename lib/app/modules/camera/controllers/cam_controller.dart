import 'dart:io';

import 'package:camera/camera.dart';
import 'package:get/get.dart';
import 'package:higrow/app/core/utils/logger.dart';
import 'package:higrow/app/data/services/api_client.dart';
import 'package:higrow/app/data/services/height_services.dart';

/// Drives the camera preview and the capture -> upload -> predict flow.
///
/// Named `CamController` to avoid clashing with the camera package's
/// [CameraController].
class CamController extends GetxController {
  CamController({HeightServices? heightService})
    : _heightService = heightService ?? HeightServices();

  final HeightServices _heightService;

  CameraController? cameraController;
  final isInitialized = false.obs;
  final isProcessing = false.obs;
  final errorMessage = RxnString();
  final predictedHeight = ''.obs;

  @override
  void onInit() {
    super.onInit();
    initializeCamera();
  }

  Future<void> initializeCamera({int cameraIndex = 0}) async {
    errorMessage.value = null;
    isInitialized.value = false;
    // Release a previous controller when retrying.
    await cameraController?.dispose();
    cameraController = null;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        errorMessage.value = 'No camera was found on this device.';
        return;
      }

      final controller = CameraController(
        cameras[cameraIndex.clamp(0, cameras.length - 1)],
        ResolutionPreset.medium,
        enableAudio: false,
      );
      cameraController = controller;
      await controller.initialize();

      if (isClosed) return;
      isInitialized.value = true;
    } on CameraException catch (e) {
      logger.w('Camera initialisation failed: ${e.code} ${e.description}');
      errorMessage.value =
          e.code.contains('AccessDenied')
              ? 'Camera permission was denied. Please allow camera access '
                  'in your device settings.'
              : 'Unable to start the camera.';
    }
  }

  Future<void> captureAndPredict() async {
    final controller = cameraController;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture ||
        isProcessing.value) {
      return;
    }

    isProcessing.value = true;
    XFile? image;
    try {
      image = await controller.takePicture();
      final result = await _heightService.uploadAndPredict(File(image.path));
      predictedHeight.value = result;

      // Navigate back before showing the snackbar: in GetX 4, Get.back()
      // closes an open snackbar instead of popping the route.
      Get.back(result: true);
      Get.snackbar(
        'Prediction Success',
        'Height: $result',
        duration: const Duration(seconds: 4),
      );
    } on ApiException catch (e) {
      Get.snackbar('Prediction Failed', e.message);
    } on CameraException catch (e) {
      logger.w('Capture failed: ${e.code} ${e.description}');
      Get.snackbar('Camera Error', 'Failed to capture the photo.');
    } catch (e, stackTrace) {
      logger.e('Prediction failed', error: e, stackTrace: stackTrace);
      Get.snackbar('Prediction Failed', 'Something went wrong.');
    } finally {
      if (!isClosed) isProcessing.value = false;
      if (image != null) await _deleteQuietly(image.path);
    }
  }

  void resetPrediction() => predictedHeight.value = '';

  /// Removes the captured photo from the cache directory once uploaded.
  Future<void> _deleteQuietly(String path) async {
    try {
      await File(path).delete();
    } on FileSystemException {
      // Not critical: the OS clears the cache directory eventually.
    }
  }

  @override
  void onClose() {
    cameraController?.dispose();
    super.onClose();
  }
}
