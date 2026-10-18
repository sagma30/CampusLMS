import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_curriculum_repository.dart';

/// Contract for administrative academic structure queries and management.
abstract class AdminAcademicStructureRepository {
  /// Retrieves the catalog of all registered academic departments.
  Future<List<AdminDepartmentModel>> getDepartments();

  /// Retrieves the catalog of all registered academic programs.
  Future<List<AdminProgramModel>> getPrograms();

  /// Creates a new academic program.
  Future<AdminProgramModel> createProgram(CreateProgramRequest request);

  /// Updates an existing academic program.
  Future<AdminProgramModel> updateProgram({
    required int programId,
    required UpdateProgramRequest request,
  });

  /// Deletes an unreferenced academic program.
  Future<void> deleteProgram(int programId);

  /// Retrieves the catalog of all registered academic years.
  Future<List<AdminAcademicYearModel>> getAcademicYears();

  /// Creates a new academic year.
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request);

  /// Sets an academic year as the current academic year.
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id);

  /// Retrieves the catalog of all registered academic terms.
  Future<List<AdminAcademicTermModel>> getAcademicTerms();

  /// Creates a new academic term.
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request);

  /// Updates the active status of an academic term (activation or archival).
  Future<AdminAcademicTermModel> updateTermStatus({
    required int termId,
    required bool isActive,
  });

  /// Retrieves the catalog of all registered courses.
  Future<List<AdminCourseModel>> getCourses();

  /// Creates a new academic course.
  Future<AdminCourseModel> createCourse(CreateCourseRequest request);

  /// Updates an existing academic course.
  Future<AdminCourseModel> updateCourse({
    required int courseId,
    required UpdateCourseRequest request,
  });

  /// Deletes an unreferenced academic course.
  Future<void> deleteCourse(int courseId);

  /// Retrieves course offerings with optional filtering by termId and/or courseId.
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId});

  /// Creates a new course offering linking a course to an academic term.
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request);

  /// Deletes an unreferenced course offering.
  Future<void> deleteCourseOffering(int offeringId);

  /// Retrieves faculty teachers assigned to a course offering.
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId);

  /// Assigns a faculty member to a course offering.
  Future<CourseTeacherModel> assignTeacherToOffering({
    required int offeringId,
    required AssignTeacherRequest request,
  });

  /// Replaces an existing faculty teacher in a course offering with another teacher.
  Future<CourseTeacherModel> replaceTeacherInOffering({
    required int offeringId,
    required int teacherProfileId,
    required ReplaceTeacherRequest request,
  });

  /// Updates primary teacher status for a faculty member in a course offering.
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({
    required int offeringId,
    required int teacherProfileId,
    required bool isPrimary,
  });

  /// Removes a faculty member from a course offering if no historical sessions or attendance exist.
  Future<void> removeTeacherFromOffering({
    required int offeringId,
    required int teacherProfileId,
  });

  /// Retrieves all course offerings assigned to an individual faculty member.
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId);

  /// Retrieves enrollments for a specific course offering.
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId);

  /// Enrolls a student in a course offering.
  Future<AdminEnrollmentModel> enrollStudentInOffering({
    required int offeringId,
    required EnrollStudentRequest request,
  });

  /// Removes an enrollment from a course offering if no historical records exist.
  Future<void> removeEnrollmentFromOffering({
    required int offeringId,
    required int studentProfileId,
  });

  /// Retrieves all course offerings in which an individual student is enrolled.
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId);

  /// Retrieves enrollments with optional filtering.
  Future<List<AdminEnrollmentModel>> getEnrollments({int? offeringId, int? studentProfileId});

  /// Enrolls a student via general endpoint.
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request);

  /// Removes an enrollment by its direct ID.
  Future<void> removeEnrollmentById(int enrollmentId);
}

/// Production HTTP implementation of [AdminAcademicStructureRepository] communicating with Spring Boot endpoints.
class HttpAdminAcademicStructureRepository implements AdminAcademicStructureRepository, AdminCurriculumRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpAdminAcademicStructureRepository({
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
  Future<List<AdminDepartmentModel>> getDepartments() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/departments',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminDepartmentModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of departments from /api/admin/academic-structure/departments',
    );
  }

  @override
  Future<List<AdminProgramModel>> getPrograms() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/programs',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminProgramModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of programs from /api/admin/academic-structure/programs',
    );
  }

  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/programs',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminProgramModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when creating program',
    );
  }

  @override
  Future<AdminProgramModel> updateProgram({
    required int programId,
    required UpdateProgramRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/academic-structure/programs/$programId',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminProgramModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when updating program $programId',
    );
  }

  @override
  Future<void> deleteProgram(int programId) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/programs/$programId',
      headers: headers,
    );
  }

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/academic-years',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminAcademicYearModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of academic years from /api/admin/academic-structure/academic-years',
    );
  }

  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/academic-years',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminAcademicYearModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when creating academic year',
    );
  }

  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/academic-structure/academic-years/$id/current',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AdminAcademicYearModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when setting current academic year $id',
    );
  }

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/terms',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminAcademicTermModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of academic terms from /api/admin/academic-structure/terms',
    );
  }

  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/terms',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminAcademicTermModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when creating academic term',
    );
  }

  @override
  Future<AdminAcademicTermModel> updateTermStatus({
    required int termId,
    required bool isActive,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/academic-structure/terms/$termId/status',
      headers: headers,
      body: {'isActive': isActive},
    );

    if (response is Map<String, dynamic>) {
      return AdminAcademicTermModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when updating status for academic term $termId',
    );
  }

  @override
  Future<List<AdminCourseModel>> getCourses() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/courses',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminCourseModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of courses from /api/admin/academic-structure/courses',
    );
  }

  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/courses',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCourseModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when creating course',
    );
  }

  @override
  Future<AdminCourseModel> updateCourse({
    required int courseId,
    required UpdateCourseRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/academic-structure/courses/$courseId',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCourseModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when updating course $courseId',
    );
  }

  @override
  Future<void> deleteCourse(int courseId) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/courses/$courseId',
      headers: headers,
    );
  }

  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async {
    final headers = await _getAuthHeaders();
    final queryParams = <String, String>{};
    if (termId != null) queryParams['termId'] = termId.toString();
    if (courseId != null) queryParams['courseId'] = courseId.toString();

    final uri = Uri(
      path: '/api/admin/academic-structure/offerings',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final response = await apiClient.get(
      uri.toString(),
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminCourseOfferingModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of course offerings from /api/admin/academic-structure/offerings',
    );
  }

  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/offerings',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminCourseOfferingModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when creating course offering',
    );
  }

  @override
  Future<void> deleteCourseOffering(int offeringId) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/offerings/$offeringId',
      headers: headers,
    );
  }

  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/offerings/$offeringId/teachers',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => CourseTeacherModel.fromJson(json))
          .toList();
    }
    throw MalformedResponseException(
      'Expected a list of assigned teachers from /api/admin/academic-structure/offerings/$offeringId/teachers',
    );
  }

  @override
  Future<CourseTeacherModel> assignTeacherToOffering({
    required int offeringId,
    required AssignTeacherRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/offerings/$offeringId/teachers',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return CourseTeacherModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when assigning teacher to offering $offeringId',
    );
  }

  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({
    required int offeringId,
    required int teacherProfileId,
    required ReplaceTeacherRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.put(
      '/api/admin/academic-structure/offerings/$offeringId/teachers/$teacherProfileId/replace',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return CourseTeacherModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when replacing teacher $teacherProfileId in offering $offeringId',
    );
  }

  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({
    required int offeringId,
    required int teacherProfileId,
    required bool isPrimary,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.patch(
      '/api/admin/academic-structure/offerings/$offeringId/teachers/$teacherProfileId',
      headers: headers,
      body: {'isPrimary': isPrimary},
    );

    if (response is Map<String, dynamic>) {
      return CourseTeacherModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when updating teacher primary status for offering $offeringId',
    );
  }

  @override
  Future<void> removeTeacherFromOffering({
    required int offeringId,
    required int teacherProfileId,
  }) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/offerings/$offeringId/teachers/$teacherProfileId',
      headers: headers,
    );
  }

  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/teachers/$teacherProfileId/offerings',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => CourseTeacherModel.fromJson(json))
          .toList();
    }
    throw MalformedResponseException(
      'Expected a list of course offerings from /api/admin/academic-structure/teachers/$teacherProfileId/offerings',
    );
  }

  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/offerings/$offeringId/enrollments',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminEnrollmentModel.fromJson(json))
          .toList();
    }
    throw MalformedResponseException(
      'Expected a list of enrollments from /api/admin/academic-structure/offerings/$offeringId/enrollments',
    );
  }

  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({
    required int offeringId,
    required EnrollStudentRequest request,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/offerings/$offeringId/enrollments',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminEnrollmentModel.fromJson(response);
    }
    throw MalformedResponseException(
      'Malformed response received when enrolling student into offering $offeringId',
    );
  }

  @override
  Future<void> removeEnrollmentFromOffering({
    required int offeringId,
    required int studentProfileId,
  }) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/offerings/$offeringId/enrollments/$studentProfileId',
      headers: headers,
    );
  }

  @override
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/admin/academic-structure/students/$studentProfileId/enrollments',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminEnrollmentModel.fromJson(json))
          .toList();
    }
    throw MalformedResponseException(
      'Expected a list of enrollments from /api/admin/academic-structure/students/$studentProfileId/enrollments',
    );
  }

  @override
  Future<List<AdminEnrollmentModel>> getEnrollments({int? offeringId, int? studentProfileId}) async {
    final headers = await _getAuthHeaders();
    final queryParams = <String, String>{};
    if (offeringId != null) queryParams['offeringId'] = offeringId.toString();
    if (studentProfileId != null) queryParams['studentProfileId'] = studentProfileId.toString();

    final uri = Uri(
      path: '/api/admin/academic-structure/enrollments',
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );

    final response = await apiClient.get(
      uri.toString(),
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((json) => AdminEnrollmentModel.fromJson(json))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of enrollments from /api/admin/academic-structure/enrollments',
    );
  }

  @override
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.post(
      '/api/admin/academic-structure/enrollments',
      headers: headers,
      body: request.toJson(),
    );

    if (response is Map<String, dynamic>) {
      return AdminEnrollmentModel.fromJson(response);
    }
    throw const MalformedResponseException(
      'Malformed response received when enrolling student',
    );
  }

  @override
  Future<void> removeEnrollmentById(int enrollmentId) async {
    final headers = await _getAuthHeaders();
    await apiClient.delete(
      '/api/admin/academic-structure/enrollments/$enrollmentId',
      headers: headers,
    );
  }

  // =========================================================================
  // CURRICULUM MANAGEMENT
  // =========================================================================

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
