import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_course_assignments_screen.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/attendance/teacher_create_lecture_dialog.dart';
import 'package:frontend/src/features/attendance/teacher_roster_attendance_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Teacher Dashboard Screen.
/// Faithfully reproduces the layout, typography, components, and hierarchy
/// of `docs/ui-references/teacher_dashboard_reference.png`.
class TeacherDashboardScreen extends StatefulWidget {
  final String teacherIdentifier;
  final String teacherName;
  final String? customGreeting;
  final String? departmentName;
  final TeacherAttendanceRepository attendanceRepository;
  final TeacherAssignmentsRepository assignmentsRepository;
  final VoidCallback? onSignOut;
  final VoidCallback? onScheduleTap;
  final VoidCallback? onTeachingsTap;
  final VoidCallback? onProfileTap;

  const TeacherDashboardScreen({
    super.key,
    required this.teacherIdentifier,
    this.teacherName = 'Faculty Member',
    this.customGreeting,
    this.departmentName,
    required this.attendanceRepository,
    this.assignmentsRepository = const MockTeacherAssignmentsRepository(),
    this.onSignOut,
    this.onScheduleTap,
    this.onTeachingsTap,
    this.onProfileTap,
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

    if (mounted) {
      _loadLectures();
    }
  }

  Future<void> _showCreateLectureDialog() async {
    final created = await showDialog<TeacherLectureSession>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => TeacherCreateLectureDialog(
        repository: widget.attendanceRepository,
      ),
    );

    if (created != null && mounted) {
      _openRosterScreen(created);
    }
  }

  void _showSignOutDialog() {
    showDialog<void>(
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

  void _showFeaturePreviewSheet(String title, String description) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.info_outline, color: Color(0xFF2563EB)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textNavy,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Understood'),
              ),
            ),
          ],
        ),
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
                _buildCurrentClassHeroSection(),
                const SizedBox(height: 20),
                _buildQuickActionGrid(),
                const SizedBox(height: 20),
                _buildScheduleTimelineSection(),
                const SizedBox(height: 20),
                _buildNeedsAttentionSection(),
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
                // Title: CampusLMS (Bold Navy) & Subtitle: MET IOM
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'CampusLMS',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textNavy,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'MET IOM',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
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
                    _showFeaturePreviewSheet(
                      'Search Faculty Portal',
                      'Search will allow faculty to instantly locate students, course modules, assignments, and curriculum topics.',
                    );
                  },
                ),
                // Notifications Preview Button with badge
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
                        _showFeaturePreviewSheet(
                          'Faculty Alerts & Notifications',
                          'System alerts including deadline warnings, attendance correction notices, and timetable updates.',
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
                          color: AppColors.brandRed,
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

  static final List<String> _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static final List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  String _formatTodayHeader(DateTime now) {
    final weekday = _weekdays[now.weekday - 1];
    final month = _months[now.month - 1];
    final dateStr = '$weekday, ${now.day} $month';
    if (widget.departmentName != null && widget.departmentName!.trim().isNotEmpty) {
      return '$dateStr · ${widget.departmentName!.trim()}';
    }
    return dateStr;
  }

  static DateTime? _combineDateAndTime(DateTime date, String timeStr) {
    if (timeStr.trim().isEmpty) return null;
    try {
      final trimmed = timeStr.trim().toUpperCase();
      final isPM = trimmed.endsWith('PM');
      final isAM = trimmed.endsWith('AM');
      final clean = trimmed.replaceAll('AM', '').replaceAll('PM', '').trim();
      final parts = clean.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0].trim());
        final int minute = int.parse(parts[1].trim());
        if (isPM && hour < 12) hour += 12;
        if (isAM && hour == 12) hour = 0;
        return DateTime(date.year, date.month, date.day, hour, minute);
      }
    } catch (_) {}
    return null;
  }

  bool _isLectureInProgress(TeacherLectureSession lecture, DateTime now) {
    final start = _combineDateAndTime(lecture.sessionDate, lecture.startTime);
    final end = _combineDateAndTime(lecture.sessionDate, lecture.endTime);
    if (start != null && end != null) {
      return now.isAfter(start) && now.isBefore(end);
    }
    final isSameDay = now.year == lecture.sessionDate.year &&
        now.month == lecture.sessionDate.month &&
        now.day == lecture.sessionDate.day;
    return isSameDay && !lecture.isAttendanceRecorded;
  }

  bool _isLectureUpcoming(TeacherLectureSession lecture, DateTime now) {
    final start = _combineDateAndTime(lecture.sessionDate, lecture.startTime);
    if (start != null) {
      return now.isBefore(start);
    }
    return lecture.sessionDate.isAfter(now);
  }

  _LectureHeroBadgeInfo _getHeroBadgeInfo(TeacherLectureSession lecture, DateTime now) {
    if (lecture.isAttendanceRecorded) {
      return const _LectureHeroBadgeInfo(
        label: 'RECORDED',
        dotColor: Color(0xFF16A34A),
        textColor: Color(0xFF16A34A),
        bgColor: Color(0xFFF0FDF4),
        borderColor: Color(0xFFBBF7D0),
      );
    }
    if (_isLectureInProgress(lecture, now)) {
      return const _LectureHeroBadgeInfo(
        label: 'NOW · IN PROGRESS',
        dotColor: Color(0xFFDC2626),
        textColor: Color(0xFFB91C1C),
        bgColor: Color(0xFFFEE2E2),
        borderColor: Color(0xFFFECACA),
      );
    }
    if (_isLectureUpcoming(lecture, now)) {
      return const _LectureHeroBadgeInfo(
        label: 'UPCOMING',
        dotColor: Color(0xFF2563EB),
        textColor: Color(0xFF1D4ED8),
        bgColor: Color(0xFFEFF6FF),
        borderColor: Color(0xFFBFDBFE),
      );
    }
    return const _LectureHeroBadgeInfo(
      label: 'COMPLETED',
      dotColor: Color(0xFF475569),
      textColor: Color(0xFF475569),
      bgColor: Color(0xFFF1F5F9),
      borderColor: Color(0xFFE2E8F0),
    );
  }

  // 1. Greeting Header with Date Subtitle and Cap Icon
  Widget _buildGreetingHeader() {
    final greetingText = widget.customGreeting ?? 'Good morning, ${widget.teacherName}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingText,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textNavy,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      _formatTodayHeader(DateTime.now()),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Graduation cap and teacher identifier badge
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFDBEAFE)),
              ),
              child: const Icon(
                Icons.school_outlined,
                color: Color(0xFF3B82F6),
                size: 20,
              ),
            ),
            const SizedBox(height: 6),
            PillBadge(
              key: const Key('teacher_id_badge'),
              label: widget.teacherIdentifier.isNotEmpty ? widget.teacherIdentifier : 'Faculty',
              backgroundColor: AppColors.brandRedLight,
              textColor: AppColors.brandRedDark,
              borderColor: AppColors.brandRedBorder,
            ),
          ],
        ),
      ],
    );
  }

  // 2. Current Class Hero Section ("NOW · IN PROGRESS", "UPCOMING", or "RECORDED")
  Widget _buildCurrentClassHeroSection() {
    if (_isLoadingLectures) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: CircularProgressIndicator(
            key: Key('teacher_lectures_loading_indicator'),
            color: AppColors.brandRed,
          ),
        ),
      );
    }

    if (_lecturesError != null) {
      return _buildLecturesErrorCard();
    }

    if (_lectures.isEmpty) {
      return _buildEmptyLecturesCard();
    }

    // Top active lecture session
    final currentLecture = _lectures.first;
    final bool isRecorded = currentLecture.isAttendanceRecorded;
    final now = DateTime.now();
    final badgeInfo = _getHeroBadgeInfo(currentLecture, now);

    final String courseSubtitle = widget.departmentName != null && widget.departmentName!.trim().isNotEmpty
        ? '${currentLecture.courseCode}  •  ${widget.departmentName!.trim()}'
        : currentLecture.courseCode;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Badges Row: Dynamic Status Badge + Room Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeInfo.bgColor,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: badgeInfo.borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: badgeInfo.dotColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      badgeInfo.label,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: badgeInfo.textColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  currentLecture.room != null && currentLecture.room!.trim().isNotEmpty
                      ? currentLecture.room!.trim()
                      : 'Room TBA',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Subject Title
          Text(
            currentLecture.courseTitle,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textNavy,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 3),
          // Subject Code & optional department
          Text(
            courseSubtitle,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          // Bottom Row: Time on Left, "Mark Attendance" on Right
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textNavy),
                  const SizedBox(width: 6),
                  Text(
                    '${currentLecture.startTime} – ${currentLecture.endTime}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textNavy,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                key: Key('mark_attendance_button_${currentLecture.lectureSessionId}'),
                icon: const Icon(Icons.how_to_reg_rounded, size: 16),
                label: Text(
                  isRecorded ? 'Update Attendance' : 'Mark Attendance',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                onPressed: () => _openRosterScreen(currentLecture),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 3. Quick Action Grid (3 Cards: Assignments, Materials, Announcements)
  Widget _buildQuickActionGrid() {
    final actions = [
      _ActionTileData(
        icon: Icons.assignment_outlined,
        label: 'Assignments',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TeacherCourseAssignmentsScreen(
                repository: widget.assignmentsRepository,
              ),
            ),
          );
        },
      ),
      _ActionTileData(
        icon: Icons.file_upload_outlined,
        label: 'Materials',
        onTap: () {
          _showFeaturePreviewSheet(
            'Study Materials Portal',
            'Upload syllabus files, lecture notes, and presentations directly to course offerings.',
          );
        },
      ),
      _ActionTileData(
        icon: Icons.campaign_outlined,
        label: 'Announcements',
        onTap: () {
          _showFeaturePreviewSheet(
            'Announcements Hub',
            'Broadcast department notices and lecture updates to enrolled student cohorts.',
          );
        },
      ),
    ];

    return Row(
      children: actions.map((act) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: act.onTap,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(act.icon, size: 22, color: const Color(0xFF2563EB)),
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

  _ScheduleTagInfo _getScheduleTag(TeacherLectureSession lecture, int index, DateTime now) {
    if (lecture.isAttendanceRecorded) {
      return const _ScheduleTagInfo(
        tag: 'RECORDED',
        tagColor: Color(0xFF16A34A),
        isHighlighted: false,
      );
    }
    if (_isLectureInProgress(lecture, now)) {
      return const _ScheduleTagInfo(
        tag: 'NOW',
        tagColor: Color(0xFFDC2626),
        isHighlighted: true,
      );
    }
    if (_isLectureUpcoming(lecture, now)) {
      return _ScheduleTagInfo(
        tag: index == 0 ? 'NEXT' : 'UPCOMING',
        tagColor: AppColors.textNavy,
        isHighlighted: false,
      );
    }
    return const _ScheduleTagInfo(
      tag: 'PAST',
      tagColor: AppColors.textMuted,
      isHighlighted: false,
    );
  }

  String _getScheduleSubtitle(TeacherLectureSession lecture) {
    final statusText = lecture.isAttendanceRecorded
        ? 'Attendance recorded (${lecture.markedCount}/${lecture.enrolledCount})'
        : (lecture.isCorrectionWindowExpired
            ? 'Correction closed'
            : 'Attendance pending (${lecture.enrolledCount} students)');
    if (widget.departmentName != null && widget.departmentName!.trim().isNotEmpty) {
      return '${widget.departmentName!.trim()} · $statusText';
    }
    return '${lecture.courseCode} · $statusText';
  }

  // 4. Today's Schedule Section with Timeline List
  Widget _buildScheduleTimelineSection() {
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's Schedule",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textNavy,
              ),
            ),
            Row(
              children: [
                TextButton.icon(
                  key: const Key('teacher_create_lecture_button'),
                  onPressed: _showCreateLectureDialog,
                  icon: const Icon(Icons.add, size: 16, color: AppColors.brandRed),
                  label: const Text(
                    'New Lecture',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRed,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () {
                    widget.onScheduleTap?.call();
                  },
                  child: const Row(
                    children: [
                      Text(
                        'Full schedule',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFF1E3A8A)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Schedule Container
        AppCard(
          child: _lectures.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.event_available_outlined, size: 30, color: AppColors.textMuted),
                        SizedBox(height: 8),
                        Text(
                          'No Lectures Scheduled Today',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textNavy),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Your authorized classes will appear here.',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: List.generate(_lectures.length, (index) {
                    final lecture = _lectures[index];
                    final tagInfo = _getScheduleTag(lecture, index, now);
                    final isLast = index == _lectures.length - 1;

                    return Column(
                      children: [
                        _buildScheduleRow(
                          tag: tagInfo.tag,
                          tagColor: tagInfo.tagColor,
                          time: lecture.startTime,
                          title: lecture.courseTitle,
                          subtitle: _getScheduleSubtitle(lecture),
                          room: lecture.room != null && lecture.room!.trim().isNotEmpty
                              ? lecture.room!.trim()
                              : 'Room TBA',
                          isHighlighted: tagInfo.isHighlighted,
                        ),
                        if (!isLast)
                          const Divider(height: 16, color: AppColors.cardBorder),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _buildScheduleRow({
    required String tag,
    required Color tagColor,
    required String time,
    required String title,
    required String subtitle,
    required String room,
    required bool isHighlighted,
  }) {
    return Container(
      padding: isHighlighted ? const EdgeInsets.all(10) : const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFF0F7FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: tagColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            room,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // 5. Needs Attention Section
  Widget _buildNeedsAttentionSection() {
    // Only pending lectures within the active 7-day correction window that have unrecorded attendance
    final pendingAttendanceLectures = _lectures
        .where((l) => !l.isAttendanceRecorded && !l.isCorrectionWindowExpired)
        .toList();

    final int pendingCount = pendingAttendanceLectures.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Needs Attention',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textNavy,
              ),
            ),
            PillBadge(
              label: pendingCount == 0 ? '0 Pending' : '$pendingCount Pending',
              backgroundColor: pendingCount == 0 ? const Color(0xFFF0FDF4) : const Color(0xFFFEE2E2),
              textColor: pendingCount == 0 ? const Color(0xFF16A34A) : const Color(0xFF991B1B),
              borderColor: pendingCount == 0 ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (pendingAttendanceLectures.isEmpty)
          AppCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.check_circle_outline, color: Color(0xFF16A34A), size: 22),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'All Caught Up',
                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textNavy),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'No pending attendance records require your attention.',
                          style: TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...pendingAttendanceLectures.map((lecture) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.how_to_reg_outlined, color: Color(0xFFDC2626), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Attendance pending: ${lecture.courseTitle}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textNavy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${lecture.courseCode} · ${lecture.startTime} – ${lecture.endTime} (${lecture.enrolledCount} enrolled)',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      key: Key('needs_attention_mark_button_${lecture.lectureSessionId}'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandRed,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: () => _openRosterScreen(lecture),
                      child: const Text('Mark Now', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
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
              Text('No Current Lecture', style: AppTypography.cardTitle),
              const SizedBox(height: 4),
              const Text(
                'You currently have no scheduled lecture sessions in progress.',
                textAlign: TextAlign.center,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                key: const Key('empty_schedule_create_lecture_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New Lecture', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                onPressed: _showCreateLectureDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionTileData {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTileData({
    required this.icon,
    required this.label,
    required this.onTap,
  });
}

class _LectureHeroBadgeInfo {
  final String label;
  final Color dotColor;
  final Color textColor;
  final Color bgColor;
  final Color borderColor;

  const _LectureHeroBadgeInfo({
    required this.label,
    required this.dotColor,
    required this.textColor,
    required this.bgColor,
    required this.borderColor,
  });
}

class _ScheduleTagInfo {
  final String tag;
  final Color tagColor;
  final bool isHighlighted;

  const _ScheduleTagInfo({
    required this.tag,
    required this.tagColor,
    required this.isHighlighted,
  });
}
