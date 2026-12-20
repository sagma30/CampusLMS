import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/attendance/teacher_create_lecture_dialog.dart';
import 'package:frontend/src/features/attendance/teacher_roster_attendance_screen.dart';
import 'package:frontend/src/features/dashboard/teacher_dashboard_screen.dart';

class MockTeacherAttendanceRepo implements TeacherAttendanceRepository {
  List<TeacherLectureSession> lecturesToReturn;
  TeacherLectureRoster? rosterToReturn;
  TeacherAttendanceSubmissionResult? submissionResultToReturn;
  List<TeacherCourseOption> courseOptionsToReturn;
  TeacherLectureSession? sessionCreatedToReturn;

  bool shouldThrowOnLectures = false;
  Exception? lectureException;

  bool shouldThrowOnRoster = false;
  Exception? rosterException;

  bool shouldThrowOnSubmit = false;
  Exception? submitException;

  bool shouldThrowOnCourses = false;
  Exception? coursesException;

  bool shouldThrowOnCreateSession = false;
  Exception? createSessionException;

  int submitCallCount = 0;
  List<AttendanceSubmissionItem>? lastSubmittedRecords;
  String? lastCorrectionReason;
  CreateLectureSessionPayload? lastCreatedPayload;

  MockTeacherAttendanceRepo({
    List<TeacherLectureSession>? lectures,
    this.rosterToReturn,
    this.submissionResultToReturn,
    List<TeacherCourseOption>? courseOptions,
    this.sessionCreatedToReturn,
  })  : lecturesToReturn = lectures ?? [],
        courseOptionsToReturn = courseOptions ?? [];

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async {
    if (shouldThrowOnLectures) {
      throw lectureException ?? const ServerException('Simulated lecture error');
    }
    return lecturesToReturn;
  }

  @override
  Future<TeacherLectureRoster> getLectureRoster(int lectureSessionId) async {
    if (shouldThrowOnRoster) {
      throw rosterException ?? const ServerException('Simulated roster error');
    }
    if (rosterToReturn != null) {
      return rosterToReturn!;
    }
    throw const MalformedResponseException('No roster mock provided');
  }

  @override
  Future<TeacherAttendanceSubmissionResult> submitAttendance({
    required int lectureSessionId,
    required List<AttendanceSubmissionItem> records,
    String? correctionReason,
  }) async {
    submitCallCount++;
    lastSubmittedRecords = records;
    lastCorrectionReason = correctionReason;

    if (shouldThrowOnSubmit) {
      throw submitException ?? const ServerException('Simulated submit error');
    }

    return submissionResultToReturn ??
        TeacherAttendanceSubmissionResult(
          lectureSessionId: lectureSessionId,
          totalProcessed: records.length,
          presentCount: records.where((r) => r.status == 'PRESENT').length,
          absentCount: records.where((r) => r.status == 'ABSENT').length,
          message: 'Attendance successfully recorded',
        );
  }

  @override
  Future<List<TeacherCourseOption>> getAssignedCourseOfferings() async {
    if (shouldThrowOnCourses) {
      throw coursesException ?? const ServerException('Simulated courses error');
    }
    return courseOptionsToReturn;
  }

  @override
  Future<TeacherLectureSession> createLectureSession(CreateLectureSessionPayload payload) async {
    lastCreatedPayload = payload;
    if (shouldThrowOnCreateSession) {
      throw createSessionException ?? const ServerException('Simulated create error');
    }
    return sessionCreatedToReturn ??
        TeacherLectureSession(
          lectureSessionId: 501,
          courseOfferingId: payload.courseOfferingId,
          courseCode: 'MCA101',
          courseTitle: 'Data Structures & Algorithms',
          sessionDate: DateTime.parse(payload.sessionDate),
          startTime: payload.startTime,
          endTime: payload.endTime,
          status: 'SCHEDULED',
          room: null,
          enrolledCount: 2,
          markedCount: 0,
        );
  }
}

void main() {
  final sampleLecture = TeacherLectureSession(
    lectureSessionId: 300,
    courseOfferingId: 200,
    courseCode: 'MCA101',
    courseTitle: 'Data Structures & Algorithms',
    sessionDate: DateTime(2026, 10, 12),
    startTime: '09:30 AM',
    endTime: '10:30 AM',
    status: 'CONDUCTED',
    room: 'Room 302',
    enrolledCount: 2,
    markedCount: 0,
  );

  final sampleRoster = TeacherLectureRoster(
    lectureSessionId: 300,
    courseOfferingId: 200,
    courseCode: 'MCA101',
    courseTitle: 'Data Structures & Algorithms',
    sessionDate: DateTime(2026, 10, 12),
    startTime: '09:30 AM',
    endTime: '10:30 AM',
    sessionStatus: 'CONDUCTED',
    students: const [
      TeacherRosterStudent(
        studentProfileId: 1,
        studentId: 'STU-2026-001',
        firstName: 'Aarav',
        lastName: 'Sharma',
        currentStatus: null,
      ),
      TeacherRosterStudent(
        studentProfileId: 2,
        studentId: 'STU-2026-002',
        firstName: 'Pooja',
        lastName: 'Verma',
        currentStatus: null,
      ),
    ],
  );

  group('TeacherDashboardScreen Widget Tests', () {
    testWidgets('Renders dashboard header, teacher badge, and authorized lectures list', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(
        lectures: [sampleLecture],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-100',
            teacherName: 'Dr. Ramesh Deshmukh',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Good morning, Dr. Ramesh Deshmukh'), findsOneWidget);
      expect(find.text('MCA101'), findsOneWidget);
      expect(find.text('Data Structures & Algorithms'), findsWidgets);
      expect(find.text('COMPLETED'), findsOneWidget);
      expect(find.text('Mark Attendance'), findsOneWidget);
    });

    testWidgets('Shows error view with retry button on lecture load failure', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo();
      repo.shouldThrowOnLectures = true;
      repo.lectureException = const NetworkException('Unable to reach server');

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-100',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Lectures'), findsOneWidget);
      expect(find.byKey(const Key('teacher_lectures_retry_button')), findsOneWidget);

      // Now fix error and tap retry
      repo.shouldThrowOnLectures = false;
      repo.lecturesToReturn = [sampleLecture];

      await tester.tap(find.byKey(const Key('teacher_lectures_retry_button')));
      await tester.pumpAndSettle();

      expect(find.textContaining('MCA101'), findsWidgets);
    });

    testWidgets('Tapping Sign Out on avatar shows dialog and confirms sign out', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(lectures: [sampleLecture]);
      bool signedOut = false;

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-100',
            attendanceRepository: repo,
            onSignOut: () {
              signedOut = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_avatar_button')));
      await tester.pumpAndSettle();

      expect(find.text('Sign Out'), findsWidgets);
      expect(find.byKey(const Key('teacher_confirm_signout_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('teacher_confirm_signout_button')));
      await tester.pumpAndSettle();

      expect(signedOut, isTrue);
    });
  });

  group('TeacherRosterAttendanceScreen Widget Tests', () {
    testWidgets('Loads roster, renders students, and supports Mark All Present', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Student Roster (2)'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Pooja Verma'), findsOneWidget);

      // Tap Mark All Present
      await tester.tap(find.byKey(const Key('mark_all_present_button')));
      await tester.pumpAndSettle();

      expect(find.text('2 Present • 0 Absent'), findsWidgets);
      expect(find.text('Ready to submit'), findsOneWidget);
    });

    testWidgets('Mark All Absent sets all students to absent', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Mark All Absent
      await tester.tap(find.byKey(const Key('mark_all_absent_button')));
      await tester.pumpAndSettle();

      expect(find.text('0 Present • 2 Absent'), findsWidgets);
      expect(find.text('Ready to submit'), findsOneWidget);
    });

    testWidgets('Individual student present/absent chips toggle status', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Student 1 -> Present
      await tester.tap(find.byKey(const Key('present_chip_1')));
      await tester.pumpAndSettle();

      // Student 2 -> Absent
      await tester.tap(find.byKey(const Key('absent_chip_2')));
      await tester.pumpAndSettle();

      expect(find.text('1 Present • 1 Absent'), findsWidgets);
    });

    testWidgets('Validation error prevents submit if students are unmarked', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Mark only student 1
      await tester.tap(find.byKey(const Key('present_chip_1')));
      await tester.pumpAndSettle();

      // Try submitting
      await tester.tap(find.byKey(const Key('teacher_submit_attendance_button')));
      await tester.pumpAndSettle();

      // SnackBar shows unmarked warning
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Please mark attendance for all 2 students (1 unmarked).'), findsOneWidget);
      expect(repo.submitCallCount, 0);
    });

    testWidgets('Submits attendance successfully and prevents duplicate submit while in flight', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('mark_all_present_button')));
      await tester.pumpAndSettle();

      // Enter optional correction reason
      await tester.scrollUntilVisible(
        find.byKey(const Key('correction_reason_input')),
        100.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('correction_reason_input')), 'Testing submission');
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.byKey(const Key('teacher_submit_attendance_button')));
      await tester.pump(); // Start in-flight submit

      // Verify repository was called once
      expect(repo.submitCallCount, 1);
      expect(repo.lastSubmittedRecords?.length, 2);
      expect(repo.lastCorrectionReason, 'Testing submission');

      await tester.pumpAndSettle(); // Finish submit and navigation
    });

    testWidgets('Displays Conflict dialog when 7-day correction window has expired (409)', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(rosterToReturn: sampleRoster);
      repo.shouldThrowOnSubmit = true;
      repo.submitException = const ConflictException(
        'Attendance correction rejected: 7-day correction window has expired.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherRosterAttendanceScreen(
            lectureSessionId: 300,
            courseCode: 'MCA101',
            courseTitle: 'Data Structures & Algorithms',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('mark_all_present_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('teacher_submit_attendance_button')));
      await tester.pumpAndSettle();

      expect(find.text('Correction Expired'), findsOneWidget);
      expect(find.textContaining('7-day correction window has expired'), findsOneWidget);
    });
  });

  group('TeacherCreateLectureDialog & Session Creation Flow', () {
    final sampleCourseOptions = [
      const TeacherCourseOption(
        courseOfferingId: 200,
        courseCode: 'MCA101',
        courseTitle: 'Data Structures & Algorithms',
        termName: 'MCA Sem 1 - 2026',
        enrolledCount: 45,
      ),
      const TeacherCourseOption(
        courseOfferingId: 201,
        courseCode: 'MCA102',
        courseTitle: 'Database Systems',
        termName: 'MCA Sem 1 - 2026',
        enrolledCount: 40,
      ),
    ];

    testWidgets('TeacherCreateLectureDialog loads assigned courses, renders form, and submits session', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(courseOptions: sampleCourseOptions);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeacherCreateLectureDialog(repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('New Lecture Session'), findsOneWidget);
      expect(find.byKey(const Key('create_lecture_course_dropdown')), findsOneWidget);
      expect(find.textContaining('MCA101'), findsOneWidget);
      expect(find.byKey(const Key('create_lecture_submit_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('create_lecture_submit_button')));
      await tester.pumpAndSettle();

      expect(repo.lastCreatedPayload, isNotNull);
      expect(repo.lastCreatedPayload?.courseOfferingId, 200);
      expect(repo.lastCreatedPayload?.startTime, '09:00:00');
      expect(repo.lastCreatedPayload?.endTime, '10:00:00');
    });

    testWidgets('TeacherCreateLectureDialog displays conflict error banner when time slot overlaps', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(courseOptions: sampleCourseOptions);
      repo.shouldThrowOnCreateSession = true;
      repo.createSessionException = const ConflictException(
        'A lecture session already exists for this course offering in this time slot',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TeacherCreateLectureDialog(repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('create_lecture_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('create_lecture_error_banner')), findsOneWidget);
      expect(find.textContaining('already exists for this course offering'), findsOneWidget);
    });

    testWidgets('TeacherDashboardScreen shows New Lecture button and opens dialog', (WidgetTester tester) async {
      final repo = MockTeacherAttendanceRepo(
        lectures: [sampleLecture],
        courseOptions: sampleCourseOptions,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'FAC-2026-001',
            teacherName: 'Prof. Sharma',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final newLectureBtn = find.byKey(const Key('teacher_create_lecture_button'));
      expect(newLectureBtn, findsOneWidget);

      await tester.tap(newLectureBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_create_lecture_dialog')), findsOneWidget);
      expect(find.text('New Lecture Session'), findsOneWidget);
    });
  });
}

