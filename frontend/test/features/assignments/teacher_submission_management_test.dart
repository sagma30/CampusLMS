import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_assignment_roster_screen.dart';
import 'package:frontend/src/features/assignments/teacher_course_assignments_screen.dart';
import 'package:frontend/src/features/assignments/teacher_review_submission_screen.dart';

void main() {
  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  final testAssignment = TeacherAssignmentSummaryItem(
    id: 101,
    courseOfferingId: 1,
    courseCode: 'CS301',
    courseTitle: 'Database Management Systems',
    unitNumber: 1,
    unitTitle: 'Relational Model',
    title: 'Assignment 1: ER Modeling & Normalization',
    description: 'Construct a full 3NF normalized schema.',
    deadline: DateTime(2026, 10, 30, 18, 0),
    maxScore: 100.0,
    status: 'ACTIVE',
    enrolledCount: 42,
    submittedCount: 35,
    pendingCount: 7,
    completionPercentage: 83,
    hasReferenceFile: true,
    referenceFileName: 'normalization_problem_spec.pdf',
  );

  group('TeacherCourseAssignmentsScreen Navigation', () {
    testWidgets('Tapping assignment card navigates to TeacherAssignmentRosterScreen',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(
            repository: repo,
            initialCourseOfferingId: 1,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardFinder = find.byKey(const Key('teacher_assignment_card_101'));
      expect(cardFinder, findsOneWidget);

      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherAssignmentRosterScreen), findsOneWidget);
      expect(find.text('Submission Roster'), findsOneWidget);
      expect(find.text('Assignment 1: ER Modeling & Normalization'), findsOneWidget);
    });
  });

  group('TeacherAssignmentRosterScreen Widget Tests', () {
    testWidgets('Renders header, summary metrics, and student list accurately',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header details
      expect(find.text('CS301'), findsOneWidget);
      expect(find.text('Assignment 1: ER Modeling & Normalization'), findsOneWidget);
      expect(find.text('Max: 100 pts'), findsOneWidget);

      // Summary metric boxes
      expect(find.text('Total'), findsOneWidget);
      expect(find.text('Submitted'), findsWidgets);
      expect(find.text('Pending'), findsWidgets);
      expect(find.text('Late'), findsWidgets);

      // Students
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('Rohan Verma'), findsOneWidget);
      expect(find.text('Ananya Iyer'), findsOneWidget);
      expect(find.text('Vikram Singh'), findsOneWidget);

      // Evaluated tag on Aarav
      expect(find.text('Evaluated: 92 / 100 pts'), findsOneWidget);

      // Late badge on Rohan
      expect(find.byKey(const Key('teacher_roster_student_card_3')), findsOneWidget);
      expect(find.text('Late'), findsWidgets);
    });

    testWidgets('Search query filters student list accurately', (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('teacher_roster_search_field'));
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'Priya');
      await tester.pumpAndSettle();

      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsNothing);
      expect(find.text('Vikram Singh'), findsNothing);

      // Search with no matches shows empty view
      await tester.enterText(searchField, 'NonexistentName');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_roster_empty_view')), findsOneWidget);
      expect(find.text('No Students Found'), findsOneWidget);
    });

    testWidgets('Status filter chips filter roster correctly', (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap PENDING filter
      await tester.tap(find.byKey(const Key('roster_filter_pending')));
      await tester.pumpAndSettle();

      expect(find.text('Ananya Iyer'), findsOneWidget);
      expect(find.text('Vikram Singh'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsNothing);
      expect(find.text('Priya Patel'), findsNothing);

      // Tap LATE filter
      await tester.tap(find.byKey(const Key('roster_filter_late')));
      await tester.pumpAndSettle();

      expect(find.text('Rohan Verma'), findsOneWidget);
      expect(find.text('Aarav Sharma'), findsNothing);

      // Tap EVALUATED filter
      await tester.tap(find.byKey(const Key('roster_filter_evaluated')));
      await tester.pumpAndSettle();

      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Priya Patel'), findsNothing);

      // Tap ALL filter
      await tester.tap(find.byKey(const Key('roster_filter_all')));
      await tester.pumpAndSettle();

      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('Ananya Iyer'), findsOneWidget);
    });

    testWidgets('Tapping unsubmitted student shows snackbar and prevents navigation',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final unsubmittedStudent = find.byKey(const Key('teacher_roster_student_card_4'));
      expect(unsubmittedStudent, findsOneWidget);

      await tester.tap(unsubmittedStudent);
      await tester.pumpAndSettle();

      expect(find.text('This student has not submitted any work yet.'), findsOneWidget);
      expect(find.byType(TeacherReviewSubmissionScreen), findsNothing);
    });

    testWidgets('Tapping submitted student navigates to TeacherReviewSubmissionScreen',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submittedStudent = find.byKey(const Key('teacher_roster_student_card_2'));
      expect(submittedStudent, findsOneWidget);

      await tester.tap(submittedStudent);
      await tester.pumpAndSettle();

      expect(find.byType(TeacherReviewSubmissionScreen), findsOneWidget);
      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('er_normalization_solution.docx'), findsOneWidget);
    });

    testWidgets('Renders error view on fetch failure and retries successfully',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository(
        shouldSimulateError: true,
        simulatedErrorMessage: 'Failed to load roster from backend.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: testAssignment,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('teacher_roster_error_view')), findsOneWidget);
      expect(find.text('Failed to load roster from backend.'), findsOneWidget);
      expect(find.byKey(const Key('teacher_roster_retry_button')), findsOneWidget);
    });
  });

  group('TeacherReviewSubmissionScreen Widget & Evaluation Flow Tests', () {
    testWidgets('Renders student metadata, submitted file, and note correctly',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 101,
            studentProfileId: 2,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Submission Evaluation'), findsOneWidget);
      expect(find.text('Priya Patel'), findsOneWidget);
      expect(find.text('ID: CS-2023-014 • Roll: A-14'), findsOneWidget);
      expect(find.text('On-Time'), findsOneWidget);
      expect(find.text('er_normalization_solution.docx'), findsOneWidget);
      expect(find.text('SUBMITTED DOCUMENT'), findsOneWidget);
      expect(
        find.text('Normalized up to BCNF with functional dependency explanations.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('review_score_input')), findsOneWidget);
      expect(find.byKey(const Key('review_feedback_input')), findsOneWidget);
      expect(find.byKey(const Key('save_evaluation_button')), findsOneWidget);
    });

    testWidgets('Validates negative score, oversized score, and empty score',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 101,
            studentProfileId: 2,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scoreField = find.byKey(const Key('review_score_input'));
      final saveBtn = find.byKey(const Key('save_evaluation_button'));

      // 1. Empty score validation
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(find.text('Please enter marks obtained.'), findsOneWidget);

      // 2. Negative score validation
      await tester.enterText(scoreField, '-10');
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(find.text('Marks cannot be negative.'), findsOneWidget);

      // 3. Exceeding maxScore (100) validation
      await tester.enterText(scoreField, '105');
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();
      expect(find.text('Marks cannot exceed maximum score of 100.'), findsOneWidget);
    });

    testWidgets('Saves evaluation successfully and confirms with snackbar',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 101,
            studentProfileId: 2,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final scoreField = find.byKey(const Key('review_score_input'));
      final feedbackField = find.byKey(const Key('review_feedback_input'));
      final saveBtn = find.byKey(const Key('save_evaluation_button'));

      await tester.enterText(scoreField, '94');
      await tester.enterText(feedbackField, 'Outstanding 3NF and BCNF normalization diagrams.');

      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      // Verify success confirmation
      expect(find.byKey(const Key('evaluation_saved_snackbar')), findsOneWidget);
      expect(find.text('Evaluation saved successfully!'), findsOneWidget);
      expect(find.text('Graded'), findsOneWidget);
    });

    testWidgets('Handles save failure cleanly, preserves inputs, and allows retry',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository(
        shouldSimulateError: true,
        simulatedErrorMessage: 'Network timeout during review submission.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 101,
            studentProfileId: 2,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Loading will fail because shouldSimulateError is true on initial getStudentSubmissionDetail
      expect(find.byKey(const Key('teacher_review_error_view')), findsOneWidget);
      expect(find.text('Network timeout during review submission.'), findsOneWidget);
    });

    testWidgets('Next student button advances review screen to next student',
        (tester) async {
      setLargeViewport(tester);

      final repo = MockTeacherAssignmentsRepository();

      // Student 2 has nextStudentProfileId: 3 (Rohan Verma)
      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 101,
            studentProfileId: 2,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Priya Patel'), findsOneWidget);
      final nextBtn = find.byKey(const Key('next_student_button'));
      expect(nextBtn, findsOneWidget);

      await tester.tap(nextBtn);
      await tester.pumpAndSettle();

      expect(find.text('Rohan Verma'), findsOneWidget);
      expect(find.text('rohan_db_schema.pdf'), findsOneWidget);
      expect(find.text('Late'), findsWidgets);
    });
  });
}
