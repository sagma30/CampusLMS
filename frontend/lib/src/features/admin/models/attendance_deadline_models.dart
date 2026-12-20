/// Models for Administrative Attendance Deadline Extensions.
library;

class AttendanceExtensionModel {
  final int id;
  final int lectureSessionId;
  final DateTime extendedDeadline;
  final String reason;
  final int grantedByUserId;
  final String grantedByUserName;
  final DateTime createdAt;
  final bool isCurrentlyActive;

  const AttendanceExtensionModel({
    required this.id,
    required this.lectureSessionId,
    required this.extendedDeadline,
    required this.reason,
    required this.grantedByUserId,
    required this.grantedByUserName,
    required this.createdAt,
    required this.isCurrentlyActive,
  });

  factory AttendanceExtensionModel.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['id'];
    final dynamic sessionVal = json['lectureSessionId'];
    final dynamic granterVal = json['grantedByUserId'];

    return AttendanceExtensionModel(
      id: idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0),
      lectureSessionId: sessionVal is num ? sessionVal.toInt() : (int.tryParse('$sessionVal') ?? 0),
      extendedDeadline: DateTime.tryParse(json['extendedDeadline'] as String? ?? '') ?? DateTime.now(),
      reason: json['reason'] as String? ?? '',
      grantedByUserId: granterVal is num ? granterVal.toInt() : (int.tryParse('$granterVal') ?? 0),
      grantedByUserName: json['grantedByUserName'] as String? ?? 'Administrator',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      isCurrentlyActive: json['isCurrentlyActive'] as bool? ?? false,
    );
  }
}

class LectureSessionExtensionStatusModel {
  final int lectureSessionId;
  final int courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final int? teacherProfileId;
  final String? teacherName;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final String sessionStatus;
  final DateTime standardDeadline;
  final DateTime effectiveDeadline;
  final bool extensionActive;
  final bool standardWindowClosed;
  final bool canSubmit;
  final String? currentReason;
  final List<AttendanceExtensionModel> extensionHistory;

  const LectureSessionExtensionStatusModel({
    required this.lectureSessionId,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    this.teacherProfileId,
    this.teacherName,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.sessionStatus,
    required this.standardDeadline,
    required this.effectiveDeadline,
    required this.extensionActive,
    required this.standardWindowClosed,
    required this.canSubmit,
    this.currentReason,
    required this.extensionHistory,
  });

  factory LectureSessionExtensionStatusModel.fromJson(Map<String, dynamic> json) {
    final dynamic idVal = json['lectureSessionId'];
    final dynamic offeringVal = json['courseOfferingId'];
    final dynamic teacherVal = json['teacherProfileId'];

    final dynamic rawHistory = json['extensionHistory'];
    final List<AttendanceExtensionModel> history = [];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map<String, dynamic>) {
          history.add(AttendanceExtensionModel.fromJson(item));
        }
      }
    }

    return LectureSessionExtensionStatusModel(
      lectureSessionId: idVal is num ? idVal.toInt() : (int.tryParse('$idVal') ?? 0),
      courseOfferingId: offeringVal is num ? offeringVal.toInt() : (int.tryParse('$offeringVal') ?? 0),
      courseCode: json['courseCode'] as String? ?? '',
      courseTitle: json['courseTitle'] as String? ?? '',
      teacherProfileId: teacherVal is num ? teacherVal.toInt() : int.tryParse('$teacherVal'),
      teacherName: json['teacherName'] as String?,
      sessionDate: DateTime.tryParse(json['sessionDate'] as String? ?? '') ?? DateTime.now(),
      startTime: json['startTime'] as String? ?? '',
      endTime: json['endTime'] as String? ?? '',
      sessionStatus: json['sessionStatus'] as String? ?? 'CONDUCTED',
      standardDeadline: DateTime.tryParse(json['standardDeadline'] as String? ?? '') ?? DateTime.now(),
      effectiveDeadline: DateTime.tryParse(json['effectiveDeadline'] as String? ?? '') ?? DateTime.now(),
      extensionActive: json['extensionActive'] as bool? ?? false,
      standardWindowClosed: json['standardWindowClosed'] as bool? ?? false,
      canSubmit: json['canSubmit'] as bool? ?? true,
      currentReason: json['currentReason'] as String?,
      extensionHistory: history,
    );
  }
}

class GrantAttendanceExtensionRequest {
  final DateTime extendedDeadline;
  final String reason;

  const GrantAttendanceExtensionRequest({
    required this.extendedDeadline,
    required this.reason,
  });

  Map<String, dynamic> toJson() => {
    'extendedDeadline': extendedDeadline.toUtc().toIso8601String(),
    'reason': reason.trim(),
  };
}

