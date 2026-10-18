import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';

/// Contract for administrative student provisioning and management operations.
abstract class AdminStudentRepository {
  /// Provisions a new student account and academic profile in the system.
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request);

  /// Retrieves system-wide overview metrics for the Admin dashboard.
  Future<AdminOverviewMetrics> getOverviewMetrics();

  /// Retrieves the directory of all registered students.
  Future<List<CreatedStudentResponse>> getStudents();

  /// Updates the active status of an individual student's account.
  Future<CreatedStudentResponse> updateStudentStatus({
    required int studentProfileId,
    required bool isActive,
  });

  /// Permanently deletes an eligible student account and profile if no protected records exist.
  Future<void> deleteStudent(int studentProfileId);
}

/// Production implementation of [AdminStudentRepository] communicating with Spring Boot admin APIs.
class HttpAdminStudentRepository implements AdminStudentRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpAdminStudentRepository({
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
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/students',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return CreatedStudentResponse.fromJson(response);
    }
    throw const MalformedResponseException('Expected a student response object from /api/admin/students');
  }

  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/overview',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminOverviewMetrics.fromJson(response);
    }
    throw const MalformedResponseException('Expected an overview metrics object from /api/admin/overview');
  }

  @override
  Future<List<CreatedStudentResponse>> getStudents() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/students',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => CreatedStudentResponse.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException('Expected a list of students from /api/admin/students');
  }

  @override
  Future<CreatedStudentResponse> updateStudentStatus({
    required int studentProfileId,
    required bool isActive,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.patch(
      '/api/admin/students/$studentProfileId/status',
      headers: headers,
      body: {'isActive': isActive},
    );

    if (response is Map<String, dynamic>) {
      return CreatedStudentResponse.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected a student response object from /api/admin/students/$studentProfileId/status',
    );
  }

  @override
  Future<void> deleteStudent(int studentProfileId) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/students/$studentProfileId',
      headers: headers,
    );
  }
}
