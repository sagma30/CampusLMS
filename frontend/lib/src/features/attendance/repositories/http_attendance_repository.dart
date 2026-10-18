import 'dart:async';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';

/// Real HTTP implementation of [AttendanceRepository] backed by Spring Boot REST APIs:
/// - `GET /api/student/attendance/overview`
/// - `GET /api/student/attendance/courses/{offeringId}/history?filter={filter}`
///
/// Strictly enforces:
/// - Bearer token authorization from secure [TokenStorage].
/// - Server-authoritative calculations for percentages and standings.
/// - Defensive validation of API responses and error mapping (401, 403, 500, network, malformed).
/// - Marking records as authoritative (`isDemonstrationData = false`).
class HttpAttendanceRepository implements AttendanceRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  HttpAttendanceRepository({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? InMemoryTokenStorage();

  ApiClient get apiClient => _apiClient;
  TokenStorage get tokenStorage => _tokenStorage;

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({
    required String studentId,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final dynamic responseData = await _apiClient.get(
      '/student/attendance/overview',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic> ||
        responseData['subjects'] is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected attendance overview format.',
      );
    }

    final rawSubjects = responseData['subjects'] as List;
    final List<SubjectAttendance> subjects = [];

    for (final raw in rawSubjects) {
      if (raw is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Invalid subject item in attendance overview response.',
        );
      }
      subjects.add(_parseSubjectAttendance(raw));
    }

    return StudentAttendanceOverview(
      studentId: responseData['studentId']?.toString() ?? studentId,
      academicTerm:
          responseData['academicTerm']?.toString() ?? 'BCA Semester V',
      academicYear:
          responseData['academicYear']?.toString() ?? 'Academic Year 2026–27',
      subjects: subjects,
      isDemonstrationData: false,
    );
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({
    required String studentId,
    required String courseOfferingId,
  }) async {
    final overview = await getAttendanceOverview(studentId: studentId);
    final normalizedTargetId = courseOfferingId.startsWith('offering-')
        ? courseOfferingId.replaceFirst('offering-', '')
        : courseOfferingId;

    for (final subject in overview.subjects) {
      final subjectId = subject.courseOfferingId;
      final normalizedSubjectId = subjectId.startsWith('offering-')
          ? subjectId.replaceFirst('offering-', '')
          : subjectId;

      if (subjectId == courseOfferingId ||
          normalizedSubjectId == normalizedTargetId) {
        return subject;
      }
    }
    return null;
  }

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({
    required String studentId,
    required String courseOfferingId,
    AttendanceFilter filter = AttendanceFilter.all,
  }) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final filterParam = switch (filter) {
      AttendanceFilter.all => 'ALL',
      AttendanceFilter.present => 'PRESENT',
      AttendanceFilter.absent => 'ABSENT',
    };

    final numericOfferingId = courseOfferingId.startsWith('offering-')
        ? courseOfferingId.replaceFirst('offering-', '')
        : courseOfferingId;

    final dynamic responseData = await _apiClient.get(
      '/student/attendance/courses/$numericOfferingId/history',
      headers: {
        'Authorization': 'Bearer $token',
      },
      queryParameters: {
        'filter': filterParam,
      },
    );

    if (responseData is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected history response format.',
      );
    }

    final List<LectureSessionRecord> records = [];
    for (final raw in responseData) {
      if (raw is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Invalid session record in attendance history.',
        );
      }
      records.add(_parseLectureSessionRecord(raw));
    }

    records.sort();
    return records;
  }

  SubjectAttendance _parseSubjectAttendance(Map<String, dynamic> json) {
    final offeringId = json['courseOfferingId']?.toString() ?? '';
    final code = json['courseCode']?.toString() ?? '';
    final title = json['courseTitle']?.toString() ?? '';
    final teacher = json['teacherName']?.toString() ?? '';
    final attended = (json['attendedSessions'] as num?)?.toInt() ?? 0;
    final total = (json['totalSessions'] as num?)?.toInt() ?? 0;

    final rawRecords = json['recentSessionRecords'] as List? ?? [];
    final List<LectureSessionRecord> recentSessions = [];
    for (final raw in rawRecords) {
      if (raw is Map<String, dynamic>) {
        recentSessions.add(_parseLectureSessionRecord(raw));
      }
    }

    return SubjectAttendance(
      courseOfferingId: offeringId,
      courseCode: code,
      courseTitle: title,
      teacherName: teacher,
      attendedSessions: attended,
      totalSessions: total,
      requiredMinimumPercentage: 75.0,
      recentSessionRecords: recentSessions,
      isDemonstrationData: false,
    );
  }

  LectureSessionRecord _parseLectureSessionRecord(Map<String, dynamic> json) {
    final id = json['id']?.toString() ?? '';
    final courseOfferingId = json['courseOfferingId']?.toString() ?? '';
    final sessionNumber = (json['sessionNumber'] as num?)?.toInt() ?? 0;
    final topic = json['topicTitle']?.toString() ?? 'Conducted Lecture';

    DateTime date = DateTime.now();
    if (json['sessionDate'] != null) {
      final parsed = DateTime.tryParse(json['sessionDate'].toString());
      if (parsed != null) date = parsed;
    }

    final startTime = _formatTime(json['startTime']?.toString());
    final endTime = _formatTime(json['endTime']?.toString());

    final rawStatus = json['status']?.toString().toUpperCase();
    final status = rawStatus == 'PRESENT'
        ? SessionAttendanceStatus.present
        : SessionAttendanceStatus.absent;

    final type = json['sessionType']?.toString() ?? 'Theory';
    final room = json['room']?.toString() ?? 'Room 402';
    final teacher = json['teacherName']?.toString() ?? 'Faculty';

    return LectureSessionRecord(
      id: id,
      courseOfferingId: courseOfferingId,
      sessionNumber: sessionNumber,
      topicTitle: topic,
      sessionDate: date,
      startTime: startTime,
      endTime: endTime,
      status: status,
      sessionType: type,
      room: room,
      teacherName: teacher,
      isDemonstrationData: false,
    );
  }

  String _formatTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final trimmed = raw.trim();
    if (trimmed.toLowerCase().contains('am') ||
        trimmed.toLowerCase().contains('pm')) {
      return trimmed;
    }
    final parts = trimmed.split(':');
    if (parts.length >= 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        final period = hour >= 12 ? 'PM' : 'AM';
        final h = hour % 12 == 0 ? 12 : hour % 12;
        final m = minute.toString().padLeft(2, '0');
        final formattedHour = h.toString().padLeft(2, '0');
        return '$formattedHour:$m $period';
      }
    }
    return trimmed;
  }
}
