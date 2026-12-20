import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/attendance/attendance_history_screen.dart';
import 'package:frontend/src/features/attendance/attendance_overview_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/attendance/subject_attendance_detail_screen.dart';
import 'package:frontend/src/features/attendance/widgets/lecture_session_history_tile.dart';
import 'package:frontend/src/features/attendance/widgets/subject_attendance_card.dart';

/// Testable fake repository with fine-grained control over delays, errors, and custom datasets.
class FakeAttendanceRepository implements AttendanceRepository {
  bool failOverview = false;
  bool failSubject = false;
  bool failHistory = false;
  Completer<StudentAttendanceOverview>? overviewCompleter;
  List<SubjectAttendance>? customSubjects;
  List<LectureSessionRecord>? customHistory;

  final MockAttendanceRepository _fallback = const MockAttendanceRepository();

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({
    required String studentId,
  }) async {
    if (overviewCompleter != null) {
      return overviewCompleter!.future;
    }
    if (failOverview) {
      throw Exception('Simulated network error loading attendance overview');
    }
    if (customSubjects != null) {
      return StudentAttendanceOverview(
        studentId: studentId,
        subjects: customSubjects!,
      );
    }
    return _fallback.getAttendanceOverview(studentId: studentId);
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({
    required String studentId,
    required String courseOfferingId,
  }) async {
    if (failSubject) {
      throw Exception('Simulated network error loading subject attendance');
    }
    return _fallback.getSubjectAttendance(
      studentId: studentId,
      courseOfferingId: courseOfferingId,
    );
  }

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({
    required String studentId,
    required String courseOfferingId,
    AttendanceFilter filter = AttendanceFilter.all,
  }) async {
    if (failHistory) {
      throw Exception('Simulated network error loading subject history');
    }
    if (customHistory != null) {
      if (filter == AttendanceFilter.present) {
        return customHistory!.where((s) => s.isPresent).toList();
      } else if (filter == AttendanceFilter.absent) {
        return customHistory!.where((s) => s.isAbsent).toList();
      }
      return customHistory!;
    }
    return _fallback.getSubjectHistory(
      studentId: studentId,
      courseOfferingId: courseOfferingId,
      filter: filter,
    );
  }
}

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('AttendanceOverviewScreen Tests', () {
    testWidgets('Renders aggregate overview metrics, notice, and 5 subject cards',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-saniya',
            repository: MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header & Term
      expect(find.text('Attendance Overview'), findsOneWidget);
      expect(find.text('Attendance'), findsOneWidget);
      expect(find.text('BCA Semester V · Academic Year 2026–27'), findsOneWidget);

      // Demonstration Notice
      expect(find.byKey(const Key('attendance_demo_notice')), findsOneWidget);
      expect(
        find.textContaining('Demonstration Data · Sample attendance for testing'),
        findsOneWidget,
      );

      // Aggregate Card (187 / 225 = 83.1%)
      expect(find.text('AGGREGATE ATTENDANCE'), findsOneWidget);
      expect(find.text('83.1%'), findsOneWidget);
      expect(find.text('187 of 225 lectures'), findsOneWidget);
      expect(find.text('Good Attendance'), findsOneWidget);

      // Subject Cards (5 subjects)
      expect(find.text('Subject Attendance'), findsOneWidget);
      expect(find.text('5 Active Modules'), findsOneWidget);
      expect(find.byType(SubjectAttendanceCard), findsNWidgets(5));
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('Java Programming (Lab)'), findsOneWidget);
      expect(find.text('Cloud Computing'), findsOneWidget);
      expect(find.text('Software Engineering'), findsOneWidget);
      expect(find.text('Entrepreneurship Essentials'), findsOneWidget);
    });

    testWidgets('Shows loading indicator while overview request is pending',
        (WidgetTester tester) async {
      final fakeRepo = FakeAttendanceRepository();
      fakeRepo.overviewCompleter = Completer<StudentAttendanceOverview>();

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('attendance_loading_view')), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Complete future and verify loading disappears
      final actualOverview =
          await const MockAttendanceRepository().getAttendanceOverview(studentId: 'student-saniya');
      fakeRepo.overviewCompleter!.complete(actualOverview);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_loading_view')), findsNothing);
      expect(find.text('83.1%'), findsOneWidget);
    });

    testWidgets('Shows error view on initial load failure and recovers on retry',
        (WidgetTester tester) async {
      final fakeRepo = FakeAttendanceRepository()..failOverview = true;

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_initial_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Attendance'), findsOneWidget);
      expect(find.byKey(const Key('attendance_retry_button')), findsOneWidget);

      // Fix error and tap Retry
      fakeRepo.failOverview = false;
      await tester.tap(find.byKey(const Key('attendance_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_initial_error_view')), findsNothing);
      expect(find.text('83.1%'), findsOneWidget);
    });

    testWidgets('Preserves cached data and displays inline error on pull-to-refresh failure',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeRepo = FakeAttendanceRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('83.1%'), findsOneWidget);

      // Trigger refresh with error
      fakeRepo.failOverview = true;
      final refreshIndicator =
          tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      // Cached data remains visible
      expect(find.text('83.1%'), findsOneWidget);
      expect(find.byType(SubjectAttendanceCard), findsNWidgets(5));

      // Refresh error banner is shown
      expect(find.byKey(const Key('attendance_refresh_error_banner')), findsOneWidget);
      expect(
        find.textContaining('Unable to refresh attendance. Showing cached data.'),
        findsOneWidget,
      );
    });

    testWidgets('Tapping subject attendance card navigates to SubjectAttendanceDetailScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-saniya',
            repository: MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find Cloud Computing card and tap it
      final cloudCard = find.byKey(const Key('subject_attendance_card_offering-it305'));
      expect(cloudCard, findsOneWidget);

      await tester.tap(cloudCard);
      await tester.pumpAndSettle();

      // Verified navigated to SubjectAttendanceDetailScreen
      expect(find.byType(SubjectAttendanceDetailScreen), findsOneWidget);
      expect(find.text('Subject Attendance Detail'), findsOneWidget);
      expect(find.text('Cloud Computing'), findsOneWidget);
      expect(find.text('Cumulative Subject Record'), findsOneWidget);
    });
  });

  group('SubjectAttendanceDetailScreen Tests', () {
    late SubjectAttendance testSubject;

    setUp(() async {
      final overview =
          await const MockAttendanceRepository().getAttendanceOverview(studentId: 'student-saniya');
      testSubject = overview.subjects.firstWhere((s) => s.courseOfferingId == 'offering-it305');
    });

    testWidgets('Renders all required metrics, standing, 3-column panel, insight, and policy card',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Screen Header & Course Details
      expect(find.text('Subject Attendance Detail'), findsOneWidget);
      expect(find.text('COURSE DETAIL'), findsOneWidget);
      expect(find.text('Cloud Computing'), findsOneWidget);
      expect(find.text('MJE-301-ECC • Dr. A. Verma'), findsOneWidget);

      // Cumulative Card
      expect(find.text('Cumulative Subject Record'), findsOneWidget);
      expect(find.text('78%'), findsOneWidget);
      expect(find.text('overall'), findsOneWidget);
      expect(find.text('Near Cutoff'), findsOneWidget);

      // 3-Column Metric Panel
      expect(find.text('Attended'), findsOneWidget);
      expect(find.text('39'), findsOneWidget);
      expect(find.text('Total Held'), findsOneWidget);
      expect(find.text('50'), findsOneWidget);
      expect(find.text('Mandatory'), findsOneWidget);
      expect(find.text('75%'), findsOneWidget);

      // Insight Callout
      expect(
        find.textContaining('1 session above the warning margin'),
        findsOneWidget,
      );

      // CTA Button
      expect(find.byKey(const Key('view_attendance_history_button')), findsOneWidget);
      expect(find.text('View Attendance History'), findsOneWidget);
      expect(find.text('Review date-wise present and absent logs'), findsOneWidget);

      // Policy Norms Card
      expect(find.text('MET IOM Policy Norms'), findsOneWidget);
      expect(
        find.textContaining('MET Institute of Management policy requires a minimum 75% aggregate'),
        findsOneWidget,
      );

      // Footer disclaimer & demo notice
      expect(find.byKey(const Key('subject_detail_demo_notice')), findsOneWidget);
      expect(
        find.textContaining('Fictional academic demonstration records only'),
        findsOneWidget,
      );
    });

    testWidgets('Tapping View Attendance History navigates to AttendanceHistoryScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final historyButton = find.byKey(const Key('view_attendance_history_button'));
      await tester.tap(historyButton);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceHistoryScreen), findsOneWidget);
      expect(find.text('Attendance History'), findsOneWidget);
    });

    testWidgets('Preserves cached data and displays error banner on refresh failure',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeRepo = FakeAttendanceRepository()..failSubject = true;

      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('78%'), findsOneWidget);

      // Pull to refresh
      final refreshIndicator =
          tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      // Data is preserved and banner is visible
      expect(find.text('78%'), findsOneWidget);
      expect(find.byKey(const Key('subject_detail_refresh_error_banner')), findsOneWidget);
      expect(
        find.textContaining('Unable to refresh latest subject record. Displaying cached data.'),
        findsOneWidget,
      );
    });

    testWidgets('Live subject suppresses footer disclaimer while demo subject shows it',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // 1. Live Subject
      final liveSubject = SubjectAttendance(
        courseOfferingId: '1',
        courseCode: 'CS101',
        courseTitle: 'Java Programming',
        teacherName: 'Prof. Sharma',
        attendedSessions: 2,
        totalSessions: 3,
        recentSessionRecords: const [],
        isDemonstrationData: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: liveSubject,
            studentId: 'STU-2026-002',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('subject_detail_footer_disclaimer')), findsNothing);
      expect(find.byKey(const Key('subject_detail_demo_notice')), findsNothing);

      // 2. Demo Subject
      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: testSubject, // testSubject has isDemonstrationData = true
            studentId: 'student-saniya',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('subject_detail_footer_disclaimer')), findsOneWidget);
      expect(find.byKey(const Key('subject_detail_demo_notice')), findsOneWidget);
    });
  });

  group('AttendanceHistoryScreen Tests', () {
    late SubjectAttendance testSubject;

    setUp(() async {
      final overview =
          await const MockAttendanceRepository().getAttendanceOverview(studentId: 'student-saniya');
      testSubject = overview.subjects.firstWhere((s) => s.courseOfferingId == 'offering-it305');
    });

    testWidgets(
        'Renders course summary with cumulative totals, and filter chips with displayed sample counts',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Screen Header
      expect(find.text('Attendance History'), findsOneWidget);
      expect(find.byKey(const Key('attendance_history_demo_notice')), findsOneWidget);

      // Course Summary Banner shows authoritative cumulative totals
      expect(find.text('COURSE CODE: MJE-301-ECC'), findsOneWidget);
      expect(find.text('Cloud Computing'), findsOneWidget);
      expect(find.text('Read-Only'), findsOneWidget);
      expect(find.text('Overall Attendance'), findsOneWidget);
      expect(find.text('78% '), findsOneWidget);
      expect(find.text('(39 Present · 11 Absent)'), findsOneWidget);

      // Filter chips show displayed sample record counts (6 total: 4 present, 2 absent)
      expect(find.byKey(const Key('filter_all')), findsOneWidget);
      expect(find.text('All (6)'), findsOneWidget);

      expect(find.byKey(const Key('filter_present')), findsOneWidget);
      expect(find.text('● Present (4)'), findsOneWidget);

      expect(find.byKey(const Key('filter_absent')), findsOneWidget);
      expect(find.text('○ Absent (2)'), findsOneWidget);

      // All 6 session tiles initially rendered
      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(6));
      expect(find.text('Lecture 50: Virtualization Architecture'), findsOneWidget);
      expect(find.text('Lecture 49: Cloud Storage Models'), findsOneWidget);
      expect(find.text('Lab 20: AWS EC2 Provisioning'), findsOneWidget);
      expect(find.text('Lecture 48: Containerization & Docker'), findsOneWidget);
      expect(find.text('Lecture 47: Serverless Microservices'), findsOneWidget);
      expect(find.text('Lecture 46: Distributed Storage'), findsOneWidget);
    });

    testWidgets('Filtering by Present and Absent updates the visible session tiles',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: const MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Present filter (4 sessions)
      await tester.tap(find.byKey(const Key('filter_present')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(4));
      expect(find.text('Lecture 50: Virtualization Architecture'), findsOneWidget);
      expect(find.text('Lab 20: AWS EC2 Provisioning'), findsOneWidget);
      expect(find.text('Lecture 48: Containerization & Docker'), findsOneWidget);
      expect(find.text('Lecture 46: Distributed Storage'), findsOneWidget);
      expect(find.text('Lecture 49: Cloud Storage Models'), findsNothing); // Absent
      expect(find.text('Lecture 47: Serverless Microservices'), findsNothing); // Absent

      // Tap Absent filter (2 sessions)
      await tester.tap(find.byKey(const Key('filter_absent')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(2));
      expect(find.text('Lecture 49: Cloud Storage Models'), findsOneWidget);
      expect(find.text('Lecture 47: Serverless Microservices'), findsOneWidget);
      expect(find.text('Lecture 50: Virtualization Architecture'), findsNothing); // Present

      // Tap All filter (6 sessions restored)
      await tester.tap(find.byKey(const Key('filter_all')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(6));
    });

    testWidgets('Displays empty filter state when no records match filter',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Create a subject with only present sessions
      final onlyPresentSession = LectureSessionRecord(
        id: 's-present-only',
        courseOfferingId: 'offering-it305',
        sessionNumber: 1,
        topicTitle: 'Only Present Topic',
        sessionDate: DateTime(2026, 9, 1),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: SessionAttendanceStatus.present,
        sessionType: 'Theory',
        room: 'Room 101',
        teacherName: 'Prof. Test',
      );

      final customSubject = SubjectAttendance(
        courseOfferingId: 'offering-it305',
        courseCode: 'IT-305',
        courseTitle: 'Cloud Computing',
        teacherName: 'Prof. Test',
        attendedSessions: 1,
        totalSessions: 1,
        recentSessionRecords: [onlyPresentSession],
      );

      final fakeRepo = FakeAttendanceRepository()..customHistory = [onlyPresentSession];

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: customSubject,
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Absent filter
      await tester.tap(find.byKey(const Key('filter_absent')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNothing);
      expect(find.byKey(const Key('attendance_history_empty_state')), findsOneWidget);
      expect(find.text('No absent sessions found'), findsOneWidget);
    });

    testWidgets('Initial error view provides retry button and recovers on success',
        (WidgetTester tester) async {
      // Empty session records in subject to force fetch through repository
      final emptyHistorySubject = SubjectAttendance(
        courseOfferingId: 'offering-it305',
        courseCode: 'IT-305',
        courseTitle: 'Cloud Computing',
        teacherName: 'Prof. Test',
        attendedSessions: 0,
        totalSessions: 0,
        recentSessionRecords: const [],
      );

      final fakeRepo = FakeAttendanceRepository()..failHistory = true;

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: emptyHistorySubject,
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_history_initial_error')), findsOneWidget);
      expect(find.text('Failed to Load History'), findsOneWidget);
      expect(find.byKey(const Key('attendance_history_retry_button')), findsOneWidget);

      // Fix error and retry
      fakeRepo.failHistory = false;
      await tester.tap(find.byKey(const Key('attendance_history_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_history_initial_error')), findsNothing);
      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(6));
    });

    testWidgets('Preserves cached records and displays error banner on refresh failure',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final fakeRepo = FakeAttendanceRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: testSubject,
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(6));

      // Trigger refresh with error
      fakeRepo.failHistory = true;
      final refreshIndicator =
          tester.widget<RefreshIndicator>(find.byType(RefreshIndicator));
      await refreshIndicator.onRefresh();
      await tester.pumpAndSettle();

      // Data is preserved
      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(6));
      expect(find.byKey(const Key('attendance_history_refresh_error_banner')), findsOneWidget);
      expect(
        find.textContaining('Unable to refresh latest history records. Preserving cached logs.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'Dynamically groups records by month/year in descending order without duplicating headers',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final nov1 = LectureSessionRecord(
        id: 'nov-1',
        courseOfferingId: '1',
        sessionNumber: 4,
        topicTitle: 'Java Concurrency',
        sessionDate: DateTime(2026, 11, 2, 10, 0),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: SessionAttendanceStatus.present,
        sessionType: 'Theory',
        room: 'Room 402',
        teacherName: 'Prof. Sharma',
        isDemonstrationData: false,
      );

      final nov2 = LectureSessionRecord(
        id: 'nov-2',
        courseOfferingId: '1',
        sessionNumber: 3,
        topicTitle: 'Java Memory Model',
        sessionDate: DateTime(2026, 11, 1, 10, 0),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: SessionAttendanceStatus.present,
        sessionType: 'Theory',
        room: 'Room 402',
        teacherName: 'Prof. Sharma',
        isDemonstrationData: false,
      );

      final oct1 = LectureSessionRecord(
        id: 'oct-1',
        courseOfferingId: '1',
        sessionNumber: 2,
        topicTitle: 'Java Collections',
        sessionDate: DateTime(2026, 10, 12, 10, 0),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: SessionAttendanceStatus.absent,
        sessionType: 'Theory',
        room: 'Room 402',
        teacherName: 'Prof. Sharma',
        isDemonstrationData: false,
      );

      final liveSubject = SubjectAttendance(
        courseOfferingId: '1',
        courseCode: 'CS101',
        courseTitle: 'Java Programming',
        teacherName: 'Prof. Sharma',
        attendedSessions: 2,
        totalSessions: 3,
        recentSessionRecords: [nov1, nov2, oct1],
        isDemonstrationData: false,
      );

      final fakeRepo = FakeAttendanceRepository();
      fakeRepo.customHistory = [nov1, nov2, oct1];

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: liveSubject,
            studentId: 'STU-2026-002',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // November header exists once with 2 lectures
      expect(find.byKey(const Key('month_header_NOVEMBER 2026')), findsOneWidget);
      expect(find.text('NOVEMBER 2026'), findsOneWidget);
      expect(find.text('2 lectures'), findsOneWidget);

      // October header exists once with 1 lecture
      expect(find.byKey(const Key('month_header_OCTOBER 2026')), findsOneWidget);
      expect(find.text('OCTOBER 2026'), findsOneWidget);
      expect(find.text('1 lecture'), findsOneWidget);

      // Verify descending order: November header appears above October header
      final novOffset = tester.getTopLeft(find.byKey(const Key('month_header_NOVEMBER 2026'))).dy;
      final octOffset = tester.getTopLeft(find.byKey(const Key('month_header_OCTOBER 2026'))).dy;
      expect(novOffset < octOffset, isTrue);

      // No hardcoded "SEPTEMBER 2026" or "Sample records"
      expect(find.text('SEPTEMBER 2026'), findsNothing);
      expect(find.text('Sample records'), findsNothing);

      // Live data suppresses the fictional demonstration disclaimer
      expect(find.byKey(const Key('attendance_history_demo_notice')), findsNothing);
      expect(find.byKey(const Key('attendance_history_footer_disclaimer')), findsNothing);
      expect(find.textContaining('Fictional academic demonstration'), findsNothing);

      // Filter by Absent: November disappears, October shows 1 lecture
      await tester.tap(find.byKey(const Key('filter_absent')));
      await tester.pumpAndSettle();

      expect(find.text('NOVEMBER 2026'), findsNothing);
      expect(find.text('OCTOBER 2026'), findsOneWidget);
      expect(find.byType(LectureSessionHistoryTile), findsOneWidget);

      // Filter by Present: November shows 2 lectures, October disappears
      await tester.tap(find.byKey(const Key('filter_present')));
      await tester.pumpAndSettle();

      expect(find.text('NOVEMBER 2026'), findsOneWidget);
      expect(find.text('2 lectures'), findsOneWidget);
      expect(find.text('OCTOBER 2026'), findsNothing);
      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(2));
    });

    testWidgets('Demonstration subject displays footer and top demonstration disclaimers',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final demoSession = LectureSessionRecord(
        id: 'demo-1',
        courseOfferingId: '1',
        sessionNumber: 1,
        topicTitle: 'Demo Session',
        sessionDate: DateTime(2026, 11, 2),
        startTime: '10:00 AM',
        endTime: '11:00 AM',
        status: SessionAttendanceStatus.present,
        sessionType: 'Theory',
        room: 'Room 101',
        teacherName: 'Prof. Demo',
        isDemonstrationData: true,
      );

      final demoSubject = SubjectAttendance(
        courseOfferingId: '1',
        courseCode: 'CS101',
        courseTitle: 'Demo Programming',
        teacherName: 'Prof. Demo',
        attendedSessions: 1,
        totalSessions: 1,
        recentSessionRecords: [demoSession],
        isDemonstrationData: true,
      );

      final fakeRepo = FakeAttendanceRepository();
      fakeRepo.customHistory = [demoSession];

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: demoSubject,
            studentId: 'student-saniya',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Demo disclaimers are visible
      expect(find.byKey(const Key('attendance_history_demo_notice')), findsOneWidget);
      expect(find.byKey(const Key('attendance_history_footer_disclaimer')), findsOneWidget);
      expect(find.textContaining('Fictional academic demonstration'), findsOneWidget);
    });
  });
}
