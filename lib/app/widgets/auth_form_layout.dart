import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:higrow/app/constants/app_colors.dart';
import 'package:higrow/app/core/controllers/auth_form_controller.dart';
import 'package:higrow/app/widgets/input_field.dart';

/// Shared layout of the login and register screens.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    super.key,
    required this.controller,
    required this.title,
    required this.submitLabel,
    required this.footerPrompt,
    required this.footerActionLabel,
    required this.onFooterAction,
  });

  final AuthFormController controller;
  final String title;
  final String submitLabel;
  final String footerPrompt;
  final String footerActionLabel;
  final VoidCallback onFooterAction;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder:
              (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 35),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: AutofillGroup(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          height: 34,
                          width: 102,
                          child: Image.asset('assets/images/logo.png'),
                        ),
                        const SizedBox(height: 60),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: AppColors.black,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Obx(
                          () => InputField(
                            hintText: 'Email',
                            controller: controller.emailController,
                            errorText: controller.emailError.value,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => InputField(
                            hintText: 'Password',
                            controller: controller.passwordController,
                            obscureText: true,
                            errorText: controller.passwordError.value,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => controller.submit(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: controller.submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            child: Obx(
                              () =>
                                  controller.isLoading.value
                                      ? const SizedBox.square(
                                        dimension: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.white,
                                        ),
                                      )
                                      : Text(
                                        submitLabel,
                                        style: GoogleFonts.inter(
                                          color: AppColors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              footerPrompt,
                              style: GoogleFonts.inter(
                                color: AppColors.grey,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: onFooterAction,
                              child: Text(
                                footerActionLabel,
                                style: GoogleFonts.inter(
                                  color: AppColors.orange,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
