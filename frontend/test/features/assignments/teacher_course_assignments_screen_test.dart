import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_course_assignments_screen.dart';
import 'package:frontend/src/features/assignments/teacher_create_assignment_screen.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/dashboard/teacher_dashboard_screen.dart';

class _FakeTeacherAttendanceRepository implements TeacherAttendanceRepository {
  final List<TeacherLectureSession> sessions;

  _FakeTeacherAttendanceRepository([this.sessions = const []]);

  @override
  Future<List<TeacherLectureSession>> getAuthorizedLectures() async => sessions;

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
  const testCourses = [
    TeacherCourseOfferingItem(
      courseOfferingId: 1,
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      termName: 'Fall 2026',
      programName: 'B.Tech CS',
      enrolledCount: 42,
      isPrimary: true,
    ),
    TeacherCourseOfferingItem(
      courseOfferingId: 2,
      courseCode: 'CS305',
      courseTitle: 'Web Technologies',
      termName: 'Fall 2026',
      programName: 'B.Tech CS',
      enrolledCount: 38,
      isPrimary: false,
    ),
  ];

  final testAssignments = {
    1: [
      TeacherAssignmentSummaryItem(
        id: 101,
        courseOfferingId: 1,
        courseCode: 'CS301',
        courseTitle: 'Database Management Systems',
        unitNumber: 1,
        unitTitle: 'Relational Model',
        title: 'Assignment 1: ER Modeling',
        description: 'Construct a 3NF schema.',
        deadline: DateTime(2026, 10, 30, 18, 0),
        maxScore: 100.0,
        status: 'ACTIVE',
        enrolledCount: 42,
        submittedCount: 35,
        pendingCount: 7,
        completionPercentage: 83,
        hasReferenceFile: true,
        referenceFileName: 'normalization_spec.pdf',
      ),
      TeacherAssignmentSummaryItem(
        id: 102,
        courseOfferingId: 1,
        courseCode: 'CS301',
        courseTitle: 'Database Management Systems',
        unitNumber: 2,
        unitTitle: 'Transactions',
        title: 'Assignment 2: Query Optimization',
        description: 'Analyze query plans.',
        deadline: DateTime(2026, 10, 15, 18, 0),
        maxScore: 50.0,
        status: 'CLOSED',
        enrolledCount: 42,
        submittedCount: 42,
        pendingCount: 0,
        completionPercentage: 100,
        hasReferenceFile: false,
      ),
    ],
    2: [
      TeacherAssignmentSummaryItem(
        id: 201,
        courseOfferingId: 2,
        courseCode: 'CS305',
        courseTitle: 'Web Technologies',
        unitNumber: 1,
        unitTitle: 'Flutter',
        title: 'Lab 1: UI Widgets',
        description: 'Build responsive views.',
        deadline: DateTime(2026, 11, 5, 23, 59),
        maxScore: 50.0,
        status: 'ACTIVE',
        enrolledCount: 38,
        submittedCount: 19,
        pendingCount: 19,
        completionPercentage: 50,
        hasReferenceFile: false,
      ),
    ],
  };

  group('TeacherCourseAssignmentsScreen', () {
    testWidgets('renders loading state initially', (tester) async {
      const repo = MockTeacherAssignmentsRepository(
        simulatedDelay: Duration(milliseconds: 200),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );

      expect(find.byKey(const Key('teacher_assignments_loading_indicator')), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('renders error view when course loading fails', (tester) async {
      final repo = MockTeacherAssignmentsRepository(
        shouldSimulateError: true,
        simulatedErrorMessage: 'Network timeout',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_assignments_error_view')), findsOneWidget);
      expect(find.text('Failed to load courses'), findsOneWidget);
      expect(find.text('Network timeout'), findsOneWidget);
    });

    testWidgets('renders empty state when teacher has no assigned courses', (tester) async {
      const repo = MockTeacherAssignmentsRepository(
        customCourses: [],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_no_courses_view')), findsOneWidget);
      expect(find.text('No Assigned Courses Found'), findsOneWidget);
    });

    testWidgets('renders course offerings, course header, and assignments list', (tester) async {
      final repo = MockTeacherAssignmentsRepository(
        customCourses: testCourses,
        customAssignmentsByOfferingId: testAssignments,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Courses chips
      expect(find.byKey(const Key('course_chip_1')), findsOneWidget);
      expect(find.byKey(const Key('course_chip_2')), findsOneWidget);
      expect(find.text('CS301'), findsWidgets);
      expect(find.text('CS305'), findsOneWidget);

      // Course header
      expect(find.text('Database Management Systems'), findsWidgets);
      expect(find.text('42 enrolled'), findsOneWidget);
      expect(find.text('B.Tech CS • Fall 2026'), findsOneWidget);

      // Assignments for Course 1
      expect(find.byKey(const Key('teacher_assignment_card_101')), findsOneWidget);
      expect(find.byKey(const Key('teacher_assignment_card_102')), findsOneWidget);
      expect(find.text('Assignment 1: ER Modeling'), findsOneWidget);
      expect(find.text('UNIT 1 • Relational Model'), findsOneWidget);
      expect(find.text('ACTIVE'), findsOneWidget);
      expect(find.text('CLOSED'), findsOneWidget);
      expect(find.text('Submissions: 35 / 42'), findsOneWidget);
      expect(find.text('83%'), findsOneWidget);
      expect(find.text('normalization_spec.pdf'), findsOneWidget);
    });

    testWidgets('switching courses loads assignments for the selected course', (tester) async {
      final repo = MockTeacherAssignmentsRepository(
        customCourses: testCourses,
        customAssignmentsByOfferingId: testAssignments,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Course 1 is active
      expect(find.byKey(const Key('teacher_assignment_card_101')), findsOneWidget);
      expect(find.byKey(const Key('teacher_assignment_card_201')), findsNothing);

      // Tap Course 2 chip
      await tester.tap(find.byKey(const Key('course_chip_2')));
      await tester.pumpAndSettle();

      // Course 2 assignments are now shown
      expect(find.byKey(const Key('teacher_assignment_card_101')), findsNothing);
      expect(find.byKey(const Key('teacher_assignment_card_201')), findsOneWidget);
      expect(find.text('Lab 1: UI Widgets'), findsOneWidget);
      expect(find.text('Submissions: 19 / 38'), findsOneWidget);
      expect(find.text('50%'), findsOneWidget);
    });

    testWidgets('renders empty state when course has zero assignments', (tester) async {
      final repo = MockTeacherAssignmentsRepository(
        customCourses: testCourses,
        customAssignmentsByOfferingId: {
          1: [],
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_assignments_empty_view')), findsOneWidget);
      expect(find.text('No Assignments Created'), findsOneWidget);
      expect(find.text('No coursework has been created for this course offering yet.'), findsOneWidget);
    });

    testWidgets('TeacherDashboardScreen quick action navigates to TeacherCourseAssignmentsScreen', (tester) async {
      final attendanceRepo = _FakeTeacherAttendanceRepository([]);
      final assignmentsRepo = MockTeacherAssignmentsRepository(
        customCourses: testCourses,
        customAssignmentsByOfferingId: testAssignments,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherDashboardScreen(
            teacherIdentifier: 'TCH-001',
            attendanceRepository: attendanceRepo,
            assignmentsRepository: assignmentsRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find Assignments quick action tile and tap it
      final assignmentsTile = find.widgetWithText(InkWell, 'Assignments');
      expect(assignmentsTile, findsOneWidget);
      await tester.tap(assignmentsTile);
      await tester.pumpAndSettle();

      // Should be on TeacherCourseAssignmentsScreen
      expect(find.byType(TeacherCourseAssignmentsScreen), findsOneWidget);
      expect(find.text('Assignments & Coursework'), findsOneWidget);
      expect(find.text('Database Management Systems'), findsWidgets);
      expect(find.byKey(const Key('teacher_assignment_card_101')), findsOneWidget);
    });

    testWidgets('Tapping Create Assignment button opens TeacherCreateAssignmentScreen and refreshes list on success', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final assignmentsMap = {
        1: [
          TeacherAssignmentSummaryItem(
            id: 101,
            courseOfferingId: 1,
            courseCode: 'CS301',
            courseTitle: 'Database Management Systems',
            unitNumber: 1,
            unitTitle: 'Relational Model',
            title: 'Assignment 1: ER Modeling',
            description: 'Construct a 3NF schema.',
            deadline: DateTime(2026, 10, 30, 18, 0),
            maxScore: 100.0,
            status: 'ACTIVE',
            enrolledCount: 42,
            submittedCount: 35,
            pendingCount: 7,
            completionPercentage: 83,
            hasReferenceFile: false,
          ),
        ],
      };

      final repo = MockTeacherAssignmentsRepository(
        customCourses: testCourses,
        customAssignmentsByOfferingId: assignmentsMap,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(repository: repo),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Assignment 1: ER Modeling'), findsOneWidget);
      expect(find.text('Brand New Assignment'), findsNothing);

      // Tap Create Assignment button
      final createButton = find.byKey(const Key('create_assignment_button'));
      expect(createButton, findsOneWidget);
      await tester.tap(createButton);
      await tester.pumpAndSettle();

      // We are now on TeacherCreateAssignmentScreen
      expect(find.byType(TeacherCreateAssignmentScreen), findsOneWidget);

      // Enter title
      await tester.enterText(
        find.byKey(const Key('assignment_title_input')),
        'Brand New Assignment',
      );

      // Submit
      await tester.tap(find.byKey(const Key('create_assignment_submit_button')));
      await tester.pumpAndSettle();

      // Screen popped, back on TeacherCourseAssignmentsScreen
      expect(find.byType(TeacherCreateAssignmentScreen), findsNothing);
      expect(find.byType(TeacherCourseAssignmentsScreen), findsOneWidget);

      // New assignment is visible in refreshed list
      expect(find.text('Brand New Assignment'), findsOneWidget);
      expect(find.text('Assignment created successfully.'), findsOneWidget);
    });
  });
}
