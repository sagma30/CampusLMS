import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/core/services/document_picker_service.dart';
import 'package:frontend/src/features/assignments/assignment_submit_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/assignments/repositories/http_assignments_repository.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_create_assignment_screen.dart';
import 'package:http/http.dart' as http;

class RecordingApiClient extends ApiClient {
  String? lastPath;
  String? lastMethod;
  String? lastFileFieldName;
  String? lastFileName;
  List<int>? lastFileBytes;
  String? lastMimeType;
  Map<String, String>? lastFields;
  List<http.MultipartFile>? lastMultipartFiles;

  RecordingApiClient() : super(baseUrl: 'http://localhost:8080');

  @override
  Future<dynamic> multipartRequest(
    String path, {
    required String method,
    required String fileFieldName,
    required String fileName,
    required List<int> fileBytes,
    String? mimeType,
    Map<String, String>? fields,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    lastPath = path;
    lastMethod = method;
    lastFileFieldName = fileFieldName;
    lastFileName = fileName;
    lastFileBytes = fileBytes;
    lastMimeType = mimeType;
    lastFields = fields;

    return {
      'id': 'sub-999',
      'assignmentId': '10',
      'assignmentTitle': 'Test Assignment',
      'studentProfileId': 5,
      'studentName': 'Test Student',
      'rollNumber': 'CS-001',
      'fileName': fileName,
      'fileSizeBytes': fileBytes.length,
      'mimeType': mimeType ?? 'application/pdf',
      'submittedAt': DateTime.now().toIso8601String(),
      'status': 'SUBMITTED',
      'submissionCount': 1,
      'isDemonstrationData': false,
    };
  }

  @override
  Future<dynamic> sendMultipart(
    String path, {
    required String method,
    required List<http.MultipartFile> files,
    Map<String, String>? fields,
    Map<String, String>? headers,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    lastPath = path;
    lastMethod = method;
    lastMultipartFiles = files;

    return {
      'id': 101,
      'courseOfferingId': 50,
      'courseCode': 'CS301',
      'courseTitle': 'Software Engineering',
      'title': 'Sprint 1 Project',
      'description': 'Deliverable',
      'deadline': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
      'maxScore': 100.0,
      'referenceFileName': files.firstWhere((f) => f.field == 'referenceFile').filename,
      'referenceFileSizeBytes': 1024,
      'referenceMimeType': 'application/pdf',
      'enrolledCount': 25,
      'submittedCount': 0,
      'pendingCount': 25,
      'completionPercentage': 0,
      'reviewedCount': 0,
      'status': 'ACTIVE',
    };
  }
}

void main() {
  final testAssignment = AssignmentItem(
    id: 'asgn-10',
    courseOfferingId: '50',
    courseCode: 'CS301',
    courseTitle: 'Software Engineering',
    teacherName: 'Dr. Smith',
    unitNumber: 2,
    title: 'Mobile Architecture Spec',
    description: 'Implement clean architecture slice',
    deadline: DateTime.now().add(const Duration(days: 5)),
    maxScore: 100,
    isDemonstrationData: false,
  );

  final testCourse = TeacherCourseOfferingItem(
    courseOfferingId: 50,
    courseCode: 'CS301',
    courseTitle: 'Software Engineering',
    termName: 'Fall 2026',
    programName: 'B.Tech CS',
    enrolledCount: 30,
  );

  void setLargeViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());
  }

  group('Student AssignmentSubmitScreen Native Picker Tests', () {
    testWidgets('Native picker selects valid PDF and enables continue', (tester) async {
      setLargeViewport(tester);
      final pdfBytes = utf8.encode('%PDF-1.4 Real genuine PDF document');
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'Architecture_Design.pdf',
          sizeBytes: pdfBytes.length,
          mimeType: 'application/pdf',
          bytes: pdfBytes,
          path: '/path/Architecture_Design.pdf',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap dropzone to invoke native picker
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(mockPicker.pickCallCount, equals(1));
      expect(find.byKey(const Key('selected_submission_card')), findsOneWidget);
      expect(find.text('Architecture_Design.pdf'), findsOneWidget);
      expect(find.text('Ready to submit'), findsOneWidget);

      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNotNull);
    });

    testWidgets('Native picker cancellation does not alter screen state or show errors', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(documentToReturn: null);

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(mockPicker.pickCallCount, equals(1));
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);
      expect(find.byKey(const Key('submit_validation_error_banner')), findsNothing);
    });

    testWidgets('Native picker selecting unsupported file format (.zip) displays error banner', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'DangerousScript.zip',
          sizeBytes: 1024,
          mimeType: 'application/zip',
          bytes: const [1, 2, 3],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('unsupported format'), findsOneWidget);
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);

      final continueBtn = tester.widget<ElevatedButton>(find.byKey(const Key('submit_continue_button')));
      expect(continueBtn.onPressed, isNull);
    });

    testWidgets('Native picker selecting file > 20 MB displays limit error banner', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'MassiveDataset.pdf',
          sizeBytes: 25 * 1024 * 1024, // 25 MB
          mimeType: 'application/pdf',
          bytes: const [1, 2, 3],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('exceeds the maximum 20 MB limit'), findsOneWidget);
      expect(find.byKey(const Key('selected_submission_card')), findsNothing);
    });

    testWidgets('Native picker error displays error banner', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(
        errorToThrow: const DocumentPickerException('Unable to read selected document from storage.'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('submit_validation_error_banner')), findsOneWidget);
      expect(find.textContaining('Unable to read selected document'), findsOneWidget);
    });

    testWidgets('User can remove selected file and replace via native picker', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'FirstFile.pdf',
          sizeBytes: 1024 * 1024,
          mimeType: 'application/pdf',
          bytes: const [1, 2, 3],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentSubmitScreen(
            assignment: testAssignment,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Pick first file
      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      expect(find.text('FirstFile.pdf'), findsOneWidget);

      // Remove file
      await tester.tap(find.byKey(const Key('delete_selected_file_button')));
      await tester.pumpAndSettle();
      expect(find.text('FirstFile.pdf'), findsNothing);

      // Pick second file
      mockPicker.documentToReturn = SelectedDocument(
        name: 'SecondFile.docx',
        sizeBytes: 2 * 1024 * 1024,
        mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        bytes: const [4, 5, 6],
      );

      await tester.tap(find.byKey(const Key('assignment_upload_dropzone')));
      await tester.pumpAndSettle();
      expect(find.text('SecondFile.docx'), findsOneWidget);
    });
  });

  group('Teacher CreateAssignmentScreen Native Picker Tests', () {
    testWidgets('Native picker attaches reference file with genuine document', (tester) async {
      setLargeViewport(tester);
      final docBytes = utf8.encode('%PDF-1.4 Teacher Syllabus Document');
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'Syllabus_2026.pdf',
          sizeBytes: docBytes.length,
          mimeType: 'application/pdf',
          bytes: docBytes,
        ),
      );

      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Attach file
      await tester.tap(find.byKey(const Key('assignment_attach_file_button')));
      await tester.pumpAndSettle();

      expect(mockPicker.pickCallCount, equals(1));
      expect(find.text('Syllabus_2026.pdf'), findsOneWidget);
      expect(find.byKey(const Key('assignment_remove_file_button')), findsOneWidget);

      // Remove file
      await tester.tap(find.byKey(const Key('assignment_remove_file_button')));
      await tester.pumpAndSettle();

      expect(find.text('Syllabus_2026.pdf'), findsNothing);
      expect(find.byKey(const Key('assignment_attach_file_button')), findsOneWidget);
    });

    testWidgets('Native picker cancellation retains empty attachment state', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(documentToReturn: null);
      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_attach_file_button')));
      await tester.pumpAndSettle();

      expect(mockPicker.pickCallCount, equals(1));
      expect(find.byKey(const Key('assignment_attach_file_button')), findsOneWidget);
    });

    testWidgets('Native picker selecting unsupported file shows error and prevents submit', (tester) async {
      setLargeViewport(tester);
      final mockPicker = MockDocumentPickerService(
        documentToReturn: SelectedDocument(
          name: 'virus.exe',
          sizeBytes: 2048,
          mimeType: 'application/octet-stream',
          bytes: const [1, 2],
        ),
      );
      const repo = MockTeacherAssignmentsRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: TeacherCreateAssignmentScreen(
            course: testCourse,
            repository: repo,
            documentPicker: mockPicker,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('assignment_attach_file_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('File extension is not permitted. Supported: PDF, DOCX, PPT, PPTX.'),
        findsOneWidget,
      );
    });
  });

  group('Multipart Upload Real Bytes Verification', () {
    test('HttpAssignmentsRepository transmits genuine selected file bytes in multipart request', () async {
      final genuineBytes = utf8.encode('AUTHENTIC_STUDENT_ASSIGNMENT_SUBMISSION_12345');
      final recordingApiClient = RecordingApiClient();
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('jwt-test-token');

      final repo = HttpAssignmentsRepository(
        apiClient: recordingApiClient,
        tokenStorage: tokenStorage,
      );

      final result = await repo.submitAssignment(
        assignmentId: '10',
        studentId: '5',
        fileName: 'Student_Report.pdf',
        fileSizeBytes: genuineBytes.length,
        mimeType: 'application/pdf',
        fileBytes: genuineBytes,
        studentNote: 'Please evaluate with rubric',
      );

      expect(result.fileName, equals('Student_Report.pdf'));
      expect(recordingApiClient.lastPath, equals('/student/assignments/10/submissions'));
      expect(recordingApiClient.lastMethod, equals('POST'));
      expect(recordingApiClient.lastFileFieldName, equals('file'));
      expect(recordingApiClient.lastFileName, equals('Student_Report.pdf'));
      expect(recordingApiClient.lastFileBytes, equals(genuineBytes));
      expect(recordingApiClient.lastMimeType, equals('application/pdf'));
      expect(recordingApiClient.lastFields?['studentNote'], equals('Please evaluate with rubric'));
    });

    test('TeacherAssignmentsRepository transmits genuine selected reference file bytes in multipart request', () async {
      final genuineReferenceBytes = utf8.encode('GENUINE_TEACHER_REFERENCE_SPECIFICATION');
      final recordingApiClient = RecordingApiClient();
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('teacher-jwt-token');

      final repo = HttpTeacherAssignmentsRepository(
        apiClient: recordingApiClient,
        tokenStorage: tokenStorage,
      );

      final payload = CreateAssignmentPayload(
        title: 'Project Milestone 1',
        description: 'Complete architecture diagram',
        deadline: DateTime.now().add(const Duration(days: 7)),
        maxScore: 100,
        referenceFile: DemoPickableFile(
          name: 'Milestone1_Spec.pdf',
          sizeBytes: genuineReferenceBytes.length,
          mimeType: 'application/pdf',
          bytes: genuineReferenceBytes,
        ),
      );

      final result = await repo.createAssignment(
        courseOfferingId: 50,
        payload: payload,
      );

      expect(result.id, equals(101));
      expect(recordingApiClient.lastPath, equals('/api/teacher/courses/50/assignments'));
      expect(recordingApiClient.lastMethod, equals('POST'));
      expect(recordingApiClient.lastMultipartFiles, isNotNull);
      expect(recordingApiClient.lastMultipartFiles!.length, equals(2));

      final referencePart = recordingApiClient.lastMultipartFiles!
          .firstWhere((f) => f.field == 'referenceFile');
      expect(referencePart.filename, equals('Milestone1_Spec.pdf'));

      final referencePartBytes = await referencePart.finalize().toBytes();
      expect(referencePartBytes, equals(genuineReferenceBytes));
    });
  });
}
