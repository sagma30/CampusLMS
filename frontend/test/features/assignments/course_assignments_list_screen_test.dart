import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

void main() {
  group('CourseAssignmentsListScreen Widget Tests', () {
    testWidgets('Renders app bar, course title, demo badge, and filter carousel', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Assignments'), findsOneWidget);
      expect(find.text('MJ-302'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('Demo Fixtures'), findsOneWidget);
      expect(find.byKey(const Key('assignments_back_button')), findsOneWidget);

      // 4 Filter categories
      expect(find.byKey(const Key('assignment_filter_all')), findsOneWidget);
      expect(find.byKey(const Key('assignment_filter_pending')), findsOneWidget);
      expect(find.byKey(const Key('assignment_filter_submitted')), findsOneWidget);
      expect(find.byKey(const Key('assignment_filter_closed')), findsOneWidget);
    });

    testWidgets('Renders assignment cards with title, deadline, points, and status badges', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Should render assignments in offering-mj302
      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.text('Design Tokens & Color Contrast Audit'), findsOneWidget);
      expect(find.text('User Empathy & Persona Map'), findsOneWidget);
      expect(find.text('Heuristic Evaluation Report'), findsOneWidget);

      // Status badges
      expect(find.text('Submitted'), findsNWidgets(2)); // Filter chip label and card status pill
      expect(find.text('Closed / Overdue'), findsOneWidget);
      expect(find.text('19/20 pts'), findsOneWidget); // Graded score badge
    });

    testWidgets('Filtering by Pending, Submitted, and Closed updates list accordingly', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Pending filter
      await tester.tap(find.byKey(const Key('assignment_filter_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.text('Design Tokens & Color Contrast Audit'), findsNothing);
      expect(find.text('Heuristic Evaluation Report'), findsNothing);

      // Tap Submitted filter
      await tester.tap(find.byKey(const Key('assignment_filter_submitted')));
      await tester.pumpAndSettle();

      expect(find.text('Design Tokens & Color Contrast Audit'), findsOneWidget);
      expect(find.text('User Empathy & Persona Map'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsNothing);

      // Tap Closed filter
      await tester.tap(find.byKey(const Key('assignment_filter_closed')));
      await tester.pumpAndSettle();

      expect(find.text('Heuristic Evaluation Report'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsNothing);

      // Tap All filter
      await tester.tap(find.byKey(const Key('assignment_filter_all')));
      await tester.pumpAndSettle();

      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.text('Heuristic Evaluation Report'), findsOneWidget);
    });

    testWidgets('Displays loading indicator while repository is fetching data', (WidgetTester tester) async {
      final repo = MockAssignmentsRepository(
        simulatedDelay: const Duration(seconds: 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
            repository: repo,
          ),
        ),
      );

      expect(find.byKey(const Key('assignments_loading_indicator')), findsOneWidget);
      expect(find.text('Loading assignments...'), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(const Key('assignments_loading_indicator')), findsNothing);
      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
    });

    testWidgets('Displays error view with functional retry button upon repository failure', (WidgetTester tester) async {
      bool simulateError = true;
      final testAssignments = [
        AssignmentItem(
          id: 'asgn-retry-1',
          courseOfferingId: 'offering-retry',
          courseCode: 'MJ-302',
          courseTitle: 'UI/UX Design',
          title: 'Retry Test Assignment',
          description: 'Description',
          deadline: DateTime.now().add(const Duration(days: 3)),
          teacherName: 'Mrs. Shubhangi Phade',
        ),
      ];

      final fakeRepo = _ControlledAssignmentsRepository(
        shouldFail: () => simulateError,
        data: testAssignments,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-retry',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Assignments'), findsOneWidget);
      expect(find.byKey(const Key('assignments_retry_button')), findsOneWidget);

      // Fix failure and tap retry
      simulateError = false;
      await tester.tap(find.byKey(const Key('assignments_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_error_view')), findsNothing);
      expect(find.text('Retry Test Assignment'), findsOneWidget);
    });

    testWidgets('Displays empty course view when no assignments exist', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-empty',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_empty_view')), findsOneWidget);
      expect(find.text('No Assignments Yet'), findsOneWidget);
    });

    testWidgets('Displays filter empty view when a specific filter yields 0 assignments', (WidgetTester tester) async {
      final repo = MockAssignmentsRepository(
        initialAssignments: [
          AssignmentItem(
            id: 'only-pending',
            courseOfferingId: 'offering-single',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            title: 'Only Pending Assignment',
            description: 'Description',
            deadline: DateTime.now().add(const Duration(days: 3)),
            teacherName: 'Mrs. Shubhangi Phade',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-single',
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Closed filter (which has 0 items)
      await tester.tap(find.byKey(const Key('assignment_filter_closed')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_empty_filter_view')), findsOneWidget);
      expect(find.text('No Closed Assignments'), findsOneWidget);
    });

    testWidgets('Back button triggers Navigator.pop', (WidgetTester tester) async {
      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CourseAssignmentsListScreen(
                        courseOfferingId: 'offering-mj302',
                      ),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Assignments'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Assignments'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('assignments_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
    });

    testWidgets('Tapping assignment card invokes onAssignmentTap callback or displays fallback snackbar', (WidgetTester tester) async {
      AssignmentItem? tappedItem;

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
            onAssignmentTap: (item) => tappedItem = item,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final firstCard = find.byKey(const Key('assignment_card_asgn-uiux-1'));
      expect(firstCard, findsOneWidget);

      await tester.tap(firstCard);
      await tester.pumpAndSettle();

      expect(tappedItem, isNotNull);
      expect(tappedItem!.id, 'asgn-uiux-1');
    });

    testWidgets('Tapping assignment card without custom callback navigates to AssignmentDetailScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: 'offering-mj302',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final firstCard = find.byKey(const Key('assignment_card_asgn-uiux-1'));
      expect(firstCard, findsOneWidget);

      await tester.tap(firstCard);
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentDetailScreen), findsOneWidget);
      expect(find.text('Assignment Detail'), findsOneWidget);
      expect(find.text('TASK OVERVIEW'), findsOneWidget);
    });
  });
}

class _ControlledAssignmentsRepository extends MockAssignmentsRepository {
  final bool Function() shouldFail;
  final List<AssignmentItem> data;

  _ControlledAssignmentsRepository({
    required this.shouldFail,
    required this.data,
  });

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  }) async {
    if (shouldFail()) {
      throw Exception('Simulated network failure');
    }
    return data;
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async {
    if (shouldFail()) {
      throw Exception('Simulated network failure');
    }
    return data;
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    return [];
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  }) async {
    return null;
  }

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }
}
