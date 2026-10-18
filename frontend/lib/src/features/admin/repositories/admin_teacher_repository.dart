import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';

/// Contract for administrative faculty (teacher) management operations.
abstract class AdminTeacherRepository {
  /// Retrieves the directory of all faculty members.
  Future<List<AdminTeacherResponse>> getTeachers();

  /// Retrieves details for an individual faculty member by their profile ID.
  Future<AdminTeacherResponse> getTeacher(int id);

  /// Provisions a new faculty account in the system.
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request);

  /// Updates editable details for an existing faculty member.
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request);

  /// Updates the active status of an individual faculty member's account.
  Future<AdminTeacherResponse> updateTeacherStatus({
    required int teacherProfileId,
    required bool isActive,
  });

  /// Retrieves the list of available departments for faculty assignment.
  Future<List<DepartmentItem>> getDepartments();
}

/// Production implementation of [AdminTeacherRepository] communicating with Spring Boot admin APIs.
class HttpAdminTeacherRepository implements AdminTeacherRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpAdminTeacherRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  Future<Map<String, String>> _getAuthHeaders() async {
    final String? token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('No active authentication session. Please sign in as Administrator.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  @override
  Future<List<AdminTeacherResponse>> getTeachers() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/teachers',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminTeacherResponse.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException('Expected a list of teachers from /api/admin/teachers');
  }

  @override
  Future<AdminTeacherResponse> getTeacher(int id) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/teachers/$id',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminTeacherResponse.fromJson(response);
    }
    throw MalformedResponseException('Expected a teacher object from /api/admin/teachers/$id');
  }

  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/teachers',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminTeacherResponse.fromJson(response);
    }
    throw const MalformedResponseException('Expected a teacher object from /api/admin/teachers');
  }

  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/teachers/$id',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminTeacherResponse.fromJson(response);
    }
    throw MalformedResponseException('Expected a teacher object from /api/admin/teachers/$id');
  }

  @override
  Future<AdminTeacherResponse> updateTeacherStatus({
    required int teacherProfileId,
    required bool isActive,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.patch(
      '/api/admin/teachers/$teacherProfileId/status',
      headers: headers,
      body: {'isActive': isActive},
    );

    if (response is Map<String, dynamic>) {
      return AdminTeacherResponse.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected a teacher response object from /api/admin/teachers/$teacherProfileId/status',
    );
  }

  @override
  Future<List<DepartmentItem>> getDepartments() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/departments',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => DepartmentItem.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException('Expected a list of departments from /api/admin/departments');
  }
}
