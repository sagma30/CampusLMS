import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_create_assignment_screen.dart';

void main() {
  const testCourse = TeacherCourseOfferingItem(
    courseOfferingId: 1,
    courseCode: 'CS301',
    courseTitle: 'Database Management Systems',
    termName: 'Fall 2026',
    programName: 'B.Tech CS',
    enrolledCount: 42,
    isPrimary: true,
  );

  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('TeacherCreateAssignmentScreen', () {
    testWidgets('renders all initial form elements, course info, and default values', (tester) async {
      setLargeViewport(tester);
      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Course context
      expect(find.text('CS301'), findsOneWidget);
      expect(find.text('Database Management Systems'), findsOneWidget);
      expect(find.text('B.Tech CS • Fall 2026'), findsOneWidget);

      // Form inputs
      expect(find.byKey(const Key('assignment_title_input')), findsOneWidget);
      expect(find.byKey(const Key('assignment_description_input')), findsOneWidget);
      expect(find.byKey(const Key('assignment_unit_input')), findsOneWidget);
      final scoreField = tester.widget<TextFormField>(find.byKey(const Key('assignment_max_score_input')));
      expect(scoreField.controller?.text, '100');

      // Deadline buttons
      expect(find.byKey(const Key('assignment_deadline_date_button')), findsOneWidget);
      expect(find.byKey(const Key('assignment_deadline_time_button')), findsOneWidget);

      // File attachment section
      expect(find.byKey(const Key('assignment_attach_file_button')), findsOneWidget);

      // Submit button
      expect(find.byKey(const Key('create_assignment_submit_button')), findsOneWidget);
      expect(find.text('Publish Assignment'), findsOneWidget);
    });

    testWidgets('validates required assignment title', (tester) async {
      setLargeViewport(tester);
      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Submit with empty title
      await tester.tap(find.byKey(const Key('create_assignment_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Assignment title is required.'), findsOneWidget);
    });

    testWidgets('validates maximum score greater than zero', (tester) async {
      setLargeViewport(tester);
      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter valid title
      await tester.enterText(
        find.byKey(const Key('assignment_title_input')),
        'Valid Assignment Title',
      );

      // Enter 0 for max score
      await tester.enterText(
        find.byKey(const Key('assignment_max_score_input')),
        '0',
      );

      await tester.tap(find.byKey(const Key('create_assignment_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Must be > 0'), findsOneWidget);
    });

    testWidgets('handles reference file selection and removal', (tester) async {
      setLargeViewport(tester);
      const sampleFile = DemoPickableFile(
        name: 'assignment_instructions.pdf',
        sizeBytes: 1024 * 1024,
        mimeType: 'application/pdf',
      );

      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
            availableReferenceFiles: [sampleFile],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open file selection modal
      await tester.tap(find.byKey(const Key('assignment_attach_file_button')));
      await tester.pumpAndSettle();

      // Tap sample file
      final fileTile = find.byKey(const Key('sample_file_assignment_instructions.pdf'));
      expect(fileTile, findsOneWidget);
      await tester.tap(fileTile);
      await tester.pumpAndSettle();

      // Verify file is attached
      expect(find.text('assignment_instructions.pdf'), findsOneWidget);
      expect(find.byKey(const Key('assignment_remove_file_button')), findsOneWidget);

      // Remove attached file
      await tester.tap(find.byKey(const Key('assignment_remove_file_button')));
      await tester.pumpAndSettle();

      expect(find.text('assignment_instructions.pdf'), findsNothing);
      expect(find.byKey(const Key('assignment_attach_file_button')), findsOneWidget);
    });

    testWidgets('shows validation error when attaching an invalid file format or oversized file', (tester) async {
      setLargeViewport(tester);
      const invalidFile = DemoPickableFile(
        name: 'dangerous_script.exe',
        sizeBytes: 1024,
        mimeType: 'application/octet-stream',
      );

      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        const MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
            availableReferenceFiles: [invalidFile],
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open file selection modal and choose invalid file
      await tester.tap(find.byKey(const Key('assignment_attach_file_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('sample_file_dangerous_script.exe')));
      await tester.pumpAndSettle();

      expect(
        find.text('File extension is not permitted. Supported: PDF, DOCX, PPT, PPTX.'),
        findsOneWidget,
      );
    });

    testWidgets('shows error banner on repository failure and preserves user-entered data', (tester) async {
      setLargeViewport(tester);
      final repo = MockTeacherAssignmentsRepository(
        shouldSimulateError: true,
        simulatedErrorMessage: 'Teacher is not authorized to create assignments for this course offering.',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Enter form data
      await tester.enterText(
        find.byKey(const Key('assignment_title_input')),
        'Database Final Project',
      );
      await tester.enterText(
        find.byKey(const Key('assignment_description_input')),
        'Complete end-to-end schema and stored procedures.',
      );
      await tester.enterText(
        find.byKey(const Key('assignment_unit_input')),
        '4',
      );
      await tester.enterText(
        find.byKey(const Key('assignment_max_score_input')),
        '75',
      );

      // Submit
      await tester.tap(find.byKey(const Key('create_assignment_submit_button')));
      await tester.pumpAndSettle();

      // Error banner is displayed
      expect(find.byKey(const Key('create_assignment_error_banner')), findsOneWidget);
      expect(
        find.text('Teacher is not authorized to create assignments for this course offering.'),
        findsOneWidget,
      );

      // Data is preserved
      expect(find.text('Database Final Project'), findsOneWidget);
      expect(find.text('Complete end-to-end schema and stored procedures.'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('75'), findsOneWidget);
    });

    testWidgets('successful submission calls repository and pops screen with true', (tester) async {
      setLargeViewport(tester);
      final createdList = <TeacherAssignmentDetailItem>[];
      final repo = MockTeacherAssignmentsRepository(
        createdAssignments: createdList,
      );

      bool? popResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                key: const Key('open_screen_button'),
                onPressed: () async {
                  popResult = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                      builder: (_) => TeacherCreateAssignmentScreen(
                        course: testCourse,
                        repository: repo,
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('open_screen_button')));
      await tester.pumpAndSettle();

      expect(find.byType(TeacherCreateAssignmentScreen), findsOneWidget);

      // Enter valid fields
      await tester.enterText(
        find.byKey(const Key('assignment_title_input')),
        'Assignment 1: ER Diagrams',
      );
      await tester.enterText(
        find.byKey(const Key('assignment_description_input')),
        'Draw clean Chen-notation diagrams.',
      );

      // Submit form
      await tester.tap(find.byKey(const Key('create_assignment_submit_button')));
      await tester.pumpAndSettle();

      // Screen popped with true
      expect(popResult, isTrue);
      expect(find.byType(TeacherCreateAssignmentScreen), findsNothing);
      expect(createdList.length, 1);
      expect(createdList[0].title, 'Assignment 1: ER Diagrams');
      expect(createdList[0].courseOfferingId, 1);
    });
  });
}
