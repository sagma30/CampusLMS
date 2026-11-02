import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/assignments/submission_confirmation_screen.dart';

void main() {
  group('SubmissionConfirmationScreen Widget Tests', () {
    late AssignmentItem pendingAssignment;
    late AssignmentItem submittedAssignment;
    late AssignmentItem overdueAssignment;
    late DemoPickableFile validPdfFile;
    late DemoPickableFile oversizedPdfFile;
    late DemoPickableFile unsupportedZipFile;

    setUp(() async {
      final repo = MockAssignmentsRepository();
      final items = await repo.getAssignmentsForCourse(
        courseOfferingId: 'offering-mj302',
      );
      pendingAssignment = items.firstWhere((a) => a.id == 'asgn-uiux-1');
      submittedAssignment = items.firstWhere((a) => a.id == 'asgn-uiux-2');
      overdueAssignment = items.firstWhere((a) => a.id == 'asgn-uiux-4');

      validPdfFile = DemoPickableFile.sampleFiles.firstWhere(
        (f) => f.name.endsWith('.pdf') && f.isValid,
      );
      oversizedPdfFile = DemoPickableFile.sampleFiles.firstWhere(
        (f) => f.sizeBytes > AllowedSubmissionFormat.maxFileSizeBytes,
      );
      unsupportedZipFile = DemoPickableFile.sampleFiles.firstWhere(
        (f) => f.name.endsWith('.zip'),
      );
    });

    testWidgets(
      'Renders top bar, branding, title, profile action, and assignment header matching Figma',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SubmissionConfirmationScreen(
              assignment: pendingAssignment,
              selectedFile: validPdfFile,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('confirmation_back_button')), findsOneWidget);
        expect(find.text('M'), findsOneWidget); // Red emblem
        expect(find.text('Submission Confirmation'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget); // Profile action

        expect(find.text('UI/UX Design · Unit 3'), findsOneWidget);
        expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      },
    );

    testWidgets(
      'Renders SELECTED FILE section with verified badge, 20 MB requirement, and valid format badge',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SubmissionConfirmationScreen(
              assignment: pendingAssignment,
              selectedFile: validPdfFile,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SELECTED FILE'), findsOneWidget);
        expect(find.text('Verified ready'), findsOneWidget);
        expect(
          find.text('Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)'),
          findsOneWidget,
        );
        expect(find.text('Valid Format'), findsOneWidget);

        expect(
          find.byKey(const Key('confirmation_selected_file_card')),
          findsOneWidget,
        );
        expect(find.text(validPdfFile.name), findsOneWidget);
        expect(find.textContaining('3.4 MB'), findsOneWidget);
        expect(find.textContaining('PDF Document'), findsOneWidget);
        expect(find.byIcon(Icons.verified_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'Renders DOCUMENT PREVIEW illustration and tapping opens dialog modal',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: SubmissionConfirmationScreen(
              assignment: pendingAssignment,
              selectedFile: validPdfFile,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('DOCUMENT PREVIEW'), findsOneWidget);
        final previewCard = find.byKey(
          const Key('confirmation_document_preview_card'),
        );
        expect(previewCard, findsOneWidget);
        expect(find.text('Tap to preview full layout'), findsOneWidget);

        // Tap to open preview dialog
        await tester.tap(previewCard);
        await tester.pumpAndSettle();

        expect(find.byType(AlertDialog), findsOneWidget);
        expect(find.text('Document Preview'), findsOneWidget);
        expect(find.text('Artifact Integrity:'), findsOneWidget);
        expect(
          find.textContaining('Verified format compliance'),
          findsOneWidget,
        );

        // Close dialog
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
      },
    );

    testWidgets(
      'No submission is recorded merely by opening confirmation or viewing the preview',
      (WidgetTester tester) async {
        final repo = MockAssignmentsRepository();

        await tester.pumpWidget(
          MaterialApp(
            home: SubmissionConfirmationScreen(
              assignment: pendingAssignment,
              selectedFile: validPdfFile,
              repository: repo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Tap preview
        await tester.tap(
          find.byKey(const Key('confirmation_document_preview_card')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();

        // Repository remains unmutated
        final updated = await repo.getAssignmentDetails(
          assignmentId: pendingAssignment.id,
        );
        expect(updated?.submission, isNull);
      },
    );

    testWidgets('Change file button pops navigation back', (
      WidgetTester tester,
    ) async {
      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SubmissionConfirmationScreen(
                        assignment: pendingAssignment,
                        selectedFile: validPdfFile,
                      ),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Confirmation'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Confirmation'));
      await tester.pumpAndSettle();

      final changeBtn = find.byKey(
        const Key('confirmation_change_file_button'),
      );
      expect(changeBtn, findsOneWidget);
      await tester.tap(changeBtn);
      await tester.pumpAndSettle();

      expect(popped, isTrue);
    });

    testWidgets(
      'Initial submission invokes submitAssignment and creates version 1',
      (WidgetTester tester) async {
        final repo = MockAssignmentsRepository();
        AssignmentSubmissionItem? resultSubmission;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    final res = await Navigator.of(context).push<dynamic>(
                      MaterialPageRoute(
                        builder: (_) => SubmissionConfirmationScreen(
                          assignment: pendingAssignment,
                          selectedFile: validPdfFile,
                          repository: repo,
                          studentId: 'student-saniya',
                        ),
                      ),
                    );
                    resultSubmission = res as AssignmentSubmissionItem?;
                  },
                  child: const Text('Open Confirmation'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open Confirmation'));
        await tester.pumpAndSettle();

        final submitBtn = find.byKey(const Key('confirmation_submit_button'));
        expect(submitBtn, findsOneWidget);
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(resultSubmission, isNotNull);
        expect(resultSubmission!.version, 1);
        expect(resultSubmission!.isReplaced, isFalse);
        expect(resultSubmission!.fileName, validPdfFile.name);

        final inRepo = await repo.getAssignmentDetails(
          assignmentId: pendingAssignment.id,
        );
        expect(inRepo?.submission, isNotNull);
        expect(inRepo?.submission?.version, 1);
      },
    );

    testWidgets(
      'Replacement submission invokes replaceSubmission and increments version to 2',
      (WidgetTester tester) async {
        final repo = MockAssignmentsRepository();
        AssignmentSubmissionItem? resultSubmission;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () async {
                    final res = await Navigator.of(context).push<dynamic>(
                      MaterialPageRoute(
                        builder: (_) => SubmissionConfirmationScreen(
                          assignment: submittedAssignment, // already has v1
                          selectedFile: validPdfFile,
                          repository: repo,
                          studentId: 'student-saniya',
                        ),
                      ),
                    );
                    resultSubmission = res as AssignmentSubmissionItem?;
                  },
                  child: const Text('Open Confirmation'),
                );
              },
            ),
          ),
        );

        await tester.tap(find.text('Open Confirmation'));
        await tester.pumpAndSettle();

        final submitBtn = find.byKey(const Key('confirmation_submit_button'));
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        expect(resultSubmission, isNotNull);
        expect(resultSubmission!.version, 2);
        expect(resultSubmission!.isReplaced, isTrue);

        final inRepo = await repo.getAssignmentDetails(
          assignmentId: submittedAssignment.id,
        );
        expect(inRepo?.submission?.version, 2);
        expect(inRepo?.submission?.isReplaced, isTrue);
      },
    );

    testWidgets('Loading state disables actions and prevents duplicate submissions', (
      WidgetTester tester,
    ) async {
      int calls = 0;
      final fakeRepo = _MockCountingAssignmentsRepository(
        onSubmitting: () => calls++,
        delay: const Duration(seconds: 1),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SubmissionConfirmationScreen(
            assignment: pendingAssignment,
            selectedFile: validPdfFile,
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('confirmation_submit_button'));
      await tester.tap(submitBtn);
      // Pump without settling to catch loading state
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // Attempt second tap while in flight
      await tester.tap(submitBtn);
      await tester.pump(const Duration(milliseconds: 100));

      // Settle
      await tester.pumpAndSettle();
      expect(calls, 1); // Exactly 1 call executed
    });

    testWidgets('Repository failure displays error banner and allows retry', (
      WidgetTester tester,
    ) async {
      bool fail = true;
      final fakeRepo = _MockFailableAssignmentsRepository(
        shouldFail: () => fail,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SubmissionConfirmationScreen(
            assignment: pendingAssignment,
            selectedFile: validPdfFile,
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('confirmation_submit_button'));
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirmation_error_banner')),
        findsOneWidget,
      );
      expect(find.textContaining('Simulated submission failure'), findsOneWidget);

      // Fix failure and retry
      fail = false;
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirmation_error_banner')),
        findsNothing,
      );
    });

    testWidgets('Closed/overdue assignment cannot be submitted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SubmissionConfirmationScreen(
            assignment: overdueAssignment,
            selectedFile: validPdfFile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = tester.widget<ElevatedButton>(
        find.byKey(const Key('confirmation_submit_button')),
      );
      expect(submitBtn.onPressed, isNull); // Disabled
    });

    testWidgets('Oversized or invalid format file cannot be submitted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SubmissionConfirmationScreen(
            assignment: pendingAssignment,
            selectedFile: oversizedPdfFile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('confirmation_submit_button'));
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirmation_error_banner')),
        findsOneWidget,
      );
      expect(
        find.textContaining('exceeds the maximum permitted 20 MB limit'),
        findsOneWidget,
      );
    });

    testWidgets('Unsupported format file cannot be submitted', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SubmissionConfirmationScreen(
            assignment: pendingAssignment,
            selectedFile: unsupportedZipFile,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('confirmation_submit_button'));
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('confirmation_error_banner')),
        findsOneWidget,
      );
      expect(
        find.textContaining('Unsupported file format'),
        findsOneWidget,
      );
    });
  });
}

class _MockCountingAssignmentsRepository extends MockAssignmentsRepository {
  final VoidCallback onSubmitting;
  final Duration delay;

  _MockCountingAssignmentsRepository({
    required this.onSubmitting,
    required this.delay,
  });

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
    onSubmitting();
    await Future<void>.delayed(delay);
    return AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v1',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      studentNote: studentNote,
    );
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
    onSubmitting();
    await Future<void>.delayed(delay);
    return AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v2',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      version: 2,
      isReplaced: true,
      studentNote: studentNote,
    );
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  }) async => null;

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  }) async => [];

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async => [];

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async => [];
}

class _MockFailableAssignmentsRepository extends MockAssignmentsRepository {
  final bool Function() shouldFail;

  _MockFailableAssignmentsRepository({required this.shouldFail});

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
    if (shouldFail()) {
      throw Exception('Simulated submission failure.');
    }
    return AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v1',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      studentNote: studentNote,
    );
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
    if (shouldFail()) {
      throw Exception('Simulated submission failure.');
    }
    return AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v2',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      version: 2,
      isReplaced: true,
      studentNote: studentNote,
    );
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  }) async => null;

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  }) async => [];

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async => [];

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async => [];
}
