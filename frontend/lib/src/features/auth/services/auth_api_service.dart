import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/auth/models/auth_models.dart';

/// Authentication API Service responsible for login, session resolution, and logout.
class AuthApiService {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  AuthApiService({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? InMemoryTokenStorage();

  TokenStorage get tokenStorage => _tokenStorage;
  ApiClient get apiClient => _apiClient;

  /// Authenticates with user identifier (student ID or email) and password.
  /// 
  /// Upon successful response (HTTP 200), securely stores the JWT and returns
  /// the parsed [LoginResponseModel].
  Future<LoginResponseModel> login({
    required String identifier,
    required String password,
  }) async {
    final dynamic responseData = await _apiClient.post(
      '/auth/login',
      body: {
        'identifier': identifier,
        'password': password,
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException('Server returned an unexpected response format');
    }

    final LoginResponseModel loginResponse = LoginResponseModel.fromJson(responseData);

    // Save token to secure token storage
    await _tokenStorage.saveToken(loginResponse.token);

    return loginResponse;
  }

  /// Retrieves the current authenticated user's profile from GET /api/auth/me.
  Future<CurrentUserModel> getCurrentUser() async {
    final String? token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const InvalidCredentialsException('No authentication token found. Please sign in again.');
    }

    final dynamic responseData = await _apiClient.get(
      '/auth/me',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException('Server returned an unexpected user response');
    }

    return CurrentUserModel.fromJson(responseData);
  }

  /// Clears the authenticated session.
  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}
