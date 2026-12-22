import 'package:higrow/app/constants/api_endpoints.dart';
import 'package:higrow/app/core/utils/logger.dart';
import 'package:higrow/app/data/services/api_client.dart';
import 'package:higrow/app/data/services/token_storage.dart';

/// Authentication and user profile API.
class AuthServices {
  AuthServices({ApiClient? client, TokenStorage? tokenStorage})
    : _client = client ?? ApiClient(),
      _tokenStorage = tokenStorage ?? TokenStorage();

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  /// Registers a new account and stores its token.
  ///
  /// Throws [ApiException] on failure.
  Future<void> register(String email, String password) =>
      _authenticate(ApiEndpoints.authRegister, email, password);

  /// Logs in and stores the returned token.
  ///
  /// Throws [ApiException] on failure.
  Future<void> login(String email, String password) =>
      _authenticate(ApiEndpoints.authLogin, email, password);

  /// Returns the current user's profile, or `null` when not logged in or the
  /// request fails.
  Future<Map<String, dynamic>?> getProfile() async {
    final token = await _tokenStorage.read();
    if (token == null) return null;

    try {
      final response = await _client.get(ApiEndpoints.profile, token: token);
      if (!ApiClient.isSuccess(response)) {
        logger.w('Profile request failed (${response.statusCode})');
        return null;
      }
      final data = ApiClient.decode(response);
      if (data is! Map<String, dynamic>) return null;
      // Some backends wrap the profile in a "user" object.
      final user = data['user'];
      return user is Map<String, dynamic> ? user : data;
    } on ApiException catch (e) {
      logger.w('Profile request failed: ${e.message}');
      return null;
    }
  }

  Future<void> logout() => _tokenStorage.clear();

  Future<String?> getToken() => _tokenStorage.read();

  Future<bool> isLoggedIn() async => await _tokenStorage.read() != null;

  Future<void> _authenticate(String url, String email, String password) async {
    final response = await _client.post(
      url,
      body: {'email': email, 'password': password},
    );

    if (!ApiClient.isSuccess(response)) {
      throw ApiException(
        'Authentication failed.',
        statusCode: response.statusCode,
      );
    }

    final data = ApiClient.decode(response);
    final token = data is Map ? data['token'] : null;
    if (token is! String || token.isEmpty) {
      throw const ApiException('Unexpected response from the server.');
    }
    await _tokenStorage.save(token);
  }
}
