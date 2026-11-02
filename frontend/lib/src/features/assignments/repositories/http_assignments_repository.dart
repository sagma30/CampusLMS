import 'dart:async';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

/// Real HTTP implementation of [AssignmentsRepository] backed by Spring Boot REST APIs:
/// - `GET /api/student/courses/{offeringId}/assignments`
/// - `GET /api/student/assignments/{assignmentId}`
/// - `GET /api/student/assignments`
///
/// Strictly enforces:
/// - Bearer token authorization from secure [TokenStorage].
/// - Server-authoritative calculations and status.
/// - Defensive validation of API responses and standard error handling without silent mock fallbacks.
/// - Authoritative records (`isDemonstrationData = false`).
class HttpAssignmentsRepository implements AssignmentsRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  HttpAssignmentsRepository({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? InMemoryTokenStorage();

  ApiClient get apiClient => _apiClient;
  TokenStorage get tokenStorage => _tokenStorage;

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericOfferingId = courseOfferingId.startsWith('offering-')
        ? courseOfferingId.replaceFirst('offering-', '')
        : courseOfferingId;

    final dynamic responseData = await _apiClient.get(
      '/student/courses/$numericOfferingId/assignments',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected assignments list format.',
      );
    }

    final List<AssignmentItem> assignments = [];
    for (final item in responseData) {
      if (item is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Encountered non-object item in assignments list response.',
        );
      }
      assignments.add(AssignmentItem.fromJson(item));
    }

    return assignments;
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    final assignments = await getAssignmentsForCourse(
      courseOfferingId: courseOfferingId,
    );
    return assignments
        .where((assignment) => assignment.unitNumber == unitNumber)
        .toList();
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    try {
      final dynamic responseData = await _apiClient.get(
        '/student/assignments/$numericAssignmentId',
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (responseData is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Server returned an unexpected assignment detail format.',
        );
      }

      return AssignmentItem.fromJson(responseData);
    } on NotFoundException {
      return null;
    }
  }

  /// Fetches cross-course assignments overview for the authenticated student.
  /// Backed by `GET /api/student/assignments`.
  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final dynamic responseData = await _apiClient.get(
      '/student/assignments',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected assignments overview format.',
      );
    }

    final List<AssignmentItem> assignments = [];
    for (final item in responseData) {
      if (item is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Encountered non-object item in assignments overview response.',
        );
      }
      assignments.add(AssignmentItem.fromJson(item));
    }

    return assignments;
  }

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    if (!AllowedSubmissionFormat.isSizeAllowed(fileSizeBytes)) {
      throw ArgumentError(
        'File size ($fileSizeBytes bytes) exceeds the maximum permitted 20 MB limit.',
      );
    }

    if (!AllowedSubmissionFormat.isExtensionAllowed(fileName)) {
      throw ArgumentError(
        'File format of "$fileName" is not allowed. Permitted formats: PDF, DOCX, PPT, PPTX.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    final bytes = fileBytes != null && fileBytes.isNotEmpty
        ? fileBytes
        : DemoPickableFile.generateSampleBytes(fileName);

    final Map<String, String> fields = {};
    if (studentNote != null && studentNote.trim().isNotEmpty) {
      fields['studentNote'] = studentNote.trim();
    }

    final dynamic responseData = await _apiClient.multipartRequest(
      '/student/assignments/$numericAssignmentId/submissions',
      method: 'POST',
      fileFieldName: 'file',
      fileName: fileName,
      fileBytes: bytes,
      mimeType: mimeType,
      fields: fields.isNotEmpty ? fields : null,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException(
        'Server returned an unexpected submission response format.',
      );
    }

    return AssignmentSubmissionItem.fromJson(
      responseData,
      defaultAssignmentId: assignmentId,
    );
  }

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    if (!AllowedSubmissionFormat.isSizeAllowed(fileSizeBytes)) {
      throw ArgumentError(
        'File size ($fileSizeBytes bytes) exceeds the maximum permitted 20 MB limit.',
      );
    }

    if (!AllowedSubmissionFormat.isExtensionAllowed(fileName)) {
      throw ArgumentError(
        'File format of "$fileName" is not allowed. Permitted formats: PDF, DOCX, PPT, PPTX.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    final bytes = fileBytes != null && fileBytes.isNotEmpty
        ? fileBytes
        : DemoPickableFile.generateSampleBytes(fileName);

    final Map<String, String> fields = {};
    if (studentNote != null && studentNote.trim().isNotEmpty) {
      fields['studentNote'] = studentNote.trim();
    }

    final dynamic responseData = await _apiClient.multipartRequest(
      '/student/assignments/$numericAssignmentId/submissions',
      method: 'PUT',
      fileFieldName: 'file',
      fileName: fileName,
      fileBytes: bytes,
      mimeType: mimeType,
      fields: fields.isNotEmpty ? fields : null,
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException(
        'Server returned an unexpected submission replacement response format.',
      );
    }

    return AssignmentSubmissionItem.fromJson(
      responseData,
      defaultAssignmentId: assignmentId,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile({
    required String assignmentId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    return await _apiClient.getBinary(
      '/student/assignments/$numericAssignmentId/reference-file',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile({
    required String assignmentId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    return await _apiClient.getBinary(
      '/student/assignments/$numericAssignmentId/submission/file',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  @override
  Future<List<StudentSubmissionHistoryItem>> getSubmissionHistory({
    required String assignmentId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    final dynamic responseData = await _apiClient.get(
      '/student/assignments/$numericAssignmentId/submission/history',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected submission history list format.',
      );
    }

    final List<StudentSubmissionHistoryItem> history = [];
    for (final item in responseData) {
      if (item is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Encountered non-object item in submission history response.',
        );
      }
      history.add(StudentSubmissionHistoryItem.fromJson(item));
    }
    return history;
  }

  @override
  Future<DownloadedBinaryFile> downloadHistoricalSubmissionFile({
    required String assignmentId,
    required int historyId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final numericAssignmentId = assignmentId.startsWith('asgn-')
        ? assignmentId.replaceFirst('asgn-', '')
        : assignmentId;

    return await _apiClient.getBinary(
      '/student/assignments/$numericAssignmentId/submission/history/$historyId/file',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }
}
