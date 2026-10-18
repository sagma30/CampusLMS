import 'dart:async';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';

/// Real HTTP implementation of [CoursesRepository] backed by Spring Boot REST APIs:
/// - `GET /api/student/courses`
/// - `GET /api/student/courses/{offeringId}`
///
/// Strictly enforces:
/// - Bearer token authorization from secure [TokenStorage].
/// - Authenticated student identity resolved on server via JWT principal.
/// - Defensive validation of API responses and standard error handling without silent mock fallbacks.
/// - Authoritative records (`isDemonstrationData = false`).
class HttpCoursesRepository implements CoursesRepository {
  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  HttpCoursesRepository({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
  })  : _apiClient = apiClient ?? ApiClient(),
        _tokenStorage = tokenStorage ?? InMemoryTokenStorage();

  ApiClient get apiClient => _apiClient;
  TokenStorage get tokenStorage => _tokenStorage;

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final dynamic responseData = await _apiClient.get(
      '/student/courses',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! List) {
      throw const MalformedResponseException(
        'Server returned an unexpected enrolled courses format.',
      );
    }

    final List<CourseEnrollment> courses = [];
    for (final item in responseData) {
      if (item is! Map<String, dynamic>) {
        throw const MalformedResponseException(
          'Encountered non-object item in course list response.',
        );
      }
      courses.add(CourseEnrollment.fromJson(item));
    }

    return courses;
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    final token = await _tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException(
        'No authentication token found. Please sign in again.',
      );
    }

    final dynamic responseData = await _apiClient.get(
      '/student/courses/$courseOfferingId',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (responseData is! Map<String, dynamic>) {
      throw const MalformedResponseException(
        'Server returned an unexpected course detail format.',
      );
    }

    return CourseDetail.fromJson(responseData);
  }
}
