import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:higrow/app/constants/app_colors.dart';
import 'package:higrow/app/modules/camera/controllers/cam_controller.dart';

class CameraView extends GetView<CamController> {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Camera', style: TextStyle(color: AppColors.white)),
        centerTitle: true,
        backgroundColor: AppColors.yellow2,
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: Obx(() {
        final error = controller.errorMessage.value;
        if (error != null) return _buildError(error);

        final cameraController = controller.cameraController;
        if (!controller.isInitialized.value || cameraController == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CameraPreview(cameraController),
                ),
              ),
              const SizedBox(height: 20),
              if (controller.predictedHeight.value.isNotEmpty)
                Text(
                  'Height: ${controller.predictedHeight.value}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: controller.captureAndPredict,
                icon:
                    controller.isProcessing.value
                        ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                        : null,
                label: Text(
                  controller.isProcessing.value
                      ? 'Measuring...'
                      : 'Capture & Predict Height',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.yellow2,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  textStyle: const TextStyle(fontSize: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              ElevatedButton.icon(
                onPressed: controller.resetPrediction,
                icon: const Icon(Icons.refresh),
                label: const Text('Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey[700],
                  foregroundColor: AppColors.white,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography, size: 48, color: AppColors.grey),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.initializeCamera,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.yellow2,
                foregroundColor: AppColors.white,
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
