import 'package:flutter/foundation.dart';

/// Standing classification based on student attendance relative to institutional cutoffs.
enum AttendanceStanding {
  good,
  nearCutoff,
  attention;

  String get label => switch (this) {
        AttendanceStanding.good => 'Good',
        AttendanceStanding.nearCutoff => 'Near cutoff',
        AttendanceStanding.attention => 'Attention',
      };

  String get overviewBadgeLabel => switch (this) {
        AttendanceStanding.good => 'Good Attendance',
        AttendanceStanding.nearCutoff => 'Near Cutoff',
        AttendanceStanding.attention => 'Attention Required',
      };

  static AttendanceStanding fromPercentage(double percentage) {
    if (percentage >= 80.0) return AttendanceStanding.good;
    if (percentage >= 75.0) return AttendanceStanding.nearCutoff;
    return AttendanceStanding.attention;
  }
}

/// Status of student attendance for an individual conducted lecture session.
enum SessionAttendanceStatus {
  present,
  absent;

  String get label => switch (this) {
        SessionAttendanceStatus.present => 'Present',
        SessionAttendanceStatus.absent => 'Absent',
      };
}

/// Filter criteria for lecture session history logs.
enum AttendanceFilter {
  all,
  present,
  absent;

  String get label => switch (this) {
        AttendanceFilter.all => 'All',
        AttendanceFilter.present => 'Present',
        AttendanceFilter.absent => 'Absent',
      };
}

/// Domain exception for attendance operations.
class AttendanceException implements Exception {
  final String message;

  const AttendanceException(this.message);

  @override
  String toString() => 'AttendanceException: $message';
}

/// Immutable domain model representing a single conducted lecture session record.
@immutable
class LectureSessionRecord implements Comparable<LectureSessionRecord> {
  final String id;
  final String courseOfferingId;
  final int sessionNumber;
  final String topicTitle;
  final DateTime sessionDate;
  final String startTime;
  final String endTime;
  final SessionAttendanceStatus status;
  final String sessionType;
  final String room;
  final String teacherName;
  final bool isDemonstrationData;

  const LectureSessionRecord({
    required this.id,
    required this.courseOfferingId,
    required this.sessionNumber,
    required this.topicTitle,
    required this.sessionDate,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.sessionType,
    required this.room,
    required this.teacherName,
    this.isDemonstrationData = true,
  });

  String get timeRange => '$startTime - $endTime';
  bool get isPresent => status == SessionAttendanceStatus.present;
  bool get isAbsent => status == SessionAttendanceStatus.absent;

  @override
  int compareTo(LectureSessionRecord other) =>
      other.sessionDate.compareTo(sessionDate); // Reverse chronological

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LectureSessionRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          courseOfferingId == other.courseOfferingId &&
          sessionNumber == other.sessionNumber &&
          topicTitle == other.topicTitle &&
          sessionDate == other.sessionDate &&
          startTime == other.startTime &&
          endTime == other.endTime &&
          status == other.status &&
          sessionType == other.sessionType &&
          room == other.room &&
          teacherName == other.teacherName &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        id,
        courseOfferingId,
        sessionNumber,
        topicTitle,
        sessionDate,
        startTime,
        endTime,
        status,
        sessionType,
        room,
        teacherName,
        isDemonstrationData,
      );
}

/// Immutable attendance record for a single registered subject offering.
///
/// Distinguishes authoritative cumulative semester totals ([attendedSessions], [totalSessions])
/// from available recent session logs ([recentSessionRecords]).
@immutable
class SubjectAttendance {
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String teacherName;
  final int attendedSessions;
  final int totalSessions;
  final double requiredMinimumPercentage;
  final List<LectureSessionRecord> recentSessionRecords;
  final String? insightMessage;
  final bool isDemonstrationData;

  SubjectAttendance({
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.teacherName,
    required this.attendedSessions,
    required this.totalSessions,
    this.requiredMinimumPercentage = 75.0,
    required List<LectureSessionRecord> recentSessionRecords,
    this.insightMessage,
    this.isDemonstrationData = true,
  }) : recentSessionRecords = List<LectureSessionRecord>.unmodifiable(
          List<LectureSessionRecord>.of(recentSessionRecords)..sort(),
        );

  int get absentSessions => totalSessions - attendedSessions;

  /// Formula 1: Current attendance percentage.
  double get percentage =>
      totalSessions > 0 ? (attendedSessions / totalSessions) * 100.0 : 0.0;

  AttendanceStanding get standing =>
      AttendanceStanding.fromPercentage(percentage);

  bool get isBelowCutoff => percentage < requiredMinimumPercentage;

  bool get hasCompleteSessionLog =>
      recentSessionRecords.length == totalSessions;

  /// Formula 2: Sessions above minimum required attended count for the current total held.
  int get sessionsAboveMinimumRequirement {
    if (totalSessions == 0) return 0;
    final minimumRequired =
        (totalSessions * (requiredMinimumPercentage / 100.0)).ceil();
    return attendedSessions - minimumRequired;
  }

  /// Formula 3: Maximum additional consecutive absences permitted before dropping below 75%.
  int get maximumPermissibleAbsences {
    if (totalSessions == 0 || percentage < requiredMinimumPercentage) return 0;
    final rate = requiredMinimumPercentage / 100.0;
    final maxAbsences =
        ((attendedSessions - rate * totalSessions) / rate).floor();
    return maxAbsences > 0 ? maxAbsences : 0;
  }

  /// Formula 4: Additional consecutive attended sessions required to reach 75% cutoff.
  int get sessionsRequiredToReachCutoff {
    if (totalSessions == 0 || percentage >= requiredMinimumPercentage) return 0;
    final deficit = 3 * totalSessions - 4 * attendedSessions;
    return deficit > 0 ? deficit : 0;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectAttendance &&
          runtimeType == other.runtimeType &&
          courseOfferingId == other.courseOfferingId &&
          courseCode == other.courseCode &&
          courseTitle == other.courseTitle &&
          teacherName == other.teacherName &&
          attendedSessions == other.attendedSessions &&
          totalSessions == other.totalSessions &&
          requiredMinimumPercentage == other.requiredMinimumPercentage &&
          listEquals(recentSessionRecords, other.recentSessionRecords) &&
          insightMessage == other.insightMessage &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        courseOfferingId,
        courseCode,
        courseTitle,
        teacherName,
        attendedSessions,
        totalSessions,
        requiredMinimumPercentage,
        Object.hashAll(recentSessionRecords),
        insightMessage,
        isDemonstrationData,
      );
}

/// Immutable aggregate attendance overview derived dynamically from enrolled subjects.
@immutable
class StudentAttendanceOverview {
  final String studentId;
  final String academicTerm;
  final String academicYear;
  final double requiredMinimumPercentage;
  final List<SubjectAttendance> subjects;
  final bool isDemonstrationData;

  StudentAttendanceOverview({
    required this.studentId,
    this.academicTerm = 'BCA Semester V',
    this.academicYear = 'Academic Year 2026–27',
    this.requiredMinimumPercentage = 75.0,
    required List<SubjectAttendance> subjects,
    this.isDemonstrationData = true,
  }) : subjects = List<SubjectAttendance>.unmodifiable(List.of(subjects));

  factory StudentAttendanceOverview.empty(
    String studentId, {
    String academicTerm = 'BCA Semester V',
    String academicYear = 'Academic Year 2026–27',
  }) {
    return StudentAttendanceOverview(
      studentId: studentId,
      academicTerm: academicTerm,
      academicYear: academicYear,
      subjects: const <SubjectAttendance>[],
      isDemonstrationData: true,
    );
  }

  int get overallAttended =>
      subjects.fold(0, (sum, sub) => sum + sub.attendedSessions);

  int get overallTotal =>
      subjects.fold(0, (sum, sub) => sum + sub.totalSessions);

  int get overallAbsent => overallTotal - overallAttended;

  double get overallPercentage =>
      overallTotal > 0 ? (overallAttended / overallTotal) * 100.0 : 0.0;

  AttendanceStanding get overallStanding =>
      AttendanceStanding.fromPercentage(overallPercentage);

  int get activeModulesCount => subjects.length;

  /// Maximum additional consecutive absences permitted across overall lectures before dropping below minimum requirement.
  int get maximumPermissibleAbsences {
    if (overallTotal == 0 || overallPercentage < requiredMinimumPercentage) return 0;
    final rate = requiredMinimumPercentage / 100.0;
    final maxAbsences =
        ((overallAttended - rate * overallTotal) / rate).floor();
    return maxAbsences > 0 ? maxAbsences : 0;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentAttendanceOverview &&
          runtimeType == other.runtimeType &&
          studentId == other.studentId &&
          academicTerm == other.academicTerm &&
          academicYear == other.academicYear &&
          requiredMinimumPercentage == other.requiredMinimumPercentage &&
          listEquals(subjects, other.subjects) &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        studentId,
        academicTerm,
        academicYear,
        requiredMinimumPercentage,
        Object.hashAll(subjects),
        isDemonstrationData,
      );
}
