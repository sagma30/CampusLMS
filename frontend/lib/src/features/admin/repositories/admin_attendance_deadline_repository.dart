import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/attendance_deadline_models.dart';

/// Contract for administrative attendance deadline extensions.
abstract class AdminAttendanceDeadlineRepository {
  /// Retrieves lecture sessions along with their deadline and extension status.
  Future<List<LectureSessionExtensionStatusModel>> getSessionsWithExtensionStatus();

  /// Retrieves extension status for a single lecture session.
  Future<LectureSessionExtensionStatusModel> getSessionExtensionStatus(int sessionId);

  /// Grants an administrative attendance deadline extension for a lecture session.
  Future<AttendanceExtensionModel> grantExtension({
    required int sessionId,
    required GrantAttendanceExtensionRequest request,
  });
}

class HttpAdminAttendanceDeadlineRepository implements AdminAttendanceDeadlineRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpAdminAttendanceDeadlineRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('Authentication token not found');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  @override
  Future<List<LectureSessionExtensionStatusModel>> getSessionsWithExtensionStatus() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/attendance/deadline-extensions/sessions',
      headers: headers,
    );

    if (response is List) {
      return response
          .map((item) => LectureSessionExtensionStatusModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw const MalformedResponseException('Malformed list response received for lecture sessions');
  }

  @override
  Future<LectureSessionExtensionStatusModel> getSessionExtensionStatus(int sessionId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/attendance/deadline-extensions/sessions/$sessionId',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return LectureSessionExtensionStatusModel.fromJson(response);
    }
    throw MalformedResponseException('Malformed response received for session $sessionId');
  }

  @override
  Future<AttendanceExtensionModel> grantExtension({
    required int sessionId,
    required GrantAttendanceExtensionRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/attendance/deadline-extensions/sessions/$sessionId',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AttendanceExtensionModel.fromJson(response);
    }
    throw MalformedResponseException('Malformed response received when granting extension for session $sessionId');
  }
}

