import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:higrow/app/core/utils/logger.dart';
import 'package:higrow/app/data/services/api_client.dart';
import 'package:higrow/app/data/services/auth_services.dart';
import 'package:higrow/app/routes/app_pages.dart';

/// Shared state and logic of the email/password forms (login and register).
abstract class AuthFormController extends GetxController {
  AuthFormController({AuthServices? authServices})
    : authServices = authServices ?? AuthServices();

  @protected
  final AuthServices authServices;

  final isLoading = false.obs;
  final emailError = RxnString();
  final passwordError = RxnString();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  /// Performs the actual request. Throws [ApiException] on failure.
  @protected
  Future<void> authenticate(String email, String password);

  /// Called when the server rejects the credentials (4xx response).
  @protected
  void onAuthRejected();

  @override
  void onInit() {
    super.onInit();
    // Clear a field's error as soon as the user edits it.
    emailController.addListener(() => emailError.value = null);
    passwordController.addListener(() => passwordError.value = null);
  }

  /// Validates the form and returns whether it can be submitted.
  bool validateFormFields() {
    emailError.value =
        emailController.text.trim().isEmpty ? 'Email is required' : null;
    passwordError.value =
        passwordController.text.trim().isEmpty ? 'Password is required' : null;
    return emailError.value == null && passwordError.value == null;
  }

  Future<void> submit() async {
    if (isLoading.value || !validateFormFields()) return;

    isLoading.value = true;
    try {
      await authenticate(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      clearFields();
      Get.offAllNamed(Routes.BOTTOM_NAV_BAR);
    } on ApiException catch (e) {
      if (e.isClientError) {
        onAuthRejected();
      } else {
        Get.snackbar('Something went wrong', e.message);
      }
    } catch (e, stackTrace) {
      logger.e('Authentication failed', error: e, stackTrace: stackTrace);
      Get.snackbar('Something went wrong', 'Please try again later.');
    } finally {
      if (!isClosed) isLoading.value = false;
    }
  }

  void clearFields() {
    emailController.clear();
    passwordController.clear();
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
