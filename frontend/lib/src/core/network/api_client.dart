import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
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

  /// Performs an HTTP Multipart request for file uploads and replacements.
  Future<dynamic> multipartRequest(
    String path, {
    required String method,
    required String fileFieldName,
    required String fileName,
    required List<int> fileBytes,
    String? mimeType,
    Map<String, String>? fields,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    MediaType? contentType;
    if (mimeType != null && mimeType.contains('/')) {
      try {
        contentType = MediaType.parse(mimeType);
      } catch (_) {
        // Fall back to default octet-stream if unparseable
      }
    }

    final file = http.MultipartFile.fromBytes(
      fileFieldName,
      fileBytes,
      filename: fileName,
      contentType: contentType,
    );

    return sendMultipart(
      path,
      method: method,
      files: [file],
      fields: fields,
      headers: headers,
      timeout: timeout,
    );
  }

  /// Performs an HTTP Multipart request with multiple files or parts.
  Future<dynamic> sendMultipart(
    String path, {
    required String method,
    required List<http.MultipartFile> files,
    Map<String, String>? fields,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    final Uri uri = _buildUri(path);
    final request = http.MultipartRequest(method, uri);

    request.headers['Accept'] = 'application/json';
    if (headers != null) {
      request.headers.addAll(headers);
    }

    if (fields != null) {
      request.fields.addAll(fields);
    }

    request.files.addAll(files);

    try {
      final http.StreamedResponse streamedResponse =
          await _client.send(request).timeout(timeout);
      final http.Response response =
          await http.Response.fromStream(streamedResponse);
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

  /// Performs an HTTP GET request expecting a binary file response.
  /// Strictly does not decode the body as UTF-8 or JSON.
  Future<DownloadedBinaryFile> getBinary(
    String path, {
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 45),
  }) async {
    final Uri uri = _buildUri(path);
    final Map<String, String> requestHeaders = {
      'Accept': '*/*',
      ...?headers,
    };

    try {
      final http.Response response = await _client
          .get(uri, headers: requestHeaders)
          .timeout(timeout);

      final int statusCode = response.statusCode;
      if (statusCode >= 200 && statusCode < 300) {
        final contentDisposition = response.headers['content-disposition'] ??
            response.headers['Content-Disposition'];
        final contentType = response.headers['content-type'] ??
            response.headers['Content-Type'];
        final fileName = parseFilenameFromContentDisposition(contentDisposition);
        final bytes = response.bodyBytes;

        return DownloadedBinaryFile(
          bytes: bytes,
          fileName: fileName,
          contentType: contentType,
          contentLength: bytes.length,
        );
      }

      // If status >= 400, process standard error mapping
      _processResponse(response);
      throw ApiException(
        'Download request failed with status $statusCode',
        statusCode: statusCode,
      );
    } on SocketException {
      throw const NetworkException('Unable to reach the server. Please check your connection.');
    } on TimeoutException {
      throw const NetworkException('Download connection timed out. Please try again.');
    } on http.ClientException {
      throw const NetworkException('Network error occurred during file download.');
    } on ApiException {
      rethrow;
    } catch (e) {
      if (e is Exception && e.toString().contains('SocketException')) {
        throw const NetworkException('Unable to reach the server. Please check your connection.');
      }
      throw ApiException('An unexpected error occurred during download: ${e.toString()}');
    }
  }

  /// Parses filename parameter from Content-Disposition header.
  static String? parseFilenameFromContentDisposition(String? contentDisposition) {
    if (contentDisposition == null || contentDisposition.isEmpty) return null;
    final regExp = RegExp(
      r"""filename\*?=(?:UTF-8'')?(?:"([^"]+)"|([^;\s]+))""",
      caseSensitive: false,
    );
    final match = regExp.firstMatch(contentDisposition);
    if (match != null) {
      final raw = match.group(1) ?? match.group(2);
      if (raw != null) {
        return Uri.decodeComponent(raw.trim());
      }
    }
    return null;
  }

  void close() {
    _client.close();
  }
}

/// Represents a downloaded binary file with raw bytes and server-provided headers.
class DownloadedBinaryFile {
  final List<int> bytes;
  final String? fileName;
  final String? contentType;
  final int contentLength;

  const DownloadedBinaryFile({
    required this.bytes,
    this.fileName,
    this.contentType,
    required this.contentLength,
  });

  Uint8List get byteData =>
      bytes is Uint8List ? (bytes as Uint8List) : Uint8List.fromList(bytes);
}
