import 'dart:io';

import 'package:higrow/app/constants/api_endpoints.dart';
import 'package:higrow/app/core/utils/logger.dart';
import 'package:higrow/app/data/models/height_record.dart';
import 'package:higrow/app/data/services/api_client.dart';
import 'package:higrow/app/data/services/token_storage.dart';
import 'package:http/http.dart' as http;

/// Height prediction and measurement history API.
class HeightServices {
  HeightServices({ApiClient? client, TokenStorage? tokenStorage})
    : _client = client ?? ApiClient(),
      _tokenStorage = tokenStorage ?? TokenStorage();

  final ApiClient _client;
  final TokenStorage _tokenStorage;

  /// Uploads [file], asks the backend to predict the height and returns it
  /// formatted as `"<value> cm"`.
  ///
  /// Throws [ApiException] on failure.
  Future<String> uploadAndPredict(File file) async {
    final token = await _requireToken();

    final upload = await _client.postFile(
      ApiEndpoints.heightUploadPhoto,
      field: 'photo',
      filePath: file.path,
      token: token,
    );
    _ensureSuccess(upload, 'Failed to upload the photo.');

    final uploadData = ApiClient.decode(upload);
    final id = uploadData is Map ? uploadData['id'] : null;
    if (id == null) {
      throw const ApiException('Unexpected response from the server.');
    }

    final submit = await _client.post(
      ApiEndpoints.heightSubmitData,
      token: token,
      body: {'id': id},
    );
    _ensureSuccess(submit, 'Failed to predict the height.');

    final result = ApiClient.decode(submit);
    final height = result is Map ? result['height_cm'] : null;
    if (height == null) {
      throw const ApiException('Unexpected response from the server.');
    }
    return '$height cm';
  }

  /// Fetches all measurements of the current user.
  ///
  /// Throws [ApiException] on failure.
  Future<List<HeightRecord>> fetchRecords() async {
    final token = await _requireToken();

    final response = await _client.get(
      ApiEndpoints.heightRecords,
      token: token,
    );
    _ensureSuccess(response, 'Failed to load measurements.');

    final data = ApiClient.decode(response);
    if (data is! List) {
      throw const ApiException('Unexpected response from the server.');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(HeightRecord.fromJson)
        .toList();
  }

  Future<String> _requireToken() async {
    final token = await _tokenStorage.read();
    if (token == null) {
      throw const ApiException(
        'Your session has expired. Please log in again.',
        statusCode: 401,
      );
    }
    return token;
  }

  void _ensureSuccess(http.Response response, String message) {
    if (ApiClient.isSuccess(response)) return;
    // Log the body for debugging but keep server details out of the UI.
    logger.w('$message (${response.statusCode}): ${response.body}');
    throw ApiException(message, statusCode: response.statusCode);
  }
}
