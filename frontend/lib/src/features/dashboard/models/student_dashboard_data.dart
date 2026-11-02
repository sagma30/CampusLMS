import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';

// Data models for Student Dashboard.
// Separates domain data representation from presentation widgets.

class StudentProfileData {
  final String name;
  final String rollNumber;
  final String institution;
  final String programAndSemester;

  const StudentProfileData({
    required this.name,
    required this.rollNumber,
    required this.institution,
    required this.programAndSemester,
  });
}

enum ScheduleStatus { ongoing, next, completed }

class LectureScheduleItem {
  final String subjectCodeAndTitle;
  final String subtitle;
  final String timeRange;
  final ScheduleStatus status;
  final String? badgeText;

  const LectureScheduleItem({
    required this.subjectCodeAndTitle,
    required this.subtitle,
    required this.timeRange,
    required this.status,
    this.badgeText,
  });
}

class SubjectWatchlistItem {
  final String subjectName;
  final int percentage;
  final bool isWarning; // True when percentage <= 75% per Rule §5

  const SubjectWatchlistItem({
    required this.subjectName,
    required this.percentage,
    required this.isWarning,
  });
}

class AttendanceOverviewData {
  final int overallPercentage;
  final int attendedSessions;
  final int totalSessions;
  final int minPercentage;
  final String standingStatus;
  final int safeLeaveSessions;
  final List<SubjectWatchlistItem> watchlist;

  const AttendanceOverviewData({
    required this.overallPercentage,
    required this.attendedSessions,
    required this.totalSessions,
    required this.minPercentage,
    required this.standingStatus,
    required this.safeLeaveSessions,
    required this.watchlist,
  });

  /// Derives dashboard attendance representation from authoritative [StudentAttendanceOverview].
  ///
  /// Strictly respects:
  /// - Server overall percentage and attended/total session counts.
  /// - Mathematically sound overall permissible leave calculation (avoids summing subject values).
  /// - Watchlist items mapped with `isWarning` when individual subject is below cutoff (<= 75%).
  factory AttendanceOverviewData.fromStudentOverview(
    StudentAttendanceOverview overview,
  ) {
    final watchlist = overview.subjects.map((s) {
      final name = s.courseTitle.isNotEmpty ? s.courseTitle : s.courseCode;
      return SubjectWatchlistItem(
        subjectName: name,
        percentage: s.percentage.round(),
        isWarning: s.isBelowCutoff,
      );
    }).toList();

    final standingLabel = overview.overallTotal == 0
        ? 'No Sessions Yet'
        : switch (overview.overallStanding) {
            AttendanceStanding.good => 'Good Standing',
            AttendanceStanding.nearCutoff => 'Near Cutoff',
            AttendanceStanding.attention => 'Attention Required',
          };

    return AttendanceOverviewData(
      overallPercentage: overview.overallPercentage.round(),
      attendedSessions: overview.overallAttended,
      totalSessions: overview.overallTotal,
      minPercentage: overview.requiredMinimumPercentage.round(),
      standingStatus: standingLabel,
      safeLeaveSessions: overview.maximumPermissibleAbsences,
      watchlist: watchlist,
    );
  }
}

class AssignmentSummaryData {
  final String courseHeader;
  final String dueBadge;
  final String title;
  final String description;
  final String deadlineText;
  final String? assignmentId;
  final String? courseOfferingId;
  final String? courseCode;
  final String? courseTitle;

  const AssignmentSummaryData({
    required this.courseHeader,
    required this.dueBadge,
    required this.title,
    required this.description,
    required this.deadlineText,
    this.assignmentId,
    this.courseOfferingId,
    this.courseCode,
    this.courseTitle,
  });

  /// Maps an authoritative [AssignmentItem] into the dashboard assignment card representation.
  factory AssignmentSummaryData.fromAssignmentItem(
    AssignmentItem item, {
    DateTime? now,
  }) {
    final ref = now ?? DateTime.now();
    final courseHeader = item.courseTitle.isNotEmpty && item.courseCode.isNotEmpty
        ? '${item.courseTitle.toUpperCase()} • ${item.courseCode.toUpperCase()}'
        : (item.courseCode.isNotEmpty
            ? item.courseCode.toUpperCase()
            : (item.courseTitle.isNotEmpty ? item.courseTitle.toUpperCase() : 'ASSIGNMENT'));

    final diff = item.deadline.difference(ref);
    final isSameDay = item.deadline.year == ref.year &&
        item.deadline.month == ref.month &&
        item.deadline.day == ref.day;
    final tomorrow = ref.add(const Duration(days: 1));
    final isTomorrow = item.deadline.year == tomorrow.year &&
        item.deadline.month == tomorrow.month &&
        item.deadline.day == tomorrow.day;

    final String dueBadge;
    if (item.isPastDeadline(ref)) {
      dueBadge = 'Overdue';
    } else if (isSameDay) {
      dueBadge = 'Due Today';
    } else if (isTomorrow) {
      dueBadge = 'Due Tomorrow';
    } else {
      final days = diff.inDays > 0 ? diff.inDays : 1;
      dueBadge = 'Due in ${days}d';
    }

    return AssignmentSummaryData(
      courseHeader: courseHeader,
      dueBadge: dueBadge,
      title: item.title,
      description: item.description,
      deadlineText: formatDeadlineText(item.deadline, ref),
      assignmentId: item.id,
      courseOfferingId: item.courseOfferingId,
      courseCode: item.courseCode,
      courseTitle: item.courseTitle,
    );
  }

  static String formatDeadlineText(DateTime deadline, [DateTime? now]) {
    final ref = now ?? DateTime.now();
    final hour = deadline.hour;
    final minute = deadline.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final timeStr = '$displayHour:$minute $period';

    final isSameDay = deadline.year == ref.year &&
        deadline.month == ref.month &&
        deadline.day == ref.day;
    final tomorrow = ref.add(const Duration(days: 1));
    final isTomorrow = deadline.year == tomorrow.year &&
        deadline.month == tomorrow.month &&
        deadline.day == tomorrow.day;

    if (isSameDay || isTomorrow) {
      return timeStr;
    }

    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final monthStr = months[deadline.month - 1];
    return '${deadline.day} $monthStr · $timeStr';
  }
}

class NoticeData {
  final String tag;
  final String title;

  const NoticeData({
    required this.tag,
    required this.title,
  });
}

enum ActivityIconType { pdf, graded }

class RecentActivityItem {
  final String title;
  final String subtitle;
  final ActivityIconType iconType;
  final String? badgeText;
  final bool hasDownload;
  final String? materialId;
  final String? assignmentId;
  final String? courseOfferingId;
  final String? courseCode;
  final String? courseTitle;

  const RecentActivityItem({
    required this.title,
    required this.subtitle,
    required this.iconType,
    this.badgeText,
    this.hasDownload = false,
    this.materialId,
    this.assignmentId,
    this.courseOfferingId,
    this.courseCode,
    this.courseTitle,
  });
}

/// Explicit sample mock data source for laptop demonstration.
/// Does not claim connection to live database.
class MockStudentDashboardData {
  static const StudentProfileData profile = StudentProfileData(
    name: 'Saniya',
    rollNumber: '#24',
    institution: 'MET Institute of Management',
    programAndSemester: 'BCA Semester V',
  );

  static const List<LectureScheduleItem> todaySchedule = [
    LectureScheduleItem(
      subjectCodeAndTitle: 'UI/UX Design – MJ-302',
      subtitle: 'Mrs. Shubhangi Phade • Lecture 2',
      timeRange: '11:00 AM - 12:00 PM',
      status: ScheduleStatus.ongoing,
      badgeText: 'Ends in 25m',
    ),
    LectureScheduleItem(
      subjectCodeAndTitle: 'Java LAB (P)',
      subtitle: 'ND & Ms. Sujata Kangune',
      timeRange: '12:45 - 2:45 PM',
      status: ScheduleStatus.next,
      badgeText: '2h Lab',
    ),
    LectureScheduleItem(
      subjectCodeAndTitle: 'Software Engineering',
      subtitle: 'Software Engine',
      timeRange: '10:00 - 11:00 AM',
      status: ScheduleStatus.completed,
      badgeText: 'Completed',
    ),
  ];

  static const AttendanceOverviewData attendance = AttendanceOverviewData(
    overallPercentage: 85,
    attendedSessions: 142,
    totalSessions: 167,
    minPercentage: 75,
    standingStatus: 'Good Standing',
    safeLeaveSessions: 16,
    watchlist: [
      SubjectWatchlistItem(
        subjectName: 'Cloud Computing',
        percentage: 78,
        isWarning: false,
      ),
      SubjectWatchlistItem(
        subjectName: 'Entrepreneurship',
        percentage: 65,
        isWarning: true, // <= 75% triggers attendance warning chip
      ),
    ],
  );

  static const AssignmentSummaryData assignment = AssignmentSummaryData(
    courseHeader: 'UI/UX DESIGN • MJ-302',
    dueBadge: 'Due Tomorrow',
    title: 'Interactive Mobile Wireframes',
    description: 'Figma prototype submission & specs',
    deadlineText: '11:59 PM',
    assignmentId: 'asgn-uiux-1',
    courseOfferingId: 'offering-mj302',
    courseCode: 'MJ-302',
    courseTitle: 'UI/UX Design',
  );

  static const NoticeData notice = NoticeData(
    tag: 'NOTICE • MET IOM',
    title: 'Mid-Term Examination Schedule Released',
  );

  static const List<RecentActivityItem> recentActivities = [
    RecentActivityItem(
      title: 'Unit 4 - Micro-interactions.pdf',
      subtitle: 'UI/UX Design • 2h ago',
      iconType: ActivityIconType.pdf,
      hasDownload: true,
      materialId: 'mat-uiux-u4-1',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
    ),
    RecentActivityItem(
      title: 'Java Lab Practical 2',
      subtitle: 'Java Programming • Graded',
      iconType: ActivityIconType.graded,
      badgeText: 'Grade A+',
      assignmentId: 'asgn-java-2',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Java LAB (P)',
    ),
  ];
}
