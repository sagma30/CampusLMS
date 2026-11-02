import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/dashboard/models/student_dashboard_data.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/circular_progress_ring.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';
import 'package:frontend/src/shared/widgets/section_header.dart';

/// Student Dashboard Screen
/// Faithfully reproduces the layout and design from `docs/ui-references/student-dashboard.png`.
class StudentDashboardScreen extends StatelessWidget {
  final StudentProfileData profile;
  final bool isProfileLoading;
  final String? profileErrorMessage;
  final VoidCallback? onProfileRetry;
  final List<LectureScheduleItem> schedule;
  final AttendanceOverviewData attendance;
  final bool isAttendanceLoading;
  final String? attendanceErrorMessage;
  final VoidCallback? onAttendanceRetry;
  final AssignmentSummaryData? assignment;
  final bool isAssignmentLoading;
  final String? assignmentErrorMessage;
  final VoidCallback? onAssignmentRetry;
  final int? pendingAssignmentsCount;
  final NoticeData notice;
  final List<RecentActivityItem> recentActivities;
  final ValueChanged<String>? onQuickActionTap;
  final VoidCallback? onScheduleTap;
  final VoidCallback? onAttendanceDetailsTap;
  final VoidCallback? onAssignmentSubmitTap;
  final VoidCallback? onNoticeViewTap;
  final VoidCallback? onActivityViewAllTap;
  final ValueChanged<RecentActivityItem>? onActivityItemTap;

  const StudentDashboardScreen({
    super.key,
    this.profile = MockStudentDashboardData.profile,
    this.isProfileLoading = false,
    this.profileErrorMessage,
    this.onProfileRetry,
    this.schedule = MockStudentDashboardData.todaySchedule,
    this.attendance = MockStudentDashboardData.attendance,
    this.isAttendanceLoading = false,
    this.attendanceErrorMessage,
    this.onAttendanceRetry,
    this.assignment = MockStudentDashboardData.assignment,
    this.isAssignmentLoading = false,
    this.assignmentErrorMessage,
    this.onAssignmentRetry,
    this.pendingAssignmentsCount,
    this.notice = MockStudentDashboardData.notice,
    this.recentActivities = MockStudentDashboardData.recentActivities,
    this.onQuickActionTap,
    this.onScheduleTap,
    this.onAttendanceDetailsTap,
    this.onAssignmentSubmitTap,
    this.onNoticeViewTap,
    this.onActivityViewAllTap,
    this.onActivityItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: SafeArea(
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(overscroll: false),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreetingHeader(),
                const SizedBox(height: 16),
                _buildQuickActionGrid(),
                const SizedBox(height: 20),
                _buildTodayScheduleSection(),
                const SizedBox(height: 20),
                _buildAttendanceSection(),
                const SizedBox(height: 20),
                _buildAssignmentsSection(),
                const SizedBox(height: 16),
                _buildNoticeBanner(),
                const SizedBox(height: 20),
                _buildRecentActivitySection(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 1. Greeting Header
  Widget _buildGreetingHeader() {
    if (isProfileLoading) {
      return Container(
        key: const Key('profile_loading_view'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                key: Key('profile_loading_indicator'),
                strokeWidth: 2,
                color: AppColors.brandRed,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading student profile...',
              style: AppTypography.caption.copyWith(fontSize: 13),
            ),
          ],
        ),
      );
    }

    if (profileErrorMessage != null) {
      return Container(
        key: const Key('profile_error_view'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.brandRed, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Profile Unavailable',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profileErrorMessage!,
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            if (onProfileRetry != null)
              TextButton(
                key: const Key('profile_retry_button'),
                onPressed: onProfileRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandRed,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    final rollLabel = profile.rollNumber.startsWith('Roll ')
        ? profile.rollNumber
        : 'Roll ${profile.rollNumber}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${profile.name}',
                style: AppTypography.pageTitle,
              ),
              const SizedBox(height: 4),
              Text(
                '${profile.institution} • ${profile.programAndSemester}',
                style: AppTypography.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        PillBadge(
          key: const Key('student_roll_badge'),
          label: rollLabel,
          backgroundColor: AppColors.brandRedLight,
          textColor: AppColors.brandRedDark,
          borderColor: AppColors.brandRedBorder,
          leading: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.brandRedDark,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }

  // 2. Quick Action Grid (4 pills in a row)
  Widget _buildQuickActionGrid() {
    final List<_QuickActionConfig> actions = [
      const _QuickActionConfig(
        id: 'courses',
        label: 'Courses',
        icon: Icons.school_outlined,
        iconColor: Color(0xFF991B1B),
        containerBg: Color(0xFFFDF2F2),
      ),
      const _QuickActionConfig(
        id: 'attendance',
        label: 'Attendance',
        icon: Icons.checklist_rounded,
        iconColor: Color(0xFF16A34A),
        containerBg: Color(0xFFF0FDF4),
      ),
      const _QuickActionConfig(
        id: 'tasks',
        label: 'Tasks',
        icon: Icons.assignment_outlined,
        iconColor: Color(0xFFCA8A04),
        containerBg: Color(0xFFFEFCE8),
      ),
      const _QuickActionConfig(
        id: 'materials',
        label: 'Materials',
        icon: Icons.folder_outlined,
        iconColor: Color(0xFF475569),
        containerBg: Color(0xFFF8FAFC),
      ),
    ];

    return Row(
      children: actions.map((act) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              key: Key('quick_action_${act.id}'),
              onTap: () => onQuickActionTap?.call(act.id),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: act.containerBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(act.icon, color: act.iconColor, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      act.label,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textNavy,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 3. Today's Schedule Section
  Widget _buildTodayScheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: "Today's Schedule",
          inlineBadge: const PillBadge(
            label: 'Tue, 15 Sep',
            backgroundColor: Color(0xFFF1F5F9),
            textColor: AppColors.textNavy,
            fontSize: 11,
          ),
          trailing: const Text(
            '3 of 5 completed',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          key: const Key('today_schedule_card'),
          onTap: onScheduleTap,
          behavior: HitTestBehavior.opaque,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                // 1. Ongoing Lecture (NOW) with crimson accent bar
                _buildOngoingLectureItem(schedule.firstWhere(
                  (s) => s.status == ScheduleStatus.ongoing,
                  orElse: () => schedule[0],
                )),
                const Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
                // 2. Next Lecture
                _buildNextLectureItem(schedule.firstWhere(
                  (s) => s.status == ScheduleStatus.next,
                  orElse: () => schedule[1],
                )),
                const Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
                // 3. Completed Lecture
                _buildCompletedLectureItem(schedule.firstWhere(
                  (s) => s.status == ScheduleStatus.completed,
                  orElse: () => schedule[2],
                )),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOngoingLectureItem(LectureScheduleItem item) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 4,
            decoration: const BoxDecoration(
              color: AppColors.brandRedDark,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(16)),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PillBadge(
                        label: '● NOW',
                        backgroundColor: Color(0xFF991B1B),
                        textColor: Colors.white,
                        fontSize: 10,
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        item.badgeText ?? 'Ends in 25m',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandRedDark,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        item.timeRange,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.subjectCodeAndTitle,
                    style: AppTypography.cardTitle,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.textSubtle, width: 1.5),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.subtitle,
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNextLectureItem(LectureScheduleItem item) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '● NEXT • ${item.timeRange}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandRedDark,
                ),
              ),
              const Spacer(),
              if (item.badgeText != null)
                PillBadge(
                  label: item.badgeText!,
                  backgroundColor: const Color(0xFFF1F5F9),
                  textColor: AppColors.textNavy,
                  fontSize: 10,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.subjectCodeAndTitle,
            style: AppTypography.cardTitle,
          ),
          const SizedBox(height: 4),
          Text(
            item.subtitle,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildCompletedLectureItem(LectureScheduleItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(
              color: AppColors.greenLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check,
              size: 12,
              color: AppColors.green,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${item.timeRange} • ${item.subjectCodeAndTitle}',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textNavy,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const PillBadge(
            label: 'Completed',
            backgroundColor: AppColors.greenLight,
            textColor: AppColors.green,
            fontSize: 10,
          ),
        ],
      ),
    );
  }

  // 4. Attendance Section
  Widget _buildAttendanceSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Attendance',
          actionLabel: 'Details →',
          onActionTap: onAttendanceDetailsTap,
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: _buildAttendanceCardContent(),
        ),
      ],
    );
  }

  Widget _buildAttendanceCardContent() {
    if (isAttendanceLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: CircularProgressIndicator(
            key: Key('attendance_loading_indicator'),
            strokeWidth: 2.5,
            color: AppColors.brandRed,
          ),
        ),
      );
    }

    if (attendanceErrorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          key: const Key('attendance_error_view'),
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.brandRed,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Attendance Unavailable',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    attendanceErrorMessage!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (onAttendanceRetry != null)
              TextButton(
                key: const Key('attendance_retry_button'),
                onPressed: onAttendanceRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandRed,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircularProgressRing(
              percentage: attendance.overallPercentage.toDouble(),
              size: 56,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        attendance.standingStatus,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: attendance.totalSessions == 0
                              ? AppColors.textSubtle
                              : (attendance.overallPercentage <
                                      attendance.minPercentage
                                  ? AppColors.brandRedDark
                                  : (attendance.overallPercentage < 80
                                      ? AppColors.amber
                                      : AppColors.green)),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${attendance.attendedSessions} / ${attendance.totalSessions} Sessions • Min ${attendance.minPercentage}%',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'ALLOWED LEAVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textMuted,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${attendance.safeLeaveSessions} safe sessions',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: attendance.safeLeaveSessions > 0
                        ? AppColors.green
                        : (attendance.overallPercentage <
                                    attendance.minPercentage &&
                                attendance.totalSessions > 0
                            ? AppColors.brandRedDark
                            : AppColors.amber),
                  ),
                ),
              ],
            ),
          ],
        ),
        if (attendance.watchlist.isNotEmpty) ...[
          const SizedBox(height: 16),
          // Subject Watchlist Box (Alert Box)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.amberBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.amberBorder, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      size: 16,
                      color: AppColors.amber,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Subject Watchlist',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: onAttendanceDetailsTap,
                      child: const Text(
                        'Details →',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: attendance.watchlist.map((sub) {
                    return PillBadge(
                      key: Key('watchlist_pill_${sub.subjectName}'),
                      label: '${sub.subjectName} • ${sub.percentage}%',
                      backgroundColor: sub.isWarning ? AppColors.redLight : Colors.white,
                      textColor: sub.isWarning ? AppColors.red : AppColors.textNavy,
                      borderColor: sub.isWarning ? AppColors.redBorder : AppColors.amberBorder,
                      fontSize: 11,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  // 5. Assignments Section
  Widget _buildAssignmentsSection() {
    final String trailingText = isAssignmentLoading
        ? 'Loading...'
        : (assignmentErrorMessage != null
            ? 'Unavailable'
            : '${pendingAssignmentsCount ?? (assignment != null ? 1 : 0)} Pending');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Assignments •',
          trailing: Text(
            trailingText,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildAssignmentCardContent(),
      ],
    );
  }

  Widget _buildAssignmentCardContent() {
    if (isAssignmentLoading && assignment == null) {
      return const AppCard(
        key: Key('assignment_loading_card'),
        padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Center(
          child: CircularProgressIndicator(
            key: Key('assignment_loading_indicator'),
            strokeWidth: 2.5,
            color: AppColors.brandRed,
          ),
        ),
      );
    }

    if (assignmentErrorMessage != null && assignment == null) {
      return AppCard(
        key: const Key('assignment_error_card'),
        padding: const EdgeInsets.all(16),
        child: Row(
          key: const Key('assignment_error_view'),
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: AppColors.brandRed,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assignments Unavailable',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textNavy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    assignmentErrorMessage!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            if (onAssignmentRetry != null)
              TextButton(
                key: const Key('assignment_retry_button'),
                onPressed: onAssignmentRetry,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.brandRed,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Retry'),
              ),
          ],
        ),
      );
    }

    if (assignment == null) {
      return AppCard(
        key: const Key('assignment_empty_card'),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.greenLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                color: AppColors.green,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All caught up!',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textNavy,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'No pending assignments due.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final currentAssignment = assignment!;
    return AppCard(
      key: const Key('assignment_summary_card'),
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: InkWell(
        key: const Key('assignment_card_inkwell'),
        onTap: onAssignmentSubmitTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  currentAssignment.courseHeader,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.brandRedDark,
                  ),
                ),
                const Spacer(),
                PillBadge(
                  label: currentAssignment.dueBadge,
                  backgroundColor: AppColors.redLight,
                  textColor: AppColors.brandRedDark,
                  leading: const Icon(
                    Icons.access_time_filled_rounded,
                    size: 12,
                    color: AppColors.brandRedDark,
                  ),
                  fontSize: 11,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              currentAssignment.title,
              style: AppTypography.cardTitle,
            ),
            const SizedBox(height: 4),
            Text(
              currentAssignment.description,
              style: AppTypography.caption,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 15,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  currentAssignment.deadlineText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textNavy,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  key: const Key('assignment_submit_button'),
                  onPressed: onAssignmentSubmitTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRedDark,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: const Size(0, 36),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Submit',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 6. Institutional Notice Banner
  Widget _buildNoticeBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.slateCardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xFFDC2626),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notice.tag,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  notice.title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton(
            key: const Key('notice_view_button'),
            onPressed: onNoticeViewTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFF475569)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              minimumSize: const Size(0, 32),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            child: const Text(
              'View',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // 7. Recent Activity Section
  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Recent Activity',
          actionLabel: 'View All',
          onActionTap: onActivityViewAllTap,
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: List.generate(recentActivities.length, (index) {
              final item = recentActivities[index];
              return Column(
                children: [
                  GestureDetector(
                    key: Key('recent_activity_item_$index'),
                    behavior: HitTestBehavior.opaque,
                    onTap: (item.materialId != null || item.assignmentId != null)
                        ? () => onActivityItemTap?.call(item)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: item.iconType == ActivityIconType.pdf
                                  ? const Color(0xFFFEE2E2)
                                  : AppColors.greenLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              item.iconType == ActivityIconType.pdf
                                  ? Icons.picture_as_pdf_rounded
                                  : Icons.verified_outlined,
                              size: 18,
                              color: item.iconType == ActivityIconType.pdf
                                  ? const Color(0xFFDC2626)
                                  : AppColors.green,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.subtitle,
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                          if (item.hasDownload)
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.download_rounded,
                                size: 16,
                                color: AppColors.textNavy,
                              ),
                            )
                          else if (item.badgeText != null)
                            PillBadge(
                              label: item.badgeText!,
                              backgroundColor: AppColors.greenLight,
                              textColor: AppColors.green,
                              fontSize: 10,
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (index < recentActivities.length - 1)
                    const Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _QuickActionConfig {
  final String id;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color containerBg;

  const _QuickActionConfig({
    required this.id,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.containerBg,
  });
}
