import 'package:higrow/app/core/controllers/auth_form_controller.dart';

class RegisterController extends AuthFormController {
  RegisterController({super.authServices});

  @override
  Future<void> authenticate(String email, String password) =>
      authServices.register(email, password);

  @override
  void onAuthRejected() => emailError.value = 'Email may already be registered';
}
