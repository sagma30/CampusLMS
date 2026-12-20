import 'dart:async';
import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/attendance/subject_attendance_detail_screen.dart';
import 'package:frontend/src/features/attendance/widgets/subject_attendance_card.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen presenting the student's aggregate attendance overview and subject breakdown.
///
/// Follows Figma reference `docs/ui-references/attendance-overview.png`.
class AttendanceOverviewScreen extends StatefulWidget {
  final String studentId;
  final AttendanceRepository repository;
  final WebSocketService? webSocketService;

  const AttendanceOverviewScreen({
    super.key,
    this.studentId = 'student-saniya',
    this.repository = const MockAttendanceRepository(),
    this.webSocketService,
  });

  @override
  State<AttendanceOverviewScreen> createState() =>
      _AttendanceOverviewScreenState();
}

class _AttendanceOverviewScreenState extends State<AttendanceOverviewScreen> {
  bool _isLoading = true;
  Object? _initialError;
  String? _initialErrorMessage;
  String? _refreshErrorMessage;
  StudentAttendanceOverview? _overview;
  StreamSubscription? _wsSubscription;

  @override
  void initState() {
    super.initState();
    _loadOverview();

    _wsSubscription = widget.webSocketService?.onAttendanceUpdated.listen((event) {
      debugPrint('[AttendanceOverview] Real-time event received. Refreshing authoritative overview...');
      _loadOverview(isRefresh: true);
    });
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AttendanceOverviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) {
      _loadOverview();
    }
  }

  Future<void> _loadOverview({bool isRefresh = false}) async {
    if (!isRefresh) {
      setState(() {
        _isLoading = true;
        _initialError = null;
        _initialErrorMessage = null;
      });
    } else {
      setState(() {
        _refreshErrorMessage = null;
      });
    }

    try {
      final overview = await widget.repository.getAttendanceOverview(
        studentId: widget.studentId,
      );

      if (!mounted) return;
      setState(() {
        _overview = overview;
        _isLoading = false;
        _initialError = null;
        _initialErrorMessage = null;
        _refreshErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final cleanMessage = e
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('AttendanceException: ', '')
          .replaceFirst('ApiException: ', '');

      setState(() {
        _isLoading = false;
        if (_overview == null) {
          _initialError = e;
          _initialErrorMessage = cleanMessage;
        } else {
          _refreshErrorMessage =
              'Unable to refresh attendance. Showing cached data.';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.cardBg,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('attendance_overview_back_button'),
        icon: const Icon(
          Icons.arrow_back_rounded,
          color: AppColors.textNavy,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.brandRedDark,
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Center(
              child: Text(
                'M',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                  fontFamily: 'serif',
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'MET INSTITUTE OF MANAGEMENT',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                'Attendance Overview',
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
    if (_isLoading && _overview == null) {
      return const Center(
        key: Key('attendance_loading_view'),
        child: CircularProgressIndicator(
          color: AppColors.brandRedDark,
        ),
      );
    }

    // 2. Initial Error State
    if (_initialErrorMessage != null && _overview == null) {
      return _buildInitialErrorView();
    }

    final overview = _overview!;

    return RefreshIndicator(
      color: AppColors.brandRedDark,
      onRefresh: () => _loadOverview(isRefresh: true),
      child: ListView(
        key: const Key('attendance_overview_list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          // A. Fictional Demonstration Notice
          if (overview.isDemonstrationData) ...[
            _buildDemonstrationNotice(),
            const SizedBox(height: 10),
          ],

          // B. Inline Refresh Warning (if refresh failed but cache is intact)
          if (_refreshErrorMessage != null) ...[
            _buildRefreshErrorBanner(),
            const SizedBox(height: 10),
          ],

          // C. Screen Heading Area
          Text(
            'Attendance',
            style: AppTypography.pageTitle.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${overview.academicTerm} · ${overview.academicYear}',
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),

          // D. Aggregate Attendance Card
          _buildAggregateCard(overview),
          const SizedBox(height: 24),

          // E. Subject Attendance Section Header
          Row(
            children: [
              Text(
                'Subject Attendance',
                style: AppTypography.sectionTitle.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textNavy,
                ),
              ),
              const Spacer(),
              Text(
                '${overview.activeModulesCount} Active Modules',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Tap subject for lecture log & breakdown',
            style: AppTypography.caption.copyWith(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 12),

          // F. Subject Attendance Cards or Empty State
          if (overview.subjects.isEmpty)
            _buildEmptySubjectsView()
          else
            ...overview.subjects.map(
              (subject) => SubjectAttendanceCard(
                subject: subject,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SubjectAttendanceDetailScreen(
                        subject: subject,
                        studentId: widget.studentId,
                        repository: widget.repository,
                        webSocketService: widget.webSocketService,
                      ),
                    ),
                  );
                },
              ),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDemonstrationNotice() {
    return Container(
      key: const Key('attendance_demo_notice'),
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
      key: const Key('attendance_refresh_error_banner'),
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
            key: const Key('attendance_refresh_retry_button'),
            onPressed: () => _loadOverview(isRefresh: true),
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

  Widget _buildAggregateCard(StudentAttendanceOverview overview) {
    final standing = overview.overallStanding;
    final (Color badgeBg, Color badgeBorder, Color badgeText) = switch (standing) {
      AttendanceStanding.good => (
          AppColors.greenLight,
          AppColors.greenBorder,
          AppColors.green,
        ),
      AttendanceStanding.nearCutoff => (
          AppColors.amberLight,
          AppColors.amberBorder,
          AppColors.amber,
        ),
      AttendanceStanding.attention => (
          AppColors.redLight,
          AppColors.redBorder,
          AppColors.red,
        ),
    };

    final progressValue = overview.overallTotal > 0
        ? (overview.overallAttended / overview.overallTotal).clamp(0.0, 1.0)
        : 0.0;

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Header Label and Standing Pill
          Row(
            children: [
              Text(
                'AGGREGATE ATTENDANCE',
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              PillBadge(
                label: standing.overviewBadgeLabel,
                backgroundColor: badgeBg,
                borderColor: badgeBorder,
                textColor: badgeText,
                fontSize: 11,
                leading: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: badgeText,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Row 2: Percentage Display
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${overview.overallPercentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textNavy,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'overall',
                style: AppTypography.caption.copyWith(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Row 3: Linear Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progressValue,
              minHeight: 8,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF1E3A8A), // Navy bar matching Figma reference
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Row 4: Sessions Held vs Required Minimum
          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Text(
                '${overview.overallAttended} of ${overview.overallTotal} lectures',
                style: AppTypography.caption.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textNavy,
                ),
              ),
              const Spacer(),
              Text(
                'Req. minimum: ${overview.requiredMinimumPercentage.toStringAsFixed(0)}%',
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySubjectsView() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        key: const Key('attendance_empty_view'),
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
                Icons.event_busy_outlined,
                color: AppColors.textSubtle,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'No Enrolled Subjects Found',
              style: AppTypography.cardTitle.copyWith(fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'No subject attendance records registered for this student.',
              style: AppTypography.caption.copyWith(fontSize: 12),
            ),
          ],
        ),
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

    final bool isServer = error is ServerException ||
        (error is ApiException &&
            error.statusCode != null &&
            error.statusCode! >= 500) ||
        _initialErrorMessage?.toLowerCase().contains('server error') == true;

    final IconData iconData = isUnauthorized
        ? Icons.lock_outline_rounded
        : isForbidden
            ? Icons.block_outlined
            : isNetwork
                ? Icons.wifi_off_rounded
                : isServer
                    ? Icons.cloud_off_rounded
                    : Icons.error_outline_rounded;

    return Center(
      key: const Key('attendance_initial_error_view'),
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
              child: Icon(
                iconData,
                color: AppColors.red,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to Load Attendance',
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
              key: const Key('attendance_retry_button'),
              onPressed: () => _loadOverview(isRefresh: false),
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
          ],
        ),
      ),
    );
  }
}
