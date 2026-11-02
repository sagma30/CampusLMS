import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';

void main() {
  group('HttpTeacherAssignmentsRepository', () {
    const String testToken = 'valid.jwt.teacher.token';
    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    test('getAssignedCourses sends GET /api/teacher/courses with Bearer token and parses items', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/teacher/courses'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseJson = [
          {
            'courseOfferingId': 1,
            'courseCode': 'CS301',
            'courseTitle': 'Database Management Systems',
            'termName': 'Fall 2026',
            'programName': 'B.Tech Computer Science',
            'enrolledCount': 42,
            'isPrimary': true,
          },
          {
            'courseOfferingId': 2,
            'courseCode': 'CS305',
            'courseTitle': 'Web Technologies',
            'termName': 'Fall 2026',
            'programName': 'B.Tech Computer Science',
            'enrolledCount': 38,
            'isPrimary': false,
          },
        ];

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final courses = await repository.getAssignedCourses();

      expect(courses.length, 2);
      expect(courses[0].courseOfferingId, 1);
      expect(courses[0].courseCode, 'CS301');
      expect(courses[0].courseTitle, 'Database Management Systems');
      expect(courses[0].enrolledCount, 42);
      expect(courses[0].isPrimary, isTrue);

      expect(courses[1].courseOfferingId, 2);
      expect(courses[1].courseCode, 'CS305');
      expect(courses[1].isPrimary, isFalse);
    });

    test('getAssignedCourses throws UnauthorizedException when token is missing', () async {
      final emptyTokenStorage = InMemoryTokenStorage();
      final mockClient = MockClient((_) async => http.Response('[]', 200));
      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: emptyTokenStorage,
      );

      expect(
        () => repository.getAssignedCourses(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('getAssignedCourses throws MalformedResponseException when response is not a List', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'unexpected map'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.getAssignedCourses(),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('getCourseAssignments sends GET /api/teacher/courses/{offeringId}/assignments and parses summaries', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/teacher/courses/1/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseJson = [
          {
            'id': 101,
            'courseOfferingId': 1,
            'courseCode': 'CS301',
            'courseTitle': 'Database Management Systems',
            'unitNumber': 1,
            'unitTitle': 'Relational Model',
            'title': 'Assignment 1: ER Modeling',
            'description': 'Construct a 3NF schema.',
            'deadline': '2026-10-30T18:00:00Z',
            'maxScore': 100.0,
            'status': 'ACTIVE',
            'enrolledCount': 42,
            'submittedCount': 35,
            'pendingCount': 7,
            'completionPercentage': 83,
            'hasReferenceFile': true,
            'referenceFileName': 'normalization_spec.pdf',
          },
        ];

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final assignments = await repository.getCourseAssignments(1);

      expect(assignments.length, 1);
      expect(assignments[0].id, 101);
      expect(assignments[0].courseOfferingId, 1);
      expect(assignments[0].title, 'Assignment 1: ER Modeling');
      expect(assignments[0].unitNumber, 1);
      expect(assignments[0].unitTitle, 'Relational Model');
      expect(assignments[0].isActive, isTrue);
      expect(assignments[0].submittedCount, 35);
      expect(assignments[0].enrolledCount, 42);
      expect(assignments[0].completionPercentage, 83);
      expect(assignments[0].hasReferenceFile, isTrue);
      expect(assignments[0].referenceFileName, 'normalization_spec.pdf');
    });

    test('getCourseAssignments throws MalformedResponseException when response is not a List', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'not a list'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.getCourseAssignments(1),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('createAssignment sends POST with JSON when no reference file is attached', () async {
      final deadline = DateTime.utc(2026, 11, 20, 18, 0);
      final payload = CreateAssignmentPayload(
        title: 'Assignment 3: Normalization',
        description: 'Design schemas in 3NF.',
        deadline: deadline,
        maxScore: 50.0,
        curriculumUnitId: 2,
      );

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, endsWith('/teacher/courses/1/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Content-Type'], contains('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['title'], equals('Assignment 3: Normalization'));
        expect(body['description'], equals('Design schemas in 3NF.'));
        expect(body['deadline'], equals('2026-11-20T18:00:00.000Z'));
        expect(body['maxScore'], equals(50.0));
        expect(body['curriculumUnitId'], equals(2));

        final responseJson = {
          'id': 103,
          'courseOfferingId': 1,
          'courseCode': 'CS301',
          'courseTitle': 'Database Management Systems',
          'academicTermName': 'Fall Term 2026',
          'programName': 'BCA',
          'semesterName': 'Semester V',
          'unitNumber': 2,
          'unitTitle': 'Relational Model',
          'title': 'Assignment 3: Normalization',
          'description': 'Design schemas in 3NF.',
          'deadline': '2026-11-20T18:00:00Z',
          'maxScore': 50.0,
          'referenceFileName': null,
          'referenceFileSizeBytes': null,
          'referenceMimeType': null,
          'enrolledCount': 42,
          'submittedCount': 0,
          'pendingCount': 42,
          'completionPercentage': 0,
          'reviewedCount': 0,
          'status': 'ACTIVE',
        };

        return http.Response(
          jsonEncode(responseJson),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final result = await repository.createAssignment(
        courseOfferingId: 1,
        payload: payload,
      );

      expect(result.id, 103);
      expect(result.title, 'Assignment 3: Normalization');
      expect(result.maxScore, 50.0);
      expect(result.enrolledCount, 42);
      expect(result.status, 'ACTIVE');
    });

    test('createAssignment sends multipart request when reference file is attached', () async {
      final deadline = DateTime.utc(2026, 11, 25, 23, 59);
      const testFile = DemoPickableFile(
        name: 'spec.pdf',
        sizeBytes: 2048,
        mimeType: 'application/pdf',
      );

      final payload = CreateAssignmentPayload(
        title: 'Project Milestone 1',
        description: 'Review attached PDF spec.',
        deadline: deadline,
        maxScore: 100.0,
        referenceFile: testFile,
      );

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, endsWith('/teacher/courses/1/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Content-Type'], contains('multipart/form-data'));

        final responseJson = {
          'id': 104,
          'courseOfferingId': 1,
          'courseCode': 'CS301',
          'courseTitle': 'Database Management Systems',
          'title': 'Project Milestone 1',
          'description': 'Review attached PDF spec.',
          'deadline': '2026-11-25T23:59:00Z',
          'maxScore': 100.0,
          'referenceFileName': 'spec.pdf',
          'referenceFileSizeBytes': 2048,
          'referenceMimeType': 'application/pdf',
          'enrolledCount': 42,
          'submittedCount': 0,
          'pendingCount': 42,
          'completionPercentage': 0,
          'reviewedCount': 0,
          'status': 'ACTIVE',
        };

        return http.Response(
          jsonEncode(responseJson),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final result = await repository.createAssignment(
        courseOfferingId: 1,
        payload: payload,
      );

      expect(result.id, 104);
      expect(result.referenceFileName, 'spec.pdf');
      expect(result.hasReferenceFile, isTrue);
    });

    test('createAssignment throws MalformedResponseException when response is not a Map', () async {
      final payload = CreateAssignmentPayload(
        title: 'Faulty Response Test',
        deadline: DateTime.now().add(const Duration(days: 1)),
      );

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode(['not a map']),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.createAssignment(
          courseOfferingId: 1,
          payload: payload,
        ),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('getAssignmentSubmissions sends GET /api/teacher/assignments/{id}/submissions and parses roster', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/teacher/assignments/101/submissions'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final responseJson = [
          {
            'studentProfileId': 1,
            'studentId': 'CS-001',
            'firstName': 'Aarav',
            'lastName': 'Sharma',
            'fullName': 'Aarav Sharma',
            'rollNumber': 'A-01',
            'submissionId': 501,
            'submissionStatus': 'SUBMITTED',
            'submittedAt': '2026-10-25T14:30:00Z',
            'isLate': false,
            'fileName': 'er_diag.pdf',
            'fileSizeBytes': 1850000,
            'isReviewed': true,
            'score': 92.0,
          },
          {
            'studentProfileId': 4,
            'studentId': 'CS-035',
            'firstName': 'Ananya',
            'lastName': 'Iyer',
            'fullName': 'Ananya Iyer',
            'rollNumber': 'A-35',
            'submissionStatus': 'PENDING',
            'isLate': false,
            'isReviewed': false,
          },
        ];

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final roster = await repository.getAssignmentSubmissions(101);

      expect(roster.length, 2);
      expect(roster[0].studentProfileId, 1);
      expect(roster[0].isSubmitted, isTrue);
      expect(roster[0].score, 92.0);
      expect(roster[1].studentProfileId, 4);
      expect(roster[1].isPending, isTrue);
    });

    test('getAssignmentStatusBreakdown sends GET /api/teacher/assignments/{id}/status-breakdown and parses data', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/teacher/assignments/101/status-breakdown'));

        final responseJson = {
          'assignmentId': 101,
          'assignmentTitle': 'Assignment 1',
          'courseCode': 'CS301',
          'courseTitle': 'DBMS',
          'termBatchLabel': 'Fall 2026',
          'totalEnrolled': 42,
          'submittedCount': 35,
          'pendingCount': 7,
          'reviewedCount': 12,
          'submissionPercentage': 83,
          'onTimeRatePercentage': 94,
          'deadline': '2026-10-30T18:00:00Z',
          'recentTurnIns': [],
        };

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final breakdown = await repository.getAssignmentStatusBreakdown(101);

      expect(breakdown.assignmentId, 101);
      expect(breakdown.totalEnrolled, 42);
      expect(breakdown.submittedCount, 35);
      expect(breakdown.pendingCount, 7);
      expect(breakdown.submissionPercentage, 83);
    });

    test('getStudentSubmissionDetail sends GET /api/teacher/assignments/{id}/submissions/{studentId} and parses detail', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/teacher/assignments/101/submissions/2'));

        final responseJson = {
          'submissionId': 502,
          'assignmentId': 101,
          'assignmentTitle': 'Assignment 1',
          'courseCode': 'CS301',
          'courseTitle': 'DBMS',
          'studentProfileId': 2,
          'studentId': 'CS-014',
          'fullName': 'Priya Patel',
          'rollNumber': 'A-14',
          'programSemesterLabel': 'B.Tech CS',
          'submittedAt': '2026-10-25T14:30:00Z',
          'deadline': '2026-10-30T18:00:00Z',
          'isLate': false,
          'fileName': 'solution.docx',
          'fileSizeBytes': 2450000,
          'version': 1,
          'maxScore': 100.0,
          'nextStudentProfileId': 3,
        };

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      final detail = await repository.getStudentSubmissionDetail(
        assignmentId: 101,
        studentProfileId: 2,
      );

      expect(detail.submissionId, 502);
      expect(detail.fullName, 'Priya Patel');
      expect(detail.fileName, 'solution.docx');
      expect(detail.nextStudentProfileId, 3);
    });

    test('reviewSubmission sends PUT /api/teacher/assignments/{id}/submissions/{studentId}/review and handles HTTP 204', () async {
      bool reviewEndpointHit = false;

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, endsWith('/teacher/assignments/101/submissions/2/review'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Content-Type'], equals('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['score'], equals(88.0));
        expect(body['feedback'], equals('Very well structured solution.'));

        reviewEndpointHit = true;
        return http.Response('', 204);
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      await repository.reviewSubmission(
        assignmentId: 101,
        studentProfileId: 2,
        payload: const ReviewSubmissionPayload(
          score: 88.0,
          feedback: 'Very well structured solution.',
        ),
      );

      expect(reviewEndpointHit, isTrue);
    });

    test('reviewSubmission throws BadRequestException when server returns HTTP 400', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Score cannot exceed assignment maximum score of 100.0'}),
          400,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpTeacherAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.reviewSubmission(
          assignmentId: 101,
          studentProfileId: 2,
          payload: const ReviewSubmissionPayload(score: 150.0),
        ),
        throwsA(isA<BadRequestException>()),
      );
    });
  });
}

