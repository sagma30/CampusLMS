import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';

/// Contract for teacher attendance operations.
abstract class TeacherAttendanceRepository {
  /// Retrieves the authorized lectures for the authenticated teacher.
  Future<List<TeacherLectureSession>> getAuthorizedLectures();

  /// Retrieves the student roster for a specific lecture session.
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId);

  /// Submits attendance records for a lecture session.
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  });

  /// Retrieves assigned course offerings for the authenticated teacher.
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings();

  /// Creates a new lecture session.
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload);
}

/// Production implementation of [TeacherAttendanceRepository] utilizing Spring Boot APIs.
class HttpTeacherAttendanceRepository implements TeacherAttendanceRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpTeacherAttendanceRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  Future<Map<String, String>> _getAuthHeaders() async {
    final String? token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('No active authentication session. Please sign in.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/lectures',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherLectureSession.fromJson(item))
          .toList();
    }
    throw const MalformedResponseException('Expected a list of lectures from /api/teacher/lectures');
  }

  @override
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/lectures/$lectureSessionId/roster',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return TeacherLectureRoster.fromJson(response);
    }
    throw MalformedResponseException('Expected a roster object from /api/teacher/lectures/$lectureSessionId/roster');
  }

  @override
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  }) async {
    final headers = await _getAuthHeaders();
    final body = {
      'records': records.map((r) => r.toJson()).toList(),
      if (correctionReason != null && correctionReason.trim().isNotEmpty)
        'correctionReason': correctionReason.trim(),
    };

    final response = await apiClient.post(
      '/api/teacher/lectures/$lectureSessionId/attendance',
      headers: headers,
      body: body,
    );

    if (response is Map<String, dynamic>) {
      return TeacherAttendanceSubmissionResult.fromJson(response);
    }
    throw MalformedResponseException('Expected response object from /api/teacher/lectures/$lectureSessionId/attendance');
  }

  @override
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/lectures/assigned-courses',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherCourseOption.fromJson(item))
          .toList();
    }
    throw const MalformedResponseException('Expected a list of assigned courses from /api/teacher/lectures/assigned-courses');
  }

  @override
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/teacher/lectures',
      headers: headers,
      body: payload.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return TeacherLectureSession.fromJson(response);
    }
    throw const MalformedResponseException('Expected created lecture session object from /api/teacher/lectures');
  }
}

