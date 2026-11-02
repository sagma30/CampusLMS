import 'package:frontend/src/features/assignments/models/assignment_models.dart';

int _toInt(dynamic value, [int defaultValue = 0]) {
  if (value is num) return value.toInt();
  if (value != null) return int.tryParse(value.toString()) ?? defaultValue;
  return defaultValue;
}

int? _toNullableInt(dynamic value) {
  if (value is num) return value.toInt();
  if (value != null) return int.tryParse(value.toString());
  return null;
}

double _toDouble(dynamic value, [double defaultValue = 0.0]) {
  if (value is num) return value.toDouble();
  if (value != null) return double.tryParse(value.toString()) ?? defaultValue;
  return defaultValue;
}

/// Domain model representing a course offering assigned to a teacher.
/// Maps directly to Spring Boot `TeacherCourseOfferingResponse`.
class TeacherCourseOfferingItem {
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String termName;
  final String programName;
  final int enrolledCount;
  final bool isPrimary;

  const TeacherCourseOfferingItem({
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.termName,
    required this.programName,
    required this.enrolledCount,
    this.isPrimary = true,
  });

  factory TeacherCourseOfferingItem.fromJson(Map<String, dynamic> json) {
    return TeacherCourseOfferingItem(
      courseOfferingId: _toInt(json['courseOfferingId']),
      courseCode: (json['courseCode'] as String?)?.trim() ?? '',
      courseTitle: (json['courseTitle'] as String?)?.trim() ?? '',
      termName: (json['termName'] as String?)?.trim() ?? '',
      programName: (json['programName'] as String?)?.trim() ?? '',
      enrolledCount: _toInt(json['enrolledCount']),
      isPrimary: json['isPrimary'] == true || json['primary'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseOfferingId': courseOfferingId,
      'courseCode': courseCode,
      'courseTitle': courseTitle,
      'termName': termName,
      'programName': programName,
      'enrolledCount': enrolledCount,
      'isPrimary': isPrimary,
    };
  }

  TeacherCourseOfferingItem copyWith({
    int? courseOfferingId,
    String? courseCode,
    String? courseTitle,
    String? termName,
    String? programName,
    int? enrolledCount,
    bool? isPrimary,
  }) {
    return TeacherCourseOfferingItem(
      courseOfferingId: courseOfferingId ?? this.courseOfferingId,
      courseCode: courseCode ?? this.courseCode,
      courseTitle: courseTitle ?? this.courseTitle,
      termName: termName ?? this.termName,
      programName: programName ?? this.programName,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      isPrimary: isPrimary ?? this.isPrimary,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherCourseOfferingItem &&
          runtimeType == other.runtimeType &&
          courseOfferingId == other.courseOfferingId;

  @override
  int get hashCode => courseOfferingId.hashCode;

  @override
  String toString() =>
      'TeacherCourseOfferingItem(id: $courseOfferingId, code: $courseCode, title: $courseTitle)';
}

/// Domain model representing an assignment summary in the teacher assignment list.
/// Maps directly to Spring Boot `TeacherAssignmentSummaryResponse`.
class TeacherAssignmentSummaryItem {
  final int id;
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final int? unitNumber;
  final String? unitTitle;
  final String title;
  final String description;
  final DateTime deadline;
  final double maxScore;
  final String status; // "ACTIVE", "CLOSED"
  final int enrolledCount;
  final int submittedCount;
  final int pendingCount;
  final int completionPercentage;
  final bool hasReferenceFile;
  final String? referenceFileName;

  const TeacherAssignmentSummaryItem({
    required this.id,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    this.unitNumber,
    this.unitTitle,
    required this.title,
    required this.description,
    required this.deadline,
    this.maxScore = 100.0,
    required this.status,
    required this.enrolledCount,
    required this.submittedCount,
    required this.pendingCount,
    required this.completionPercentage,
    this.hasReferenceFile = false,
    this.referenceFileName,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';
  bool get isClosed => status.toUpperCase() == 'CLOSED';

  factory TeacherAssignmentSummaryItem.fromJson(Map<String, dynamic> json) {
    DateTime parsedDeadline = DateTime.now();
    if (json['deadline'] != null) {
      final parsed = DateTime.tryParse(json['deadline'].toString());
      if (parsed != null) parsedDeadline = parsed;
    }

    return TeacherAssignmentSummaryItem(
      id: _toInt(json['id']),
      courseOfferingId: _toInt(json['courseOfferingId']),
      courseCode: (json['courseCode'] as String?)?.trim() ?? '',
      courseTitle: (json['courseTitle'] as String?)?.trim() ?? '',
      unitNumber: _toNullableInt(json['unitNumber']),
      unitTitle: (json['unitTitle'] as String?)?.trim(),
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      deadline: parsedDeadline,
      maxScore: _toDouble(json['maxScore'], 100.0),
      status: (json['status'] as String?)?.trim() ?? 'ACTIVE',
      enrolledCount: _toInt(json['enrolledCount']),
      submittedCount: _toInt(json['submittedCount']),
      pendingCount: _toInt(json['pendingCount']),
      completionPercentage: _toInt(json['completionPercentage']),
      hasReferenceFile: json['hasReferenceFile'] == true,
      referenceFileName: (json['referenceFileName'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseOfferingId': courseOfferingId,
      'courseCode': courseCode,
      'courseTitle': courseTitle,
      'unitNumber': unitNumber,
      'unitTitle': unitTitle,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'maxScore': maxScore,
      'status': status,
      'enrolledCount': enrolledCount,
      'submittedCount': submittedCount,
      'pendingCount': pendingCount,
      'completionPercentage': completionPercentage,
      'hasReferenceFile': hasReferenceFile,
      'referenceFileName': referenceFileName,
    };
  }

  TeacherAssignmentSummaryItem copyWith({
    int? id,
    int? courseOfferingId,
    String? courseCode,
    String? courseTitle,
    int? unitNumber,
    String? unitTitle,
    String? title,
    String? description,
    DateTime? deadline,
    double? maxScore,
    String? status,
    int? enrolledCount,
    int? submittedCount,
    int? pendingCount,
    int? completionPercentage,
    bool? hasReferenceFile,
    String? referenceFileName,
  }) {
    return TeacherAssignmentSummaryItem(
      id: id ?? this.id,
      courseOfferingId: courseOfferingId ?? this.courseOfferingId,
      courseCode: courseCode ?? this.courseCode,
      courseTitle: courseTitle ?? this.courseTitle,
      unitNumber: unitNumber ?? this.unitNumber,
      unitTitle: unitTitle ?? this.unitTitle,
      title: title ?? this.title,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      maxScore: maxScore ?? this.maxScore,
      status: status ?? this.status,
      enrolledCount: enrolledCount ?? this.enrolledCount,
      submittedCount: submittedCount ?? this.submittedCount,
      pendingCount: pendingCount ?? this.pendingCount,
      completionPercentage:
          completionPercentage ?? this.completionPercentage,
      hasReferenceFile: hasReferenceFile ?? this.hasReferenceFile,
      referenceFileName: referenceFileName ?? this.referenceFileName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherAssignmentSummaryItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'TeacherAssignmentSummaryItem(id: $id, courseCode: $courseCode, title: $title, status: $status)';
}

/// Request payload for creating an assignment.
/// Maps directly to Spring Boot `CreateAssignmentRequest`.
class CreateAssignmentPayload {
  final String title;
  final String? description;
  final DateTime deadline;
  final double maxScore;
  final int? curriculumUnitId;
  final DemoPickableFile? referenceFile;

  const CreateAssignmentPayload({
    required this.title,
    this.description,
    required this.deadline,
    this.maxScore = 100.0,
    this.curriculumUnitId,
    this.referenceFile,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      if (description != null && description!.trim().isNotEmpty)
        'description': description!.trim(),
      'deadline': deadline.toUtc().toIso8601String(),
      'maxScore': maxScore,
      if (curriculumUnitId != null) 'curriculumUnitId': curriculumUnitId,
    };
  }
}

/// Domain model representing the full assignment detail returned on creation or detail query.
/// Maps directly to Spring Boot `TeacherAssignmentDetailResponse`.
class TeacherAssignmentDetailItem {
  final int id;
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String? academicTermName;
  final String? programName;
  final String? semesterName;
  final int? unitNumber;
  final String? unitTitle;
  final String title;
  final String description;
  final DateTime deadline;
  final double maxScore;
  final String? referenceFileName;
  final int? referenceFileSizeBytes;
  final String? referenceMimeType;
  final int enrolledCount;
  final int submittedCount;
  final int pendingCount;
  final int completionPercentage;
  final int reviewedCount;
  final String status;

  const TeacherAssignmentDetailItem({
    required this.id,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    this.academicTermName,
    this.programName,
    this.semesterName,
    this.unitNumber,
    this.unitTitle,
    required this.title,
    required this.description,
    required this.deadline,
    this.maxScore = 100.0,
    this.referenceFileName,
    this.referenceFileSizeBytes,
    this.referenceMimeType,
    required this.enrolledCount,
    required this.submittedCount,
    required this.pendingCount,
    required this.completionPercentage,
    this.reviewedCount = 0,
    required this.status,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';
  bool get isClosed => status.toUpperCase() == 'CLOSED';
  bool get hasReferenceFile =>
      referenceFileName != null && referenceFileName!.isNotEmpty;

  TeacherAssignmentSummaryItem toSummaryItem() {
    return TeacherAssignmentSummaryItem(
      id: id,
      courseOfferingId: courseOfferingId,
      courseCode: courseCode,
      courseTitle: courseTitle,
      unitNumber: unitNumber,
      unitTitle: unitTitle,
      title: title,
      description: description,
      deadline: deadline,
      maxScore: maxScore,
      status: status,
      enrolledCount: enrolledCount,
      submittedCount: submittedCount,
      pendingCount: pendingCount,
      completionPercentage: completionPercentage,
      hasReferenceFile: hasReferenceFile,
      referenceFileName: referenceFileName,
    );
  }

  factory TeacherAssignmentDetailItem.fromJson(Map<String, dynamic> json) {
    DateTime parsedDeadline = DateTime.now();
    if (json['deadline'] != null) {
      final parsed = DateTime.tryParse(json['deadline'].toString());
      if (parsed != null) parsedDeadline = parsed;
    }

    return TeacherAssignmentDetailItem(
      id: _toInt(json['id']),
      courseOfferingId: _toInt(json['courseOfferingId']),
      courseCode: (json['courseCode'] as String?)?.trim() ?? '',
      courseTitle: (json['courseTitle'] as String?)?.trim() ?? '',
      academicTermName: (json['academicTermName'] as String?)?.trim(),
      programName: (json['programName'] as String?)?.trim(),
      semesterName: (json['semesterName'] as String?)?.trim(),
      unitNumber: _toNullableInt(json['unitNumber']),
      unitTitle: (json['unitTitle'] as String?)?.trim(),
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      deadline: parsedDeadline,
      maxScore: _toDouble(json['maxScore'], 100.0),
      referenceFileName: (json['referenceFileName'] as String?)?.trim(),
      referenceFileSizeBytes: _toNullableInt(json['referenceFileSizeBytes']),
      referenceMimeType: (json['referenceMimeType'] as String?)?.trim(),
      enrolledCount: _toInt(json['enrolledCount']),
      submittedCount: _toInt(json['submittedCount']),
      pendingCount: _toInt(json['pendingCount']),
      completionPercentage: _toInt(json['completionPercentage']),
      reviewedCount: _toInt(json['reviewedCount']),
      status: (json['status'] as String?)?.trim() ?? 'ACTIVE',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseOfferingId': courseOfferingId,
      'courseCode': courseCode,
      'courseTitle': courseTitle,
      'academicTermName': academicTermName,
      'programName': programName,
      'semesterName': semesterName,
      'unitNumber': unitNumber,
      'unitTitle': unitTitle,
      'title': title,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'maxScore': maxScore,
      'referenceFileName': referenceFileName,
      'referenceFileSizeBytes': referenceFileSizeBytes,
      'referenceMimeType': referenceMimeType,
      'enrolledCount': enrolledCount,
      'submittedCount': submittedCount,
      'pendingCount': pendingCount,
      'completionPercentage': completionPercentage,
      'reviewedCount': reviewedCount,
      'status': status,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherAssignmentDetailItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'TeacherAssignmentDetailItem(id: $id, courseCode: $courseCode, title: $title)';
}

/// Domain model representing a single student in an assignment submission roster.
/// Maps directly to Spring Boot `StudentSubmissionRosterItemResponse`.
class TeacherSubmissionRosterItem {
  final int studentProfileId;
  final String studentId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String rollNumber;
  final int? submissionId;
  final String submissionStatus; // "SUBMITTED" or "PENDING"
  final DateTime? submittedAt;
  final bool isLate;
  final String? fileName;
  final int? fileSizeBytes;
  final String? mimeType;
  final int? version;
  final bool isReviewed;
  final double? score;

  const TeacherSubmissionRosterItem({
    required this.studentProfileId,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.rollNumber,
    this.submissionId,
    required this.submissionStatus,
    this.submittedAt,
    this.isLate = false,
    this.fileName,
    this.fileSizeBytes,
    this.mimeType,
    this.version,
    this.isReviewed = false,
    this.score,
  });

  bool get isSubmitted => submissionStatus.toUpperCase() == 'SUBMITTED';
  bool get isPending => !isSubmitted;
  bool get isEvaluated => isReviewed || score != null;

  String? get formattedFileSize => AssignmentSubmissionItem.formatBytes(fileSizeBytes);

  factory TeacherSubmissionRosterItem.fromJson(Map<String, dynamic> json) {
    DateTime? parsedSubmittedAt;
    if (json['submittedAt'] != null) {
      parsedSubmittedAt = DateTime.tryParse(json['submittedAt'].toString());
    }

    final double? parsedScore = json['score'] != null
        ? _toDouble(json['score'])
        : null;

    final String fName = (json['firstName'] as String?)?.trim() ?? '';
    final String lName = (json['lastName'] as String?)?.trim() ?? '';
    final String full = (json['fullName'] as String?)?.trim() ??
        (fName.isNotEmpty || lName.isNotEmpty ? '$fName $lName'.trim() : 'Unknown Student');

    return TeacherSubmissionRosterItem(
      studentProfileId: _toInt(json['studentProfileId']),
      studentId: (json['studentId'] as String?)?.trim() ?? '',
      firstName: fName,
      lastName: lName,
      fullName: full,
      rollNumber: (json['rollNumber'] as String?)?.trim() ?? '',
      submissionId: _toNullableInt(json['submissionId']),
      submissionStatus: (json['submissionStatus'] as String?)?.trim().toUpperCase() ?? 'PENDING',
      submittedAt: parsedSubmittedAt,
      isLate: json['isLate'] == true || json['late'] == true,
      fileName: (json['fileName'] as String?)?.trim(),
      fileSizeBytes: _toNullableInt(json['fileSizeBytes']),
      mimeType: (json['mimeType'] as String?)?.trim(),
      version: _toNullableInt(json['version']),
      isReviewed: json['isReviewed'] == true || json['reviewed'] == true,
      score: parsedScore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentProfileId': studentProfileId,
      'studentId': studentId,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'rollNumber': rollNumber,
      'submissionId': submissionId,
      'submissionStatus': submissionStatus,
      'submittedAt': submittedAt?.toIso8601String(),
      'isLate': isLate,
      'fileName': fileName,
      'fileSizeBytes': fileSizeBytes,
      'mimeType': mimeType,
      'version': version,
      'isReviewed': isReviewed,
      'score': score,
    };
  }

  TeacherSubmissionRosterItem copyWith({
    int? studentProfileId,
    String? studentId,
    String? firstName,
    String? lastName,
    String? fullName,
    String? rollNumber,
    int? submissionId,
    String? submissionStatus,
    DateTime? submittedAt,
    bool? isLate,
    String? fileName,
    int? fileSizeBytes,
    String? mimeType,
    int? version,
    bool? isReviewed,
    double? score,
  }) {
    return TeacherSubmissionRosterItem(
      studentProfileId: studentProfileId ?? this.studentProfileId,
      studentId: studentId ?? this.studentId,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      submissionId: submissionId ?? this.submissionId,
      submissionStatus: submissionStatus ?? this.submissionStatus,
      submittedAt: submittedAt ?? this.submittedAt,
      isLate: isLate ?? this.isLate,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      mimeType: mimeType ?? this.mimeType,
      version: version ?? this.version,
      isReviewed: isReviewed ?? this.isReviewed,
      score: score ?? this.score,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherSubmissionRosterItem &&
          runtimeType == other.runtimeType &&
          studentProfileId == other.studentProfileId &&
          submissionId == other.submissionId &&
          submissionStatus == other.submissionStatus &&
          isReviewed == other.isReviewed &&
          score == other.score;

  @override
  int get hashCode => Object.hash(
        studentProfileId,
        submissionId,
        submissionStatus,
        isReviewed,
        score,
      );

  @override
  String toString() =>
      'TeacherSubmissionRosterItem(profileId: $studentProfileId, name: $fullName, status: $submissionStatus, reviewed: $isReviewed, score: $score)';
}

/// Domain model representing the status metrics breakdown for an assignment.
/// Maps directly to Spring Boot `AssignmentStatusBreakdownResponse`.
class AssignmentStatusBreakdown {
  final int assignmentId;
  final String assignmentTitle;
  final String courseCode;
  final String courseTitle;
  final String termBatchLabel;
  final int totalEnrolled;
  final int submittedCount;
  final int pendingCount;
  final int reviewedCount;
  final int submissionPercentage;
  final int onTimeRatePercentage;
  final DateTime? reviewStartedAt;
  final DateTime deadline;
  final List<TeacherSubmissionRosterItem> recentTurnIns;

  const AssignmentStatusBreakdown({
    required this.assignmentId,
    required this.assignmentTitle,
    required this.courseCode,
    required this.courseTitle,
    required this.termBatchLabel,
    required this.totalEnrolled,
    required this.submittedCount,
    required this.pendingCount,
    required this.reviewedCount,
    required this.submissionPercentage,
    required this.onTimeRatePercentage,
    this.reviewStartedAt,
    required this.deadline,
    this.recentTurnIns = const [],
  });

  factory AssignmentStatusBreakdown.fromJson(Map<String, dynamic> json) {
    DateTime parsedDeadline = DateTime.now();
    if (json['deadline'] != null) {
      final parsed = DateTime.tryParse(json['deadline'].toString());
      if (parsed != null) parsedDeadline = parsed;
    }

    DateTime? parsedReviewStartedAt;
    if (json['reviewStartedAt'] != null) {
      parsedReviewStartedAt = DateTime.tryParse(json['reviewStartedAt'].toString());
    }

    List<TeacherSubmissionRosterItem> turnIns = [];
    if (json['recentTurnIns'] is List) {
      turnIns = (json['recentTurnIns'] as List)
          .whereType<Map<String, dynamic>>()
          .map((item) => TeacherSubmissionRosterItem.fromJson(item))
          .toList();
    }

    return AssignmentStatusBreakdown(
      assignmentId: _toInt(json['assignmentId']),
      assignmentTitle: (json['assignmentTitle'] as String?)?.trim() ?? '',
      courseCode: (json['courseCode'] as String?)?.trim() ?? '',
      courseTitle: (json['courseTitle'] as String?)?.trim() ?? '',
      termBatchLabel: (json['termBatchLabel'] as String?)?.trim() ?? '',
      totalEnrolled: _toInt(json['totalEnrolled']),
      submittedCount: _toInt(json['submittedCount']),
      pendingCount: _toInt(json['pendingCount']),
      reviewedCount: _toInt(json['reviewedCount']),
      submissionPercentage: _toInt(json['submissionPercentage']),
      onTimeRatePercentage: _toInt(json['onTimeRatePercentage'], 100),
      reviewStartedAt: parsedReviewStartedAt,
      deadline: parsedDeadline,
      recentTurnIns: turnIns,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'assignmentId': assignmentId,
      'assignmentTitle': assignmentTitle,
      'courseCode': courseCode,
      'courseTitle': courseTitle,
      'termBatchLabel': termBatchLabel,
      'totalEnrolled': totalEnrolled,
      'submittedCount': submittedCount,
      'pendingCount': pendingCount,
      'reviewedCount': reviewedCount,
      'submissionPercentage': submissionPercentage,
      'onTimeRatePercentage': onTimeRatePercentage,
      'reviewStartedAt': reviewStartedAt?.toIso8601String(),
      'deadline': deadline.toIso8601String(),
      'recentTurnIns': recentTurnIns.map((e) => e.toJson()).toList(),
    };
  }
}

/// Domain model representing the detailed submission of an individual student.
/// Maps directly to Spring Boot `TeacherStudentSubmissionDetailResponse`.
class TeacherStudentSubmissionDetail {
  final int submissionId;
  final int assignmentId;
  final String assignmentTitle;
  final String courseCode;
  final String courseTitle;
  final int? unitNumber;
  final String? unitTitle;
  final int studentProfileId;
  final String studentId;
  final String fullName;
  final String rollNumber;
  final String programSemesterLabel;
  final DateTime submittedAt;
  final DateTime deadline;
  final bool isLate;
  final String? studentNote;
  final String fileName;
  final int? fileSizeBytes;
  final String? mimeType;
  final int version;
  final DateTime? reviewedAt;
  final double? score;
  final double? maxScore;
  final String? feedback;
  final int? nextStudentProfileId;

  const TeacherStudentSubmissionDetail({
    required this.submissionId,
    required this.assignmentId,
    required this.assignmentTitle,
    required this.courseCode,
    required this.courseTitle,
    this.unitNumber,
    this.unitTitle,
    required this.studentProfileId,
    required this.studentId,
    required this.fullName,
    required this.rollNumber,
    required this.programSemesterLabel,
    required this.submittedAt,
    required this.deadline,
    this.isLate = false,
    this.studentNote,
    required this.fileName,
    this.fileSizeBytes,
    this.mimeType,
    this.version = 1,
    this.reviewedAt,
    this.score,
    this.maxScore = 100.0,
    this.feedback,
    this.nextStudentProfileId,
  });

  bool get isReviewed => reviewedAt != null || score != null;
  String? get formattedFileSize => AssignmentSubmissionItem.formatBytes(fileSizeBytes);

  factory TeacherStudentSubmissionDetail.fromJson(Map<String, dynamic> json) {
    DateTime parsedSubmittedAt = DateTime.now();
    if (json['submittedAt'] != null) {
      final parsed = DateTime.tryParse(json['submittedAt'].toString());
      if (parsed != null) parsedSubmittedAt = parsed;
    }

    DateTime parsedDeadline = DateTime.now();
    if (json['deadline'] != null) {
      final parsed = DateTime.tryParse(json['deadline'].toString());
      if (parsed != null) parsedDeadline = parsed;
    }

    DateTime? parsedReviewedAt;
    if (json['reviewedAt'] != null) {
      parsedReviewedAt = DateTime.tryParse(json['reviewedAt'].toString());
    }

    final double? parsedScore = json['score'] != null
        ? _toDouble(json['score'])
        : null;

    final double parsedMaxScore = json['maxScore'] != null
        ? _toDouble(json['maxScore'])
        : 100.0;

    return TeacherStudentSubmissionDetail(
      submissionId: _toInt(json['submissionId']),
      assignmentId: _toInt(json['assignmentId']),
      assignmentTitle: (json['assignmentTitle'] as String?)?.trim() ?? '',
      courseCode: (json['courseCode'] as String?)?.trim() ?? '',
      courseTitle: (json['courseTitle'] as String?)?.trim() ?? '',
      unitNumber: _toNullableInt(json['unitNumber']),
      unitTitle: (json['unitTitle'] as String?)?.trim(),
      studentProfileId: _toInt(json['studentProfileId']),
      studentId: (json['studentId'] as String?)?.trim() ?? '',
      fullName: (json['fullName'] as String?)?.trim() ?? 'Unknown Student',
      rollNumber: (json['rollNumber'] as String?)?.trim() ?? '',
      programSemesterLabel: (json['programSemesterLabel'] as String?)?.trim() ?? '',
      submittedAt: parsedSubmittedAt,
      deadline: parsedDeadline,
      isLate: json['isLate'] == true || json['late'] == true,
      studentNote: (json['studentNote'] as String?)?.trim(),
      fileName: (json['fileName'] as String?)?.trim() ?? 'submitted_document',
      fileSizeBytes: _toNullableInt(json['fileSizeBytes']),
      mimeType: (json['mimeType'] as String?)?.trim(),
      version: _toInt(json['version'], 1),
      reviewedAt: parsedReviewedAt,
      score: parsedScore,
      maxScore: parsedMaxScore,
      feedback: (json['feedback'] as String?)?.trim(),
      nextStudentProfileId: _toNullableInt(json['nextStudentProfileId']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'submissionId': submissionId,
      'assignmentId': assignmentId,
      'assignmentTitle': assignmentTitle,
      'courseCode': courseCode,
      'courseTitle': courseTitle,
      'unitNumber': unitNumber,
      'unitTitle': unitTitle,
      'studentProfileId': studentProfileId,
      'studentId': studentId,
      'fullName': fullName,
      'rollNumber': rollNumber,
      'programSemesterLabel': programSemesterLabel,
      'submittedAt': submittedAt.toIso8601String(),
      'deadline': deadline.toIso8601String(),
      'isLate': isLate,
      'studentNote': studentNote,
      'fileName': fileName,
      'fileSizeBytes': fileSizeBytes,
      'mimeType': mimeType,
      'version': version,
      'reviewedAt': reviewedAt?.toIso8601String(),
      'score': score,
      'maxScore': maxScore,
      'feedback': feedback,
      'nextStudentProfileId': nextStudentProfileId,
    };
  }

  TeacherStudentSubmissionDetail copyWith({
    int? submissionId,
    int? assignmentId,
    String? assignmentTitle,
    String? courseCode,
    String? courseTitle,
    int? unitNumber,
    String? unitTitle,
    int? studentProfileId,
    String? studentId,
    String? fullName,
    String? rollNumber,
    String? programSemesterLabel,
    DateTime? submittedAt,
    DateTime? deadline,
    bool? isLate,
    String? studentNote,
    String? fileName,
    int? fileSizeBytes,
    String? mimeType,
    int? version,
    DateTime? reviewedAt,
    double? score,
    double? maxScore,
    String? feedback,
    int? nextStudentProfileId,
  }) {
    return TeacherStudentSubmissionDetail(
      submissionId: submissionId ?? this.submissionId,
      assignmentId: assignmentId ?? this.assignmentId,
      assignmentTitle: assignmentTitle ?? this.assignmentTitle,
      courseCode: courseCode ?? this.courseCode,
      courseTitle: courseTitle ?? this.courseTitle,
      unitNumber: unitNumber ?? this.unitNumber,
      unitTitle: unitTitle ?? this.unitTitle,
      studentProfileId: studentProfileId ?? this.studentProfileId,
      studentId: studentId ?? this.studentId,
      fullName: fullName ?? this.fullName,
      rollNumber: rollNumber ?? this.rollNumber,
      programSemesterLabel: programSemesterLabel ?? this.programSemesterLabel,
      submittedAt: submittedAt ?? this.submittedAt,
      deadline: deadline ?? this.deadline,
      isLate: isLate ?? this.isLate,
      studentNote: studentNote ?? this.studentNote,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      mimeType: mimeType ?? this.mimeType,
      version: version ?? this.version,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      score: score ?? this.score,
      maxScore: maxScore ?? this.maxScore,
      feedback: feedback ?? this.feedback,
      nextStudentProfileId: nextStudentProfileId ?? this.nextStudentProfileId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TeacherStudentSubmissionDetail &&
          runtimeType == other.runtimeType &&
          submissionId == other.submissionId &&
          studentProfileId == other.studentProfileId &&
          score == other.score &&
          feedback == other.feedback;

  @override
  int get hashCode => Object.hash(
        submissionId,
        studentProfileId,
        score,
        feedback,
      );

  @override
  String toString() =>
      'TeacherStudentSubmissionDetail(submissionId: $submissionId, student: $fullName, score: $score)';
}

/// Payload sent to evaluate/review a submission.
/// Maps directly to Spring Boot `ReviewSubmissionRequest`.
class ReviewSubmissionPayload {
  final double? score;
  final String? feedback;

  const ReviewSubmissionPayload({
    this.score,
    this.feedback,
  });

  Map<String, dynamic> toJson() {
    return {
      if (score != null) 'score': score,
      if (feedback != null && feedback!.trim().isNotEmpty)
        'feedback': feedback!.trim()
      else
        'feedback': null,
    };
  }
}

