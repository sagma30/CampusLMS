import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';

class InMemoryTokenStorage implements TokenStorage {
  String? _token;

  InMemoryTokenStorage([this._token]);

  @override
  Future<String?> getToken() async => _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<void> clearToken() async => _token = null;

  @override
  Future<bool> hasToken() async => _token != null && _token!.isNotEmpty;
}

void main() {
  group('HttpAdminTeacherRepository', () {
    test('throws UnauthorizedException when no active token exists', () async {
      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(
          client: MockClient((_) async => http.Response('[]', 200)),
          baseUrl: 'http://localhost:8080',
        ),
        tokenStorage: InMemoryTokenStorage(null),
      );

      expect(() => repo.getTeachers(), throwsA(isA<UnauthorizedException>()));
    });

    test('getTeachers successfully parses teacher list and attaches Bearer token', () async {
      late http.Request capturedRequest;
      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'userId': 10,
              'employeeId': 'TCH-2026-001',
              'firstName': 'Priya',
              'lastName': 'Sharma',
              'email': 'priya.sharma@campus.edu',
              'departmentCode': 'CS',
              'departmentName': 'Computer Science',
              'qualification': 'Ph.D. in Computer Science',
              'isActive': true,
              'createdAt': '2026-03-01T10:00:00',
            }
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-test-token'),
      );

      final teachers = await repo.getTeachers();

      expect(capturedRequest.headers['Authorization'], 'Bearer admin-test-token');
      expect(capturedRequest.url.path, '/api/admin/teachers');
      expect(teachers.length, 1);
      expect(teachers.first.employeeId, 'TCH-2026-001');
      expect(teachers.first.fullName, 'Priya Sharma');
      expect(teachers.first.departmentCode, 'CS');
      expect(teachers.first.qualification, 'Ph.D. in Computer Science');
      expect(teachers.first.isActive, true);
    });

    test('getTeacher successfully fetches single faculty by ID', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/admin/teachers/1');
        return http.Response(
          jsonEncode({
            'id': 1,
            'userId': 10,
            'employeeId': 'TCH-2026-001',
            'firstName': 'Priya',
            'lastName': 'Sharma',
            'email': 'priya.sharma@campus.edu',
            'departmentCode': 'CS',
            'departmentName': 'Computer Science',
            'qualification': 'Ph.D.',
            'isActive': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      final teacher = await repo.getTeacher(1);
      expect(teacher.employeeId, 'TCH-2026-001');
      expect(teacher.fullName, 'Priya Sharma');
    });

    test('createTeacher sends POST and parses created faculty response', () async {
      late http.Request capturedRequest;
      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'id': 2,
            'userId': 20,
            'employeeId': 'TCH-2026-002',
            'firstName': 'Rajesh',
            'lastName': 'Kumar',
            'email': 'rajesh.kumar@campus.edu',
            'departmentCode': 'IT',
            'departmentName': 'Information Technology',
            'qualification': 'M.Tech',
            'isActive': true,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      final teacher = await repo.createTeacher(
        const CreateTeacherRequest(
          employeeId: 'TCH-2026-002',
          firstName: 'Rajesh',
          lastName: 'Kumar',
          email: 'rajesh.kumar@campus.edu',
          password: 'Password123!',
          departmentCode: 'IT',
          qualification: 'M.Tech',
        ),
      );

      expect(capturedRequest.method, 'POST');
      expect(capturedRequest.url.path, '/api/admin/teachers');
      expect(teacher.id, 2);
      expect(teacher.employeeId, 'TCH-2026-002');
      expect(teacher.fullName, 'Rajesh Kumar');
    });

    test('updateTeacher sends PUT with editable details', () async {
      late http.Request capturedRequest;
      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'id': 2,
            'userId': 20,
            'employeeId': 'TCH-2026-002',
            'firstName': 'Rajesh',
            'lastName': 'Verma',
            'email': 'rajesh.kumar@campus.edu',
            'departmentCode': 'CS',
            'departmentName': 'Computer Science',
            'qualification': 'Ph.D.',
            'isActive': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      final teacher = await repo.updateTeacher(
        2,
        const UpdateTeacherRequest(
          firstName: 'Rajesh',
          lastName: 'Verma',
          departmentCode: 'CS',
          qualification: 'Ph.D.',
        ),
      );

      expect(capturedRequest.method, 'PUT');
      expect(capturedRequest.url.path, '/api/admin/teachers/2');
      expect(teacher.lastName, 'Verma');
      expect(teacher.departmentCode, 'CS');
      expect(teacher.qualification, 'Ph.D.');
    });

    test('updateTeacherStatus sends PATCH with isActive payload', () async {
      late http.Request capturedRequest;
      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({
            'id': 2,
            'userId': 20,
            'employeeId': 'TCH-2026-002',
            'firstName': 'Rajesh',
            'lastName': 'Kumar',
            'email': 'rajesh.kumar@campus.edu',
            'departmentCode': 'IT',
            'departmentName': 'Information Technology',
            'qualification': 'M.Tech',
            'isActive': false,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      final teacher = await repo.updateTeacherStatus(
        teacherProfileId: 2,
        isActive: false,
      );

      expect(capturedRequest.method, 'PATCH');
      expect(capturedRequest.url.path, '/api/admin/teachers/2/status');
      final body = jsonDecode(capturedRequest.body) as Map<String, dynamic>;
      expect(body['isActive'], false);
      expect(teacher.isActive, false);
    });

    test('getDepartments sends GET and parses department list', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, '/api/admin/departments');
        return http.Response(
          jsonEncode([
            {'id': 1, 'code': 'CS', 'name': 'Computer Science'},
            {'id': 2, 'code': 'IT', 'name': 'Information Technology'},
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      final depts = await repo.getDepartments();
      expect(depts.length, 2);
      expect(depts[0].code, 'CS');
      expect(depts[0].name, 'Computer Science');
      expect(depts[1].code, 'IT');
    });

    test('rethrows ConflictException when backend returns 409', () async {
      final mockClient = MockClient((_) async => http.Response(
            jsonEncode({'message': 'Faculty member with Employee ID already exists.'}),
            409,
            headers: {'content-type': 'application/json'},
          ));

      final repo = HttpAdminTeacherRepository(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080'),
        tokenStorage: InMemoryTokenStorage('admin-token'),
      );

      expect(
        () => repo.createTeacher(
          const CreateTeacherRequest(
            employeeId: 'TCH-2026-001',
            firstName: 'Priya',
            lastName: 'Sharma',
            email: 'priya.sharma@campus.edu',
            password: 'Password123!',
            departmentCode: 'CS',
          ),
        ),
        throwsA(isA<ConflictException>()),
      );
    });
  });
}
