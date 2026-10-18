import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('CreateStudentRequest & CreatedStudentResponse models', () {
    test('CreateStudentRequest serializes correctly to JSON', () {
      const request = CreateStudentRequest(
        studentId: ' STU-2026-003 ',
        firstName: ' Rohan ',
        lastName: ' Verma ',
        email: ' Rohan.Verma@Campus.EDU ',
        password: 'Password123!',
        programCode: ' BCA ',
        academicYear: ' 2026-2027 ',
        semesterNumber: 5,
        division: ' A ',
      );

      final json = request.toJson();

      expect(json['studentId'], equals('STU-2026-003'));
      expect(json['firstName'], equals('Rohan'));
      expect(json['lastName'], equals('Verma'));
      expect(json['email'], equals('rohan.verma@campus.edu'));
      expect(json['password'], equals('Password123!'));
      expect(json['programCode'], equals('BCA'));
      expect(json['academicYear'], equals('2026-2027'));
      expect(json['semesterNumber'], equals(5));
      expect(json['division'], equals('A'));
    });

    test('CreatedStudentResponse deserializes correctly from backend JSON', () {
      final json = {
        'id': 701,
        'userId': 501,
        'studentId': 'STU-2026-003',
        'firstName': 'Rohan',
        'lastName': 'Verma',
        'email': 'rohan.verma@campus.edu',
        'programCode': 'BCA',
        'programName': 'Bachelor of Computer Applications',
        'academicYear': '2026-2027',
        'semesterNumber': 5,
        'division': 'A',
        'isActive': true,
        'createdAt': '2026-10-12T12:00:00Z',
      };

      final response = CreatedStudentResponse.fromJson(json);

      expect(response.id, equals(701));
      expect(response.userId, equals(501));
      expect(response.studentId, equals('STU-2026-003'));
      expect(response.firstName, equals('Rohan'));
      expect(response.lastName, equals('Verma'));
      expect(response.fullName, equals('Rohan Verma'));
      expect(response.email, equals('rohan.verma@campus.edu'));
      expect(response.programCode, equals('BCA'));
      expect(response.programName, equals('Bachelor of Computer Applications'));
      expect(response.academicYear, equals('2026-2027'));
      expect(response.semesterNumber, equals(5));
      expect(response.division, equals('A'));
      expect(response.isActive, isTrue);
      expect(response.createdAt, isNotNull);
    });
  });

  group('HttpAdminStudentRepository Unit Tests', () {
    const testRequest = CreateStudentRequest(
      studentId: 'STU-2026-003',
      firstName: 'Rohan',
      lastName: 'Verma',
      email: 'rohan.verma@campus.edu',
      password: 'Password123!',
      programCode: 'BCA',
      academicYear: '2026-2027',
      semesterNumber: 5,
      division: 'A',
    );

    test('Throws UnauthorizedException when token is missing', () async {
      final tokenStorage = InMemoryTokenStorage();
      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080',
        client: MockClient((_) async => http.Response('{}', 200)),
      );
      final repository = HttpAdminStudentRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.createStudent(testRequest),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('Calls POST /api/admin/students with Bearer token and returns created student', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/admin/students'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));
        expect(request.headers['Content-Type'], equals('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['studentId'], equals('STU-2026-003'));
        expect(body['firstName'], equals('Rohan'));
        expect(body['email'], equals('rohan.verma@campus.edu'));

        return http.Response(
          jsonEncode({
            'id': 701,
            'userId': 501,
            'studentId': 'STU-2026-003',
            'firstName': 'Rohan',
            'lastName': 'Verma',
            'email': 'rohan.verma@campus.edu',
            'programCode': 'BCA',
            'programName': 'Bachelor of Computer Applications',
            'academicYear': '2026-2027',
            'semesterNumber': 5,
            'division': 'A',
            'isActive': true,
            'createdAt': '2026-10-12T12:00:00Z',
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final result = await repository.createStudent(testRequest);

      expect(result.studentId, equals('STU-2026-003'));
      expect(result.fullName, equals('Rohan Verma'));
      expect(result.programCode, equals('BCA'));
      expect(result.isActive, isTrue);
    });

    test('Propagates ConflictException when backend returns 409 Conflict', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Conflict',
            'message': 'Student ID is already registered: STU-2026-003',
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.createStudent(testRequest),
        throwsA(predicate((e) =>
            e is ConflictException &&
            e.message.contains('Student ID is already registered'))),
      );
    });

    test('Propagates BadRequestException when backend returns 400 Bad Request', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Bad Request',
            'message': 'Validation failed for one or more fields',
          }),
          400,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.createStudent(testRequest),
        throwsA(isA<BadRequestException>()),
      );
    });

    test('getOverviewMetrics() calls GET /api/admin/overview and returns metrics', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/admin/overview'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));

        return http.Response(
          jsonEncode({
            'totalStudents': 42,
            'totalTeachers': 8,
            'activeStudents': 39,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final metrics = await repository.getOverviewMetrics();
      expect(metrics.totalStudents, equals(42));
      expect(metrics.totalTeachers, equals(8));
      expect(metrics.activeStudents, equals(39));
    });

    test('getStudents() calls GET /api/admin/students and returns student list', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.url.path, equals('/api/admin/students'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));

        return http.Response(
          jsonEncode([
            {
              'id': 701,
              'userId': 501,
              'studentId': 'STU-2026-001',
              'firstName': 'Aarav',
              'lastName': 'Sharma',
              'email': 'aarav.sharma@campus.edu',
              'programCode': 'MCA',
              'programName': 'Master of Computer Applications',
              'academicYear': '2026-2027',
              'semesterNumber': 1,
              'division': 'A',
              'isActive': true,
              'createdAt': '2026-10-12T10:00:00Z',
            }
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final students = await repository.getStudents();
      expect(students.length, equals(1));
      expect(students.first.studentId, equals('STU-2026-001'));
      expect(students.first.fullName, equals('Aarav Sharma'));
      expect(students.first.isActive, isTrue);
    });

    test('updateStudentStatus() calls PATCH /api/admin/students/{id}/status and returns updated student', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PATCH'));
        expect(request.url.path, equals('/api/admin/students/701/status'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));
        expect(request.headers['Content-Type'], equals('application/json'));

        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['isActive'], isFalse);

        return http.Response(
          jsonEncode({
            'id': 701,
            'userId': 501,
            'studentId': 'STU-2026-001',
            'firstName': 'Aarav',
            'lastName': 'Sharma',
            'email': 'aarav.sharma@campus.edu',
            'programCode': 'MCA',
            'programName': 'Master of Computer Applications',
            'academicYear': '2026-2027',
            'semesterNumber': 1,
            'division': 'A',
            'isActive': false,
            'createdAt': '2026-10-12T10:00:00Z',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final updated = await repository.updateStudentStatus(studentProfileId: 701, isActive: false);
      expect(updated.id, equals(701));
      expect(updated.studentId, equals('STU-2026-001'));
      expect(updated.isActive, isFalse);
    });

    test('updateStudentStatus() propagates NotFoundException on 404', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Not Found',
            'message': 'Student not found with ID: 999',
          }),
          404,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.updateStudentStatus(studentProfileId: 999, isActive: false),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('deleteStudent() calls DELETE /api/admin/students/{id} with Bearer token', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        expect(request.url.path, equals('/api/admin/students/701'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));

        return http.Response('', 204);
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      await expectLater(repository.deleteStudent(701), completes);
    });

    test('deleteStudent() throws ConflictException on 409 Conflict', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Conflict',
            'message': "Cannot delete student 'STU-2026-001' because academic course enrollments exist. Use account deactivation instead.",
          }),
          409,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(baseUrl: 'http://localhost:8080', client: mockClient);
      final repository = HttpAdminStudentRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      expect(
        () => repository.deleteStudent(701),
        throwsA(
          isA<ConflictException>().having(
            (e) => e.message,
            'message',
            contains('academic course enrollments exist'),
          ),
        ),
      );
    });
  });
}

