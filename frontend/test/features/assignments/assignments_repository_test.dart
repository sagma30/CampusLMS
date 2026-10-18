import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

void main() {
  group('AllowedSubmissionFormat & Validation Rules', () {
    test('Permits valid extensions: PDF, DOCX, PPT, PPTX', () {
      expect(AllowedSubmissionFormat.isExtensionAllowed('solution.pdf'), isTrue);
      expect(AllowedSubmissionFormat.isExtensionAllowed('report.docx'), isTrue);
      expect(AllowedSubmissionFormat.isExtensionAllowed('slides.pptx'), isTrue);
      expect(AllowedSubmissionFormat.isExtensionAllowed('deck.ppt'), isTrue);
      expect(AllowedSubmissionFormat.isExtensionAllowed('CASE_INSENSITIVE.PDF'), isTrue);
    });

    test('Rejects unapproved extensions: DOC, ZIP, EXE, TXT', () {
      // Legacy .doc is explicitly excluded
      expect(AllowedSubmissionFormat.isExtensionAllowed('legacy.doc'), isFalse);
      expect(AllowedSubmissionFormat.isExtensionAllowed('archive.zip'), isFalse);
      expect(AllowedSubmissionFormat.isExtensionAllowed('program.exe'), isFalse);
      expect(AllowedSubmissionFormat.isExtensionAllowed('notes.txt'), isFalse);
    });

    test('Validates 20 MB file size boundary strictly', () {
      const maxAllowed = 20 * 1024 * 1024; // 20,971,520 bytes
      expect(AllowedSubmissionFormat.isSizeAllowed(1), isTrue);
      expect(AllowedSubmissionFormat.isSizeAllowed(maxAllowed), isTrue);
      expect(AllowedSubmissionFormat.isSizeAllowed(maxAllowed + 1), isFalse);
      expect(AllowedSubmissionFormat.isSizeAllowed(0), isFalse);
      expect(AllowedSubmissionFormat.isSizeAllowed(-100), isFalse);
    });

    test('DemoPickableFile evaluates valid and invalid fixtures correctly', () {
      final valid = DemoPickableFile.sampleFiles.first;
      expect(valid.isValid, isTrue);
      expect(valid.formattedSize, isNotEmpty);

      final oversized = DemoPickableFile.sampleFiles.firstWhere((f) => f.sizeBytes > 20 * 1024 * 1024);
      expect(oversized.isSizeAllowed, isFalse);
      expect(oversized.isValid, isFalse);

      final unsupported = DemoPickableFile.sampleFiles.firstWhere((f) => f.name.endsWith('.zip'));
      expect(unsupported.isFormatAllowed, isFalse);
      expect(unsupported.isValid, isFalse);
    });
  });

  group('AssignmentItem Status & Deadline Rules', () {
    final now = DateTime(2026, 10, 15, 12, 0);

    test('Resolves pending status when open and unsubmitted', () {
      final item = AssignmentItem(
        id: 'asgn-test-1',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Open Assignment',
        description: 'Test description',
        deadline: DateTime(2026, 10, 20, 12, 0), // Future
        teacherName: 'Mrs. Shubhangi Phade',
      );

      expect(item.getStatus(now), AssignmentStatus.pending);
      expect(item.canSubmitOrReplace(now), isTrue);
      expect(item.isPastDeadline(now), isFalse);
    });

    test('Resolves submitted status when submission exists and no score', () {
      final item = AssignmentItem(
        id: 'asgn-test-2',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Submitted Assignment',
        description: 'Test description',
        deadline: DateTime(2026, 10, 20, 12, 0), // Future
        teacherName: 'Mrs. Shubhangi Phade',
        submission: AssignmentSubmissionItem(
          id: 'sub-1',
          assignmentId: 'asgn-test-2',
          studentProfileId: 'student-saniya',
          fileName: 'submission.pdf',
          fileSizeBytes: 2048000,
          mimeType: 'application/pdf',
          submittedAt: DateTime(2026, 10, 14, 10, 0),
        ),
      );

      expect(item.getStatus(now), AssignmentStatus.submitted);
      expect(item.canSubmitOrReplace(now), isTrue); // Before deadline: eligible to replace
    });

    test('Resolves overdue status when deadline has passed without submission', () {
      final item = AssignmentItem(
        id: 'asgn-test-3',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Overdue Assignment',
        description: 'Test description',
        deadline: DateTime(2026, 10, 10, 12, 0), // Past
        teacherName: 'Mrs. Shubhangi Phade',
      );

      expect(item.getStatus(now), AssignmentStatus.overdue);
      expect(item.canSubmitOrReplace(now), isFalse); // Locked
      expect(item.isPastDeadline(now), isTrue);
    });

    test('Resolves graded status when score is present', () {
      final item = AssignmentItem(
        id: 'asgn-test-4',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Graded Assignment',
        description: 'Test description',
        deadline: DateTime(2026, 10, 10, 12, 0), // Past
        teacherName: 'Mrs. Shubhangi Phade',
        submission: AssignmentSubmissionItem(
          id: 'sub-2',
          assignmentId: 'asgn-test-4',
          studentProfileId: 'student-saniya',
          fileName: 'submission.pdf',
          fileSizeBytes: 2048000,
          mimeType: 'application/pdf',
          submittedAt: DateTime(2026, 10, 9, 10, 0),
        ),
        score: 18.5,
        feedback: 'Good work',
      );

      expect(item.getStatus(now), AssignmentStatus.graded);
    });
  });

  group('MockAssignmentsRepository Operations', () {
    test('Returns course assignments for valid course offering', () async {
      final repository = MockAssignmentsRepository();
      final assignments = await repository.getAssignmentsForCourse(
        courseOfferingId: 'offering-mj302',
      );

      expect(assignments, isNotEmpty);
      expect(assignments.any((a) => a.id == 'asgn-uiux-1'), isTrue);
    });

    test('Returns empty list for empty course offering', () async {
      final repository = MockAssignmentsRepository();
      final assignments = await repository.getAssignmentsForCourse(
        courseOfferingId: 'offering-empty',
      );

      expect(assignments, isEmpty);
    });

    test('Filters assignments by unit number', () async {
      final repository = MockAssignmentsRepository();
      final unit1Assignments = await repository.getAssignmentsForUnit(
        courseOfferingId: 'offering-mj302',
        unitNumber: 1,
      );

      expect(unit1Assignments, isNotEmpty);
      expect(unit1Assignments.every((a) => a.unitNumber == 1), isTrue);
    });

    test('Returns details for existing assignment and null for unknown ID', () async {
      final repository = MockAssignmentsRepository();
      final details = await repository.getAssignmentDetails(assignmentId: 'asgn-uiux-1');
      expect(details, isNotNull);
      expect(details!.title, 'Interactive Mobile Wireframes');

      final unknown = await repository.getAssignmentDetails(assignmentId: 'unknown-id');
      expect(unknown, isNull);
    });

    test('submitAssignment successfully records submission and updates repository state', () async {
      final repository = MockAssignmentsRepository();
      final submission = await repository.submitAssignment(
        assignmentId: 'asgn-uiux-1',
        studentId: 'student-saniya',
        fileName: 'Saniya_Wireframes_v1.pdf',
        fileSizeBytes: 3500000,
        mimeType: 'application/pdf',
      );

      expect(submission.fileName, 'Saniya_Wireframes_v1.pdf');
      expect(submission.version, 1);
      expect(submission.isReplaced, isFalse);

      final updated = await repository.getAssignmentDetails(assignmentId: 'asgn-uiux-1');
      expect(updated!.submission, isNotNull);
      expect(updated.submission!.fileName, 'Saniya_Wireframes_v1.pdf');
    });

    test('submitAssignment rejects oversized files (>20 MB)', () async {
      final repository = MockAssignmentsRepository();
      expect(
        () => repository.submitAssignment(
          assignmentId: 'asgn-uiux-1',
          studentId: 'student-saniya',
          fileName: 'Oversized.pdf',
          fileSizeBytes: 25 * 1024 * 1024, // 25 MB
          mimeType: 'application/pdf',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('submitAssignment rejects disallowed file formats', () async {
      final repository = MockAssignmentsRepository();
      expect(
        () => repository.submitAssignment(
          assignmentId: 'asgn-uiux-1',
          studentId: 'student-saniya',
          fileName: 'Archive.zip',
          fileSizeBytes: 2000000,
          mimeType: 'application/zip',
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('submitAssignment rejects submission when deadline has passed', () async {
      final repository = MockAssignmentsRepository();
      // asgn-uiux-4 is an overdue assignment with past deadline
      expect(
        () => repository.submitAssignment(
          assignmentId: 'asgn-uiux-4',
          studentId: 'student-saniya',
          fileName: 'Late_Submission.pdf',
          fileSizeBytes: 2000000,
          mimeType: 'application/pdf',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('replaceSubmission increments version and updates submission record', () async {
      final repository = MockAssignmentsRepository();
      // asgn-uiux-2 already has a v1 submission and deadline is in the future
      final replaced = await repository.replaceSubmission(
        assignmentId: 'asgn-uiux-2',
        studentId: 'student-saniya',
        fileName: 'Saniya_WCAG_Audit_v2.docx',
        fileSizeBytes: 1900000,
        mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      );

      expect(replaced.fileName, 'Saniya_WCAG_Audit_v2.docx');
      expect(replaced.version, 2);
      expect(replaced.isReplaced, isTrue);

      final updated = await repository.getAssignmentDetails(assignmentId: 'asgn-uiux-2');
      expect(updated!.submission!.version, 2);
      expect(updated.submission!.isReplaced, isTrue);
    });

    test('replaceSubmission rejects replacement when deadline has passed', () async {
      final repository = MockAssignmentsRepository();
      // asgn-mad-1 is a submitted assignment whose deadline is in the past
      expect(
        () => repository.replaceSubmission(
          assignmentId: 'asgn-mad-1',
          studentId: 'student-saniya',
          fileName: 'Saniya_Late_Replace.pdf',
          fileSizeBytes: 2000000,
          mimeType: 'application/pdf',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Throws exception when shouldSimulateError is true', () async {
      final repository = MockAssignmentsRepository(shouldSimulateError: true);
      expect(
        () => repository.getAssignmentsForCourse(courseOfferingId: 'offering-mj302'),
        throwsException,
      );
    });
  });
}
