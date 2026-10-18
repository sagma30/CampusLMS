import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/profile/models/student_profile_model.dart';
import 'package:frontend/src/features/profile/repositories/student_profile_repository.dart';

/// Real HTTP implementation of [StudentProfileRepository] backed by Spring Boot REST API:
/// `GET /api/student/profile`.
class HttpStudentProfileRepository implements StudentProfileRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  HttpStudentProfileRepository({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? InMemoryTokenStorage();

  ApiClient get apiClient => _apiClient;
  TokenStorage get tokenStorage => _tokenStorage;

  @override
  Future<StudentProfile> getStudentProfile() async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final dynamic responseData = await _apiClient.get(
      '/student/profile',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException(
        'Server returned an unexpected student profile format.',
      );
    }

    return StudentProfile.fromJson(responseData);
  }
}
