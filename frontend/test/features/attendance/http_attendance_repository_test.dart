import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';

void main() {
  group('HttpAttendanceRepository — Real Endpoint Mapping & Authorization', () {
    const String testToken = 'valid.jwt.attendance.token';
    const String testStudentId = 'STU-2026-001';

    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    test('getAttendanceOverview maps valid Spring Boot overview response into models', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/attendance/overview'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        expect(request.headers['Accept'], equals('application/json'));

        final responseJson = {
          'studentId': testStudentId,
          'academicTerm': 'Semester 1',
          'academicYear': '2026-2027',
          'overallAttended': 8,
          'overallTotal': 10,
          'overallPercentage': 80.0,
          'overallStanding': 'GOOD',
          'subjects': [
            {
              'courseOfferingId': 200,
              'courseCode': 'MCA101',
              'courseTitle': 'Data Structures & Algorithms',
              'teacherName': 'Prof. Ramesh Deshmukh',
              'attendedSessions': 8,
              'totalSessions': 10,
              'percentage': 80.0,
              'standing': 'GOOD',
              'isBelowCutoff': false,
              'recentSessionRecords': [
                {
                  'id': 1001,
                  'courseOfferingId': 200,
                  'sessionNumber': 1,
                  'topicTitle': 'Graph Algorithms',
                  'sessionDate': '2026-10-12',
                  'startTime': '09:30:00',
                  'endTime': '10:30:00',
                  'status': 'PRESENT',
                  'sessionType': 'Theory',
                  'room': 'Room 402',
                  'teacherName': 'Prof. Ramesh Deshmukh',
                },
              ],
            },
            {
              'courseOfferingId': 201,
              'courseCode': 'MCA102',
              'courseTitle': 'Database Management',
              'teacherName': 'Dr. Sunil Patil',
              'attendedSessions': 14,
              'totalSessions': 20,
              'percentage': 70.0,
              'standing': 'ATTENTION',
              'isBelowCutoff': true,
              'recentSessionRecords': <Map<String, dynamic>>[],
            },
          ],
        };

        return http.Response(
          jsonEncode(responseJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final overview = await repository.getAttendanceOverview(studentId: testStudentId);

      expect(overview.studentId, equals(testStudentId));
      expect(overview.academicTerm, equals('Semester 1'));
      expect(overview.academicYear, equals('2026-2027'));
      expect(overview.isDemonstrationData, isFalse);
      expect(overview.activeModulesCount, equals(2));
      expect(overview.overallAttended, equals(22)); // 8 + 14
      expect(overview.overallTotal, equals(30)); // 10 + 20
      expect(overview.overallAbsent, equals(8));
      expect(overview.overallPercentage, closeTo(73.33, 0.05));
      expect(overview.overallStanding, equals(AttendanceStanding.attention));

      // Subject 1 checks
      final sub1 = overview.subjects[0];
      expect(sub1.courseOfferingId, equals('200'));
      expect(sub1.courseCode, equals('MCA101'));
      expect(sub1.courseTitle, equals('Data Structures & Algorithms'));
      expect(sub1.teacherName, equals('Prof. Ramesh Deshmukh'));
      expect(sub1.attendedSessions, equals(8));
      expect(sub1.totalSessions, equals(10));
      expect(sub1.percentage, equals(80.0));
      expect(sub1.standing, equals(AttendanceStanding.good));
      expect(sub1.isBelowCutoff, isFalse);
      expect(sub1.isDemonstrationData, isFalse);
      expect(sub1.recentSessionRecords.length, equals(1));

      final session1 = sub1.recentSessionRecords[0];
      expect(session1.id, equals('1001'));
      expect(session1.courseOfferingId, equals('200'));
      expect(session1.sessionNumber, equals(1));
      expect(session1.topicTitle, equals('Graph Algorithms'));
      expect(session1.sessionDate, equals(DateTime(2026, 10, 12)));
      expect(session1.startTime, equals('09:30 AM'));
      expect(session1.endTime, equals('10:30 AM'));
      expect(session1.status, equals(SessionAttendanceStatus.present));
      expect(session1.isPresent, isTrue);
      expect(session1.isAbsent, isFalse);
      expect(session1.sessionType, equals('Theory'));
      expect(session1.room, equals('Room 402'));
      expect(session1.teacherName, equals('Prof. Ramesh Deshmukh'));
      expect(session1.isDemonstrationData, isFalse);

      // Subject 2 checks
      final sub2 = overview.subjects[1];
      expect(sub2.courseOfferingId, equals('201'));
      expect(sub2.courseCode, equals('MCA102'));
      expect(sub2.attendedSessions, equals(14));
      expect(sub2.totalSessions, equals(20));
      expect(sub2.percentage, equals(70.0));
      expect(sub2.standing, equals(AttendanceStanding.attention));
      expect(sub2.isBelowCutoff, isTrue);
      expect(sub2.isDemonstrationData, isFalse);
      expect(sub2.recentSessionRecords, isEmpty);
    });

    test('getSubjectHistory maps Spring Boot history response with query parameter', () async {
      final requestedFilters = <String?>[];

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/attendance/courses/200/history'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));
        requestedFilters.add(request.url.queryParameters['filter']);

        final historyJson = [
          {
            'id': 1001,
            'courseOfferingId': 200,
            'sessionNumber': 1,
            'topicTitle': 'Lecture 1: Intro',
            'sessionDate': '2026-10-10',
            'startTime': '09:30:00',
            'endTime': '10:30:00',
            'status': 'PRESENT',
            'sessionType': 'Theory',
            'room': 'Room 402',
            'teacherName': 'Prof. Ramesh Deshmukh',
          },
          {
            'id': 1002,
            'courseOfferingId': 200,
            'sessionNumber': 2,
            'topicTitle': 'Lecture 2: Trees',
            'sessionDate': '2026-10-11',
            'startTime': '11:00:00',
            'endTime': '12:00:00',
            'status': 'ABSENT',
            'sessionType': 'Theory',
            'room': 'Room 402',
            'teacherName': 'Prof. Ramesh Deshmukh',
          },
        ];

        return http.Response(
          jsonEncode(historyJson),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      // 1. Filter ALL
      final allRecords = await repository.getSubjectHistory(
        studentId: testStudentId,
        courseOfferingId: '200',
        filter: AttendanceFilter.all,
      );
      expect(requestedFilters.last, equals('ALL'));
      expect(allRecords.length, equals(2));
      expect(allRecords[0].sessionNumber, equals(2)); // Reverse chronological order
      expect(allRecords[0].isAbsent, isTrue);
      expect(allRecords[1].isPresent, isTrue);

      // 2. Filter PRESENT
      await repository.getSubjectHistory(
        studentId: testStudentId,
        courseOfferingId: 'offering-200',
        filter: AttendanceFilter.present,
      );
      expect(requestedFilters.last, equals('PRESENT'));

      // 3. Filter ABSENT
      await repository.getSubjectHistory(
        studentId: testStudentId,
        courseOfferingId: '200',
        filter: AttendanceFilter.absent,
      );
      expect(requestedFilters.last, equals('ABSENT'));
    });

    test('getSubjectAttendance returns matching SubjectAttendance from overview', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'studentId': testStudentId,
            'academicTerm': 'Semester 1',
            'academicYear': '2026-2027',
            'overallAttended': 5,
            'overallTotal': 5,
            'subjects': [
              {
                'courseOfferingId': 200,
                'courseCode': 'MCA101',
                'courseTitle': 'DSA',
                'teacherName': 'Prof. RD',
                'attendedSessions': 5,
                'totalSessions': 5,
                'percentage': 100.0,
                'standing': 'GOOD',
                'isBelowCutoff': false,
                'recentSessionRecords': [],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      // Match with numeric string '200'
      final subFound = await repository.getSubjectAttendance(
        studentId: testStudentId,
        courseOfferingId: '200',
      );
      expect(subFound, isNotNull);
      expect(subFound!.courseCode, equals('MCA101'));

      // Match with prefixed 'offering-200'
      final subFoundPrefixed = await repository.getSubjectAttendance(
        studentId: testStudentId,
        courseOfferingId: 'offering-200',
      );
      expect(subFoundPrefixed, isNotNull);
      expect(subFoundPrefixed!.courseCode, equals('MCA101'));

      // Non-existent subject returns null
      final subNotFound = await repository.getSubjectAttendance(
        studentId: testStudentId,
        courseOfferingId: '999',
      );
      expect(subNotFound, isNull);
    });

    test('Throws UnauthorizedException when authentication token is missing', () async {
      final emptyStorage = InMemoryTokenStorage();
      final repository = HttpAttendanceRepository(tokenStorage: emptyStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<UnauthorizedException>()),
      );

      expect(
        () => repository.getSubjectHistory(
          studentId: testStudentId,
          courseOfferingId: '200',
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('Handles 401 Unauthorized by throwing UnauthorizedException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized', 'message': 'JWT has expired'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<UnauthorizedException>()),
      );

      expect(
        () => repository.getSubjectHistory(
          studentId: testStudentId,
          courseOfferingId: '200',
        ),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('Handles 403 Forbidden by throwing ForbiddenException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Forbidden', 'message': 'Student is not enrolled in this course offering'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<ForbiddenException>()),
      );

      expect(
        () => repository.getSubjectHistory(
          studentId: testStudentId,
          courseOfferingId: '999',
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('Handles 500 Server Error by throwing ServerException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Internal Server Error', 'message': 'Database connection pool exhausted'}),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<ServerException>()),
      );

      expect(
        () => repository.getSubjectHistory(
          studentId: testStudentId,
          courseOfferingId: '200',
        ),
        throwsA(isA<ServerException>()),
      );
    });

    test('Handles network connection failures by throwing NetworkException', () async {
      final mockClient = MockClient((request) async {
        throw const SocketException('Failed host lookup');
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<NetworkException>()),
      );

      expect(
        () => repository.getSubjectHistory(
          studentId: testStudentId,
          courseOfferingId: '200',
        ),
        throwsA(isA<NetworkException>()),
      );
    });

    test('Handles timeout failures by throwing NetworkException', () async {
      final mockClient = MockClient((request) async {
        throw TimeoutException('Request timed out');
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<NetworkException>()),
      );
    });

    test('Handles malformed responses by throwing MalformedResponseException', () async {
      // 1. Missing 'subjects' field in overview
      final mockClientMissingSubjects = MockClient((request) async {
        return http.Response(
          jsonEncode({'studentId': testStudentId}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repoMissing = HttpAttendanceRepository(
        apiClient: ApiClient(client: mockClientMissingSubjects, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repoMissing.getAttendanceOverview(studentId: testStudentId),
        throwsA(isA<MalformedResponseException>()),
      );

      // 2. Non-list response in history
      final mockClientNonListHistory = MockClient((request) async {
        return http.Response(
          jsonEncode({'message': 'not a list'}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repoNonList = HttpAttendanceRepository(
        apiClient: ApiClient(client: mockClientNonListHistory, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repoNonList.getSubjectHistory(studentId: testStudentId, courseOfferingId: '200'),
        throwsA(isA<MalformedResponseException>()),
      );

      // 3. Invalid items inside history list
      final mockClientInvalidItem = MockClient((request) async {
        return http.Response(
          jsonEncode(['invalid-string-item']),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repoInvalidItem = HttpAttendanceRepository(
        apiClient: ApiClient(client: mockClientInvalidItem, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repoInvalidItem.getSubjectHistory(studentId: testStudentId, courseOfferingId: '200'),
        throwsA(isA<MalformedResponseException>()),
      );
    });
  });
}
