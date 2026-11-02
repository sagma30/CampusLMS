import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/assignment_submit_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

void main() {
  group('AssignmentDetailScreen Widget Tests', () {
    late AssignmentItem pendingAssignment;
    late AssignmentItem submittedAssignment;
    late AssignmentItem gradedAssignment;
    late AssignmentItem overdueAssignment;

    setUp(() async {
      final repo = MockAssignmentsRepository();
      pendingAssignment = (await repo.getAssignmentDetails(assignmentId: 'asgn-uiux-1'))!;
      submittedAssignment = (await repo.getAssignmentDetails(assignmentId: 'asgn-uiux-2'))!;
      gradedAssignment = (await repo.getAssignmentDetails(assignmentId: 'asgn-uiux-3'))!;
      overdueAssignment = (await repo.getAssignmentDetails(assignmentId: 'asgn-uiux-4'))!;
    });

    testWidgets('Renders top bar, breadcrumb, course header, and status badges matching Figma', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Assignment Detail'), findsOneWidget);
      expect(find.byKey(const Key('assignment_detail_back_button')), findsOneWidget);
      expect(find.byKey(const Key('assignment_detail_breadcrumb_back')), findsOneWidget);
      expect(find.text('Assignments'), findsOneWidget);
      expect(find.text('MET INSTITUTE OF MANAGEMENT · LMS'), findsOneWidget);
      expect(find.text('UI/UX Design · Unit 3'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.text('Pending'), findsOneWidget);
    });

    testWidgets('Renders TASK OVERVIEW card with Core Deliverables checklist', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('TASK OVERVIEW'), findsOneWidget);
      expect(find.text('Core Deliverables'), findsOneWidget);
      expect(find.text('5 core mobile wireframe screens'), findsOneWidget);
      expect(find.text('Annotation of primary user actions'), findsOneWidget);
      expect(find.textContaining('Wireframe_Rubric_and_Guidelines.pdf'), findsOneWidget);
    });

    testWidgets('Renders SUBMISSION REQUIREMENTS card with 20 MB limit and allowed formats', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SUBMISSION REQUIREMENTS'), findsOneWidget);
      expect(find.text('Accepted Formats'), findsOneWidget);
      expect(find.text('PDF · DOCX · PPT'), findsOneWidget);
      expect(find.text('PPTX included'), findsOneWidget);
      expect(find.text('Max File Limit'), findsOneWidget);
      expect(find.text('20 MB'), findsOneWidget);
      expect(find.text('Single file upload'), findsOneWidget);
    });

    testWidgets('Renders upload dropzone and Submit Assignment CTA in Pending state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool submitTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(
            assignment: pendingAssignment,
            onSubmitTap: () => submitTapped = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_detail_dropzone_card')), findsOneWidget);
      expect(find.text('Tap to attach completed artifact'), findsOneWidget);
      expect(find.text('Supports PDF or slide presentation decks'), findsOneWidget);

      final submitBtn = find.byKey(const Key('assignment_detail_submit_button'));
      expect(submitBtn, findsOneWidget);
      expect(find.text('Submit Assignment →'), findsOneWidget);

      await tester.tap(submitBtn);
      await tester.pumpAndSettle();
      expect(submitTapped, isTrue);
    });

    testWidgets('Renders submitted artifact card and Replace Submission CTA in Submitted state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: submittedAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Submitted Artifact'), findsOneWidget);
      expect(find.text('Saniya_Roll24_WCAG_Audit.docx'), findsOneWidget);
      expect(find.text('Replace Submission'), findsOneWidget);
    });

    testWidgets('Renders locked notice and disabled CTA in Overdue state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: overdueAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Submissions Closed'), findsOneWidget);
      expect(find.textContaining('The deadline for this assignment has expired'), findsOneWidget);

      final submitBtn = find.byKey(const Key('assignment_detail_submit_button'));
      expect(submitBtn, findsOneWidget);
      expect(find.text('Submission Closed · Deadline Passed'), findsOneWidget);

      final elevatedBtn = tester.widget<ElevatedButton>(submitBtn);
      expect(elevatedBtn.onPressed, isNull); // Disabled
    });

    testWidgets('Renders score and faculty feedback in Graded state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: gradedAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Submitted Artifact'), findsOneWidget);
      expect(find.text('Saniya_Roll24_Persona_Map.pdf'), findsOneWidget);
      expect(find.text('Faculty Feedback'), findsOneWidget);
      expect(find.textContaining('Excellent depth on primary student personas'), findsOneWidget);
    });

    testWidgets('Header back button and breadcrumb link pop navigation', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AssignmentDetailScreen(assignment: pendingAssignment),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Detail'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Detail'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_detail_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('assignment_detail_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
    });

    testWidgets('Tapping Submit Assignment button without custom callback pushes AssignmentSubmitScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('assignment_detail_submit_button'));
      expect(submitBtn, findsOneWidget);

      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentSubmitScreen), findsOneWidget);
      expect(find.text('Submit Assignment'), findsOneWidget);
      expect(find.text('Upload Document'), findsOneWidget);
    });

    testWidgets('Full flow: Detail -> Submit -> Confirm -> Complete updates Detail screen to Submitted state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAssignmentsRepository();
      final freshPending = await repo.getAssignmentDetails(assignmentId: 'asgn-uiux-1');

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(
            assignment: freshPending!,
            repository: repo,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pending'), findsOneWidget);

      // Tap Submit Assignment on Detail
      await tester.tap(find.byKey(const Key('assignment_detail_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentSubmitScreen), findsOneWidget);

      // Tap dropzone on Submit screen to open picker
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      // Select valid PDF
      await tester.tap(find.byKey(const Key('mock_file_option_Interactive_Wireframes_Prototype.pdf')));
      await tester.pumpAndSettle();

      // Tap Continue -> on Submit
      await tester.tap(find.byKey(const Key('submit_continue_button')));
      await tester.pumpAndSettle();

      expect(find.text('Submission Confirmation'), findsOneWidget);

      // Tap Submit Assignment on Confirmation
      await tester.tap(find.byKey(const Key('confirmation_submit_button')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      // Should be back on AssignmentDetailScreen with Submitted state and SnackBar
      expect(find.byType(AssignmentDetailScreen), findsOneWidget);
      expect(find.text('Assignment submitted successfully!'), findsOneWidget);
      expect(find.text('Replace Submission'), findsOneWidget);
      expect(find.text('Submitted Artifact'), findsOneWidget);
      expect(find.text('Interactive_Wireframes_Prototype.pdf'), findsOneWidget);
    });
  });
}


