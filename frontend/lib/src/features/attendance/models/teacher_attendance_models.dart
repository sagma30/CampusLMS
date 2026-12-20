/// Models for Teacher Attendance
/// Represents a lecture session assigned to a teacher.
class TeacherLectureSession {
  final int lectureSessionId;
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final String status;
  final String? room;
  final int enrolledCount;
  final int markedCount;
  final bool extensionActive;
  final DateTime? effectiveDeadline;
  final bool canSubmit;
  final String? extensionReason;

  const TeacherLectureSession({
    required this.lectureSessionId,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    this.room,
    required this.enrolledCount,
    required this.markedCount,
    this.extensionActive = false,
    this.effectiveDeadline,
    this.canSubmit = true,
    this.extensionReason,
  });

  bool get isAttendanceRecorded => markedCount > 0;

  bool get isCorrectionWindowExpired {
    if (canSubmit) return false;
    final now = DateTime.now();
    return now.difference(sessionDate).inDays > 7;
  }

  factory TeacherLectureSession.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['lectureSessionId'];
    final dynamic offeringVal = json['courseOfferingId'];

    final int lectureSessionId = idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0);
    final int courseOfferingId = offeringVal is num ? offeringVal.toInt() : (int.tryParse('$offeringVal') ?? 0);

    final String dateStr = json['sessionDate'] as String? ?? '';
    final DateTime sessionDate = DateTime.tryParse(dateStr) ?? DateTime.now();

    final bool extActive = json['extensionActive'] as bool? ?? false;
    final String? deadlineStr = json['effectiveDeadline'] as String?;
    final DateTime? effectiveDeadline = deadlineStr != null ? DateTime.tryParse(deadlineStr) : null;
    final bool rawCanSubmit = json['canSubmit'] as bool? ?? true;

    return TeacherLectureSession(
      lectureSessionId: lectureSessionId,
      courseOfferingId: courseOfferingId,
      courseCode: json['courseCode'] as String? ?? '',
      courseTitle: json['courseTitle'] as String? ?? '',
      sessionDate: sessionDate,
      startTime: _formatTimeString(json['startTime'] as String? ?? ''),
      endTime: _formatTimeString(json['endTime'] as String? ?? ''),
      status: json['status'] as String? ?? 'CONDUCTED',
      room: json['room'] as String?,
      enrolledCount: (json['enrolledCount'] as num?)?.toInt() ?? 0,
      markedCount: (json['markedCount'] as num?)?.toInt() ?? 0,
      extensionActive: extActive,
      effectiveDeadline: effectiveDeadline,
      canSubmit: rawCanSubmit,
      extensionReason: json['extensionReason'] as String?,
    );
  }

  static String _formatTimeString(String rawTime) {
    if (rawTime.isEmpty) return '';
    try {
      final parts = rawTime.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final period = hour >= 12 ? 'PM' : 'AM';
        final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
        final displayMinute = minute.toString().padLeft(2, '0');
        return '${displayHour.toString().padLeft(2, '0')}:$displayMinute $period';
      }
    } catch (_) {}
    return rawTime;
  }
}

/// Represents an enrolled student in a lecture roster.
class TeacherRosterStudent {
  final int studentProfileId;
  final String studentId;
  final String firstName;
  final String lastName;
  final String? currentStatus; // 'PRESENT', 'ABSENT', or null

  const TeacherRosterStudent({
    required this.studentProfileId,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    this.currentStatus,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory TeacherRosterStudent.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['studentProfileId'];
    final int profileId = idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0);

    return TeacherRosterStudent(
      studentProfileId: profileId,
      studentId: json['studentId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      currentStatus: json['currentStatus'] as String?,
    );
  }
}

/// Complete roster response for a lecture session.
class TeacherLectureRoster {
  final int lectureSessionId;
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final String sessionStatus;
  final List<TeacherRosterStudent> students;
  final bool extensionActive;
  final DateTime? effectiveDeadline;
  final bool canSubmit;
  final String? extensionReason;

  const TeacherLectureRoster({
    required this.lectureSessionId,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.sessionStatus,
    required this.students,
    this.extensionActive = false,
    this.effectiveDeadline,
    this.canSubmit = true,
    this.extensionReason,
  });

  bool get isCorrectionWindowExpired {
    if (canSubmit) return false;
    final now = DateTime.now();
    return now.difference(sessionDate).inDays > 7;
  }

  factory TeacherLectureRoster.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['lectureSessionId'];
    final dynamic offeringVal = json['courseOfferingId'];

    final int lectureSessionId = idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0);
    final int courseOfferingId = offeringVal is num ? offeringVal.toInt() : (int.tryParse('$offeringVal') ?? 0);

    final String dateStr = json['sessionDate'] as String? ?? '';
    final DateTime sessionDate = DateTime.tryParse(dateStr) ?? DateTime.now();

    final dynamic rawStudents = json['students'];
    final List<TeacherRosterStudent> studentList = [];
    if (rawStudents is List) {
      for (final s in rawStudents) {
        if (s is Map<String, dynamic>) {
          studentList.add(TeacherRosterStudent.fromJson(s));
        }
      }
    }

    final bool extActive = json['extensionActive'] as bool? ?? false;
    final String? deadlineStr = json['effectiveDeadline'] as String?;
    final DateTime? effectiveDeadline = deadlineStr != null ? DateTime.tryParse(deadlineStr) : null;
    final bool rawCanSubmit = json['canSubmit'] as bool? ?? true;

    return TeacherLectureRoster(
      lectureSessionId: lectureSessionId,
      courseOfferingId: courseOfferingId,
      courseCode: json['courseCode'] as String? ?? '',
      courseTitle: json['courseTitle'] as String? ?? '',
      sessionDate: sessionDate,
      startTime: TeacherLectureSession._formatTimeString(json['startTime'] as String? ?? ''),
      endTime: TeacherLectureSession._formatTimeString(json['endTime'] as String? ?? ''),
      sessionStatus: json['sessionStatus'] as String? ?? 'CONDUCTED',
      students: studentList,
      extensionActive: extActive,
      effectiveDeadline: effectiveDeadline,
      canSubmit: rawCanSubmit,
      extensionReason: json['extensionReason'] as String?,
    );
  }
}

/// A single attendance submission item.
class AttendanceSubmissionItem {
  final int studentProfileId;
  final String status; // 'PRESENT' or 'ABSENT'

  const AttendanceSubmissionItem({
    required this.studentProfileId,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'studentProfileId': studentProfileId,
    'status': status,
  };
}

/// Result returned from attendance submission.
class TeacherAttendanceSubmissionResult {
  final int lectureSessionId;
  final int totalProcessed;
  final int presentCount;
  final int absentCount;
  final String message;

  const TeacherAttendanceSubmissionResult({
    required this.lectureSessionId,
    required this.totalProcessed,
    required this.presentCount,
    required this.absentCount,
    required this.message,
  });

  factory TeacherAttendanceSubmissionResult.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['lectureSessionId'];
    final int lectureSessionId = idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0);

    return TeacherAttendanceSubmissionResult(
      lectureSessionId: lectureSessionId,
      totalProcessed: (json['totalProcessed'] as num?)?.toInt() ?? 0,
      presentCount: (json['presentCount'] as num?)?.toInt() ?? 0,
      absentCount: (json['absentCount'] as num?)?.toInt() ?? 0,
      message: json['message'] as String? ?? 'Attendance successfully recorded',
    );
  }
}

/// Represents an assigned course option for creating a lecture session.
class TeacherCourseOption {
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String termName;
  final int enrolledCount;

  const TeacherCourseOption({
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.termName,
    required this.enrolledCount,
  });

  factory TeacherCourseOption.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['courseOfferingId'];
    final int offeringId = idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0);

    return TeacherCourseOption(
      courseOfferingId: offeringId,
      courseCode: json['courseCode'] as String? ?? '',
      courseTitle: json['courseTitle'] as String? ?? '',
      termName: json['termName'] as String? ?? '',
      enrolledCount: (json['enrolledCount'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Payload for creating a new lecture session.
class CreateLectureSessionPayload {
  final int courseOfferingId;
  final String sessionDate; // YYYY-MM-DD
  final String startTime;   // HH:mm:ss
  final String endTime;     // HH:mm:ss

  const CreateLectureSessionPayload({
    required this.courseOfferingId,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() => {
    'courseOfferingId': courseOfferingId,
    'sessionDate': sessionDate,
    'startTime': startTime,
    'endTime': endTime,
  };
}

