/// Data structures and domain models for student assignments and submissions.
/// Prepared for alignment with future Spring Boot DTOs:
/// - GET /api/courses/{offeringId}/assignments
/// - GET /api/assignments/{assignmentId}
/// - POST /api/assignments/{assignmentId}/submissions
///
/// Permitted assignment submission file formats.
/// Strict compliance with project decision: PDF, DOCX, PPT, PPTX.
/// Note: Legacy .doc is excluded, adhering to the study materials decision.
enum AllowedSubmissionFormat {
  pdf,
  docx,
  pptx,
  ppt;

  /// Maximum submission size: exactly 20 MB (20,971,520 bytes).
  /// Aligns with database constraint: CHECK (file_size_bytes > 0 AND file_size_bytes <= 20971520)
  static const int maxFileSizeBytes = 20 * 1024 * 1024; // 20,971,520 bytes

  String get extension {
    switch (this) {
      case AllowedSubmissionFormat.pdf:
        return '.pdf';
      case AllowedSubmissionFormat.docx:
        return '.docx';
      case AllowedSubmissionFormat.pptx:
        return '.pptx';
      case AllowedSubmissionFormat.ppt:
        return '.ppt';
    }
  }

  String get label {
    switch (this) {
      case AllowedSubmissionFormat.pdf:
        return 'PDF Document';
      case AllowedSubmissionFormat.docx:
        return 'Word Document (DOCX)';
      case AllowedSubmissionFormat.pptx:
        return 'PowerPoint (PPTX)';
      case AllowedSubmissionFormat.ppt:
        return 'PowerPoint (PPT)';
    }
  }

  String get badgeLabel {
    switch (this) {
      case AllowedSubmissionFormat.pdf:
        return 'PDF';
      case AllowedSubmissionFormat.docx:
        return 'DOCX';
      case AllowedSubmissionFormat.pptx:
        return 'PPTX';
      case AllowedSubmissionFormat.ppt:
        return 'PPT';
    }
  }

  /// Resolves the AllowedSubmissionFormat from a file name, or returns null if not permitted.
  static AllowedSubmissionFormat? fromFileName(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) return AllowedSubmissionFormat.pdf;
    if (lower.endsWith('.docx')) return AllowedSubmissionFormat.docx;
    if (lower.endsWith('.pptx')) return AllowedSubmissionFormat.pptx;
    if (lower.endsWith('.ppt')) return AllowedSubmissionFormat.ppt;
    return null;
  }

  /// Validates whether a file extension matches permitted formats.
  static bool isExtensionAllowed(String fileName) {
    return fromFileName(fileName) != null;
  }

  /// Validates whether file size is within the 20 MB limit.
  static bool isSizeAllowed(int bytes) {
    return bytes > 0 && bytes <= maxFileSizeBytes;
  }
}

/// Lifecycle status for student assignments.
enum AssignmentStatus {
  /// Open and awaiting student submission.
  pending,

  /// Submitted by student; awaiting evaluation or eligible for replacement before deadline.
  submitted,

  /// Deadline has expired and no submission was made. Submissions locked.
  overdue,

  /// Submitted and graded by faculty with score and optional feedback.
  graded,
}

/// Domain model representing a student's submission record for an assignment.
/// Corresponds to Spring Boot `AssignmentSubmission` and `AssignmentSubmissionHistory` entities.
class AssignmentSubmissionItem {
  final String id;
  final String assignmentId;
  final String studentProfileId;
  final String fileName;
  final int fileSizeBytes;
  final String mimeType;
  final DateTime submittedAt;
  final int version;
  final bool isReplaced;
  final bool isDemonstrationData;

  const AssignmentSubmissionItem({
    required this.id,
    required this.assignmentId,
    required this.studentProfileId,
    required this.fileName,
    required this.fileSizeBytes,
    required this.mimeType,
    required this.submittedAt,
    this.version = 1,
    this.isReplaced = false,
    this.isDemonstrationData = true,
  });

  /// Formatted file size string (e.g. "3.4 MB").
  String get formattedFileSize {
    final mb = fileSizeBytes / (1024 * 1024);
    if (mb < 0.1) {
      final kb = fileSizeBytes / 1024;
      return '${kb.toStringAsFixed(0)} KB';
    }
    return '${mb.toStringAsFixed(1)} MB';
  }

  /// Copies this submission with updated replacement metadata.
  AssignmentSubmissionItem copyWith({
    String? id,
    String? fileName,
    int? fileSizeBytes,
    String? mimeType,
    DateTime? submittedAt,
    int? version,
    bool? isReplaced,
  }) {
    return AssignmentSubmissionItem(
      id: id ?? this.id,
      assignmentId: assignmentId,
      studentProfileId: studentProfileId,
      fileName: fileName ?? this.fileName,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      mimeType: mimeType ?? this.mimeType,
      submittedAt: submittedAt ?? this.submittedAt,
      version: version ?? this.version,
      isReplaced: isReplaced ?? this.isReplaced,
      isDemonstrationData: isDemonstrationData,
    );
  }
}

/// Domain model representing an academic assignment.
/// Corresponds to Spring Boot `Assignment` entity.
class AssignmentItem {
  final String id;
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final int? unitNumber;
  final String title;
  final String description;
  final DateTime deadline;
  final double? maxScore;
  final String teacherName;
  final String? referenceAttachmentName;
  final String? referenceAttachmentSize;
  final AssignmentSubmissionItem? submission;
  final double? score;
  final String? feedback;
  final bool isDemonstrationData;

  const AssignmentItem({
    required this.id,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    this.unitNumber,
    required this.title,
    required this.description,
    required this.deadline,
    this.maxScore,
    required this.teacherName,
    this.referenceAttachmentName,
    this.referenceAttachmentSize,
    this.submission,
    this.score,
    this.feedback,
    this.isDemonstrationData = true,
  });

  /// Whether the deadline has passed relative to the provided [now] (defaults to DateTime.now()).
  bool isPastDeadline([DateTime? now]) {
    final reference = now ?? DateTime.now();
    return reference.isAfter(deadline);
  }

  /// Authoritative submission eligibility rule:
  /// Per DECISION_LEDGER.md (#27) and AGENTS.md (§6):
  /// - Students may submit and replace their submission at any time before the deadline.
  /// - Once the deadline passes, submissions are strictly locked.
  /// (Note: The project's 7-day correction window applies to Teacher Attendance corrections, not student assignment submissions).
  bool canSubmitOrReplace([DateTime? now]) {
    return !isPastDeadline(now);
  }

  /// Resolved lifecycle status.
  AssignmentStatus getStatus([DateTime? now]) {
    if (score != null) return AssignmentStatus.graded;
    if (submission != null) return AssignmentStatus.submitted;
    if (isPastDeadline(now)) return AssignmentStatus.overdue;
    return AssignmentStatus.pending;
  }

  /// Copies this assignment with an updated submission or score.
  AssignmentItem copyWith({
    AssignmentSubmissionItem? submission,
    double? score,
    String? feedback,
  }) {
    return AssignmentItem(
      id: id,
      courseOfferingId: courseOfferingId,
      courseCode: courseCode,
      courseTitle: courseTitle,
      unitNumber: unitNumber,
      title: title,
      description: description,
      deadline: deadline,
      maxScore: maxScore,
      teacherName: teacherName,
      referenceAttachmentName: referenceAttachmentName,
      referenceAttachmentSize: referenceAttachmentSize,
      submission: submission ?? this.submission,
      score: score ?? this.score,
      feedback: feedback ?? this.feedback,
      isDemonstrationData: isDemonstrationData,
    );
  }
}

/// Helper model representing selectable sample files for demonstration and testing.
/// Enables realistic file validation tests and demo submission UI without requiring
/// third-party native file picker plugins.
class DemoPickableFile {
  final String name;
  final int sizeBytes;
  final String mimeType;

  const DemoPickableFile({
    required this.name,
    required this.sizeBytes,
    required this.mimeType,
  });

  bool get isFormatAllowed => AllowedSubmissionFormat.isExtensionAllowed(name);
  bool get isSizeAllowed => AllowedSubmissionFormat.isSizeAllowed(sizeBytes);
  bool get isValid => isFormatAllowed && isSizeAllowed;

  String get formattedSize {
    final mb = sizeBytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }

  String get formatLabel {
    final format = AllowedSubmissionFormat.fromFileName(name);
    return format?.label ?? 'Unknown Document';
  }

  /// Curated list of realistic sample files for testing both success and edge cases.
  static const List<DemoPickableFile> sampleFiles = [
    DemoPickableFile(
      name: 'Interactive_Wireframes_Prototype.pdf',
      sizeBytes: 3565158, // ~3.4 MB
      mimeType: 'application/pdf',
    ),
    DemoPickableFile(
      name: 'Design_System_Specification.docx',
      sizeBytes: 1887436, // ~1.8 MB
      mimeType: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    ),
    DemoPickableFile(
      name: 'User_Research_Findings.pptx',
      sizeBytes: 8650752, // ~8.2 MB
      mimeType: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    ),
    DemoPickableFile(
      name: 'Mobile_UX_Overview_Slides.ppt',
      sizeBytes: 4194304, // ~4.0 MB
      mimeType: 'application/vnd.ms-powerpoint',
    ),
    DemoPickableFile(
      name: 'HighRes_Raw_Prototype_Assets.pdf',
      sizeBytes: 25690112, // ~24.5 MB - EXCEEDS 20 MB LIMIT
      mimeType: 'application/pdf',
    ),
    DemoPickableFile(
      name: 'Legacy_Project_Draft.doc',
      sizeBytes: 1048576, // ~1.0 MB - LEGACY .DOC UNSUPPORTED
      mimeType: 'application/msword',
    ),
    DemoPickableFile(
      name: 'All_Project_Assets_Bundle.zip',
      sizeBytes: 5242880, // ~5.0 MB - UNSUPPORTED FORMAT
      mimeType: 'application/zip',
    ),
  ];
}
