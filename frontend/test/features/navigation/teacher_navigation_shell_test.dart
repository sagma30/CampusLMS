import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/navigation/teacher_navigation_shell.dart';
import 'package:frontend/src/features/profile/models/teacher_profile_model.dart';
import 'package:frontend/src/features/profile/repositories/teacher_profile_repository.dart';

class _FakeTeacherAttendanceRepo implements TeacherAttendanceRepository {
  final List<TeacherLectureSession> lectures;

  _FakeTeacherAttendanceRepo({this.lectures = const []});

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async => lectures;

  @override
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId) async =>
      throw UnimplementedError();

  @override
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings() async => [];

  @override
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload) async =>
      throw UnimplementedError();
}

void main() {
  final sampleLecture = TeacherLectureSession(
    lectureSessionId: 101,
    courseOfferingId: 50,
    courseCode: 'MJ-302',
    courseTitle: 'UI/UX Design',
    sessionDate: DateTime(2026, 9, 15),
    startTime: '11:00 AM',
    endTime: '12:00 PM',
    status: 'CONDUCTED',
    room: 'Lab 3',
    enrolledCount: 45,
    markedCount: 0,
  );

  group('TeacherNavigationShell Tests', () {
    testWidgets('Renders persistent bottom navigation with 4 tabs and defaults to Home', (WidgetTester tester) async {
      final repo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);
      final profileRepo = MockTeacherProfileRepository(
        customProfile: MockTeacherProfileRepository.createDefaultMockProfile(
          employeeId: 'TCH-001',
          firstName: 'Ms.',
          lastName: 'Shubhangi',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-001',
            teacherName: 'Ms. Shubhangi',
            attendanceRepository: repo,
            profileRepository: profileRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check bottom nav items
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Teachings'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Default is Home tab
      expect(find.text('Good morning, Ms. Shubhangi'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsWidgets);
      expect(find.text('COMPLETED'), findsOneWidget);
    });

    testWidgets('Tapping Teachings tab switches to Teachings preview placeholder', (WidgetTester tester) async {
      final repo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-001',
            teacherName: 'Ms. Shubhangi',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Teachings'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teachings_tab_placeholder')), findsOneWidget);
      expect(find.text('Teachings & Course Hub'), findsOneWidget);
      expect(find.text('Approved Reference Ready • Next Sprint Scope'), findsOneWidget);
    });

    testWidgets('Tapping Schedule tab switches to Schedule placeholder', (WidgetTester tester) async {
      final repo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-001',
            teacherName: 'Ms. Shubhangi',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Schedule'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('schedule_tab_placeholder')), findsOneWidget);
      expect(find.text('Faculty Schedule & Timetable'), findsOneWidget);
    });

    testWidgets('Tapping Profile tab shows faculty details and sign out button', (WidgetTester tester) async {
      final repo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);
      final profileRepo = MockTeacherProfileRepository(
        customProfile: MockTeacherProfileRepository.createDefaultMockProfile(
          employeeId: 'TCH-001',
          firstName: 'Ms.',
          lastName: 'Shubhangi',
        ),
      );
      bool signedOut = false;

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-001',
            teacherName: 'Ms. Shubhangi',
            attendanceRepository: repo,
            profileRepository: profileRepo,
            onSignOut: () {
              signedOut = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('profile_tab_view')), findsOneWidget);
      expect(find.text('TCH-001 • Faculty Portal'), findsOneWidget);
      expect(find.text('MET Institute of Management'), findsOneWidget);

      // Ensure Sign out button on profile tab is scrolled into view before tapping
      await tester.scrollUntilVisible(
        find.byKey(const Key('teacher_profile_signout_button')),
        100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(find.byKey(const Key('teacher_profile_signout_button')));
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to sign out from the Faculty Portal?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('teacher_shell_confirm_signout_button')));
      await tester.pumpAndSettle();

      expect(signedOut, isTrue);
    });

    testWidgets('Tapping Full schedule on Home switches tab to Schedule', (WidgetTester tester) async {
      final repo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-001',
            teacherName: 'Ms. Shubhangi',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Full schedule'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('schedule_tab_placeholder')), findsOneWidget);
    });

    testWidgets('Resolves authenticated teacher profile dynamically and updates greeting, avatar, and Profile tab', (WidgetTester tester) async {
      final attendanceRepo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);
      const customProfile = TeacherProfile(
        id: 1,
        userId: 2,
        employeeId: 'TCH-2026-001',
        firstName: 'Rajesh',
        lastName: 'Sharma',
        fullName: 'Rajesh Sharma',
        email: 'rajesh.sharma@campus.edu',
        departmentCode: 'COMP_APP',
        departmentName: 'Computer Applications',
        qualification: 'M.Tech, Ph.D in Computer Science',
        isActive: true,
      );

      final profileRepo = MockTeacherProfileRepository(
        customProfile: customProfile,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-2026-001',
            // Default generic fallback passed in widget
            teacherName: 'Faculty Member',
            attendanceRepository: attendanceRepo,
            profileRepository: profileRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Home tab greeting should reflect resolved profile name
      expect(find.text('Good morning, Rajesh Sharma'), findsOneWidget);
      // Avatar initial should be 'R'
      expect(find.text('R'), findsOneWidget);

      // Navigate to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Rajesh Sharma'), findsOneWidget);
      expect(find.text('TCH-2026-001 • Faculty Portal'), findsOneWidget);
      expect(find.text('Computer Applications'), findsOneWidget);
      expect(find.text('M.Tech, Ph.D in Computer Science'), findsOneWidget);
      expect(find.text('rajesh.sharma@campus.edu'), findsOneWidget);
    });

    testWidgets('Gracefully handles profile loading error and falls back to teacherIdentifier without breaking workflow', (WidgetTester tester) async {
      final attendanceRepo = _FakeTeacherAttendanceRepo(lectures: [sampleLecture]);
      const errorProfileRepo = MockTeacherProfileRepository(
        shouldSimulateError: true,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherNavigationShell(
            teacherIdentifier: 'TCH-2026-001',
            teacherName: 'Faculty Member',
            attendanceRepository: attendanceRepo,
            profileRepository: errorProfileRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Home tab should fall back gracefully
      expect(find.text('Good morning, Faculty Member'), findsOneWidget);
      // Working attendance and dashboard layout remain fully intact
      expect(find.text('UI/UX Design'), findsWidgets);
      expect(find.text('COMPLETED'), findsOneWidget);

      // Navigate to Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Faculty Member'), findsOneWidget);
      expect(find.text('TCH-2026-001 • Faculty Portal'), findsOneWidget);
    });
  });
}
