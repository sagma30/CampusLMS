import 'dart:async';

import 'package:frontend/src/features/attendance/models/attendance_models.dart';
export 'package:frontend/src/features/attendance/repositories/http_attendance_repository.dart';

/// Abstract contract for student attendance data access.
///
/// Designed to align with future Spring Boot backend endpoints:
/// - `GET /api/students/{studentId}/attendance/overview`
/// - `GET /api/students/{studentId}/attendance/courses/{offeringId}`
/// - `GET /api/students/{studentId}/attendance/courses/{offeringId}/history?filter={filter}`
abstract class AttendanceRepository {
  /// Retrieves aggregate attendance overview and subject summaries for [studentId].
  Future<StudentAttendanceOverview> getAttendanceOverview({
    required String studentId,
  });

  /// Retrieves detailed attendance and recent session logs for a specific subject offering.
  Future<SubjectAttendance?> getSubjectAttendance({
    required String studentId,
    required String courseOfferingId,
  });

  /// Retrieves filtered lecture session history for a specific subject offering.
  Future<List<LectureSessionRecord>> getSubjectHistory({
    required String studentId,
    required String courseOfferingId,
    AttendanceFilter filter = AttendanceFilter.all,
  });
}

/// [DEMONSTRATION ONLY]: In-memory mock attendance repository providing student fixtures.
///
/// DISCLAIMER: The fixtures in this repository are purely fictional demonstration data
/// created for client testing and UI verification for BCA Semester V.
/// They DO NOT represent the official academic attendance of MET Institute of Management.
/// Real exam-form eligibility enforcement is NOT applied.
///
/// NOTE ON AGGREGATE METRICS:
/// The aggregate attendance metrics (187 / 225 = 83.1%) are derived directly from the
/// authoritative sum of individual subject totals, rather than hardcoding the
/// reference screenshot's detached card figure (142 / 167 = 85.0%).
class MockAttendanceRepository implements AttendanceRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;
  final Map<String, List<SubjectAttendance>>? customStudentSubjects;

  const MockAttendanceRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
    this.customStudentSubjects,
  });

  /// Established enrolled student ID for demonstration workflows.
  static const String defaultDemonstrationStudentId = 'student-saniya';

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({
    required String studentId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw const AttendanceException(
        'Simulated network error while fetching attendance overview.',
      );
    }

    final subjects = _getSubjectsForStudent(studentId);
    return StudentAttendanceOverview(
      studentId: studentId,
      academicTerm: 'BCA Semester V',
      academicYear: 'Academic Year 2026–27',
      subjects: subjects,
      isDemonstrationData: true,
    );
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({
    required String studentId,
    required String courseOfferingId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw const AttendanceException(
        'Simulated network error while fetching subject attendance details.',
      );
    }

    final subjects = _getSubjectsForStudent(studentId);
    final matchIndex =
        subjects.indexWhere((s) => s.courseOfferingId == courseOfferingId);
    if (matchIndex == -1) return null;
    return subjects[matchIndex];
  }

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({
    required String studentId,
    required String courseOfferingId,
    AttendanceFilter filter = AttendanceFilter.all,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw const AttendanceException(
        'Simulated network error while fetching attendance session history.',
      );
    }

    final subject = await getSubjectAttendance(
      studentId: studentId,
      courseOfferingId: courseOfferingId,
    );
    if (subject == null) return const <LectureSessionRecord>[];

    final records = subject.recentSessionRecords;
    return switch (filter) {
      AttendanceFilter.all => records,
      AttendanceFilter.present =>
        records.where((r) => r.isPresent).toList(),
      AttendanceFilter.absent =>
        records.where((r) => r.isAbsent).toList(),
    };
  }

  /// Resolves subject attendance records scoped to [studentId].
  ///
  /// Supports demonstration ID aliases and fallbacks aligned with [MockCoursesRepository],
  /// while preserving strict isolation for explicit empty or unknown student test IDs.
  List<SubjectAttendance> _getSubjectsForStudent(String studentId) {
    if (customStudentSubjects != null) {
      final normalizedId = studentId.toLowerCase().trim();
      return customStudentSubjects![studentId] ??
          customStudentSubjects![normalizedId] ??
          const <SubjectAttendance>[];
    }

    final normalizedId = studentId.toLowerCase().trim();
    if (normalizedId == defaultDemonstrationStudentId ||
        normalizedId == 'saniya' ||
        normalizedId == '24' ||
        normalizedId == '#24' ||
        normalizedId == 'met-2024-8841') {
      return _defaultSaniyaSubjects;
    } else if (normalizedId.isEmpty ||
        normalizedId == 'student-empty' ||
        normalizedId.startsWith('unknown-')) {
      // Explicit isolation for unenrolled, fresh, or unknown test student IDs
      return const <SubjectAttendance>[];
    }

    // Fallback: If an ordinary interactive demo ID is entered (e.g. college login ID), default to Saniya's subjects
    return _defaultSaniyaSubjects;
  }

  /// Sample recent lecture session history for Cloud Computing (IT-305).
  ///
  /// Reconciles with the Figma visual reference (docs/ui-references/attendance-history.png).
  /// Note: Distinguishes this 6-session recent sample history log from the 50 total held sessions.
  static final List<LectureSessionRecord> _cloudComputingRecentSessions = [
    LectureSessionRecord(
      id: 'sess-it305-50',
      courseOfferingId: 'offering-it305',
      sessionNumber: 50,
      topicTitle: 'Lecture 50: Virtualization Architecture',
      sessionDate: DateTime(2026, 9, 15, 11, 0),
      startTime: '11:00 AM',
      endTime: '12:00 PM',
      status: SessionAttendanceStatus.present,
      sessionType: 'Theory',
      room: 'Room 405',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
    LectureSessionRecord(
      id: 'sess-it305-49',
      courseOfferingId: 'offering-it305',
      sessionNumber: 49,
      topicTitle: 'Lecture 49: Cloud Storage Models',
      sessionDate: DateTime(2026, 9, 13, 10, 0),
      startTime: '10:00 AM',
      endTime: '11:00 AM',
      status: SessionAttendanceStatus.absent,
      sessionType: 'Theory',
      room: 'Room 405',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
    LectureSessionRecord(
      id: 'sess-it305-lab20',
      courseOfferingId: 'offering-it305',
      sessionNumber: 48,
      topicTitle: 'Lab 20: AWS EC2 Provisioning',
      sessionDate: DateTime(2026, 9, 12, 12, 45),
      startTime: '12:45 PM',
      endTime: '01:45 PM',
      status: SessionAttendanceStatus.present,
      sessionType: 'Lab (Practical)',
      room: 'Lab 2',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
    LectureSessionRecord(
      id: 'sess-it305-48',
      courseOfferingId: 'offering-it305',
      sessionNumber: 47,
      topicTitle: 'Lecture 48: Containerization & Docker',
      sessionDate: DateTime(2026, 9, 10, 10, 0),
      startTime: '10:00 AM',
      endTime: '11:00 AM',
      status: SessionAttendanceStatus.present,
      sessionType: 'Theory',
      room: 'Room 405',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
    LectureSessionRecord(
      id: 'sess-it305-47',
      courseOfferingId: 'offering-it305',
      sessionNumber: 46,
      topicTitle: 'Lecture 47: Serverless Microservices',
      sessionDate: DateTime(2026, 9, 8, 11, 0),
      startTime: '11:00 AM',
      endTime: '12:00 PM',
      status: SessionAttendanceStatus.absent,
      sessionType: 'Theory',
      room: 'Room 405',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
    LectureSessionRecord(
      id: 'sess-it305-46',
      courseOfferingId: 'offering-it305',
      sessionNumber: 45,
      topicTitle: 'Lecture 46: Distributed Storage',
      sessionDate: DateTime(2026, 9, 6, 14, 0),
      startTime: '02:00 PM',
      endTime: '03:00 PM',
      status: SessionAttendanceStatus.present,
      sessionType: 'Theory',
      room: 'Room 405',
      teacherName: 'Dr. A. Verma',
      isDemonstrationData: true,
    ),
  ];

  /// Default mock fixtures matching the five BCA Semester V courses.
  ///
  /// Authoritative totals:
  /// 1. UI/UX Design: 46 / 50 (92.0%, Good)
  /// 2. Java LAB (P): 42 / 50 (84.0%, Good)
  /// 3. Cloud Computing: 39 / 50 (78.0%, Near Cutoff)
  /// 4. Software Engineering: 43 / 50 (86.0%, Good)
  /// 5. Entrepreneurship & Management: 17 / 25 (68.0%, Attention)
  /// Total: 187 / 225 = 83.1%
  static final List<SubjectAttendance> _defaultSaniyaSubjects = [
    SubjectAttendance(
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302-UIX',
      courseTitle: 'UI/UX Design',
      teacherName: 'Mrs. Shubhangi Phade',
      attendedSessions: 46,
      totalSessions: 50,
      recentSessionRecords: const [],
      isDemonstrationData: true,
    ),
    SubjectAttendance(
      courseOfferingId: 'offering-cs304p',
      courseCode: 'MJ-301-JP',
      courseTitle: 'Java Programming (Lab)',
      teacherName: 'ND & Ms. Sujata Kangune',
      attendedSessions: 42,
      totalSessions: 50,
      recentSessionRecords: const [],
      isDemonstrationData: true,
    ),
    SubjectAttendance(
      courseOfferingId: 'offering-it305',
      courseCode: 'MJE-301-ECC',
      courseTitle: 'Cloud Computing',
      teacherName: 'Dr. A. Verma',
      attendedSessions: 39,
      totalSessions: 50,
      recentSessionRecords: _cloudComputingRecentSessions,
      insightMessage:
          '1 session above the warning margin. Attending the upcoming 3 sessions secures safe examination clearance.',
      isDemonstrationData: true,
    ),
    SubjectAttendance(
      courseOfferingId: 'offering-cs301',
      courseCode: 'MIN-301-SE',
      courseTitle: 'Software Engineering',
      teacherName: 'Prof. R. Sharma',
      attendedSessions: 43,
      totalSessions: 50,
      recentSessionRecords: const [],
      isDemonstrationData: true,
    ),
    SubjectAttendance(
      courseOfferingId: 'offering-mg306',
      courseCode: 'VSC-301-ES',
      courseTitle: 'Entrepreneurship Essentials',
      teacherName: 'Dr. K. Mehta',
      attendedSessions: 17,
      totalSessions: 25,
      recentSessionRecords: const [],
      insightMessage:
          'Attendance is below the mandatory 75% cutoff. Action required to avoid exam detention.',
      isDemonstrationData: true,
    ),
  ];
}
