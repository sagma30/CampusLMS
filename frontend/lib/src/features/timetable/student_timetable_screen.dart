import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/timetable/models/timetable_models.dart';
import 'package:frontend/src/features/timetable/repositories/timetable_repository.dart';
import 'package:frontend/src/features/timetable/widgets/timetable_lecture_card.dart';
import 'package:frontend/src/features/timetable/widgets/weekly_day_selector.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen presenting the student's weekly and daily academic schedule.
///
/// Features:
/// - Inline demonstration-data disclosure banner.
/// - Horizontal 7-day selector with lecture counts.
/// - Chronological lecture card stack for the selected day.
/// - Instant in-memory day switching without redundant repository calls.
/// - Full-page error state for initial load failure.
/// - Resilient refresh failure handling that preserves previously loaded schedule data
///   and displays an inline retry message.
/// - Empty state for weekend/lecture-free days.
class StudentTimetableScreen extends StatefulWidget {
  final String studentId;
  final TimetableRepository repository;
  final DateTime? referenceDate;

  const StudentTimetableScreen({
    super.key,
    this.studentId = 'student-saniya',
    this.repository = const MockTimetableRepository(),
    this.referenceDate,
  });

  @override
  State<StudentTimetableScreen> createState() => _StudentTimetableScreenState();
}

class _StudentTimetableScreenState extends State<StudentTimetableScreen> {
  bool _isLoading = true;
  String? _initialErrorMessage;
  String? _refreshErrorMessage;
  WeeklyTimetable? _weeklySchedule;
  late TimetableDay _selectedDay;

  @override
  void initState() {
    super.initState();
    final anchor = widget.referenceDate ?? DateTime.now();
    _selectedDay = TimetableDay.fromDateTime(anchor);
    _loadWeeklySchedule();
  }

  @override
  void didUpdateWidget(covariant StudentTimetableScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId ||
        oldWidget.referenceDate != widget.referenceDate) {
      if (widget.referenceDate != null) {
        _selectedDay = TimetableDay.fromDateTime(widget.referenceDate!);
      }
      _loadWeeklySchedule();
    }
  }

  Future<void> _loadWeeklySchedule({bool isRefresh = false}) async {
    if (!isRefresh) {
      setState(() {
        _isLoading = true;
        _initialErrorMessage = null;
      });
    } else {
      setState(() {
        _refreshErrorMessage = null;
      });
    }

    try {
      final schedule = await widget.repository.getWeeklySchedule(
        studentId: widget.studentId,
        referenceDate: widget.referenceDate,
      );

      if (!mounted) return;
      setState(() {
        _weeklySchedule = schedule;
        _isLoading = false;
        _initialErrorMessage = null;
        _refreshErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final cleanMessage = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('TimetableException: ', '');

      setState(() {
        _isLoading = false;
        if (_weeklySchedule == null) {
          // No prior schedule loaded -> full-page error
          _initialErrorMessage = cleanMessage;
        } else {
          // Prior schedule exists -> preserve cache and show inline banner
          _refreshErrorMessage =
              'Unable to refresh schedule. Showing cached data.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    // 1. Initial Loading State (when no prior data exists)
    if (_isLoading && _weeklySchedule == null) {
      return const Center(
        key: Key('timetable_loading_view'),
        child: CircularProgressIndicator(
          color: AppColors.brandRedDark,
        ),
      );
    }

    // 2. Initial Load Error State (when no prior data exists)
    if (_initialErrorMessage != null && _weeklySchedule == null) {
      return _buildInitialErrorView();
    }

    // 3. Populated View (or Cached View with Inline Refresh Warning)
    final schedule = _weeklySchedule!;
    final daily = schedule.getSchedule(_selectedDay);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // A. Demonstration Data Disclosure Banner
        _buildDemonstrationNotice(),

        // B. Header Area (Title and Academic Term Context)
        _buildHeaderArea(schedule),

        // C. Seven-Day Selector Strip
        WeeklyDaySelector(
          selectedDay: _selectedDay,
          onDaySelected: (day) {
            setState(() {
              _selectedDay = day;
            });
          },
          lectureCounts: {
            for (final day in TimetableDay.values)
              day: schedule.getSchedule(day).totalLectures,
          },
        ),
        const SizedBox(height: 12),

        // D. Main Schedule Content
        Expanded(
          child: RefreshIndicator(
            color: AppColors.brandRedDark,
            onRefresh: () => _loadWeeklySchedule(isRefresh: true),
            child: ListView(
              key: const Key('timetable_schedule_list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                // Inline Refresh Error Banner (if refresh failed but cache is intact)
                if (_refreshErrorMessage != null) ...[
                  _buildRefreshErrorBanner(),
                  const SizedBox(height: 12),
                ],

                // Selected Day Heading Row
                _buildDayHeadingRow(daily),
                const SizedBox(height: 12),

                // Lecture Cards or Empty Day State
                if (daily.isEmpty)
                  _buildEmptyDayView(daily)
                else
                  ...daily.lectures.map(
                    (lecture) => TimetableLectureCard(
                      key: Key('lecture_card_${lecture.id}'),
                      lecture: lecture,
                    ),
                  ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Top disclaimer notice confirming data is demonstration mock data.
  Widget _buildDemonstrationNotice() {
    return Container(
      key: const Key('timetable_demo_notice'),
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.brandRedLight,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.brandRedBorder),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.info_outline,
            size: 15,
            color: AppColors.brandRedDark,
          ),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Demonstration Schedule • Sample data for testing. Not official MET Institute timetable.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.brandRedDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Header displaying screen title and student/academic term details.
  Widget _buildHeaderArea(WeeklyTimetable schedule) {
    final canPop = Navigator.of(context).canPop();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (canPop) ...[
                IconButton(
                  key: const Key('timetable_back_button'),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: AppColors.textNavy,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                'Timetable',
                style: AppTypography.pageTitle.copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '${schedule.academicTerm} • MET Institute of Management',
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  /// Heading above the lectures for the active day with count badge.
  Widget _buildDayHeadingRow(DailyTimetable daily) {
    return Row(
      children: [
        Text(
          '${daily.day.label} Schedule',
          style: AppTypography.sectionTitle.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textNavy,
          ),
        ),
        const Spacer(),
        PillBadge(
          label: '${daily.totalLectures} ${daily.totalLectures == 1 ? "Lecture" : "Lectures"}',
          backgroundColor: AppColors.cardBg,
          textColor: AppColors.textNavy,
          borderColor: AppColors.cardBorder,
          fontSize: 11,
        ),
      ],
    );
  }

  /// Inline banner shown when a refresh fails, keeping the prior schedule visible.
  Widget _buildRefreshErrorBanner() {
    return Container(
      key: const Key('timetable_refresh_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.amberBorder),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: AppColors.amber,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _refreshErrorMessage!,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          TextButton(
            key: const Key('timetable_refresh_retry_button'),
            onPressed: () => _loadWeeklySchedule(isRefresh: true),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Retry',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.brandRedDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Empty state rendered when a day has zero scheduled sessions.
  Widget _buildEmptyDayView(DailyTimetable daily) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        key: const Key('timetable_empty_day_view'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.cardBg,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(
                Icons.event_available_outlined,
                color: AppColors.textSubtle,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No Lectures Scheduled',
              style: AppTypography.cardTitle.copyWith(
                fontSize: 15,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'There are no classes scheduled for ${daily.day.label}.',
              style: AppTypography.caption.copyWith(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Full-page error state rendered when initial data load fails.
  Widget _buildInitialErrorView() {
    return Center(
      key: const Key('timetable_initial_error_view'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.redLight,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.redBorder),
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: AppColors.red,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to Load Timetable',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _initialErrorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('timetable_retry_button'),
              onPressed: () => _loadWeeklySchedule(isRefresh: false),
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRedDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
            if (Navigator.of(context).canPop()) ...[
              const SizedBox(height: 12),
              TextButton(
                key: const Key('timetable_error_back_button'),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'Back to Dashboard',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textNavy,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
