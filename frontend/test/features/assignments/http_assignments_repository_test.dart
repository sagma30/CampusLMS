import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

void main() {
  group('HttpAssignmentsRepository — Endpoint Mapping, Authorization & Parsing', () {
    const String testToken = 'valid.jwt.student.token';
    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    test(
        'getAssignmentsForCourse sends GET /api/student/courses/{offeringId}/assignments with Bearer token and parses assignments',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/courses/12/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseJson = [
          {
            'assignmentId': 101,
            'courseOfferingId': 12,
            'courseCode': 'MJ-302',
            'courseTitle': 'UI/UX Design',
            'unitNumber': 3,
            'unitTitle': 'Unit 3: Wireframes',
            'title': 'Interactive Mobile Wireframes',
            'description': 'Design Figma wireframes following 8pt grid.',
            'deadline': '2026-10-25T18:00:00Z',
            'maxScore': 20.0,
            'teacherName': 'Mrs. Shubhangi Phade',
            'hasReferenceFile': true,
            'referenceFileName': 'Rubric.pdf',
            'status': 'PENDING',
            'isLate': false,
            'submittedAt': null,
            'submissionFileName': null,
            'submissionFileSizeBytes': null,
            'submissionVersion': null,
            'score': null,
            'feedback': null,
            'canSubmitOrReplace': true,
          },
          {
            'assignmentId': 102,
            'courseOfferingId': 12,
            'courseCode': 'MJ-302',
            'courseTitle': 'UI/UX Design',
            'unitNumber': 2,
            'unitTitle': 'Unit 2: Contrast',
            'title': 'Design Tokens Audit',
            'description': 'Audit portal against WCAG 2.1 AA.',
            'deadline': '2026-10-28T18:00:00Z',
            'maxScore': 20.0,
            'teacherName': 'Mrs. Shubhangi Phade',
            'hasReferenceFile': false,
            'referenceFileName': null,
            'status': 'SUBMITTED',
            'isLate': false,
            'submittedAt': '2026-10-21T10:00:00Z',
            'submissionFileName': 'Audit.docx',
            'submissionFileSizeBytes': 1887436,
            'submissionVersion': 1,
            'score': null,
            'feedback': null,
            'canSubmitOrReplace': true,
          },
          {
            'assignmentId': 103,
            'courseOfferingId': 12,
            'courseCode': 'MJ-302',
            'courseTitle': 'UI/UX Design',
            'unitNumber': 1,
            'unitTitle': 'Unit 1: Empathy',
            'title': 'Persona Map',
            'description': 'Synthesise user personas.',
            'deadline': '2026-10-10T18:00:00Z',
            'maxScore': 20.0,
            'teacherName': 'Mrs. Shubhangi Phade',
            'hasReferenceFile': false,
            'referenceFileName': null,
            'status': 'GRADED',
            'isLate': false,
            'submittedAt': '2026-10-09T12:00:00Z',
            'submissionFileName': 'Persona_Map.pdf',
            'submissionFileSizeBytes': 3565158,
            'submissionVersion': 1,
            'score': 19.0,
            'feedback': 'Excellent personas and synthesis.',
            'canSubmitOrReplace': false,
          },
        ];

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final repo = HttpAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      // Verifies normalization of 'offering-12' -> '12'
      final assignments = await repo.getAssignmentsForCourse(
        courseOfferingId: 'offering-12',
      );

      expect(assignments.length, equals(3));

      // 1. Pending assignment
      expect(assignments[0].id, equals('101'));
      expect(assignments[0].courseOfferingId, equals('12'));
      expect(assignments[0].courseCode, equals('MJ-302'));
      expect(assignments[0].unitNumber, equals(3));
      expect(assignments[0].title, equals('Interactive Mobile Wireframes'));
      expect(assignments[0].maxScore, equals(20.0));
      expect(assignments[0].referenceAttachmentName, equals('Rubric.pdf'));
      expect(assignments[0].submission, isNull);
      expect(assignments[0].score, isNull);
      expect(assignments[0].isDemonstrationData, isFalse);

      // 2. Submitted assignment
      expect(assignments[1].id, equals('102'));
      expect(assignments[1].submission, isNotNull);
      expect(assignments[1].submission!.fileName, equals('Audit.docx'));
      expect(assignments[1].submission!.fileSizeBytes, equals(1887436));
      expect(assignments[1].submission!.formattedFileSize, equals('1.8 MB'));
      expect(assignments[1].submission!.mimeType,
          equals('application/vnd.openxmlformats-officedocument.wordprocessingml.document'));
      expect(assignments[1].submission!.isDemonstrationData, isFalse);
      expect(assignments[1].isDemonstrationData, isFalse);

      // 3. Graded assignment
      expect(assignments[2].id, equals('103'));
      expect(assignments[2].score, equals(19.0));
      expect(assignments[2].feedback, equals('Excellent personas and synthesis.'));
      expect(assignments[2].submission, isNotNull);
      expect(assignments[2].submission!.fileName, equals('Persona_Map.pdf'));
      expect(assignments[2].isDemonstrationData, isFalse);
    });

    test('getAssignmentsForCourse handles empty list correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode([]), 200,
            headers: {'content-type': 'application/json'});
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final assignments =
          await repo.getAssignmentsForCourse(courseOfferingId: '50');
      expect(assignments, isEmpty);
    });

    test('getAssignmentsForCourse throws UnauthorizedException when token missing',
        () async {
      final emptyStorage = InMemoryTokenStorage();
      final repo = HttpAssignmentsRepository(tokenStorage: emptyStorage);

      expect(
        () => repo.getAssignmentsForCourse(courseOfferingId: '12'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test(
        'getAssignmentsForCourse throws MalformedResponseException when response is not a List',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'unexpected map format'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAssignmentsForCourse(courseOfferingId: '12'),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test(
        'getAssignmentsForCourse throws MalformedResponseException when item in list is non-map',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode(['not a map']),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAssignmentsForCourse(courseOfferingId: '12'),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('getAssignmentsForUnit filters assignments matching unitNumber', () async {
      final mockClient = MockClient((request) async {
        final responseJson = [
          {
            'assignmentId': 201,
            'courseOfferingId': 15,
            'courseCode': 'MJ-303',
            'courseTitle': 'Cloud Computing',
            'unitNumber': 1,
            'title': 'Cloud Intro',
            'description': 'Basics',
            'deadline': '2026-10-30T18:00:00Z',
            'teacherName': 'Prof. Sharma',
            'status': 'PENDING',
          },
          {
            'assignmentId': 202,
            'courseOfferingId': 15,
            'courseCode': 'MJ-303',
            'courseTitle': 'Cloud Computing',
            'unitNumber': 2,
            'title': 'Docker Assignment',
            'description': 'Containerization',
            'deadline': '2026-11-05T18:00:00Z',
            'teacherName': 'Prof. Sharma',
            'status': 'PENDING',
          },
        ];

        return http.Response(jsonEncode(responseJson), 200,
            headers: {'content-type': 'application/json'});
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final unit1Assignments = await repo.getAssignmentsForUnit(
        courseOfferingId: '15',
        unitNumber: 1,
      );
      expect(unit1Assignments.length, equals(1));
      expect(unit1Assignments.first.id, equals('201'));

      final unit3Assignments = await repo.getAssignmentsForUnit(
        courseOfferingId: '15',
        unitNumber: 3,
      );
      expect(unit3Assignments, isEmpty);
    });

    test(
        'getAssignmentDetails sends GET /api/student/assignments/{assignmentId} and parses detailed DTO',
        () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/assignments/101'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final detailJson = {
          'assignmentId': 101,
          'courseOfferingId': 12,
          'courseCode': 'MJ-302',
          'courseTitle': 'UI/UX Design',
          'termName': 'BCA Semester V',
          'programName': 'BCA',
          'semesterName': 'Semester V',
          'unitNumber': 3,
          'unitTitle': 'Unit 3: Wireframes',
          'title': 'Interactive Mobile Wireframes',
          'description': 'Detailed rubric description and guidelines.',
          'deadline': '2026-10-25T18:00:00Z',
          'maxScore': 20.0,
          'teacherName': 'Mrs. Shubhangi Phade',
          'hasReferenceFile': true,
          'referenceFileName': 'Wireframe_Rubric.pdf',
          'referenceFileSizeBytes': 1468006, // ~1.4 MB
          'referenceMimeType': 'application/pdf',
          'status': 'SUBMITTED',
          'isLate': false,
          'submissionId': 501,
          'submittedAt': '2026-10-22T14:30:00Z',
          'submissionFileName': 'Saniya_Wireframes.pdf',
          'submissionFileSizeBytes': 3565158, // ~3.4 MB
          'submissionMimeType': 'application/pdf',
          'submissionVersion': 1,
          'studentNote': 'Attached Figma prototype URL in comment',
          'reviewedAt': null,
          'score': null,
          'feedback': null,
          'historyCount': 0,
          'canSubmitOrReplace': true,
        };

        return http.Response(jsonEncode(detailJson), 200,
            headers: {'content-type': 'application/json; charset=utf-8'});
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      // Verifies normalization of 'asgn-101' -> '101'
      final detail = await repo.getAssignmentDetails(assignmentId: 'asgn-101');

      expect(detail, isNotNull);
      expect(detail!.id, equals('101'));
      expect(detail.courseOfferingId, equals('12'));
      expect(detail.title, equals('Interactive Mobile Wireframes'));
      expect(detail.referenceAttachmentName, equals('Wireframe_Rubric.pdf'));
      expect(detail.referenceAttachmentSize, equals('1.4 MB'));
      expect(detail.isDemonstrationData, isFalse);

      expect(detail.submission, isNotNull);
      expect(detail.submission!.id, equals('501'));
      expect(detail.submission!.fileName, equals('Saniya_Wireframes.pdf'));
      expect(detail.submission!.formattedFileSize, equals('3.4 MB'));
      expect(detail.submission!.mimeType, equals('application/pdf'));
      expect(detail.submission!.version, equals(1));
      expect(detail.submission!.isReplaced, isFalse);
      expect(detail.submission!.isDemonstrationData, isFalse);
    });

    test('getAssignmentDetails returns null when server returns 404 Not Found',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Not Found', 'message': 'Assignment 999 not found'}),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final detail = await repo.getAssignmentDetails(assignmentId: '999');
      expect(detail, isNull);
    });

    test(
        'getAssignmentDetails throws UnauthorizedException when token is missing',
        () async {
      final emptyStorage = InMemoryTokenStorage();
      final repo = HttpAssignmentsRepository(tokenStorage: emptyStorage);

      expect(
        () => repo.getAssignmentDetails(assignmentId: '101'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test(
        'getAssignmentDetails throws MalformedResponseException when response is not Map',
        () async {
      final mockClient = MockClient((request) async {
        return http.Response(jsonEncode(['unexpected array']), 200,
            headers: {'content-type': 'application/json'});
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAssignmentDetails(assignmentId: '101'),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('getAssignmentsOverview fetches student overview list', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final responseJson = [
          {
            'assignmentId': 301,
            'courseOfferingId': 10,
            'courseCode': 'MJ-301',
            'courseTitle': 'Core Java',
            'title': 'Multithreading Lab',
            'deadline': '2026-11-01T18:00:00Z',
            'teacherName': 'Dr. Alan Turing',
            'status': 'PENDING',
          },
        ];

        return http.Response(jsonEncode(responseJson), 200,
            headers: {'content-type': 'application/json'});
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final overview = await repo.getAssignmentsOverview();
      expect(overview.length, equals(1));
      expect(overview.first.id, equals('301'));
      expect(overview.first.courseCode, equals('MJ-301'));
      expect(overview.first.isDemonstrationData, isFalse);
    });

    test(
        'submitAssignment sends POST multipart request to /api/student/assignments/{id}/submissions and parses response',
        () async {
      final mockClient = MockClient.streaming((request, bodyStream) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, endsWith('/student/assignments/101/submissions'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        expect(request, isA<http.MultipartRequest>());
        final multipartReq = request as http.MultipartRequest;
        expect(multipartReq.fields['studentNote'], equals('Initial submission note'));
        expect(multipartReq.files.length, equals(1));
        expect(multipartReq.files.first.field, equals('file'));
        expect(multipartReq.files.first.filename, equals('my_wireframes.pdf'));

        final responseJson = {
          'submissionId': 501,
          'assignmentId': 101,
          'fileName': 'my_wireframes.pdf',
          'fileSizeBytes': 1024,
          'mimeType': 'application/pdf',
          'submittedAt': '2026-10-20T10:00:00Z',
          'version': 1,
          'studentNote': 'Initial submission note',
          'isLate': false,
          'status': 'SUBMITTED',
        };

        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(responseJson))),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repo.submitAssignment(
        assignmentId: 'asgn-101',
        studentId: 'student-saniya',
        fileName: 'my_wireframes.pdf',
        fileSizeBytes: 1024,
        mimeType: 'application/pdf',
        fileBytes: utf8.encode('%PDF-1.4 test'),
        studentNote: 'Initial submission note',
      );

      expect(result.id, equals('501'));
      expect(result.assignmentId, equals('101'));
      expect(result.fileName, equals('my_wireframes.pdf'));
      expect(result.version, equals(1));
      expect(result.isReplaced, equals(false));
      expect(result.studentNote, equals('Initial submission note'));
      expect(result.isDemonstrationData, isFalse);
    });

    test(
        'replaceSubmission sends PUT multipart request to /api/student/assignments/{id}/submissions and parses replacement',
        () async {
      final mockClient = MockClient.streaming((request, bodyStream) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, endsWith('/student/assignments/101/submissions'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        expect(request, isA<http.MultipartRequest>());
        final multipartReq = request as http.MultipartRequest;
        expect(multipartReq.fields['studentNote'], equals('Updated wireframes v2'));
        expect(multipartReq.files.first.filename, equals('my_wireframes_v2.pdf'));

        final responseJson = {
          'submissionId': 501,
          'assignmentId': 101,
          'fileName': 'my_wireframes_v2.pdf',
          'fileSizeBytes': 2048,
          'mimeType': 'application/pdf',
          'submittedAt': '2026-10-20T11:00:00Z',
          'version': 2,
          'studentNote': 'Updated wireframes v2',
          'isLate': false,
          'status': 'SUBMITTED',
        };

        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(responseJson))),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repo.replaceSubmission(
        assignmentId: '101',
        studentId: 'student-saniya',
        fileName: 'my_wireframes_v2.pdf',
        fileSizeBytes: 2048,
        mimeType: 'application/pdf',
        studentNote: 'Updated wireframes v2',
      );

      expect(result.id, equals('501'));
      expect(result.version, equals(2));
      expect(result.isReplaced, equals(true));
      expect(result.fileName, equals('my_wireframes_v2.pdf'));
      expect(result.studentNote, equals('Updated wireframes v2'));
    });

    test('submitAssignment throws ConflictException when deadline has passed (409)', () async {
      final mockClient = MockClient.streaming((request, bodyStream) async {
        final conflictJson = {
          'error': 'Conflict',
          'message': 'Submissions are locked because the deadline has passed: 2026-10-18T10:00:00Z',
        };
        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(conflictJson))),
          409,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.submitAssignment(
          assignmentId: '101',
          studentId: 'student-saniya',
          fileName: 'late_submission.pdf',
          fileSizeBytes: 1024,
          mimeType: 'application/pdf',
        ),
        throwsA(isA<ConflictException>().having(
          (e) => e.message,
          'message',
          contains('Submissions are locked'),
        )),
      );
    });

    test('submitAssignment validates 20 MB file size limit client-side before request', () async {
      final repo = HttpAssignmentsRepository(
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.submitAssignment(
          assignmentId: '101',
          studentId: 'student-saniya',
          fileName: 'oversized.pdf',
          fileSizeBytes: 25 * 1024 * 1024, // 25 MB
          mimeType: 'application/pdf',
        ),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('exceeds the maximum permitted 20 MB limit'),
        )),
      );
    });

    test('submitAssignment validates file format extension client-side before request', () async {
      final repo = HttpAssignmentsRepository(
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.submitAssignment(
          assignmentId: '101',
          studentId: 'student-saniya',
          fileName: 'unsupported.exe',
          fileSizeBytes: 1024,
          mimeType: 'application/octet-stream',
        ),
        throwsA(isA<ArgumentError>().having(
          (e) => e.message,
          'message',
          contains('File format of "unsupported.exe" is not allowed'),
        )),
      );
    });

    test('submitAssignment throws UnauthorizedException when token is missing', () async {
      final emptyTokenStorage = InMemoryTokenStorage();
      final repo = HttpAssignmentsRepository(tokenStorage: emptyTokenStorage);

      expect(
        () => repo.submitAssignment(
          assignmentId: '101',
          studentId: 'student-saniya',
          fileName: 'solution.pdf',
          fileSizeBytes: 1024,
          mimeType: 'application/pdf',
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });
  });

  group('AssignmentItem & AssignmentSubmissionItem — Model Deserialization', () {
    test('AssignmentSubmissionItem.formatBytes formats sizes accurately', () {
      expect(AssignmentSubmissionItem.formatBytes(null), isNull);
      expect(AssignmentSubmissionItem.formatBytes(0), isNull);
      expect(AssignmentSubmissionItem.formatBytes(-10), isNull);
      expect(AssignmentSubmissionItem.formatBytes(51200), equals('50 KB')); // 50 KB
      expect(AssignmentSubmissionItem.formatBytes(1887436), equals('1.8 MB')); // ~1.8 MB
      expect(AssignmentSubmissionItem.formatBytes(20971520), equals('20.0 MB')); // 20 MB
    });

    test('AssignmentItem.fromJson correctly handles null and edge-case values', () {
      final minimalJson = {
        'assignmentId': 999,
        'courseOfferingId': 88,
        'courseCode': 'MJ-101',
        'courseTitle': 'Basics',
        'title': 'Minimal Assignment',
        'description': '',
        'deadline': '2026-12-31T23:59:59Z',
        'teacherName': 'Faculty',
      };

      final item = AssignmentItem.fromJson(minimalJson);
      expect(item.id, equals('999'));
      expect(item.courseOfferingId, equals('88'));
      expect(item.unitNumber, isNull);
      expect(item.maxScore, isNull);
      expect(item.score, isNull);
      expect(item.feedback, isNull);
      expect(item.referenceAttachmentName, isNull);
      expect(item.referenceAttachmentSize, isNull);
      expect(item.submission, isNull);
      expect(item.isDemonstrationData, isFalse);
    });

    test('AssignmentSubmissionItem.fromJson infers mimeType from filename if absent', () {
      final jsonNoMime = {
        'submissionId': 12,
        'assignmentId': 101,
        'submissionFileName': 'Project_Report.pptx',
        'submissionFileSizeBytes': 5242880,
        'submittedAt': '2026-10-20T12:00:00Z',
      };

      final sub = AssignmentSubmissionItem.fromJson(jsonNoMime);
      expect(
        sub.mimeType,
        equals('application/vnd.openxmlformats-officedocument.presentationml.presentation'),
      );
      expect(sub.isDemonstrationData, isFalse);
    });
  });
}
