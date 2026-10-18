import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/timetable/models/timetable_models.dart';
import 'package:frontend/src/features/timetable/repositories/timetable_repository.dart';
import 'package:frontend/src/features/timetable/student_timetable_screen.dart';

/// Test repository allowing dynamic toggling of error state to verify refresh resilience.
class _MutableTestTimetableRepository implements TimetableRepository {
  bool shouldFail = false;
  int getWeeklyScheduleCalls = 0;
  final MockTimetableRepository _delegate = const MockTimetableRepository();

  @override
  Future<WeeklyTimetable> getWeeklySchedule({
    required String studentId,
    DateTime? referenceDate,
  }) async {
    getWeeklyScheduleCalls++;
    if (shouldFail) {
      throw const TimetableException('Simulated network timeout.');
    }
    return _delegate.getWeeklySchedule(
      studentId: studentId,
      referenceDate: referenceDate,
    );
  }

  @override
  Future<DailyTimetable> getScheduleForDay({
    required String studentId,
    required TimetableDay day,
    DateTime? referenceDate,
  }) {
    return _delegate.getScheduleForDay(
      studentId: studentId,
      day: day,
      referenceDate: referenceDate,
    );
  }

  @override
  Future<DailyTimetable> getTodaySchedule({
    required String studentId,
    DateTime? referenceDate,
  }) {
    return _delegate.getTodaySchedule(
      studentId: studentId,
      referenceDate: referenceDate,
    );
  }
}

void main() {
  // Deterministic reference date: 2026-10-12 (Monday)
  final mondayRefDate = DateTime(2026, 10, 12, 10, 0);

  Widget createTestWidget({
    String studentId = 'student-saniya',
    TimetableRepository repository = const MockTimetableRepository(),
    DateTime? referenceDate,
  }) {
    return MaterialApp(
      home: StudentTimetableScreen(
        studentId: studentId,
        repository: repository,
        referenceDate: referenceDate ?? mondayRefDate,
      ),
    );
  }

  group('StudentTimetableScreen — Widget Tests', () {
    testWidgets('Renders demonstration-data notice banner and header context', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Check demonstration-data notice
      expect(find.byKey(const Key('timetable_demo_notice')), findsOneWidget);
      expect(
        find.textContaining('Demonstration Schedule • Sample data for testing'),
        findsOneWidget,
      );

      // Check header area
      expect(find.text('Timetable'), findsOneWidget);
      expect(
        find.textContaining('BCA Semester V • MET Institute of Management'),
        findsOneWidget,
      );
    });

    testWidgets('Initial load renders Monday schedule deterministically with lecture cards', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Day heading
      expect(find.text('Monday Schedule'), findsOneWidget);
      expect(find.text('3 Lectures'), findsOneWidget);

      // Check lecture cards
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('MJ-302'), findsOneWidget);
      expect(find.text('Java LAB (P)'), findsOneWidget);
      expect(find.text('CS-304P'), findsOneWidget);
      expect(find.text('Software Engineering'), findsOneWidget);
      expect(find.text('CS-301'), findsOneWidget);

      // Check room and faculty details
      expect(find.text('Mrs. Shubhangi Phade'), findsOneWidget);
      expect(find.text('Room 402'), findsNWidgets(2));
      expect(find.text('Lab 2'), findsOneWidget);
    });

    testWidgets('Tapping Tuesday in 7-day selector switches to Tuesday schedule without repository refetch', (tester) async {
      final repo = _MutableTestTimetableRepository();
      await tester.pumpWidget(createTestWidget(repository: repo));
      await tester.pumpAndSettle();

      expect(repo.getWeeklyScheduleCalls, equals(1));
      expect(find.text('Monday Schedule'), findsOneWidget);

      // Tap Tuesday pill in weekly day selector
      final tuesdayPill = find.byKey(const Key('day_selector_tuesday'));
      expect(tuesdayPill, findsOneWidget);
      await tester.tap(tuesdayPill);
      await tester.pumpAndSettle();

      // Verify Tuesday schedule appears
      expect(find.text('Tuesday Schedule'), findsOneWidget);
      expect(find.text('2 Lectures'), findsOneWidget);
      expect(find.text('Cloud Computing'), findsOneWidget);
      expect(find.text('IT-305'), findsOneWidget);
      expect(find.text('Entrepreneurship & Management'), findsOneWidget);
      expect(find.text('MG-306'), findsOneWidget);

      // Repository was NOT called again because data is cached in-memory
      expect(repo.getWeeklyScheduleCalls, equals(1));
    });

    testWidgets('Tapping Sunday displays friendly empty day view', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await tester.pumpAndSettle();

      // Tap Sunday pill
      final sundayPill = find.byKey(const Key('day_selector_sunday'));
      expect(sundayPill, findsOneWidget);
      await tester.tap(sundayPill);
      await tester.pumpAndSettle();

      expect(find.text('Sunday Schedule'), findsOneWidget);
      expect(find.text('0 Lectures'), findsOneWidget);
      expect(find.byKey(const Key('timetable_empty_day_view')), findsOneWidget);
      expect(find.text('No Lectures Scheduled'), findsOneWidget);
      expect(
        find.text('There are no classes scheduled for Sunday.'),
        findsOneWidget,
      );
    });

    testWidgets('Initial load failure displays full error state with working retry action', (tester) async {
      final repo = _MutableTestTimetableRepository()..shouldFail = true;

      await tester.pumpWidget(createTestWidget(repository: repo));
      await tester.pumpAndSettle();

      // Verify full error screen is shown when no prior schedule exists
      expect(find.byKey(const Key('timetable_initial_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Timetable'), findsOneWidget);
      expect(find.byKey(const Key('timetable_retry_button')), findsOneWidget);

      // Fix failure and tap retry
      repo.shouldFail = false;
      await tester.tap(find.byKey(const Key('timetable_retry_button')));
      await tester.pumpAndSettle();

      // Verify schedule now loads successfully
      expect(find.byKey(const Key('timetable_initial_error_view')), findsNothing);
      expect(find.text('Monday Schedule'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
    });

    testWidgets('Refresh failure preserves cached schedule, keeps day switching working, and shows inline error banner', (tester) async {
      final repo = _MutableTestTimetableRepository()..shouldFail = false;

      await tester.pumpWidget(createTestWidget(repository: repo));
      await tester.pumpAndSettle();

      // Initially loaded Monday schedule cleanly
      expect(find.text('Monday Schedule'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(repo.getWeeklyScheduleCalls, equals(1));

      // Now set repository to fail on refresh
      repo.shouldFail = true;

      // Trigger pull-to-refresh
      await tester.fling(
        find.byKey(const Key('timetable_schedule_list')),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(repo.getWeeklyScheduleCalls, equals(2));

      // CRITICAL SAFEGUARD VERIFICATION:
      // 1. The prior schedule is PRESERVED and NOT replaced with a full-page error
      expect(find.byKey(const Key('timetable_initial_error_view')), findsNothing);
      expect(find.text('Monday Schedule'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);

      // 2. An inline refresh error warning banner is displayed
      expect(find.byKey(const Key('timetable_refresh_error_banner')), findsOneWidget);
      expect(
        find.text('Unable to refresh schedule. Showing cached data.'),
        findsOneWidget,
      );

      // 3. Day switching still works seamlessly using cached schedule
      final wednesdayPill = find.byKey(const Key('day_selector_wednesday'));
      await tester.tap(wednesdayPill);
      await tester.pumpAndSettle();

      expect(find.text('Wednesday Schedule'), findsOneWidget);
      expect(find.text('3 Lectures'), findsOneWidget);
      expect(find.text('Java LAB (P)'), findsOneWidget);

      // 4. Retrying with network restored clears the inline warning banner
      repo.shouldFail = false;
      final retryButton = find.byKey(const Key('timetable_refresh_retry_button'));
      expect(retryButton, findsOneWidget);
      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('timetable_refresh_error_banner')), findsNothing);
      expect(find.text('Wednesday Schedule'), findsOneWidget);
    });

    testWidgets('Unknown student ID gracefully displays empty schedule across all days', (tester) async {
      await tester.pumpWidget(createTestWidget(
        studentId: 'unknown-student-999',
      ));
      await tester.pumpAndSettle();

      expect(find.text('Monday Schedule'), findsOneWidget);
      expect(find.text('0 Lectures'), findsOneWidget);
      expect(find.byKey(const Key('timetable_empty_day_view')), findsOneWidget);
    });
  });
}
