import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';

void main() {
  group('HttpCoursesRepository — Real Endpoint Mapping & Authorization', () {
    const String testToken = 'valid.jwt.student.token';
    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    test('getEnrolledCourses sends GET /api/student/courses with Bearer token and parses active enrollments', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/courses'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseJson = [
          {
            'courseOfferingId': '101',
            'courseCode': 'CS-301',
            'courseTitle': 'Software Engineering',
            'termName': 'Fall 2026',
            'primaryTeacher': 'Dr. Alan Turing',
            'department': 'Computer Science',
            'credits': 4,
            'conductedLectures': 15,
            'totalLecturesPlanned': null,
          },
          {
            'courseOfferingId': '102',
            'courseCode': 'CS-302P',
            'courseTitle': 'Database LAB (P)',
            'termName': 'Fall 2026',
            'primaryTeacher': 'Prof. Grace Hopper',
            'department': 'Computer Science',
            'credits': 2,
            'conductedLectures': 8,
            'totalLecturesPlanned': null,
          },
        ];

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = ApiClient(client: mockClient);
      final repo = HttpCoursesRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final courses = await repo.getEnrolledCourses(studentId: 'student-1');

      expect(courses.length, equals(2));
      expect(courses[0].courseOfferingId, equals('101'));
      expect(courses[0].courseCode, equals('CS-301'));
      expect(courses[0].courseTitle, equals('Software Engineering'));
      expect(courses[0].termName, equals('Fall 2026'));
      expect(courses[0].primaryTeacher, equals('Dr. Alan Turing'));
      expect(courses[0].department, equals('Computer Science'));
      expect(courses[0].credits, equals(4));
      expect(courses[0].conductedLectures, equals(15));
      expect(courses[0].totalLecturesPlanned, isNull);
      expect(courses[0].isDemonstrationData, isFalse);

      expect(courses[1].courseOfferingId, equals('102'));
      expect(courses[1].courseCode, equals('CS-302P'));
      expect(courses[1].isDemonstrationData, isFalse);
    });

    test('getEnrolledCourses handles empty course offerings correctly', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode([]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final courses = await repo.getEnrolledCourses(studentId: 'student-empty');
      expect(courses, isEmpty);
    });

    test('getEnrolledCourses throws UnauthorizedException when token is missing', () async {
      final emptyTokenStorage = InMemoryTokenStorage();
      final repo = HttpCoursesRepository(
        apiClient: ApiClient(),
        tokenStorage: emptyTokenStorage,
      );

      expect(
        () => repo.getEnrolledCourses(studentId: 'student-1'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('getEnrolledCourses throws UnauthorizedException on 401 server response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized', 'message': 'Full authentication is required'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getEnrolledCourses(studentId: 'student-1'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('getEnrolledCourses throws ForbiddenException on 403 response', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Forbidden', 'message': 'Student role required'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getEnrolledCourses(studentId: 'student-1'),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('getEnrolledCourses throws MalformedResponseException when response is not a list', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'unexpected': 'object'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getEnrolledCourses(studentId: 'student-1'),
        throwsA(isA<MalformedResponseException>()),
      );
    });

    test('getCourseDetails sends GET /api/student/courses/{offeringId} and returns CourseDetail', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/courses/101'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final responseJson = {
          'courseOfferingId': '101',
          'courseCode': 'CS-301',
          'courseTitle': 'Software Engineering',
          'termName': 'Fall 2026',
          'primaryTeacher': 'Dr. Alan Turing',
          'department': 'Computer Science',
          'credits': 4,
          'conductedLectures': 15,
          'totalLecturesPlanned': null,
          'syllabusOverview': 'Software lifecycle models, agile methodology, architecture, and testing.',
          'units': [
            {
              'unitNumber': 1,
              'title': 'Unit 1: Process Models',
              'description': 'Waterfall, Agile, Scrum frameworks.',
              'plannedLectures': null,
            },
            {
              'unitNumber': 2,
              'title': 'Unit 2: Architectural Design',
              'description': 'Layered, Microservices, Event-driven styles.',
              'plannedLectures': null,
            },
          ],
        };

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final detail = await repo.getCourseDetails(courseOfferingId: '101');

      expect(detail, isNotNull);
      expect(detail!.enrollment.courseOfferingId, equals('101'));
      expect(detail.enrollment.courseCode, equals('CS-301'));
      expect(detail.syllabusOverview, contains('Software lifecycle models'));
      expect(detail.units.length, equals(2));
      expect(detail.units[0].unitNumber, equals(1));
      expect(detail.units[0].title, equals('Unit 1: Process Models'));
      expect(detail.units[0].plannedLectures, isNull);
      expect(detail.isDemonstrationData, isFalse);
    });

    test('getCourseDetails throws ForbiddenException when student is not actively enrolled', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Forbidden', 'message': 'Student is not actively enrolled in this course offering'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getCourseDetails(courseOfferingId: '999'),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('getCourseDetails throws NotFoundException when course offering does not exist', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Not Found', 'message': 'Course offering not found'}),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getCourseDetails(courseOfferingId: 'non-existent'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('getCourseDetails parses units with topics and planned lectures correctly', () async {
      final mockClient = MockClient((request) async {
        final responseJson = {
          'courseOfferingId': '101',
          'courseCode': 'BCA-501',
          'courseTitle': 'Java Programming',
          'termName': 'BCA Semester V',
          'primaryTeacher': 'Dr. Alan Turing',
          'department': 'Computer Applications',
          'credits': 4,
          'conductedLectures': 12,
          'totalLecturesPlanned': 35,
          'syllabusOverview': 'Official university syllabus for Java Programming.',
          'units': [
            {
              'unitNumber': 1,
              'title': 'Unit 1: Java Basics',
              'description': 'JVM, syntax, and OOP foundations.',
              'plannedLectures': 9,
              'topics': [
                {
                  'topicCode': '1.1',
                  'title': 'Java Virtual Machine',
                  'subtopics': 'Bytecode, classloader, execution engine',
                  'sequenceOrder': 1,
                },
                {
                  'topicCode': '1.2',
                  'title': 'Data Types and Operators',
                  'subtopics': 'Primitives, type casting, precedence',
                  'sequenceOrder': 2,
                },
              ],
            },
          ],
        };

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpCoursesRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      final detail = await repo.getCourseDetails(courseOfferingId: '101');

      expect(detail, isNotNull);
      expect(detail!.enrollment.totalLecturesPlanned, equals(35));
      expect(detail.units.length, equals(1));
      expect(detail.units[0].plannedLectures, equals(9));
      expect(detail.units[0].topics.length, equals(2));
      expect(detail.units[0].topics[0].topicCode, equals('1.1'));
      expect(detail.units[0].topics[0].title, equals('Java Virtual Machine'));
      expect(detail.units[0].topics[0].subtopics, contains('Bytecode'));
      expect(detail.units[0].topics[1].topicCode, equals('1.2'));
    });
  });
}
