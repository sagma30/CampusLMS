import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/attendance/teacher_roster_attendance_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';
import 'package:frontend/src/shared/widgets/section_header.dart';

/// Teacher Dashboard Screen.
/// Follows the visual hierarchy and design tokens of the approved Campus LMS design system.
class TeacherDashboardScreen extends StatefulWidget {
  final String teacherIdentifier;
  final String teacherName;
  final TeacherAttendanceRepository attendanceRepository;
  final VoidCallback? onSignOut;

  const TeacherDashboardScreen({
    super.key,
    required this.teacherIdentifier,
    this.teacherName = 'Faculty Member',
    required this.attendanceRepository,
    this.onSignOut,
  });

  @override
  State<TeacherDashboardScreen> createState() => _TeacherDashboardScreenState();
}

class _TeacherDashboardScreenState extends State<TeacherDashboardScreen> {
  bool _isLoadingLectures = true;
  String? _lecturesError;
  Exception? _lastException;
  List<TeacherLectureSession> _lectures = [];

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadLectures();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadLectures() async {
    setState(() {
      _isLoadingLectures = true;
      _lecturesError = null;
      _lastException = null;
    });

    try {
      final lectures = await widget.attendanceRepository.getAuthorizedLectures();
      if (!mounted) return;
      setState(() {
        _lectures = lectures;
        _isLoadingLectures = false;
      });
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLectures = false;
        _lecturesError = e.message;
        _lastException = e;
      });
    } on ForbiddenException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLectures = false;
        _lecturesError = e.message;
        _lastException = e;
      });
    } on NetworkException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLectures = false;
        _lecturesError = e.message;
        _lastException = e;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLectures = false;
        _lecturesError = e.toString().replaceFirst('Exception: ', '');
        _lastException = e;
      });
    }
  }

  void _openRosterScreen(TeacherLectureSession lecture) async {
    final bool? refreshed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TeacherRosterAttendanceScreen(
          lectureSessionId: lecture.lectureSessionId,
          courseCode: lecture.courseCode,
          courseTitle: lecture.courseTitle,
          repository: widget.attendanceRepository,
        ),
      ),
    );

    if (refreshed == true && mounted) {
      _loadLectures();
    }
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sign Out', style: AppTypography.cardTitle),
        content: const Text('Are you sure you want to sign out from the Faculty Portal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('teacher_confirm_signout_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onSignOut?.call();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.brandRed,
          onRefresh: _loadLectures,
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreetingHeader(),
                const SizedBox(height: 16),
                _buildQuickActionGrid(),
                const SizedBox(height: 20),
                _buildLecturesSection(),
                const SizedBox(height: 20),
                _buildSamplePendingTasksSection(),
                const SizedBox(height: 16),
                _buildSampleNoticeBanner(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Container(
        decoration: const BoxDecoration(
          color: AppColors.cardBg,
          border: Border(
            bottom: BorderSide(color: AppColors.cardBorder, width: 1),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // MET Logo emblem with project logo asset
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.brandRedLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.brandRedBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/met_logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.brandRedDark,
                        child: const Center(
                          child: Text(
                            'M',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                // Title and Institute Subtitle
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Campus ',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandRedDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'LMS',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textDark,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'MET Institute of Management',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Search Preview Button
                IconButton(
                  key: const Key('teacher_search_button'),
                  icon: const Icon(Icons.search, size: 22, color: AppColors.textNavy),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Search is preview only'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                // Notifications Preview Button
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    IconButton(
                      key: const Key('teacher_notifications_button'),
                      icon: const Icon(
                        Icons.notifications_outlined,
                        size: 22,
                        color: AppColors.textNavy,
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Faculty notifications preview'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.brandRedDark,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                // Teacher Profile Avatar with Maroon Ring
                GestureDetector(
                  key: const Key('teacher_avatar_button'),
                  onTap: _showSignOutDialog,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.brandRedDark, width: 2),
                      color: AppColors.brandRedLight,
                    ),
                    child: Center(
                      child: Text(
                        widget.teacherName.isNotEmpty ? widget.teacherName[0].toUpperCase() : 'T',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.brandRedDark,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back, ${widget.teacherName}',
                style: AppTypography.pageTitle,
              ),
              const SizedBox(height: 4),
              const Text(
                'MET Institute of Management • Faculty Portal',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        PillBadge(
          key: const Key('teacher_id_badge'),
          label: widget.teacherIdentifier.isNotEmpty ? widget.teacherIdentifier : 'Faculty',
          backgroundColor: AppColors.brandRedLight,
          textColor: AppColors.brandRedDark,
          borderColor: AppColors.brandRedBorder,
        ),
      ],
    );
  }

  Widget _buildQuickActionGrid() {
    final List<_QuickActionConfig> actions = [
      _QuickActionConfig(
        id: 'attendance',
        label: 'Attendance',
        icon: Icons.checklist_rounded,
        iconColor: AppColors.brandRed,
        containerBg: AppColors.brandRedLight,
        onTap: () {
          // Scroll or focus to lectures section
        },
      ),
      _QuickActionConfig(
        id: 'timetable',
        label: 'Timetable',
        icon: Icons.calendar_today_outlined,
        iconColor: const Color(0xFF16A34A),
        containerBg: const Color(0xFFF0FDF4),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Timetable management will be available in future releases'),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
      _QuickActionConfig(
        id: 'assignments',
        label: 'Assignments',
        icon: Icons.assignment_outlined,
        iconColor: const Color(0xFFCA8A04),
        containerBg: const Color(0xFFFEFCE8),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Assignment grading portal preview'),
              duration: Duration(seconds: 1),
            ),
          );
        },
      ),
      _QuickActionConfig(
        id: 'signout',
        label: 'Sign Out',
        icon: Icons.logout_rounded,
        iconColor: AppColors.textMuted,
        containerBg: AppColors.canvasBg,
        onTap: _showSignOutDialog,
      ),
    ];

    return Row(
      children: actions.map((act) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: act.onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: act.containerBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(act.icon, size: 20, color: act.iconColor),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      act.label,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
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

  Widget _buildLecturesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Authorized Lectures',
          actionLabel: 'Refresh',
          onActionTap: _loadLectures,
        ),
        const SizedBox(height: 10),
        if (_isLoadingLectures)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: CircularProgressIndicator(
                key: Key('teacher_lectures_loading_indicator'),
                color: AppColors.brandRed,
              ),
            ),
          )
        else if (_lecturesError != null)
          _buildLecturesErrorCard()
        else if (_lectures.isEmpty)
          _buildEmptyLecturesCard()
        else
          ..._lectures.map(_buildLectureCard),
      ],
    );
  }

  Widget _buildLectureCard(TeacherLectureSession lecture) {
    final bool isRecorded = lecture.isAttendanceRecorded;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lecture.courseCode,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.brandRed,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lecture.courseTitle,
                        style: AppTypography.cardTitle,
                      ),
                    ],
                  ),
                ),
                PillBadge(
                  label: isRecorded ? 'Recorded' : 'Pending',
                  backgroundColor: isRecorded ? AppColors.greenLight : AppColors.amberLight,
                textColor: isRecorded ? AppColors.green : AppColors.amber,
                borderColor: isRecorded ? AppColors.greenBorder : AppColors.amberBorder,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                '${lecture.sessionDate.year}-${lecture.sessionDate.month.toString().padLeft(2, '0')}-${lecture.sessionDate.day.toString().padLeft(2, '0')}',
                style: AppTypography.caption,
              ),
              const SizedBox(width: 14),
              const Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                '${lecture.startTime} - ${lecture.endTime}',
                style: AppTypography.caption,
              ),
              if (lecture.room != null && lecture.room!.isNotEmpty) ...[
                const SizedBox(width: 14),
                const Icon(Icons.meeting_room_outlined, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text(
                  lecture.room!,
                  style: AppTypography.caption,
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isRecorded
                    ? '${lecture.markedCount}/${lecture.enrolledCount} Marked'
                    : '${lecture.enrolledCount} Students Enrolled',
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
              ),
              ElevatedButton.icon(
                key: Key('mark_attendance_button_${lecture.lectureSessionId}'),
                icon: Icon(
                  isRecorded ? Icons.edit_note : Icons.checklist_rounded,
                  size: 16,
                ),
                label: Text(isRecorded ? 'Update Attendance' : 'Mark Attendance'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () => _openRosterScreen(lecture),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  Widget _buildLecturesErrorCard() {
    return AppCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Icon(
                _lastException is UnauthorizedException
                    ? Icons.lock_clock_outlined
                    : (_lastException is ForbiddenException
                        ? Icons.gpp_bad_outlined
                        : Icons.error_outline),
                size: 36,
                color: AppColors.brandRed,
              ),
              const SizedBox(height: 8),
              Text('Unable to Load Lectures', style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              Text(
                _lecturesError ?? 'Error fetching authorized sessions.',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                key: const Key('teacher_lectures_retry_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: _loadLectures,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyLecturesCard() {
    return AppCard(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Icon(Icons.event_busy_outlined, size: 36, color: AppColors.textMuted),
              const SizedBox(height: 8),
              Text('No Authorized Lectures', style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              const Text(
                'You currently have no scheduled lecture sessions assigned.',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSamplePendingTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Pending Faculty Tasks (Preview)',
        ),
        const SizedBox(height: 10),
        AppCard(
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFEFCE8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.pending_actions, color: Color(0xFFCA8A04), size: 22),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3 Submissions Awaiting Grading',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textNavy),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Cloud Computing • Assignment 2 (Sample Preview)',
                      style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSampleNoticeBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.slateCardBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.campaign_outlined, color: Colors.white, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Faculty Notice',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Ensure all attendance corrections for the current academic week are finalized within the 7-day window.',
                  style: TextStyle(color: Color(0xD9FFFFFF), fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionConfig {
  final String id;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color containerBg;
  final VoidCallback onTap;

  const _QuickActionConfig({
    required this.id,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.containerBg,
    required this.onTap,
  });
}
