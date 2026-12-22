import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:higrow/app/routes/app_pages.dart';
import 'package:higrow/app/widgets/auth_form_layout.dart';

import '../controllers/register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      controller: controller,
      title: 'Create New Account',
      submitLabel: 'Create Account',
      footerPrompt: 'Have an account?',
      footerActionLabel: 'Log In',
      onFooterAction: () {
        // Register is opened from Login, so go back instead of stacking a
        // second Login page (which would share and later dispose the same
        // LoginController).
        if (Get.previousRoute == Routes.LOGIN) {
          Get.back();
        } else {
          Get.offAllNamed(Routes.LOGIN);
        }
      },
    );
  }
}
