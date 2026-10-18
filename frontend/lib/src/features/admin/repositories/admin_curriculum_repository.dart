import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';

/// Contract for administrative course curriculum management.
abstract class AdminCurriculumRepository {
  /// Retrieves curricula matching optional query filters (courseId, departmentId, status).
  Future<List<AdminCurriculumSummaryModel>> getCurricula({
    int? courseId,
    int? departmentId,
    String? status,
  });

  /// Retrieves full curriculum details including units and topics.
  Future<AdminCurriculumDetailModel> getCurriculumDetails(int id);

  /// Creates a new draft curriculum.
  Future<AdminCurriculumDetailModel> createCurriculum(CreateCurriculumRequest request);

  /// Updates draft curriculum metadata (title, overview, schemeVersion).
  Future<AdminCurriculumDetailModel> updateCurriculum({
    required int id,
    required UpdateCurriculumRequest request,
  });

  /// Deletes an unreferenced draft curriculum.
  Future<void> deleteCurriculum(int id);

  /// Publishes a draft curriculum after server-side validation.
  Future<AdminCurriculumDetailModel> publishCurriculum(int id);

  /// Creates a new draft revision from an existing published curriculum.
  Future<AdminCurriculumDetailModel> createCurriculumRevision(int id);

  /// Adds a unit to a draft curriculum.
  Future<AdminCurriculumUnitModel> addCurriculumUnit({
    required int curriculumId,
    required CreateCurriculumUnitRequest request,
  });

  /// Updates an existing curriculum unit.
  Future<AdminCurriculumUnitModel> updateCurriculumUnit({
    required int curriculumId,
    required int unitId,
    required UpdateCurriculumUnitRequest request,
  });

  /// Deletes a unit from a draft curriculum.
  Future<void> deleteCurriculumUnit({
    required int curriculumId,
    required int unitId,
  });

  /// Adds a topic to a curriculum unit.
  Future<AdminCurriculumTopicModel> addCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required CreateCurriculumTopicRequest request,
  });

  /// Updates an existing curriculum topic.
  Future<AdminCurriculumTopicModel> updateCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required int topicId,
    required UpdateCurriculumTopicRequest request,
  });

  /// Deletes a topic from a curriculum unit.
  Future<void> deleteCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required int topicId,
  });

  /// Binds a published curriculum to a compatible course offering.
  Future<AdminCourseOfferingModel> bindCurriculumToOffering({
    required int offeringId,
    required int curriculumId,
  });
}

/// Fallback curriculum repository when none is provided in isolated/test environments.
class DefaultCurriculumRepoFallback implements AdminCurriculumRepository {
  @override
  Future<List<AdminCurriculumSummaryModel>> getCurricula({
    int? courseId,
    int? departmentId,
    String? status,
  }) async => [];

  @override
  Future<AdminCurriculumDetailModel> getCurriculumDetails(int id) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumDetailModel> createCurriculum(CreateCurriculumRequest request) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumDetailModel> updateCurriculum({required int id, required UpdateCurriculumRequest request}) async => throw UnimplementedError();

  @override
  Future<void> deleteCurriculum(int id) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumDetailModel> publishCurriculum(int id) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumDetailModel> createCurriculumRevision(int id) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumUnitModel> addCurriculumUnit({required int curriculumId, required CreateCurriculumUnitRequest request}) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumUnitModel> updateCurriculumUnit({required int curriculumId, required int unitId, required UpdateCurriculumUnitRequest request}) async => throw UnimplementedError();

  @override
  Future<void> deleteCurriculumUnit({required int curriculumId, required int unitId}) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumTopicModel> addCurriculumTopic({required int curriculumId, required int unitId, required CreateCurriculumTopicRequest request}) async => throw UnimplementedError();

  @override
  Future<AdminCurriculumTopicModel> updateCurriculumTopic({required int curriculumId, required int unitId, required int topicId, required UpdateCurriculumTopicRequest request}) async => throw UnimplementedError();

  @override
  Future<void> deleteCurriculumTopic({required int curriculumId, required int unitId, required int topicId}) async => throw UnimplementedError();

  @override
  Future<AdminCourseOfferingModel> bindCurriculumToOffering({required int offeringId, required int curriculumId}) async => throw UnimplementedError();
}

/// Production HTTP implementation of [AdminCurriculumRepository] communicating with Spring Boot endpoints.
class HttpAdminCurriculumRepository implements AdminCurriculumRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpAdminCurriculumRepository({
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
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
  }

  @override
  Future<List<AdminCurriculumSummaryModel>> getCurricula({
    int? courseId,
    int? departmentId,
    String? status,
  }) async {
    final headers = await _getAuthHeaders();
    final queryParams = <String, String>{};
    if (courseId != null) queryParams['courseId'] = courseId.toString();
    if (departmentId != null) queryParams['departmentId'] = departmentId.toString();
    if (status != null && status.isNotEmpty) queryParams['status'] = status;

    final uri = Uri(
      path: '/api/curriculum',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final response = await apiClient.get(
      uri.toString(),
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminCurriculumSummaryModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of curricula from /api/curriculum',
    );
  }

  @override
  Future<AdminCurriculumDetailModel> getCurriculumDetails(int id) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/curriculum/$id',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumDetailModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected curriculum detail JSON from /api/curriculum/$id',
    );
  }

  @override
  Future<AdminCurriculumDetailModel> createCurriculum(CreateCurriculumRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/curriculum',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumDetailModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Expected curriculum detail JSON from POST /api/curriculum',
    );
  }

  @override
  Future<AdminCurriculumDetailModel> updateCurriculum({
    required int id,
    required UpdateCurriculumRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/curriculum/$id',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumDetailModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected curriculum detail JSON from PUT /api/curriculum/$id',
    );
  }

  @override
  Future<void> deleteCurriculum(int id) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/curriculum/$id',
      headers: headers,
    );
  }

  @override
  Future<AdminCurriculumDetailModel> publishCurriculum(int id) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/curriculum/$id/publish',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumDetailModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected curriculum detail JSON from POST /api/curriculum/$id/publish',
    );
  }

  @override
  Future<AdminCurriculumDetailModel> createCurriculumRevision(int id) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/curriculum/$id/revisions',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumDetailModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected curriculum detail JSON from POST /api/curriculum/$id/revisions',
    );
  }

  @override
  Future<AdminCurriculumUnitModel> addCurriculumUnit({
    required int curriculumId,
    required CreateCurriculumUnitRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/curriculum/$curriculumId/units',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumUnitModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected unit response JSON from POST /api/curriculum/$curriculumId/units',
    );
  }

  @override
  Future<AdminCurriculumUnitModel> updateCurriculumUnit({
    required int curriculumId,
    required int unitId,
    required UpdateCurriculumUnitRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/curriculum/$curriculumId/units/$unitId',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumUnitModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected unit response JSON from PUT /api/curriculum/$curriculumId/units/$unitId',
    );
  }

  @override
  Future<void> deleteCurriculumUnit({
    required int curriculumId,
    required int unitId,
  }) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/curriculum/$curriculumId/units/$unitId',
      headers: headers,
    );
  }

  @override
  Future<AdminCurriculumTopicModel> addCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required CreateCurriculumTopicRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/curriculum/$curriculumId/units/$unitId/topics',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumTopicModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected topic response JSON from POST /api/curriculum/$curriculumId/units/$unitId/topics',
    );
  }

  @override
  Future<AdminCurriculumTopicModel> updateCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required int topicId,
    required UpdateCurriculumTopicRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/curriculum/$curriculumId/units/$unitId/topics/$topicId',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCurriculumTopicModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected topic response JSON from PUT /api/curriculum/$curriculumId/units/$unitId/topics/$topicId',
    );
  }

  @override
  Future<void> deleteCurriculumTopic({
    required int curriculumId,
    required int unitId,
    required int topicId,
  }) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/curriculum/$curriculumId/units/$unitId/topics/$topicId',
      headers: headers,
    );
  }

  @override
  Future<AdminCourseOfferingModel> bindCurriculumToOffering({
    required int offeringId,
    required int curriculumId,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/curriculum/offerings/$offeringId/bind',
      headers: headers,
      body: BindCurriculumOfferingRequest(curriculumId: curriculumId).toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCourseOfferingModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Expected course offering response JSON from PUT /api/curriculum/offerings/$offeringId/bind',
    );
  }
}
