import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/assignment_submit_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

void main() {
  group('AssignmentSubmitScreen Widget Tests', () {
    late AssignmentItem pendingAssignment;
    late AssignmentItem overdueAssignment;

    setUp(() async {
      final repo = MockAssignmentsRepository();
      final items = await repo.getAssignmentsForCourse(courseOfferingId: 'offering-mj302');
      pendingAssignment = items.firstWhere((a) => a.id == 'asgn-uiux-1');
      overdueAssignment = items.firstWhere((a) => a.id == 'asgn-uiux-4');
    });

    testWidgets('Renders header, branding, course tag, title and deadline matching Figma', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_submit_back_button')), findsOneWidget);
      expect(find.text('MET INSTITUTE OF MANAGEMENT'), findsOneWidget);
      expect(find.text('Submit Assignment'), findsOneWidget);
      expect(find.text('M'), findsOneWidget); // Red emblem letter

      expect(find.text('MJ-302 · Unit 3'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.textContaining('Due'), findsOneWidget);
    });

    testWidgets('Renders upload dropzone with 20 MB limit and approved formats text', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(assignment: pendingAssignment),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Upload Document'), findsOneWidget);
      expect(find.byKey(const Key('assignment_upload_dropzone')), findsOneWidget);
      expect(find.text('Choose a file to upload'), findsOneWidget);
      expect(find.text('Tap to browse your device or cloud storage'), findsOneWidget);
      expect(find.text('Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)'), findsOneWidget);

      // Continue starts disabled
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNull);
    });

    testWidgets('Selecting a valid PDF displays selected file card and enables Continue', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open file chooser modal
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(find.text('Choose a File to Upload'), findsOneWidget);

      // Select valid PDF
      final pdfOption = find.byKey(const Key('mock_file_option_Interactive_Wireframes_Prototype.pdf'));
      expect(pdfOption, findsOneWidget);
      await tester.tap(pdfOption);
      await tester.pumpAndSettle();

      // Selected submission card appears
      expect(find.byKey(const Key('selected_submission_card')), findsOneWidget);
      expect(find.text('Selected Submission'), findsOneWidget);
      expect(find.text('Ready to submit'), findsOneWidget);
      expect(find.text('Interactive_Wireframes_Prototype.pdf'), findsOneWidget);
      expect(find.textContaining('3.4 MB · PDF Document'), findsOneWidget);

      // Continue is now enabled
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);
    });

    testWidgets('Selecting a valid DOCX file displays selected file card and enables Continue', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_Design_System_Specification.docx')));
      await tester.pumpAndSettle();

      expect(find.text('Design_System_Specification.docx'), findsOneWidget);
      expect(find.textContaining('1.8 MB'), findsOneWidget);
      expect(find.textContaining('Word Document (DOCX)'), findsOneWidget);
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);
    });

    testWidgets('Selecting a valid PPTX file displays selected file card and enables Continue', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_User_Research_Findings.pptx')));
      await tester.pumpAndSettle();

      expect(find.text('User_Research_Findings.pptx'), findsOneWidget);
      expect(find.textContaining('PowerPoint (PPTX)'), findsOneWidget);
      expect(find.textContaining('MB'), findsWidgets);
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);
    });

    testWidgets('Selecting a valid PPT file displays selected file card and enables Continue', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_Mobile_UX_Overview_Slides.ppt')));
      await tester.pumpAndSettle();

      expect(find.text('Mobile_UX_Overview_Slides.ppt'), findsOneWidget);
      expect(find.textContaining('4.0 MB'), findsOneWidget);
      expect(find.textContaining('PowerPoint (PPT)'), findsOneWidget);
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);
    });

    testWidgets('Change button opens chooser and permits replacing the selected file', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            initialSelectedFile: DemoPickableFile.sampleFiles[0], // PDF
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Interactive_Wireframes_Prototype.pdf'), findsOneWidget);

      // Tap Change and pick DOCX
      await tester.tap(find.byKey(const Key('change_selected_file_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_Design_System_Specification.docx')));
      await tester.pumpAndSettle();

      expect(find.text('Design_System_Specification.docx'), findsOneWidget);
      expect(find.text('Interactive_Wireframes_Prototype.pdf'), findsNothing);
    });

    testWidgets('Oversized file (>20 MB) is rejected with error banner and Continue stays disabled', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      final oversizedOption = find.byKey(const Key('mock_file_option_HighRes_Raw_Prototype_Assets.pdf'));
      expect(oversizedOption, findsOneWidget);
      await tester.tap(oversizedOption);
      await tester.pumpAndSettle();

      // Error banner is displayed
      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('exceeds the maximum 20 MB limit'), findsOneWidget);

      // Selected submission card is NOT shown
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);

      // Continue stays disabled
      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNull);
    });

    testWidgets('Unsupported .zip and legacy .doc files are rejected', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            availableFiles: DemoPickableFile.sampleFiles,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Test .zip
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_All_Project_Assets_Bundle.zip')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('unsupported format'), findsOneWidget);
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);

      // Test legacy .doc
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mock_file_option_Legacy_Project_Draft.doc')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('unsupported format'), findsOneWidget);
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);
    });

    testWidgets('Delete button clears selected file and disables Continue', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            initialSelectedFile: DemoPickableFile.sampleFiles.first,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('selected_submission_card')), findsOneWidget);
      var continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);

      // Tap delete
      await tester.tap(find.byKey(const Key('delete_selected_file_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('selected_submission_card')), findsNothing);
      continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNull);
    });

    testWidgets('Cancel and back buttons pop navigation back', (WidgetTester tester) async {
      bool poppedViaCancel = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AssignmentSubmitScreen(assignment: pendingAssignment),
                  ),
                );
                poppedViaCancel = true;
              },
              child: const Text('Open Submit'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Submit'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_cancel_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('submit_cancel_button')));
      await tester.pumpAndSettle();

      expect(poppedViaCancel, isTrue);
    });

    testWidgets('Continue invokes onContinue callback without modifying repository submission', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = MockAssignmentsRepository();
      DemoPickableFile? passedFile;

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: pendingAssignment,
            repository: repo,
            initialSelectedFile: DemoPickableFile.sampleFiles.first,
            onContinue: (file) => passedFile = file,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final continueBtn = find.byKey(const Key('submit_continue_button'));
      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      expect(passedFile, isNotNull);
      expect(passedFile!.name, 'Interactive_Wireframes_Prototype.pdf');

      // Verify repository was NOT modified prematurely
      final items = await repo.getAssignmentsForCourse(courseOfferingId: 'offering-mj302');
      final current = items.firstWhere((a) => a.id == pendingAssignment.id);
      expect(current.submission, isNull); // Still pending!
    });

    testWidgets('Closed/overdue assignment cannot proceed with submission', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: overdueAssignment,
            initialSelectedFile: DemoPickableFile.sampleFiles.first,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Deadline passed · Closed'), findsOneWidget);

      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNull); // Disabled due to past deadline
    });
  });
}
