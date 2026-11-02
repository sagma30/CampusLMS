import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/services/file_download_service.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_assignment_roster_screen.dart';
import 'package:frontend/src/features/assignments/teacher_course_assignments_screen.dart';
import 'package:frontend/src/features/assignments/teacher_review_submission_screen.dart';

class _DownloadTestTeacherRepository extends MockTeacherAssignmentsRepository {
  final List<String> downloadedSubmissionIds = [];
  final List<int> downloadedReferenceAssignmentIds = [];
  bool shouldFail = false;

  @override
  Future<List<TeacherAssignmentSummaryItem>> getCourseAssignments(int courseOfferingId) async {
    return [
      TeacherAssignmentSummaryItem(
        id: 1,
        courseOfferingId: courseOfferingId,
        courseCode: 'CS301',
        courseTitle: 'Database Systems',
        title: 'Assignment 1',
        description: 'Test description',
        deadline: DateTime.now().add(const Duration(days: 5)),
        status: 'ACTIVE',
        enrolledCount: 20,
        submittedCount: 10,
        pendingCount: 10,
        completionPercentage: 50,
        hasReferenceFile: true,
        referenceFileName: 'Assignment_1_Ref.pdf',
      ),
    ];
  }

  @override
  Future<TeacherStudentSubmissionDetail> getStudentSubmissionDetail({
    required int assignmentId,
    required int studentProfileId,
  }) async {
    return TeacherStudentSubmissionDetail(
      submissionId: 101,
      assignmentId: assignmentId,
      assignmentTitle: 'Compiler Lab Assignment 1',
      courseCode: 'CS-301',
      courseTitle: 'Compiler Architecture',
      studentProfileId: studentProfileId,
      studentId: 'STU-$studentProfileId',
      fullName: 'Saniya Patil',
      rollNumber: 'CS2023-042',
      programSemesterLabel: 'B.Tech CS Sem 5',
      deadline: DateTime.now().add(const Duration(days: 2)),
      submittedAt: DateTime.now().subtract(const Duration(days: 1)),
      fileName: 'compiler_ast_report.pdf',
      fileSizeBytes: 1024 * 512,
      mimeType: 'application/pdf',
      studentNote: 'Here is my AST report',
      version: 1,
      score: null,
      feedback: null,
      reviewedAt: null,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile(int submissionId) async {
    if (shouldFail) {
      throw Exception('Simulated teacher download failure');
    }
    downloadedSubmissionIds.add(submissionId.toString());
    return DownloadedBinaryFile(
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 Student Submission Content')),
      fileName: 'student_ast_submission.pdf',
      contentType: 'application/pdf',
      contentLength: 32,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile(int assignmentId) async {
    if (shouldFail) {
      throw Exception('Simulated reference download failure');
    }
    downloadedReferenceAssignmentIds.add(assignmentId);
    return DownloadedBinaryFile(
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 Assignment Reference File')),
      fileName: 'Assignment_${assignmentId}_Reference.pdf',
      contentType: 'application/pdf',
      contentLength: 30,
    );
  }
}

class _DownloadTestStudentRepository extends MockAssignmentsRepository {
  final List<String> downloadedReferenceIds = [];
  final List<String> downloadedSubmissionIds = [];
  final List<int> downloadedHistoryIds = [];
  bool shouldFail = false;

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile({
    required String assignmentId,
  }) async {
    if (shouldFail) {
      throw Exception('Simulated student reference download error');
    }
    downloadedReferenceIds.add(assignmentId);
    return DownloadedBinaryFile(
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 Reference Spec Document')),
      fileName: 'Course_Spec_$assignmentId.pdf',
      contentType: 'application/pdf',
      contentLength: 30,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile({
    required String assignmentId,
  }) async {
    if (shouldFail) {
      throw Exception('Simulated student submission download error');
    }
    downloadedSubmissionIds.add(assignmentId);
    return DownloadedBinaryFile(
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 Student My Submission File')),
      fileName: 'My_Submission_$assignmentId.pdf',
      contentType: 'application/pdf',
      contentLength: 32,
    );
  }

  @override
  Future<List<StudentSubmissionHistoryItem>> getSubmissionHistory({
    required String assignmentId,
  }) async {
    return [
      StudentSubmissionHistoryItem(
        historyId: 55,
        assignmentSubmissionId: 101,
        assignmentId: int.tryParse(assignmentId) ?? 1,
        fileName: 'Draft_Version_1.pdf',
        fileSizeBytes: 2048,
        mimeType: 'application/pdf',
        submittedAt: DateTime.now().subtract(const Duration(days: 4)),
        replacedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];
  }

  @override
  Future<DownloadedBinaryFile> downloadHistoricalSubmissionFile({
    required String assignmentId,
    required int historyId,
  }) async {
    if (shouldFail) {
      throw Exception('Simulated historical download error');
    }
    downloadedHistoryIds.add(historyId);
    return DownloadedBinaryFile(
      bytes: Uint8List.fromList(utf8.encode('%PDF-1.4 Historical Version File')),
      fileName: 'History_v1_$historyId.pdf',
      contentType: 'application/pdf',
      contentLength: 29,
    );
  }
}

void main() {
  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
    });
  }

  group('Teacher Download Functionality Integration Tests', () {
    testWidgets('Teacher downloads student submitted file from TeacherReviewSubmissionScreen', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestTeacherRepository();
      final downloadService = MockFileDownloadService(customSavedPath: '/storage/downloads/student_ast_submission.pdf');

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 42,
            studentProfileId: 10,
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find and tap download submission file button
      final downloadButton = find.byKey(const Key('download_submission_file_button'));
      expect(downloadButton, findsOneWidget);

      await tester.tap(downloadButton);
      await tester.pumpAndSettle();

      expect(repo.downloadedSubmissionIds, contains('101'));
      expect(downloadService.savedFilesLog.length, equals(1));
      expect(downloadService.savedFilesLog.first['fileName'], equals('student_ast_submission.pdf'));
      expect(find.textContaining('File downloaded successfully: student_ast_submission.pdf'), findsOneWidget);
    });

    testWidgets('Teacher download shows error snackbar with retry action on failure', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestTeacherRepository()..shouldFail = true;
      final downloadService = MockFileDownloadService();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherReviewSubmissionScreen(
            assignmentId: 42,
            studentProfileId: 10,
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final downloadButton = find.byKey(const Key('download_submission_file_button'));
      await tester.tap(downloadButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('Failed to download file: Exception: Simulated teacher download failure'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Now heal the repo and tap retry
      repo.shouldFail = false;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(repo.downloadedSubmissionIds, contains('101'));
      expect(downloadService.savedFilesLog.length, equals(1));
    });

    testWidgets('Teacher downloads reference attachment from TeacherCourseAssignmentsScreen', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestTeacherRepository();
      final downloadService = MockFileDownloadService();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCourseAssignmentsScreen(
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find reference attachment download chip
      final referenceChip = find.byKey(const Key('download_teacher_reference_1'));
      expect(referenceChip, findsOneWidget);

      await tester.tap(referenceChip);
      await tester.pumpAndSettle();

      expect(repo.downloadedReferenceAssignmentIds, contains(1));
      expect(downloadService.savedFilesLog.length, equals(1));
      expect(find.textContaining('Downloaded:'), findsOneWidget);
    });

    testWidgets('Teacher downloads reference attachment from TeacherAssignmentRosterScreen', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestTeacherRepository();
      final downloadService = MockFileDownloadService();

      final summaryItem = TeacherAssignmentSummaryItem(
        id: 77,
        title: 'Network Socket Programming',
        description: 'Socket client & server',
        courseOfferingId: 1,
        courseCode: 'CS-301',
        courseTitle: 'Networks',
        deadline: DateTime.now().add(const Duration(days: 3)),
        status: 'ACTIVE',
        enrolledCount: 10,
        submittedCount: 5,
        pendingCount: 5,
        completionPercentage: 50,
        hasReferenceFile: true,
        referenceFileName: 'Network_Sockets_Guide.pdf',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherAssignmentRosterScreen(
            assignment: summaryItem,
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final downloadRefBtn = find.byKey(const Key('download_roster_reference_77'));
      expect(downloadRefBtn, findsOneWidget);

      await tester.tap(downloadRefBtn);
      await tester.pumpAndSettle();

      expect(repo.downloadedReferenceAssignmentIds, contains(77));
      expect(downloadService.savedFilesLog.length, equals(1));
    });
  });

  group('Student Download Functionality Integration Tests', () {
    testWidgets('Student downloads reference attachment and current submission from AssignmentDetailScreen', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestStudentRepository();
      final downloadService = MockFileDownloadService();

      final assignment = AssignmentItem(
        id: '201',
        courseOfferingId: 'offering-1',
        courseCode: 'CS-201',
        courseTitle: 'Data Structures',
        unitNumber: 1,
        title: 'Binary Search Trees & AVL',
        description: 'Implement AVL balancing logic',
        deadline: DateTime.now().add(const Duration(days: 4)),
        teacherName: 'Prof. Sharma',
        maxScore: 25.0,
        referenceAttachmentName: 'BST_AVL_Lab_Manual.pdf',
        referenceAttachmentSize: '200 KB',
        submission: AssignmentSubmissionItem(
          id: 'sub-201',
          assignmentId: '201',
          studentProfileId: 'saniya',
          fileName: 'My_BST_Solution.pdf',
          fileSizeBytes: 1024 * 350,
          mimeType: 'application/pdf',
          submittedAt: DateTime.now().subtract(const Duration(hours: 5)),
          version: 2,
          isReplaced: true,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(
            assignment: assignment,
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Download reference specification
      final refDownloadButton = find.byKey(const Key('download_reference_file_button'));
      expect(refDownloadButton, findsOneWidget);
      await tester.tap(refDownloadButton);
      await tester.pumpAndSettle();

      expect(repo.downloadedReferenceIds, contains('201'));
      expect(downloadService.savedFilesLog.length, equals(1));
      expect(downloadService.savedFilesLog.first['fileName'], equals('Course_Spec_201.pdf'));

      // 2. Download student current submission
      final subDownloadButton = find.byKey(const Key('download_current_submission_button'));
      expect(subDownloadButton, findsOneWidget);
      await tester.tap(subDownloadButton);
      await tester.pumpAndSettle();

      expect(repo.downloadedSubmissionIds, contains('201'));
      expect(downloadService.savedFilesLog.length, equals(2));
      expect(downloadService.savedFilesLog[1]['fileName'], equals('My_Submission_201.pdf'));

      // 3. Download previous submission version (historyId = 55)
      final histDownloadButton = find.byKey(const Key('download_history_file_55'));
      expect(histDownloadButton, findsOneWidget);
      await tester.tap(histDownloadButton);
      await tester.pumpAndSettle();

      expect(repo.downloadedHistoryIds, contains(55));
      expect(downloadService.savedFilesLog.length, equals(3));
      expect(downloadService.savedFilesLog[2]['fileName'], equals('History_v1_55.pdf'));
    });

    testWidgets('Student download handles cancellation gracefully without error snackbar', (tester) async {
      setLargeViewport(tester);
      final repo = _DownloadTestStudentRepository();
      final downloadService = MockFileDownloadService(shouldCancel: true);

      final assignment = AssignmentItem(
        id: '202',
        courseOfferingId: 'offering-1',
        courseCode: 'CS-201',
        courseTitle: 'Data Structures',
        title: 'Binary Trees',
        description: 'Tree traversal',
        teacherName: 'Prof. Sharma',
        deadline: DateTime.now().add(const Duration(days: 1)),
        referenceAttachmentName: 'Tree_Spec.pdf',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(
            assignment: assignment,
            repository: repo,
            fileDownloadService: downloadService,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final refDownloadButton = find.byKey(const Key('download_reference_file_button'));
      await tester.tap(refDownloadButton);
      await tester.pumpAndSettle();

      expect(repo.downloadedReferenceIds, contains('202'));
      // No saved file logged because user cancelled
      expect(downloadService.savedFilesLog, isEmpty);
      // No error snackbar was shown
      expect(find.textContaining('Download failed'), findsNothing);
    });
  });
}
