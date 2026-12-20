import 'dart:async';
import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/attendance/widgets/lecture_session_history_tile.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen presenting the date-wise lecture session history log for a subject offering,
/// with interactive status filtering and cumulative vs sample metrics distinction.
///
/// Follows Figma reference `docs/ui-references/attendance-history.png`.
class AttendanceHistoryScreen extends StatefulWidget {
  final SubjectAttendance subject;
  final String studentId;
  final AttendanceRepository repository;
  final WebSocketService? webSocketService;

  const AttendanceHistoryScreen({
    super.key,
    required this.subject,
    this.studentId = 'student-saniya',
    this.repository = const MockAttendanceRepository(),
    this.webSocketService,
  });

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState extends State<AttendanceHistoryScreen> {
  bool _isLoading = true;
  Object? _initialError;
  String? _initialErrorMessage;
  String? _refreshErrorMessage;
  List<LectureSessionRecord> _sessionRecords = const [];
  AttendanceFilter _selectedFilter = AttendanceFilter.all;
  StreamSubscription? _wsSubscription;

  @override
  void initState() {
    super.initState();
    // Initialize immediately with the subject's local records if available, then fetch from repository
    if (widget.subject.recentSessionRecords.isNotEmpty) {
      _sessionRecords = widget.subject.recentSessionRecords;
      _isLoading = false;
    }
    _loadHistory();

    _wsSubscription = widget.webSocketService?.onAttendanceUpdated.listen((event) {
      final targetId = int.tryParse(widget.subject.courseOfferingId.replaceAll(RegExp(r'[^0-9]'), ''));
      if (targetId != null && targetId == event.courseOfferingId) {
        _loadHistory(isRefresh: true);
      }
    });
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadHistory({bool isRefresh = false}) async {
    if (!isRefresh && _sessionRecords.isEmpty) {
      setState(() {
        _isLoading = true;
        _initialError = null;
        _initialErrorMessage = null;
      });
    }

    try {
      final records = await widget.repository.getSubjectHistory(
        studentId: widget.studentId,
        courseOfferingId: widget.subject.courseOfferingId,
        filter: AttendanceFilter.all, // Always fetch all samples to compute filter counts locally
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
          _sessionRecords = records;
          _initialError = null;
          _initialErrorMessage = null;
          _refreshErrorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        final clean = e
            .toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('AttendanceException: ', '')
            .replaceFirst('ApiException: ', '');
        setState(() {
          _isLoading = false;
          if (_sessionRecords.isEmpty) {
            _initialError = e;
            _initialErrorMessage = clean;
          } else {
            _refreshErrorMessage =
                'Unable to refresh latest history records. Preserving cached logs.';
          }
        });
      }
    }
  }

  List<LectureSessionRecord> get _filteredRecords {
    return switch (_selectedFilter) {
      AttendanceFilter.all => _sessionRecords,
      AttendanceFilter.present =>
        _sessionRecords.where((r) => r.isPresent).toList(),
      AttendanceFilter.absent =>
        _sessionRecords.where((r) => r.isAbsent).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('attendance_history_back_button'),
        icon: const Icon(Icons.arrow_back, color: AppColors.textNavy),
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.brandRedDark,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const Text(
              'M',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MET INSTITUTE OF MANAGEMENT',
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  letterSpacing: 0.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                'Attendance History',
                style: AppTypography.cardTitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textNavy,
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppColors.cardBorder),
      ),
    );
  }

  Widget _buildBody() {
    // 1. Initial Loading State
    if (_isLoading && _sessionRecords.isEmpty) {
      return const Center(
        key: Key('attendance_history_loading'),
        child: CircularProgressIndicator(
          color: AppColors.brandRedDark,
        ),
      );
    }

    // 2. Initial Error State
    if (_initialErrorMessage != null && _sessionRecords.isEmpty) {
      return _buildInitialErrorView();
    }

    final filtered = _filteredRecords;
    final totalSessions = _sessionRecords.length;
    final presentSessions = _sessionRecords.where((r) => r.isPresent).length;
    final absentSessions = _sessionRecords.where((r) => r.isAbsent).length;

    // Group filtered records dynamically by Month & Year in descending chronological order
    final Map<DateTime, List<LectureSessionRecord>> groupedByMonth = {};
    for (final session in filtered) {
      final monthKey = DateTime(session.sessionDate.year, session.sessionDate.month);
      groupedByMonth.putIfAbsent(monthKey, () => []).add(session);
    }
    final sortedMonthKeys = groupedByMonth.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return RefreshIndicator(
      color: AppColors.brandRedDark,
      onRefresh: () => _loadHistory(isRefresh: true),
      child: ListView(
        key: const Key('attendance_history_list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // A. Fictional Demonstration Notice
          if (widget.subject.isDemonstrationData) ...[
            _buildDemonstrationNotice(),
            const SizedBox(height: 10),
          ],

          // B. Inline Refresh Error Banner (if refresh failed but cache is intact)
          if (_refreshErrorMessage != null) ...[
            _buildRefreshErrorBanner(),
            const SizedBox(height: 10),
          ],

          // C. Course Summary Card (with cumulative semester totals)
          _buildCourseSummaryCard(),
          const SizedBox(height: 16),

          // D. Filter Chips Row (counts based on actual displayed session records)
          _buildFilterChipsRow(
            totalCount: totalSessions,
            presentCount: presentSessions,
            absentCount: absentSessions,
          ),
          const SizedBox(height: 16),

          // E. Month Sections with Session Records or Empty Filter State
          if (filtered.isEmpty)
            _buildEmptyFilterState()
          else
            for (final monthKey in sortedMonthKeys) ...[
              _buildMonthHeader(
                monthYear: _formatMonthYear(monthKey),
                recordCount: groupedByMonth[monthKey]!.length,
              ),
              const SizedBox(height: 10),
              ...groupedByMonth[monthKey]!.map(
                (session) => LectureSessionHistoryTile(
                  session: session,
                ),
              ),
              const SizedBox(height: 8),
            ],

          const SizedBox(height: 8),

          // F. Footer Notice (only displayed for demonstration data)
          if (widget.subject.isDemonstrationData) ...[
            _buildFooterDisclaimer(),
            const SizedBox(height: 16),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildCourseSummaryCard() {
    final subject = widget.subject;

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Course code + Read-Only Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'COURSE CODE: ${subject.courseCode}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                  color: AppColors.brandRedDark,
                ),
              ),
              const PillBadge(
                label: 'Read-Only',
                backgroundColor: Color(0xFFEFF6FF),
                borderColor: Color(0xFFBFDBFE),
                textColor: Color(0xFF1E40AF),
                fontSize: 11,
                leading: Icon(
                  Icons.lock_outline,
                  size: 11,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Title
          Text(
            subject.courseTitle,
            style: AppTypography.pageTitle.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: 4),

          // Teacher / Department
          Text(
            '${subject.courseCode} · ${subject.teacherName}',
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),

          // Authoritative Overall Attendance Summary Box
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.insert_chart_outlined,
                  size: 18,
                  color: AppColors.textNavy,
                ),
                const SizedBox(width: 8),
                Text(
                  'Overall Attendance',
                  style: AppTypography.caption.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textNavy,
                  ),
                ),
                const Spacer(),
                Text(
                  '${subject.percentage.toStringAsFixed(0)}% ',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textNavy,
                  ),
                ),
                Text(
                  '(${subject.attendedSessions} Present · ${subject.absentSessions} Absent)',
                  style: AppTypography.caption.copyWith(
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

  Widget _buildFilterChipsRow({
    required int totalCount,
    required int presentCount,
    required int absentCount,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildFilterChip(
            key: const Key('filter_all'),
            label: 'All ($totalCount)',
            filter: AttendanceFilter.all,
            activeColor: AppColors.textNavy,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            key: const Key('filter_present'),
            label: '● Present ($presentCount)',
            filter: AttendanceFilter.present,
            activeColor: AppColors.textNavy,
            leadingDotColor: AppColors.green,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            key: const Key('filter_absent'),
            label: '○ Absent ($absentCount)',
            filter: AttendanceFilter.absent,
            activeColor: AppColors.textNavy,
            leadingDotColor: AppColors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required Key key,
    required String label,
    required AttendanceFilter filter,
    required Color activeColor,
    Color? leadingDotColor,
  }) {
    final isSelected = _selectedFilter == filter;

    return InkWell(
      key: key,
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? activeColor : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? activeColor : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? Colors.white : AppColors.textNavy,
          ),
        ),
      ),
    );
  }

  static const List<String> _monthNames = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];

  static String _formatMonthYear(DateTime date) {
    final monthName = (date.month >= 1 && date.month <= 12)
        ? _monthNames[date.month - 1]
        : '';
    return '$monthName ${date.year}';
  }

  Widget _buildMonthHeader({
    required String monthYear,
    required int recordCount,
  }) {
    final countLabel =
        '$recordCount ${recordCount == 1 ? 'lecture' : 'lectures'}';
    return Row(
      key: Key('month_header_$monthYear'),
      children: [
        const Icon(
          Icons.calendar_today_outlined,
          size: 14,
          color: AppColors.textNavy,
        ),
        const SizedBox(width: 6),
        Text(
          monthYear,
          style: AppTypography.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
            color: AppColors.textNavy,
          ),
        ),
        const Spacer(),
        Text(
          countLabel,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyFilterState() {
    return Container(
      key: const Key('attendance_history_empty_state'),
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(
            Icons.event_busy_outlined,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 12),
          Text(
            'No ${_selectedFilter.label.toLowerCase()} sessions found',
            style: AppTypography.cardTitle.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'No records match the selected filter in the recent attendance history.',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInitialErrorView() {
    final error = _initialError;
    final bool isUnauthorized = error is UnauthorizedException ||
        (error is ApiException && error.statusCode == 401) ||
        _initialErrorMessage?.toLowerCase().contains('session expired') == true ||
        _initialErrorMessage?.toLowerCase().contains('unauthorized') == true;

    final bool isForbidden = error is ForbiddenException ||
        (error is ApiException && error.statusCode == 403) ||
        _initialErrorMessage?.toLowerCase().contains('forbidden') == true;

    final bool isNetwork = error is NetworkException ||
        _initialErrorMessage?.toLowerCase().contains('connection') == true ||
        _initialErrorMessage?.toLowerCase().contains('network') == true;

    final IconData iconData = isUnauthorized
        ? Icons.lock_outline_rounded
        : isForbidden
            ? Icons.block_outlined
            : isNetwork
                ? Icons.wifi_off_rounded
                : Icons.cloud_off_rounded;

    return Center(
      key: const Key('attendance_history_initial_error'),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              iconData,
              size: 48,
              color: AppColors.brandRedDark,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load History',
              style: AppTypography.pageTitle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textNavy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _initialErrorMessage ?? 'An unexpected error occurred.',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              key: const Key('attendance_history_retry_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRedDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () => _loadHistory(),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemonstrationNotice() {
    return Container(
      key: const Key('attendance_history_demo_notice'),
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
              'Demonstration Data · Sample attendance for testing. Not official institutional records.',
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

  Widget _buildRefreshErrorBanner() {
    return Container(
      key: const Key('attendance_history_refresh_error_banner'),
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
            key: const Key('attendance_history_refresh_retry_button'),
            onPressed: () => _loadHistory(isRefresh: true),
            child: const Text(
              'Retry',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooterDisclaimer() {
    return Center(
      key: const Key('attendance_history_footer_disclaimer'),
      child: Text(
        'Fictional academic demonstration records only. Does not represent official college records or enforce examination eligibility.',
        textAlign: TextAlign.center,
        style: AppTypography.caption.copyWith(
          fontSize: 11,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
