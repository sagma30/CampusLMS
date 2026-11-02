import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';

void main() {
  late InMemoryTokenStorage tokenStorage;

  setUp(() async {
    tokenStorage = InMemoryTokenStorage();
    await tokenStorage.saveToken('valid.teacher.jwt.token');
  });

  group('HttpTeacherAttendanceRepository Unit Tests', () {
    test('getAuthorizedLectures parses valid lecture sessions correctly', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/teacher/lectures');
        expect(request.headers['Authorization'], 'Bearer valid.teacher.jwt.token');

        return http.Response(
          jsonEncode([
            {
              'lectureSessionId': 300,
              'courseOfferingId': 200,
              'courseCode': 'MCA101',
              'courseTitle': 'Data Structures & Algorithms',
              'sessionDate': '2026-10-12',
              'startTime': '09:30:00',
              'endTime': '10:30:00',
              'status': 'CONDUCTED',
              'room': 'Lab 302',
              'enrolledCount': 45,
              'markedCount': 45,
            },
            {
              'lectureSessionId': 301,
              'courseOfferingId': 201,
              'courseCode': 'MCA102',
              'courseTitle': 'Database Systems',
              'sessionDate': '2026-10-12',
              'startTime': '11:00:00',
              'endTime': '12:00:00',
              'status': 'CONDUCTED',
              'room': null,
              'enrolledCount': 40,
              'markedCount': 0,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final lectures = await repo.getAuthorizedLectures();
      expect(lectures.length, 2);

      final first = lectures[0];
      expect(first.lectureSessionId, 300);
      expect(first.courseOfferingId, 200);
      expect(first.courseCode, 'MCA101');
      expect(first.courseTitle, 'Data Structures & Algorithms');
      expect(first.startTime, '09:30 AM');
      expect(first.endTime, '10:30 AM');
      expect(first.room, 'Lab 302');
      expect(first.enrolledCount, 45);
      expect(first.markedCount, 45);
      expect(first.isAttendanceRecorded, isTrue);

      final second = lectures[1];
      expect(second.lectureSessionId, 301);
      expect(second.markedCount, 0);
      expect(second.isAttendanceRecorded, isFalse);
    });

    test('getLectureRoster parses valid roster response', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/teacher/lectures/300/roster');
        expect(request.headers['Authorization'], 'Bearer valid.teacher.jwt.token');

        return http.Response(
          jsonEncode({
            'lectureSessionId': 300,
            'courseOfferingId': 200,
            'courseCode': 'MCA101',
            'courseTitle': 'Data Structures & Algorithms',
            'sessionDate': '2026-10-12',
            'startTime': '09:30:00',
            'endTime': '10:30:00',
            'sessionStatus': 'CONDUCTED',
            'students': [
              {
                'studentProfileId': 1,
                'studentId': 'STU-2026-001',
                'firstName': 'Aarav',
                'lastName': 'Sharma',
                'currentStatus': 'PRESENT',
              },
              {
                'studentProfileId': 2,
                'studentId': 'STU-2026-002',
                'firstName': 'Pooja',
                'lastName': 'Verma',
                'currentStatus': null,
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final roster = await repo.getLectureRoster(300);
      expect(roster.lectureSessionId, 300);
      expect(roster.courseCode, 'MCA101');
      expect(roster.students.length, 2);

      expect(roster.students[0].studentProfileId, 1);
      expect(roster.students[0].studentId, 'STU-2026-001');
      expect(roster.students[0].fullName, 'Aarav Sharma');
      expect(roster.students[0].currentStatus, 'PRESENT');

      expect(roster.students[1].studentProfileId, 2);
      expect(roster.students[1].studentId, 'STU-2026-002');
      expect(roster.students[1].fullName, 'Pooja Verma');
      expect(roster.students[1].currentStatus, isNull);
    });

    test('submitAttendance sends proper JSON body and parses result', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/teacher/lectures/300/attendance');
        expect(request.headers['Authorization'], 'Bearer valid.teacher.jwt.token');

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['records'], isA<List>());
        final records = body['records'] as List;
        expect(records.length, 2);
        expect(records[0]['studentProfileId'], 1);
        expect(records[0]['status'], 'PRESENT');
        expect(records[1]['studentProfileId'], 2);
        expect(records[1]['status'], 'ABSENT');
        expect(body['correctionReason'], 'Routine roll call');

        return http.Response(
          jsonEncode({
            'lectureSessionId': 300,
            'sessionDate': '2026-10-12',
            'totalProcessed': 2,
            'presentCount': 1,
            'absentCount': 1,
            'message': 'Attendance successfully recorded',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final result = await repo.submitAttendance(
        lectureSessionId: 300,
        records: const [
          AttendanceSubmissionItem(studentProfileId: 1, status: 'PRESENT'),
          AttendanceSubmissionItem(studentProfileId: 2, status: 'ABSENT'),
        ],
        correctionReason: 'Routine roll call',
      );

      expect(result.lectureSessionId, 300);
      expect(result.totalProcessed, 2);
      expect(result.presentCount, 1);
      expect(result.absentCount, 1);
      expect(result.message, 'Attendance successfully recorded');
    });

    test('Missing token throws UnauthorizedException', () async {
      final emptyTokenStorage = InMemoryTokenStorage();
      final mockClient = MockClient((request) async => http.Response('[]', 200));

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: emptyTokenStorage,
      );

      expect(
        () => repo.getAuthorizedLectures(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('HTTP 401 throws UnauthorizedException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized', 'message': 'Token expired'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAuthorizedLectures(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('HTTP 403 throws ForbiddenException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Forbidden', 'message': 'Teacher not assigned to this lecture'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getLectureRoster(300),
        throwsA(isA<ForbiddenException>()),
      );
    });

    test('HTTP 409 throws ConflictException (7-day correction expired)', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Conflict',
            'message': 'Attendance correction rejected: 7-day correction window has expired.',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.submitAttendance(
          lectureSessionId: 300,
          records: const [AttendanceSubmissionItem(studentProfileId: 1, status: 'PRESENT')],
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('HTTP 400 throws BadRequestException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Bad Request', 'message': 'Validation failed for attendance payload'}),
          400,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.submitAttendance(
          lectureSessionId: 300,
          records: const [],
        ),
        throwsA(isA<BadRequestException>()),
      );
    });

    test('HTTP 500 throws ServerException', () async {
      final mockClient = MockClient((request) async {
        return http.Response('Internal Server Error', 500);
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAuthorizedLectures(),
        throwsA(isA<ServerException>()),
      );
    });

    test('Network failure throws NetworkException', () async {
      final mockClient = MockClient((request) async {
        throw const SocketException('Connection refused');
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.getAuthorizedLectures(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getAssignedCourseOfferings parses assigned courses successfully', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/teacher/lectures/assigned-courses');
        expect(request.headers['Authorization'], 'Bearer valid.teacher.jwt.token');

        return http.Response(
          jsonEncode([
            {
              'courseOfferingId': 200,
              'courseCode': 'MCA101',
              'courseTitle': 'Data Structures & Algorithms',
              'termName': 'MCA Sem 1 - 2026',
              'enrolledCount': 45,
            },
            {
              'courseOfferingId': 201,
              'courseCode': 'MCA102',
              'courseTitle': 'Database Systems',
              'termName': 'MCA Sem 1 - 2026',
              'enrolledCount': 40,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final courses = await repo.getAssignedCourseOfferings();
      expect(courses.length, 2);
      expect(courses[0].courseOfferingId, 200);
      expect(courses[0].courseCode, 'MCA101');
      expect(courses[0].courseTitle, 'Data Structures & Algorithms');
      expect(courses[0].enrolledCount, 45);
      expect(courses[1].courseOfferingId, 201);
      expect(courses[1].courseCode, 'MCA102');
    });

    test('createLectureSession sends payload and parses scheduled session response', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/teacher/lectures');
        expect(request.headers['Authorization'], 'Bearer valid.teacher.jwt.token');
        final decoded = jsonDecode(request.body) as Map<String, dynamic>;
        expect(decoded['courseOfferingId'], 200);
        expect(decoded['sessionDate'], '2026-10-24');
        expect(decoded['startTime'], '09:00:00');
        expect(decoded['endTime'], '10:00:00');

        return http.Response(
          jsonEncode({
            'lectureSessionId': 501,
            'courseOfferingId': 200,
            'courseCode': 'MCA101',
            'courseTitle': 'Data Structures & Algorithms',
            'sessionDate': '2026-10-24',
            'startTime': '09:00:00',
            'endTime': '10:00:00',
            'status': 'SCHEDULED',
            'room': null,
            'enrolledCount': 45,
            'markedCount': 0,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final session = await repo.createLectureSession(
        const CreateLectureSessionPayload(
          courseOfferingId: 200,
          sessionDate: '2026-10-24',
          startTime: '09:00:00',
          endTime: '10:00:00',
        ),
      );

      expect(session.lectureSessionId, 501);
      expect(session.status, 'SCHEDULED');
      expect(session.courseCode, 'MCA101');
      expect(session.isAttendanceRecorded, isFalse);
    });

    test('createLectureSession throws ConflictException on overlapping session', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Conflict', 'message': 'A lecture session already exists for this course offering in this time slot'}),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.createLectureSession(
          const CreateLectureSessionPayload(
            courseOfferingId: 200,
            sessionDate: '2026-10-24',
            startTime: '09:00:00',
            endTime: '10:00:00',
          ),
        ),
        throwsA(isA<ConflictException>()),
      );
    });

    test('createLectureSession throws ForbiddenException when unassigned teacher', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Forbidden', 'message': 'You are not authorized to create sessions for this course'}),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpTeacherAttendanceRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      expect(
        () => repo.createLectureSession(
          const CreateLectureSessionPayload(
            courseOfferingId: 999,
            sessionDate: '2026-10-24',
            startTime: '09:00:00',
            endTime: '10:00:00',
          ),
        ),
        throwsA(isA<ForbiddenException>()),
      );
    });
  });
}

