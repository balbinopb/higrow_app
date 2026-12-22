import 'package:higrow/app/core/controllers/auth_form_controller.dart';

class LoginController extends AuthFormController {
  LoginController({super.authServices});

  @override
  Future<void> authenticate(String email, String password) =>
      authServices.login(email, password);

  @override
  void onAuthRejected() => passwordError.value = 'Invalid email or password';
}
