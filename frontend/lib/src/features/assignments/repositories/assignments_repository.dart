import 'package:frontend/src/features/assignments/models/assignment_models.dart';

/// Abstract contract for assignment retrieval and student submission management.
/// Prepares for alignment with Spring Boot endpoints:
/// - GET /api/courses/{offeringId}/assignments
/// - GET /api/assignments/{assignmentId}
/// - POST /api/assignments/{assignmentId}/submissions
/// - PUT /api/assignments/{assignmentId}/submissions
abstract class AssignmentsRepository {
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  });

  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  });

  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  });

  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
  });

  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
  });
}

/// [DEMONSTRATION ONLY]: In-memory mock repository supplying course- and assignment-specific fixtures.
/// Does not connect to cloud object storage or remote Spring Boot endpoints.
/// All fixtures are explicitly labeled as demonstration approximations.
class MockAssignmentsRepository implements AssignmentsRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;
  final List<AssignmentItem>? initialAssignments;

  const MockAssignmentsRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
    this.initialAssignments,
  });

  static final List<AssignmentItem> _inMemoryAssignments =
      List<AssignmentItem>.from(_defaultMockAssignments);

  List<AssignmentItem> get _assignments =>
      initialAssignments ?? _inMemoryAssignments;

  /// Default mock fixtures matching institutional context (BCA Semester V).
  static final List<AssignmentItem> _defaultMockAssignments = [
    // --- UI/UX Design (offering-mj302) ---
    // 1. Pending assignment matching Dashboard preview card
    AssignmentItem(
      id: 'asgn-uiux-1',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      unitNumber: 3,
      title: 'Interactive Mobile Wireframes',
      description:
          'Design interactive high-fidelity wireframes in Figma following 8pt grid tokens. Include micro-interactions, responsive states, and prototype presentation links. [Demonstration Data]',
      deadline: DateTime.now().add(const Duration(days: 2)),
      maxScore: 20.0,
      teacherName: 'Mrs. Shubhangi Phade',
      referenceAttachmentName: 'Wireframe_Rubric_and_Guidelines.pdf',
      referenceAttachmentSize: '1.4 MB',
      submission: null, // Pending / Not submitted
      isDemonstrationData: true,
    ),

    // 2. Submitted assignment open for replacement before deadline
    AssignmentItem(
      id: 'asgn-uiux-2',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      unitNumber: 2,
      title: 'Design Tokens & Color Contrast Audit',
      description:
          'Audit existing institutional web portals against WCAG 2.1 AA standards. Prepare a detailed contrast matrix and token mapping document. [Demonstration Data]',
      deadline: DateTime.now().add(const Duration(days: 5)),
      maxScore: 20.0,
      teacherName: 'Mrs. Shubhangi Phade',
      referenceAttachmentName: 'Contrast_Audit_Template.docx',
      referenceAttachmentSize: '820 KB',
      submission: AssignmentSubmissionItem(
        id: 'sub-uiux-2-v1',
        assignmentId: 'asgn-uiux-2',
        studentProfileId: 'student-saniya',
        fileName: 'Saniya_Roll24_WCAG_Audit.docx',
        fileSizeBytes: 1887436, // ~1.8 MB
        mimeType:
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        submittedAt: DateTime.now().subtract(const Duration(days: 1)),
        version: 1,
        isReplaced: false,
        isDemonstrationData: true,
      ),
      isDemonstrationData: true,
    ),

    // 3. Graded assignment with score and feedback
    AssignmentItem(
      id: 'asgn-uiux-3',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      unitNumber: 1,
      title: 'User Empathy & Persona Map',
      description:
          'Conduct student interviews and synthesise primary and secondary user personas for the campus library portal. [Demonstration Data]',
      deadline: DateTime.now().subtract(const Duration(days: 8)),
      maxScore: 20.0,
      teacherName: 'Mrs. Shubhangi Phade',
      submission: AssignmentSubmissionItem(
        id: 'sub-uiux-3-v1',
        assignmentId: 'asgn-uiux-3',
        studentProfileId: 'student-saniya',
        fileName: 'Saniya_Roll24_Persona_Map.pdf',
        fileSizeBytes: 3565158, // ~3.4 MB
        mimeType: 'application/pdf',
        submittedAt: DateTime.now().subtract(const Duration(days: 9)),
        version: 1,
        isReplaced: false,
        isDemonstrationData: true,
      ),
      score: 19.0,
      feedback:
          'Excellent depth on primary student personas and pain point synthesis. Keep up the high standard of visual documentation.',
      isDemonstrationData: true,
    ),

    // 4. Overdue unsubmitted assignment (deadline passed)
    AssignmentItem(
      id: 'asgn-uiux-4',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      unitNumber: 1,
      title: 'Heuristic Evaluation Report',
      description:
          'Evaluate 3 college service websites using Nielsen\'s 10 Usability Heuristics and identify severity rankings. [Demonstration Data]',
      deadline: DateTime.now().subtract(const Duration(days: 14)),
      maxScore: 15.0,
      teacherName: 'Mrs. Shubhangi Phade',
      submission: null, // Overdue / Closed
      isDemonstrationData: true,
    ),

    // --- Mobile Application Development (offering-cs304p) ---
    // 5. Submitted assignment whose deadline has passed (locked for editing)
    AssignmentItem(
      id: 'asgn-mad-1',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Mobile Application Development Lab',
      unitNumber: 2,
      title: 'Flutter Navigation Shell & Layouts',
      description:
          'Implement a clean bottom navigation shell with custom tab switching and persistent top bar branding in Flutter. [Demonstration Data]',
      deadline: DateTime.now().subtract(const Duration(days: 2)),
      maxScore: 25.0,
      teacherName: 'ND & Ms. Sujata Kangune',
      submission: AssignmentSubmissionItem(
        id: 'sub-mad-1-v1',
        assignmentId: 'asgn-mad-1',
        studentProfileId: 'student-saniya',
        fileName: 'Saniya_MAD_Lab_Navigation.pdf',
        fileSizeBytes: 2450000,
        mimeType: 'application/pdf',
        submittedAt: DateTime.now().subtract(const Duration(days: 3)),
        version: 1,
        isReplaced: false,
        isDemonstrationData: true,
      ),
      isDemonstrationData: true,
    ),

    // 6. Upcoming open assignment
    AssignmentItem(
      id: 'asgn-mad-2',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Mobile Application Development Lab',
      unitNumber: 3,
      title: 'State Management & Offline Storage',
      description:
          'Build an offline-first state repository with caching and unit test coverage. [Demonstration Data]',
      deadline: DateTime.now().add(const Duration(days: 10)),
      maxScore: 25.0,
      teacherName: 'ND & Ms. Sujata Kangune',
      submission: null,
      isDemonstrationData: true,
    ),

    // 7. Graded Java Lab Practical 2 matching Dashboard Recent Academic Updates
    AssignmentItem(
      id: 'asgn-java-2',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Java LAB (P)',
      unitNumber: 2,
      title: 'Java Lab Practical 2',
      description:
          'Implement multithreaded socket communication, client-server handshake, and structured exception handling in Java. [Demonstration Data]',
      deadline: DateTime.now().subtract(const Duration(days: 5)),
      maxScore: 20.0,
      teacherName: 'ND & Ms. Sujata Kangune',
      referenceAttachmentName: 'Socket_Programming_Rubric.pdf',
      referenceAttachmentSize: '1.1 MB',
      submission: AssignmentSubmissionItem(
        id: 'sub-java-2-v1',
        assignmentId: 'asgn-java-2',
        studentProfileId: 'student-saniya',
        fileName: 'Saniya_Roll24_Java_Practical2.pdf',
        fileSizeBytes: 2150000,
        mimeType: 'application/pdf',
        submittedAt: DateTime.now().subtract(const Duration(days: 6)),
        version: 1,
        isReplaced: false,
        isDemonstrationData: true,
      ),
      score: 20.0,
      feedback:
          'Outstanding implementation. Clean multithreading architecture. Grade: A+',
      isDemonstrationData: true,
    ),
  ];

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({
    required String courseOfferingId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw Exception('Simulated network error while fetching assignments.');
    }
    return _assignments
        .where((a) => a.courseOfferingId == courseOfferingId)
        .toList();
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw Exception('Simulated network error while fetching unit assignments.');
    }
    return _assignments
        .where((a) =>
            a.courseOfferingId == courseOfferingId &&
            a.unitNumber == unitNumber)
        .toList();
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({
    required String assignmentId,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw Exception('Simulated network error while fetching assignment details.');
    }
    final index = _assignments.indexWhere((a) => a.id == assignmentId);
    if (index == -1) return null;
    return _assignments[index];
  }

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw Exception('Simulated network error during assignment submission.');
    }

    final index = _assignments.indexWhere((a) => a.id == assignmentId);
    if (index == -1) {
      throw StateError('Assignment $assignmentId not found.');
    }

    final assignment = _assignments[index];
    if (assignment.isPastDeadline()) {
      throw StateError(
          'Assignment deadline has passed. Submissions are strictly locked.');
    }

    if (!AllowedSubmissionFormat.isSizeAllowed(fileSizeBytes)) {
      throw ArgumentError(
          'File size ($fileSizeBytes bytes) exceeds the maximum permitted 20 MB limit.');
    }

    if (!AllowedSubmissionFormat.isExtensionAllowed(fileName)) {
      throw ArgumentError(
          'File format of "$fileName" is not allowed. Permitted formats: PDF, DOCX, PPT, PPTX.');
    }

    final newSubmission = AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v1',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      version: 1,
      isReplaced: false,
      isDemonstrationData: true,
    );

    _assignments[index] = assignment.copyWith(submission: newSubmission);
    return newSubmission;
  }

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw Exception('Simulated network error during submission replacement.');
    }

    final index = _assignments.indexWhere((a) => a.id == assignmentId);
    if (index == -1) {
      throw StateError('Assignment $assignmentId not found.');
    }

    final assignment = _assignments[index];
    if (assignment.isPastDeadline()) {
      throw StateError(
          'Assignment deadline has passed. Submission replacement is strictly locked.');
    }

    if (!AllowedSubmissionFormat.isSizeAllowed(fileSizeBytes)) {
      throw ArgumentError(
          'File size ($fileSizeBytes bytes) exceeds the maximum permitted 20 MB limit.');
    }

    if (!AllowedSubmissionFormat.isExtensionAllowed(fileName)) {
      throw ArgumentError(
          'File format of "$fileName" is not allowed. Permitted formats: PDF, DOCX, PPT, PPTX.');
    }

    final previousVersion = assignment.submission?.version ?? 1;
    final updatedSubmission = AssignmentSubmissionItem(
      id: 'sub-$assignmentId-v${previousVersion + 1}',
      assignmentId: assignmentId,
      studentProfileId: studentId,
      fileName: fileName,
      fileSizeBytes: fileSizeBytes,
      mimeType: mimeType,
      submittedAt: DateTime.now(),
      version: previousVersion + 1,
      isReplaced: true,
      isDemonstrationData: true,
    );

    _assignments[index] = assignment.copyWith(submission: updatedSubmission);
    return updatedSubmission;
  }
}
