import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/dashboard/teacher_dashboard_screen.dart';

class _FakeTeacherAttendanceRepository implements TeacherAttendanceRepository {
  final List<TeacherLectureSession> lectures;

  _FakeTeacherAttendanceRepository(this.lectures);

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async => lectures;

  @override
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId) async {
    throw UnimplementedError();
  }

  @override
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings() async => [];

  @override
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload) async {
    throw UnimplementedError();
  }
}

void main() {
  group('TeacherDashboardScreen - PRD Compliance Tests', () {
    testWidgets('Header formats current date dynamically and removes hardcoded September 15', (tester) async {
      final repo = _FakeTeacherAttendanceRepository([]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            teacherName: 'Rajesh Sharma',
            departmentName: 'Department of Computer Applications',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Does not contain hardcoded date or BCA Sem V
      expect(find.textContaining('Tuesday, 15 Sep'), findsNothing);
      expect(find.textContaining('BCA Sem V'), findsNothing);

      // Contains current day and month
      final now = DateTime.now();
      expect(find.textContaining('${now.day}'), findsWidgets);
      expect(find.textContaining('Department of Computer Applications'), findsWidgets);
      expect(find.text('Good morning, Rajesh Sharma'), findsOneWidget);
    });

    testWidgets('Hero section displays Room TBA when room is not assigned', (tester) async {
      final now = DateTime.now();
      final lecture = TeacherLectureSession(
        lectureSessionId: 101,
        courseOfferingId: 201,
        courseCode: 'CS301',
        courseTitle: 'Database Systems',
        sessionDate: now,
        startTime: '09:00 AM',
        endTime: '10:00 AM',
        status: 'CONDUCTED',
        room: null,
        enrolledCount: 30,
        markedCount: 0,
      );

      final repo = _FakeTeacherAttendanceRepository([lecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Room TBA'), findsWidgets);
      expect(find.text('Lab 3'), findsNothing);
      expect(find.text('CS301'), findsWidgets);
    });

    testWidgets('Schedule timeline shows honest empty state when no lectures are scheduled', (tester) async {
      final repo = _FakeTeacherAttendanceRepository([]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No Lectures Scheduled Today'), findsOneWidget);
      expect(find.text('Your authorized classes will appear here.'), findsOneWidget);

      // Verifies fake classes are never rendered
      expect(find.text('Java Programming Lab'), findsNothing);
      expect(find.textContaining('Ms. Sujata Kangune'), findsNothing);
      expect(find.text('Software Engineering'), findsNothing);
    });

    testWidgets('Schedule timeline renders only real lectures without synthetic rows', (tester) async {
      final now = DateTime.now();
      final lecture1 = TeacherLectureSession(
        lectureSessionId: 101,
        courseOfferingId: 201,
        courseCode: 'CS101',
        courseTitle: 'Introduction to Computing',
        sessionDate: now,
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: 'CONDUCTED',
        room: 'Room 204',
        enrolledCount: 25,
        markedCount: 25,
      );

      final repo = _FakeTeacherAttendanceRepository([lecture1]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Introduction to Computing'), findsWidgets);
      expect(find.text('Room 204'), findsWidgets);
      expect(find.text('RECORDED'), findsWidgets);

      // Must NOT show fake second or third lectures
      expect(find.text('Java Programming Lab'), findsNothing);
      expect(find.textContaining('Ms. Sujata Kangune'), findsNothing);
      expect(find.text('Software Engineering'), findsNothing);
    });

    testWidgets('Needs Attention shows pending attendance for unrecorded lectures within 7 days', (tester) async {
      final now = DateTime.now();
      final pendingLecture = TeacherLectureSession(
        lectureSessionId: 102,
        courseOfferingId: 202,
        courseCode: 'CS202',
        courseTitle: 'Operating Systems',
        sessionDate: now.subtract(const Duration(days: 2)),
        startTime: '02:00 PM',
        endTime: '03:00 PM',
        status: 'CONDUCTED',
        room: 'Lab 1',
        enrolledCount: 40,
        markedCount: 0,
      );

      final repo = _FakeTeacherAttendanceRepository([pendingLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 Pending'), findsOneWidget);
      expect(find.text('Attendance pending: Operating Systems'), findsOneWidget);
      expect(find.text('Mark Now'), findsOneWidget);

      // Verifies fake assignment review and fake student requests are removed
      expect(find.text('Interactive Mobile Wireframes'), findsNothing);
      expect(find.textContaining('Aarav Sharma'), findsNothing);
    });

    testWidgets('Needs Attention shows All Caught Up when all sessions have recorded attendance', (tester) async {
      final now = DateTime.now();
      final recordedLecture = TeacherLectureSession(
        lectureSessionId: 103,
        courseOfferingId: 203,
        courseCode: 'CS303',
        courseTitle: 'Computer Networks',
        sessionDate: now.subtract(const Duration(days: 1)),
        startTime: '11:00 AM',
        endTime: '12:00 PM',
        status: 'CONDUCTED',
        room: 'Room 101',
        enrolledCount: 35,
        markedCount: 35,
      );

      final repo = _FakeTeacherAttendanceRepository([recordedLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('0 Pending'), findsOneWidget);
      expect(find.text('All Caught Up'), findsOneWidget);
      expect(find.text('No pending attendance records require your attention.'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsNothing);
      expect(find.textContaining('Aarav Sharma'), findsNothing);
    });

    testWidgets('Expired historical lectures (>7 days) are not treated as pending teacher action', (tester) async {
      final now = DateTime.now();
      final expiredLecture = TeacherLectureSession(
        lectureSessionId: 104,
        courseOfferingId: 204,
        courseCode: 'CS404',
        courseTitle: 'Compiler Design',
        sessionDate: now.subtract(const Duration(days: 15)),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: 'CONDUCTED',
        room: 'Room 102',
        enrolledCount: 20,
        markedCount: 0, // unrecorded but beyond 7 days
        canSubmit: false,
      );

      final repo = _FakeTeacherAttendanceRepository([expiredLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Because the 7-day correction window expired, it should not appear in active teacher pending queue
      expect(find.text('0 Pending'), findsOneWidget);
      expect(find.text('All Caught Up'), findsOneWidget);
    });
  });
}
