import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:frontend/src/core/config/api_config.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';

/// Reusable HTTP API client.
/// 
/// Strictly never logs credentials, tokens, or private request headers.
class ApiClient {
  final http.Client _client;
  final String _baseUrl;

  ApiClient({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = (baseUrl ?? ApiConfig.baseUrl).replaceAll(RegExp(r'/+$'), '');

  String get baseUrl => _baseUrl;

  /// Performs an HTTP POST request.
  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final Uri uri = _buildUri(path);
    final Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };

    final String? encodedBody = body != null ? jsonEncode(body) : null;

    try {
      final http.Response response = await _client
          .post(uri, headers: requestHeaders, body: encodedBody)
          .timeout(timeout);
      return _processResponse(response);
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred. Please verify your connection.');
    } on FormatException {
      throw const MalformedResponseException('Received an invalid response format from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Performs an HTTP PUT request.
  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final Uri uri = _buildUri(path);
    final Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };

    final String? encodedBody = body != null ? jsonEncode(body) : null;

    try {
      final http.Response response = await _client
          .put(uri, headers: requestHeaders, body: encodedBody)
          .timeout(timeout);
      return _processResponse(response);
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred. Please verify your connection.');
    } on FormatException {
      throw const MalformedResponseException('Received an invalid response format from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Performs an HTTP PATCH request.
  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final Uri uri = _buildUri(path);
    final Map<String, String> requestHeaders = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };

    final String? encodedBody = body != null ? jsonEncode(body) : null;

    try {
      final http.Response response = await _client
          .patch(uri, headers: requestHeaders, body: encodedBody)
          .timeout(timeout);
      return _processResponse(response);
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred. Please verify your connection.');
    } on FormatException {
      throw const MalformedResponseException('Received an invalid response format from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Performs an HTTP GET request.
  Future<dynamic> get(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final Uri uri = _buildUri(path, queryParameters: queryParameters);
    final Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      ...?headers,
    };

    try {
      final http.Response response = await _client
          .get(uri, headers: requestHeaders)
          .timeout(timeout);
      return _processResponse(response);
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred. Please verify your connection.');
    } on FormatException {
      throw const MalformedResponseException('Received an invalid response format from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  /// Performs an HTTP DELETE request.
  Future<dynamic> delete(
    String path, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 15),
  }) async {
    final Uri uri = _buildUri(path);
    final Map<String, String> requestHeaders = {
      'Accept': 'application/json',
      ...?headers,
    };

    try {
      final http.Response response = await _client
          .delete(uri, headers: requestHeaders)
          .timeout(timeout);
      return _processResponse(response);
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred. Please verify your connection.');
    } on FormatException {
      throw const MalformedResponseException('Received an invalid response format from the server.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred: ${e.toString()}');
    }
  }

  Uri _buildUri(String path, {Map<String, dynamic>? queryParameters}) {
    String cleanPath = path.startsWith('/') ? path : '/$path';
    if (_baseUrl.endsWith('/api') && cleanPath.startsWith('/api/')) {
      cleanPath = cleanPath.substring(4);
    }
    final Uri parsed = Uri.parse('$_baseUrl$cleanPath');
    if (queryParameters != null && queryParameters.isNotEmpty) {
      final Map<String, dynamic> merged = Map<String, dynamic>.from(parsed.queryParameters)
        ..addAll(queryParameters.map((k, v) => MapEntry(k, v.toString())));
      return parsed.replace(queryParameters: merged);
    }
    return parsed;
  }

  dynamic _processResponse(http.Response response) {
    dynamic jsonBody;
    if (response.body.isNotEmpty) {
      try {
        jsonBody = jsonDecode(response.body);
      } catch (_) {
        // Body is not JSON
      }
    }

    final int statusCode = response.statusCode;

    if (statusCode >= 200 && statusCode < 300) {
      return jsonBody ?? <String, dynamic>{};
    }

    String? serverMessage;
    if (jsonBody is Map<String, dynamic>) {
      serverMessage = jsonBody['message'] as String? ?? jsonBody['error'] as String?;
    }

    if (statusCode == 401) {
      throw InvalidCredentialsException(serverMessage ?? 'Incorrect ID or password. Please try again.');
    } else if (statusCode == 403) {
      throw AccountDeactivatedException(serverMessage ?? 'Account is deactivated. Contact administration.');
    } else if (statusCode == 400) {
      throw BadRequestException(serverMessage ?? 'Invalid request parameters.');
    } else if (statusCode == 404) {
      throw NotFoundException(serverMessage ?? 'Resource not found.');
    } else if (statusCode == 409) {
      throw ConflictException(serverMessage ?? 'Operation could not be completed due to a conflict.');
    } else if (statusCode >= 500) {
      throw ServerException(serverMessage ?? 'Server error. Please try again later.', statusCode);
    } else {
      throw ApiException(serverMessage ?? 'Request failed with status $statusCode', statusCode: statusCode);
    }
  }

  void close() {
    _client.close();
  }
}
