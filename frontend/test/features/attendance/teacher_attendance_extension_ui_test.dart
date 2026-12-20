import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/attendance/teacher_roster_attendance_screen.dart';

class MockTeacherAttendanceRepo implements TeacherAttendanceRepository {
  TeacherLectureRoster rosterToReturn;
  int submitCallCount = 0;
  List<AttendanceSubmissionItem>? lastSubmittedRecords;

  MockTeacherAttendanceRepo({required this.rosterToReturn});

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async => [];

  @override
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId) async => rosterToReturn;

  @override
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  }) async {
    submitCallCount++;
    lastSubmittedRecords = records;
    return TeacherAttendanceSubmissionResult(
      lectureSessionId: lectureSessionId,
      totalProcessed: records.length,
      presentCount: records.where((r) => r.status == 'PRESENT').length,
      absentCount: records.where((r) => r.status == 'ABSENT').length,
      message: 'Attendance recorded',
    );
  }

  @override
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings() async => [];

  @override
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload) async {
    throw UnimplementedError();
  }
}

void main() {
  final sampleStudent = TeacherRosterStudent(
    studentProfileId: 10,
    studentId: 'STU001',
    firstName: 'Rahul',
    lastName: 'Sharma',
    currentStatus: null,
  );

  Widget createWidgetUnderTest(TeacherAttendanceRepository repo) {
    return MaterialApp(
      home: TeacherRosterAttendanceScreen(
        lectureSessionId: 300,
        courseCode: 'CS101',
        courseTitle: 'Object Oriented Programming',
        repository: repo,
      ),
    );
  }

  group('Teacher Roster Attendance Screen — Deadline Extensions', () {
    testWidgets('Active extension renders banner, enables marking chips and submit button', (tester) async {
      final rosterWithExtension = TeacherLectureRoster(
        lectureSessionId: 300,
        courseOfferingId: 20,
        courseCode: 'CS101',
        courseTitle: 'Object Oriented Programming',
        sessionDate: DateTime.now().subtract(const Duration(days: 14)), // 14 days old
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        sessionStatus: 'CONDUCTED',
        students: [sampleStudent],
        extensionActive: true,
        effectiveDeadline: DateTime.now().add(const Duration(days: 3)),
        canSubmit: true,
        extensionReason: 'Severe illness verified by hospital certificate',
      );

      final repo = MockTeacherAttendanceRepo(rosterToReturn: rosterWithExtension);
      await tester.pumpWidget(createWidgetUnderTest(repo));
      await tester.pumpAndSettle();

      // Banner should be present
      expect(find.byKey(const Key('attendance_extension_active_banner')), findsOneWidget);
      expect(find.text('Administrative Extension Active'), findsOneWidget);
      expect(find.textContaining('Severe illness verified by hospital certificate'), findsOneWidget);

      // Warning banner should NOT be present
      expect(find.byKey(const Key('attendance_window_expired_banner')), findsNothing);

      // Quick action buttons should be enabled
      final OutlinedButton markPresentBtn = tester.widget(find.byKey(const Key('mark_all_present_button')));
      expect(markPresentBtn.onPressed, isNotNull);

      // Student choice chip should be interactive
      final ChoiceChip presentChip = tester.widget(find.byKey(const Key('present_chip_10')));
      expect(presentChip.onSelected, isNotNull);

      // Tap Present chip
      await tester.tap(find.byKey(const Key('present_chip_10')));
      await tester.pumpAndSettle();

      // Submit button should be enabled
      final ElevatedButton submitBtn = tester.widget(find.byKey(const Key('teacher_submit_attendance_button')));
      expect(submitBtn.onPressed, isNotNull);

      // Submitting works
      await tester.tap(find.byKey(const Key('teacher_submit_attendance_button')));
      await tester.pumpAndSettle();

      expect(repo.submitCallCount, equals(1));
    });

    testWidgets('Expired lecture without extension renders warning and disables all submit/edit controls', (tester) async {
      final expiredRoster = TeacherLectureRoster(
        lectureSessionId: 300,
        courseOfferingId: 20,
        courseCode: 'CS101',
        courseTitle: 'Object Oriented Programming',
        sessionDate: DateTime.now().subtract(const Duration(days: 14)), // 14 days old
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        sessionStatus: 'CONDUCTED',
        students: [sampleStudent],
        extensionActive: false,
        effectiveDeadline: DateTime.now().subtract(const Duration(days: 7)),
        canSubmit: false,
        extensionReason: null,
      );

      final repo = MockTeacherAttendanceRepo(rosterToReturn: expiredRoster);
      await tester.pumpWidget(createWidgetUnderTest(repo));
      await tester.pumpAndSettle();

      // Warning banner must be displayed
      expect(find.byKey(const Key('attendance_window_expired_banner')), findsOneWidget);
      expect(
        find.textContaining('Correction Window Expired — Standard 7-day submission window has closed'),
        findsOneWidget,
      );

      // Extension active banner must NOT be displayed
      expect(find.byKey(const Key('attendance_extension_active_banner')), findsNothing);

      // Quick action buttons should be disabled
      final OutlinedButton markPresentBtn = tester.widget(find.byKey(const Key('mark_all_present_button')));
      expect(markPresentBtn.onPressed, isNull);

      final OutlinedButton markAbsentBtn = tester.widget(find.byKey(const Key('mark_all_absent_button')));
      expect(markAbsentBtn.onPressed, isNull);

      // Student choice chips should be disabled (read-only)
      final ChoiceChip presentChip = tester.widget(find.byKey(const Key('present_chip_10')));
      expect(presentChip.onSelected, isNull);

      final ChoiceChip absentChip = tester.widget(find.byKey(const Key('absent_chip_10')));
      expect(absentChip.onSelected, isNull);

      // Submit button must be disabled
      final ElevatedButton submitBtn = tester.widget(find.byKey(const Key('teacher_submit_attendance_button')));
      expect(submitBtn.onPressed, isNull);
      expect(find.text('Correction window closed'), findsOneWidget);
    });
  });
}

