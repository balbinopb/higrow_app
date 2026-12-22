import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// An error the UI can show directly to the user.
///
/// [statusCode] is set when the server answered with a non-success status and
/// is `null` for transport failures (offline, timeout, bad response body).
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// True when the server rejected the request because of the client
  /// (wrong credentials, duplicate account, ...), as opposed to a server or
  /// network failure.
  bool get isClientError =>
      statusCode != null && statusCode! >= 400 && statusCode! < 500;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Thin wrapper around [http.Client] that adds timeouts, common headers and
/// maps low-level failures to [ApiException].
class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const Duration timeout = Duration(seconds: 30);

  Future<http.Response> get(String url, {String? token}) {
    return _send(
      () => _client.get(Uri.parse(url), headers: _headers(token: token)),
    );
  }

  Future<http.Response> post(String url, {String? token, Object? body}) {
    return _send(
      () => _client.post(
        Uri.parse(url),
        headers: _headers(token: token),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  /// Uploads a single file as `multipart/form-data` under [field].
  Future<http.Response> postFile(
    String url, {
    required String field,
    required String filePath,
    String? token,
  }) {
    return _send(() async {
      final request =
          http.MultipartRequest('POST', Uri.parse(url))
            ..headers.addAll(_headers(token: token, json: false))
            ..files.add(await http.MultipartFile.fromPath(field, filePath));
      return http.Response.fromStream(await _client.send(request));
    });
  }

  /// Decodes a JSON response body.
  static dynamic decode(http.Response response) {
    try {
      return jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        'Unexpected response from the server.',
        statusCode: response.statusCode,
      );
    }
  }

  static bool isSuccess(http.Response response) =>
      response.statusCode >= 200 && response.statusCode < 300;

  Map<String, String> _headers({String? token, bool json = true}) => {
    if (json) 'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    try {
      return await request().timeout(timeout);
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on IOException {
      throw const ApiException(
        'No internet connection. Please check your network and try again.',
      );
    } on http.ClientException {
      throw const ApiException('Could not reach the server. Please try again.');
    }
  }
}
