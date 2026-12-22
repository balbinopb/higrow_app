import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:higrow/app/routes/app_pages.dart';
import 'package:higrow/app/widgets/auth_form_layout.dart';

import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      controller: controller,
      title: 'Login to your account',
      submitLabel: 'Log In',
      footerPrompt: "Don't have an account?",
      footerActionLabel: 'Sign Up',
      onFooterAction: () {
        controller.clearFields();
        Get.toNamed(Routes.REGISTER);
      },
    );
  }
}
