import 'package:get/get.dart';
import 'package:higrow/app/data/services/auth_services.dart';
import 'package:higrow/app/routes/app_pages.dart';

class ProfileController extends GetxController {
  ProfileController({AuthServices? authServices})
    : _authServices = authServices ?? AuthServices();

  final AuthServices _authServices;
  final userProfile = <String, dynamic>{}.obs;

  String get email => userProfile['email']?.toString() ?? '';

  /// Display name derived from the e-mail's local part, e.g.
  /// "jane.doe@mail.com" -> "Jane.doe".
  String get username {
    final address = email;
    final atIndex = address.indexOf('@');
    if (atIndex <= 0) return '';
    final name = address.substring(0, atIndex);
    return name[0].toUpperCase() + name.substring(1);
  }

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final profile = await _authServices.getProfile();
    if (profile != null && !isClosed) userProfile.assignAll(profile);
  }

  Future<void> logout() async {
    await _authServices.logout();
    Get.offAllNamed(Routes.LOGIN);
  }
}
