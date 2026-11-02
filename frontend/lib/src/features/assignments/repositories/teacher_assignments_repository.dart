import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';

/// Contract for teacher assignment and course offering operations.
abstract class TeacherAssignmentsRepository {
  /// Retrieves the authorized course offerings for the authenticated teacher.
  Future<List<TeacherCourseOfferingItem>> getAssignedCourses();

  /// Retrieves the assignment summaries for a specific course offering.
  Future<List<TeacherAssignmentSummaryItem>> getCourseAssignments(int courseOfferingId);

  /// Creates a new assignment for a course offering.
  Future<TeacherAssignmentDetailItem> createAssignment({
    required int courseOfferingId,
    required CreateAssignmentPayload payload,
  });

  /// Retrieves the student submission roster for a specific assignment.
  /// GET /api/teacher/assignments/{assignmentId}/submissions
  Future<List<TeacherSubmissionRosterItem>> getAssignmentSubmissions(int assignmentId);

  /// Retrieves status metrics breakdown for an assignment.
  /// GET /api/teacher/assignments/{assignmentId}/status-breakdown
  Future<AssignmentStatusBreakdown> getAssignmentStatusBreakdown(int assignmentId);

  /// Retrieves the detailed submission of an individual student.
  /// GET /api/teacher/assignments/{assignmentId}/submissions/{studentProfileId}
  Future<TeacherStudentSubmissionDetail> getStudentSubmissionDetail({
    required int assignmentId,
    required int studentProfileId,
  });

  /// Evaluates/reviews a student's submission by setting marks and feedback.
  /// PUT /api/teacher/assignments/{assignmentId}/submissions/{studentProfileId}/review
  Future<void> reviewSubmission({
    required int assignmentId,
    required int studentProfileId,
    required ReviewSubmissionPayload payload,
  });

  /// Downloads an assignment's reference specification attachment.
  /// GET /api/teacher/assignments/{assignmentId}/reference-file
  Future<DownloadedBinaryFile> downloadReferenceFile(int assignmentId);

  /// Downloads a student's submitted file for an assignment.
  /// GET /api/teacher/assignments/submissions/{submissionId}/file
  Future<DownloadedBinaryFile> downloadSubmissionFile(int submissionId);
}

/// Production implementation of [TeacherAssignmentsRepository] backed by Spring Boot APIs:
/// - GET /api/teacher/courses
/// - GET /api/teacher/courses/{offeringId}/assignments
class HttpTeacherAssignmentsRepository implements TeacherAssignmentsRepository {
  final ApiClient apiClient;
  final TokenStorage tokenStorage;

  const HttpTeacherAssignmentsRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  Future<Map<String, String>> _getAuthHeaders() async {
    final String? token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('No active authentication session. Please sign in.');
    }
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  @override
  Future<List<TeacherCourseOfferingItem>> getAssignedCourses() async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/courses',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherCourseOfferingItem.fromJson(item))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of course offerings from /api/teacher/courses',
    );
  }

  @override
  Future<List<TeacherAssignmentSummaryItem>> getCourseAssignments(int courseOfferingId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/courses/$courseOfferingId/assignments',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherAssignmentSummaryItem.fromJson(item))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of assignment summaries from /api/teacher/courses/{offeringId}/assignments',
    );
  }

  @override
  Future<TeacherAssignmentDetailItem> createAssignment({
    required int courseOfferingId,
    required CreateAssignmentPayload payload,
  }) async {
    final headers = await _getAuthHeaders();
    final requestBody = payload.toJson();

    dynamic response;
    if (payload.referenceFile != null) {
      final file = payload.referenceFile!;
      final parts = <http.MultipartFile>[
        http.MultipartFile.fromString(
          'request',
          jsonEncode(requestBody),
          contentType: MediaType('application', 'json'),
        ),
        http.MultipartFile.fromBytes(
          'referenceFile',
          file.resolvedBytes,
          filename: file.name,
          contentType: MediaType.parse(
            file.mimeType.contains('/')
                ? file.mimeType
                : 'application/octet-stream',
          ),
        ),
      ];

      response = await apiClient.sendMultipart(
        '/api/teacher/courses/$courseOfferingId/assignments',
        method: 'POST',
        files: parts,
        headers: headers,
      );
    } else {
      response = await apiClient.post(
        '/api/teacher/courses/$courseOfferingId/assignments',
        body: requestBody,
        headers: headers,
      );
    }

    if (response is Map<String, dynamic>) {
      return TeacherAssignmentDetailItem.fromJson(response);
    }
    throw const MalformedResponseException(
      'Expected an assignment detail object from POST /api/teacher/courses/{offeringId}/assignments',
    );
  }

  @override
  Future<List<TeacherSubmissionRosterItem>> getAssignmentSubmissions(int assignmentId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/assignments/$assignmentId/submissions',
      headers: headers,
    );

    if (response is List) {
      return response
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherSubmissionRosterItem.fromJson(item))
          .toList();
    }
    throw const MalformedResponseException(
      'Expected a list of submission roster items from GET /api/teacher/assignments/{assignmentId}/submissions',
    );
  }

  @override
  Future<AssignmentStatusBreakdown> getAssignmentStatusBreakdown(int assignmentId) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/assignments/$assignmentId/status-breakdown',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return AssignmentStatusBreakdown.fromJson(response);
    }
    throw const MalformedResponseException(
      'Expected an assignment status breakdown object from GET /api/teacher/assignments/{assignmentId}/status-breakdown',
    );
  }

  @override
  Future<TeacherStudentSubmissionDetail> getStudentSubmissionDetail({
    required int assignmentId,
    required int studentProfileId,
  }) async {
    final headers = await _getAuthHeaders();
    final response = await apiClient.get(
      '/api/teacher/assignments/$assignmentId/submissions/$studentProfileId',
      headers: headers,
    );

    if (response is Map<String, dynamic>) {
      return TeacherStudentSubmissionDetail.fromJson(response);
    }
    throw const MalformedResponseException(
      'Expected a student submission detail object from GET /api/teacher/assignments/{assignmentId}/submissions/{studentProfileId}',
    );
  }

  @override
  Future<void> reviewSubmission({
    required int assignmentId,
    required int studentProfileId,
    required ReviewSubmissionPayload payload,
  }) async {
    final headers = await _getAuthHeaders();
    await apiClient.put(
      '/api/teacher/assignments/$assignmentId/submissions/$studentProfileId/review',
      body: payload.toJson(),
      headers: headers,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile(int assignmentId) async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('No active authentication session. Please sign in.');
    }
    return await apiClient.getBinary(
      '/api/teacher/assignments/$assignmentId/reference-file',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile(int submissionId) async {
    final token = await tokenStorage.getToken();
    if (token == null || token.isEmpty) {
      throw const UnauthorizedException('No active authentication session. Please sign in.');
    }
    return await apiClient.getBinary(
      '/api/teacher/assignments/submissions/$submissionId/file',
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
  }
}

/// Mock implementation of [TeacherAssignmentsRepository] for offline preview and testing.
class MockTeacherAssignmentsRepository implements TeacherAssignmentsRepository {
  final List<TeacherCourseOfferingItem>? customCourses;
  final Map<int, List<TeacherAssignmentSummaryItem>>? customAssignmentsByOfferingId;
  final List<TeacherAssignmentDetailItem>? createdAssignments;
  final Map<int, List<TeacherSubmissionRosterItem>>? customRosters;
  final Map<int, AssignmentStatusBreakdown>? customBreakdowns;
  final Map<String, TeacherStudentSubmissionDetail>? customSubmissionDetails;
  final Map<String, ReviewSubmissionPayload>? reviewedSubmissionsLog;
  final bool shouldSimulateError;
  final String simulatedErrorMessage;
  final Duration simulatedDelay;

  const MockTeacherAssignmentsRepository({
    this.customCourses,
    this.customAssignmentsByOfferingId,
    this.createdAssignments,
    this.customRosters,
    this.customBreakdowns,
    this.customSubmissionDetails,
    this.reviewedSubmissionsLog,
    this.shouldSimulateError = false,
    this.simulatedErrorMessage = 'Unable to connect to server. Please try again.',
    this.simulatedDelay = Duration.zero,
  });

  static final List<TeacherCourseOfferingItem> defaultMockCourses = [
    const TeacherCourseOfferingItem(
      courseOfferingId: 1,
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      termName: 'Fall 2026',
      programName: 'B.Tech Computer Science',
      enrolledCount: 42,
      isPrimary: true,
    ),
    const TeacherCourseOfferingItem(
      courseOfferingId: 2,
      courseCode: 'CS305',
      courseTitle: 'Web Technologies & Mobile Systems',
      termName: 'Fall 2026',
      programName: 'B.Tech Computer Science',
      enrolledCount: 38,
      isPrimary: false,
    ),
  ];

  static final Map<int, List<TeacherAssignmentSummaryItem>> defaultMockAssignments = {
    1: [
      TeacherAssignmentSummaryItem(
        id: 101,
        courseOfferingId: 1,
        courseCode: 'CS301',
        courseTitle: 'Database Management Systems',
        unitNumber: 1,
        unitTitle: 'Relational Model',
        title: 'Assignment 1: ER Modeling & Normalization',
        description:
            'Construct a full 3NF normalized schema from the provided enterprise scenario specifications.',
        deadline: DateTime.now().add(const Duration(days: 7)),
        maxScore: 100.0,
        status: 'ACTIVE',
        enrolledCount: 42,
        submittedCount: 35,
        pendingCount: 7,
        completionPercentage: 83,
        hasReferenceFile: true,
        referenceFileName: 'normalization_problem_spec.pdf',
      ),
      TeacherAssignmentSummaryItem(
        id: 102,
        courseOfferingId: 1,
        courseCode: 'CS301',
        courseTitle: 'Database Management Systems',
        unitNumber: 2,
        unitTitle: 'SQL & Transactions',
        title: 'Assignment 2: Complex Queries & Index Tuning',
        description:
            'Write optimized analytical SQL queries and analyze EXPLAIN query plans on PostgreSQL tables.',
        deadline: DateTime.now().subtract(const Duration(days: 3)),
        maxScore: 50.0,
        status: 'CLOSED',
        enrolledCount: 42,
        submittedCount: 40,
        pendingCount: 2,
        completionPercentage: 95,
        hasReferenceFile: false,
      ),
    ],
    2: [
      TeacherAssignmentSummaryItem(
        id: 201,
        courseOfferingId: 2,
        courseCode: 'CS305',
        courseTitle: 'Web Technologies & Mobile Systems',
        unitNumber: 1,
        unitTitle: 'Flutter Architecture',
        title: 'Lab Milestone 1: Responsive Widget Layout',
        description:
            'Build responsive UI screens matching Figma design specifications for student navigation.',
        deadline: DateTime.now().add(const Duration(days: 12)),
        maxScore: 100.0,
        status: 'ACTIVE',
        enrolledCount: 38,
        submittedCount: 18,
        pendingCount: 20,
        completionPercentage: 47,
        hasReferenceFile: false,
      ),
    ],
  };

  static final Map<int, List<TeacherSubmissionRosterItem>> defaultMockRosters = {
    101: [
      TeacherSubmissionRosterItem(
        studentProfileId: 1,
        studentId: 'CS-2023-001',
        firstName: 'Aarav',
        lastName: 'Sharma',
        fullName: 'Aarav Sharma',
        rollNumber: 'A-01',
        submissionId: 501,
        submissionStatus: 'SUBMITTED',
        submittedAt: DateTime.now().subtract(const Duration(days: 2)),
        isLate: false,
        fileName: 'er_model_diagram_v1.pdf',
        fileSizeBytes: 1850000,
        mimeType: 'application/pdf',
        version: 1,
        isReviewed: true,
        score: 92.0,
      ),
      TeacherSubmissionRosterItem(
        studentProfileId: 2,
        studentId: 'CS-2023-014',
        firstName: 'Priya',
        lastName: 'Patel',
        fullName: 'Priya Patel',
        rollNumber: 'A-14',
        submissionId: 502,
        submissionStatus: 'SUBMITTED',
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
        isLate: false,
        fileName: 'er_normalization_solution.docx',
        fileSizeBytes: 2450000,
        mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        version: 1,
        isReviewed: false,
        score: null,
      ),
      TeacherSubmissionRosterItem(
        studentProfileId: 3,
        studentId: 'CS-2023-022',
        firstName: 'Rohan',
        lastName: 'Verma',
        fullName: 'Rohan Verma',
        rollNumber: 'A-22',
        submissionId: 503,
        submissionStatus: 'SUBMITTED',
        submittedAt: DateTime.now().subtract(const Duration(hours: 4)),
        isLate: true,
        fileName: 'rohan_db_schema.pdf',
        fileSizeBytes: 3100000,
        mimeType: 'application/pdf',
        version: 1,
        isReviewed: false,
        score: null,
      ),
      const TeacherSubmissionRosterItem(
        studentProfileId: 4,
        studentId: 'CS-2023-035',
        firstName: 'Ananya',
        lastName: 'Iyer',
        fullName: 'Ananya Iyer',
        rollNumber: 'A-35',
        submissionId: null,
        submissionStatus: 'PENDING',
        submittedAt: null,
        isLate: false,
        fileName: null,
        fileSizeBytes: null,
        mimeType: null,
        version: null,
        isReviewed: false,
        score: null,
      ),
      const TeacherSubmissionRosterItem(
        studentProfileId: 5,
        studentId: 'CS-2023-042',
        firstName: 'Vikram',
        lastName: 'Singh',
        fullName: 'Vikram Singh',
        rollNumber: 'A-42',
        submissionId: null,
        submissionStatus: 'PENDING',
        submittedAt: null,
        isLate: false,
        fileName: null,
        fileSizeBytes: null,
        mimeType: null,
        version: null,
        isReviewed: false,
        score: null,
      ),
    ],
  };

  static final Map<int, AssignmentStatusBreakdown> defaultMockBreakdowns = {
    101: AssignmentStatusBreakdown(
      assignmentId: 101,
      assignmentTitle: 'Assignment 1: ER Modeling & Normalization',
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      termBatchLabel: 'Fall 2026 • Division A',
      totalEnrolled: 42,
      submittedCount: 35,
      pendingCount: 7,
      reviewedCount: 12,
      submissionPercentage: 83,
      onTimeRatePercentage: 94,
      deadline: DateTime.now().add(const Duration(days: 7)),
    ),
  };

  static final Map<String, TeacherStudentSubmissionDetail> defaultMockSubmissionDetails = {
    '101-2': TeacherStudentSubmissionDetail(
      submissionId: 502,
      assignmentId: 101,
      assignmentTitle: 'Assignment 1: ER Modeling & Normalization',
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      unitNumber: 1,
      unitTitle: 'Relational Model',
      studentProfileId: 2,
      studentId: 'CS-2023-014',
      fullName: 'Priya Patel',
      rollNumber: 'A-14',
      programSemesterLabel: 'B.Tech CS • Sem 5',
      submittedAt: DateTime.now().subtract(const Duration(days: 1)),
      deadline: DateTime.now().add(const Duration(days: 7)),
      isLate: false,
      studentNote: 'Normalized up to BCNF with functional dependency explanations.',
      fileName: 'er_normalization_solution.docx',
      fileSizeBytes: 2450000,
      mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
      version: 1,
      reviewedAt: null,
      score: null,
      maxScore: 100.0,
      feedback: null,
      nextStudentProfileId: 3,
    ),
    '101-1': TeacherStudentSubmissionDetail(
      submissionId: 501,
      assignmentId: 101,
      assignmentTitle: 'Assignment 1: ER Modeling & Normalization',
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      unitNumber: 1,
      unitTitle: 'Relational Model',
      studentProfileId: 1,
      studentId: 'CS-2023-001',
      fullName: 'Aarav Sharma',
      rollNumber: 'A-01',
      programSemesterLabel: 'B.Tech CS • Sem 5',
      submittedAt: DateTime.now().subtract(const Duration(days: 2)),
      deadline: DateTime.now().add(const Duration(days: 7)),
      isLate: false,
      studentNote: 'Diagram included with relational schema tables.',
      fileName: 'er_model_diagram_v1.pdf',
      fileSizeBytes: 1850000,
      mimeType: 'application/pdf',
      version: 1,
      reviewedAt: DateTime.now().subtract(const Duration(hours: 12)),
      score: 92.0,
      maxScore: 100.0,
      feedback: 'Excellent 3NF decomposition and foreign key relationship design.',
      nextStudentProfileId: 2,
    ),
    '101-3': TeacherStudentSubmissionDetail(
      submissionId: 503,
      assignmentId: 101,
      assignmentTitle: 'Assignment 1: ER Modeling & Normalization',
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      unitNumber: 1,
      unitTitle: 'Relational Model',
      studentProfileId: 3,
      studentId: 'CS-2023-022',
      fullName: 'Rohan Verma',
      rollNumber: 'A-22',
      programSemesterLabel: 'B.Tech CS • Sem 5',
      submittedAt: DateTime.now().subtract(const Duration(hours: 4)),
      deadline: DateTime.now().subtract(const Duration(days: 1)),
      isLate: true,
      studentNote: null,
      fileName: 'rohan_db_schema.pdf',
      fileSizeBytes: 3100000,
      mimeType: 'application/pdf',
      version: 1,
      reviewedAt: null,
      score: null,
      maxScore: 100.0,
      feedback: null,
      nextStudentProfileId: null,
    ),
  };

  @override
  Future<List<TeacherCourseOfferingItem>> getAssignedCourses() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }
    return customCourses ?? defaultMockCourses;
  }

  @override
  Future<List<TeacherAssignmentSummaryItem>> getCourseAssignments(int courseOfferingId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }
    final map = customAssignmentsByOfferingId ?? defaultMockAssignments;
    return map[courseOfferingId] ?? const <TeacherAssignmentSummaryItem>[];
  }

  @override
  Future<TeacherAssignmentDetailItem> createAssignment({
    required int courseOfferingId,
    required CreateAssignmentPayload payload,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }

    final newId = 1000 + DateTime.now().millisecondsSinceEpoch % 10000;
    final detail = TeacherAssignmentDetailItem(
      id: newId,
      courseOfferingId: courseOfferingId,
      courseCode: 'CS301',
      courseTitle: 'Database Management Systems',
      academicTermName: 'Fall 2026',
      programName: 'B.Tech Computer Science',
      unitNumber: payload.curriculumUnitId,
      unitTitle: payload.curriculumUnitId != null ? 'Unit ${payload.curriculumUnitId}' : null,
      title: payload.title,
      description: payload.description ?? '',
      deadline: payload.deadline,
      maxScore: payload.maxScore,
      referenceFileName: payload.referenceFile?.name,
      referenceFileSizeBytes: payload.referenceFile?.sizeBytes,
      referenceMimeType: payload.referenceFile?.mimeType,
      enrolledCount: 42,
      submittedCount: 0,
      pendingCount: 42,
      completionPercentage: 0,
      reviewedCount: 0,
      status: 'ACTIVE',
    );

    createdAssignments?.add(detail);
    if (customAssignmentsByOfferingId != null &&
        customAssignmentsByOfferingId!.containsKey(courseOfferingId)) {
      customAssignmentsByOfferingId![courseOfferingId]!.insert(0, detail.toSummaryItem());
    } else if (defaultMockAssignments.containsKey(courseOfferingId)) {
      defaultMockAssignments[courseOfferingId]!.insert(0, detail.toSummaryItem());
    }

    return detail;
  }

  @override
  Future<List<TeacherSubmissionRosterItem>> getAssignmentSubmissions(int assignmentId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }
    final rosterMap = customRosters ?? defaultMockRosters;
    return rosterMap[assignmentId] ?? (defaultMockRosters[101] ?? const <TeacherSubmissionRosterItem>[]);
  }

  @override
  Future<AssignmentStatusBreakdown> getAssignmentStatusBreakdown(int assignmentId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }
    final breakdownMap = customBreakdowns ?? defaultMockBreakdowns;
    if (breakdownMap.containsKey(assignmentId)) {
      return breakdownMap[assignmentId]!;
    }
    return defaultMockBreakdowns[101]!;
  }

  @override
  Future<TeacherStudentSubmissionDetail> getStudentSubmissionDetail({
    required int assignmentId,
    required int studentProfileId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }
    final key = '$assignmentId-$studentProfileId';
    if (customSubmissionDetails != null && customSubmissionDetails!.containsKey(key)) {
      return customSubmissionDetails![key]!;
    }
    if (defaultMockSubmissionDetails.containsKey(key)) {
      return defaultMockSubmissionDetails[key]!;
    }
    // Fallback minimal submission detail
    return TeacherStudentSubmissionDetail(
      submissionId: 999,
      assignmentId: assignmentId,
      assignmentTitle: 'Assignment',
      courseCode: 'CS301',
      courseTitle: 'Database Systems',
      studentProfileId: studentProfileId,
      studentId: 'CS-$studentProfileId',
      fullName: 'Student $studentProfileId',
      rollNumber: 'A-$studentProfileId',
      programSemesterLabel: 'B.Tech CS',
      submittedAt: DateTime.now().subtract(const Duration(hours: 2)),
      deadline: DateTime.now().add(const Duration(days: 5)),
      isLate: false,
      fileName: 'submission_$studentProfileId.pdf',
      fileSizeBytes: 1024 * 1024,
      mimeType: 'application/pdf',
      version: 1,
      reviewedAt: null,
      score: null,
      maxScore: 100.0,
      feedback: null,
    );
  }

  @override
  Future<void> reviewSubmission({
    required int assignmentId,
    required int studentProfileId,
    required ReviewSubmissionPayload payload,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NetworkException(simulatedErrorMessage);
    }

    final key = '$assignmentId-$studentProfileId';
    if (reviewedSubmissionsLog != null) {
      reviewedSubmissionsLog![key] = payload;
    }

    // Update in customSubmissionDetails if present
    if (customSubmissionDetails != null && customSubmissionDetails!.containsKey(key)) {
      final existing = customSubmissionDetails![key]!;
      customSubmissionDetails![key] = existing.copyWith(
        score: payload.score,
        feedback: payload.feedback,
        reviewedAt: DateTime.now(),
      );
    } else if (defaultMockSubmissionDetails.containsKey(key)) {
      final existing = defaultMockSubmissionDetails[key]!;
      defaultMockSubmissionDetails[key] = existing.copyWith(
        score: payload.score,
        feedback: payload.feedback,
        reviewedAt: DateTime.now(),
      );
    }

    // Update in customRosters if present
    void updateRoster(List<TeacherSubmissionRosterItem> list) {
      final index = list.indexWhere((item) => item.studentProfileId == studentProfileId);
      if (index != -1) {
        list[index] = list[index].copyWith(
          isReviewed: true,
          score: payload.score,
        );
      }
    }

    if (customRosters != null && customRosters!.containsKey(assignmentId)) {
      updateRoster(customRosters![assignmentId]!);
    } else if (defaultMockRosters.containsKey(assignmentId)) {
      updateRoster(defaultMockRosters[assignmentId]!);
    }
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile(int assignmentId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NotFoundException('Reference file not found for assignment $assignmentId');
    }
    return DownloadedBinaryFile(
      bytes: utf8.encode('%PDF-1.4 Mock Teacher Assignment Reference Document'),
      fileName: 'Reference_Assignment_$assignmentId.pdf',
      contentType: 'application/pdf',
      contentLength: 48,
    );
  }

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile(int submissionId) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw NotFoundException('Submission file not found for submission $submissionId');
    }
    return DownloadedBinaryFile(
      bytes: utf8.encode('%PDF-1.4 Mock Student Submission File Content'),
      fileName: 'Student_Submission_$submissionId.pdf',
      contentType: 'application/pdf',
      contentLength: 44,
    );
  }
}

