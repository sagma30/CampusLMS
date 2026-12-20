import 'dart:async';
import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/attendance_history_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen presenting granular attendance metrics, clearance insights, and policy norms
/// for a single course offering.
///
/// Follows Figma reference `docs/ui-references/subject-attendance-detail.png`.
class SubjectAttendanceDetailScreen extends StatefulWidget {
  final SubjectAttendance subject;
  final String studentId;
  final AttendanceRepository repository;
  final WebSocketService? webSocketService;

  const SubjectAttendanceDetailScreen({
    super.key,
    required this.subject,
    this.studentId = 'student-saniya',
    this.repository = const MockAttendanceRepository(),
    this.webSocketService,
  });

  @override
  State<SubjectAttendanceDetailScreen> createState() =>
      _SubjectAttendanceDetailScreenState();
}

class _SubjectAttendanceDetailScreenState
    extends State<SubjectAttendanceDetailScreen> {
  late SubjectAttendance _currentSubject;
  String? _refreshErrorMessage;
  StreamSubscription? _wsSubscription;

  @override
  void initState() {
    super.initState();
    _currentSubject = widget.subject;

    _wsSubscription = widget.webSocketService?.onAttendanceUpdated.listen((event) {
      final targetId = int.tryParse(_currentSubject.courseOfferingId.replaceAll(RegExp(r'[^0-9]'), ''));
      if (targetId != null && targetId == event.courseOfferingId) {
        _refreshSubject();
      }
    });
  }

  @override
  void dispose() {
    _wsSubscription?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant SubjectAttendanceDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subject != widget.subject) {
      _currentSubject = widget.subject;
    }
  }

  Future<void> _refreshSubject() async {
    setState(() {
      _refreshErrorMessage = null;
    });

    try {
      final updated = await widget.repository.getSubjectAttendance(
        studentId: widget.studentId,
        courseOfferingId: _currentSubject.courseOfferingId,
      );
      if (mounted) {
        setState(() {
          if (updated != null) {
            _currentSubject = updated;
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _refreshErrorMessage =
              'Unable to refresh latest subject record. Displaying cached data.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.brandRedDark,
        onRefresh: _refreshSubject,
        child: ListView(
          key: const Key('subject_attendance_detail_list'),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // A. Fictional Demonstration Notice
            if (_currentSubject.isDemonstrationData) ...[
              _buildDemonstrationNotice(),
              const SizedBox(height: 10),
            ],

            // B. Inline Refresh Error Banner (if refresh failed but cache is intact)
            if (_refreshErrorMessage != null) ...[
              _buildRefreshErrorBanner(),
              const SizedBox(height: 10),
            ],

            // C. Course Detail Header
            _buildCourseHeader(),
            const SizedBox(height: 16),

            // D. Cumulative Record Card (Percentage, Standing, Bar, 3-Column Metrics, Insights)
            _buildCumulativeRecordCard(),
            const SizedBox(height: 20),

            // E. CTA Button: View Attendance History
            _buildHistoryNavigationCta(),
            const SizedBox(height: 18),

            // F. Institutional Policy Card
            _buildPolicyCard(),
            const SizedBox(height: 20),

            // G. Footer Disclaimer (only displayed for demonstration data)
            if (_currentSubject.isDemonstrationData) ...[
              _buildFooterDisclaimer(),
              const SizedBox(height: 16),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
        key: const Key('subject_detail_back_button'),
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
                'Subject Attendance Detail',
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

  Widget _buildCourseHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.textNavy,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.science_outlined,
                size: 13,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'COURSE DETAIL',
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: AppColors.textNavy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          _currentSubject.courseTitle,
          style: AppTypography.pageTitle.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textNavy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_currentSubject.courseCode} • ${_currentSubject.teacherName}',
          style: AppTypography.caption.copyWith(
            fontSize: 13,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildCumulativeRecordCard() {
    final standing = _currentSubject.standing;
    final progressFraction = (_currentSubject.percentage / 100.0).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Title & Standing Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cumulative Subject Record',
                style: AppTypography.cardTitle.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textNavy,
                ),
              ),
              _buildStandingPill(standing),
            ],
          ),
          const SizedBox(height: 12),

          // Percentage & Overall Label
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '${_currentSubject.percentage.toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textNavy,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'overall',
                style: AppTypography.caption.copyWith(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              width: double.infinity,
              color: const Color(0xFFE2E8F0),
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progressFraction,
                child: Container(
                  color: AppColors.textNavy,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3-Column Metric Panel
          _buildThreeColumnMetrics(),
          const SizedBox(height: 14),

          // Insight Callout Box
          _buildInsightCallout(),
        ],
      ),
    );
  }

  Widget _buildStandingPill(AttendanceStanding standing) {
    return switch (standing) {
      AttendanceStanding.good => PillBadge(
          label: standing.overviewBadgeLabel,
          backgroundColor: AppColors.greenLight,
          borderColor: AppColors.greenBorder,
          textColor: AppColors.green,
          leading: const Icon(Icons.check_circle_outline, size: 12, color: AppColors.green),
        ),
      AttendanceStanding.nearCutoff => PillBadge(
          label: standing.overviewBadgeLabel,
          backgroundColor: AppColors.amberBg,
          borderColor: AppColors.amberBorder,
          textColor: AppColors.amber,
          leading: const Icon(Icons.warning_amber_rounded, size: 12, color: AppColors.amber),
        ),
      AttendanceStanding.attention => PillBadge(
          label: standing.overviewBadgeLabel,
          backgroundColor: AppColors.brandRedLight,
          borderColor: AppColors.brandRedBorder,
          textColor: AppColors.brandRedDark,
          leading: const Icon(Icons.error_outline, size: 12, color: AppColors.brandRedDark),
        ),
    };
  }

  Widget _buildThreeColumnMetrics() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetricItem(
              label: 'Attended',
              value: '${_currentSubject.attendedSessions}',
              unit: 'lectures',
              valueColor: AppColors.textNavy,
            ),
          ),
          Container(
            height: 36,
            width: 1,
            color: const Color(0xFFCBD5E1),
          ),
          Expanded(
            child: _buildMetricItem(
              label: 'Total Held',
              value: '${_currentSubject.totalSessions}',
              unit: 'lectures',
              valueColor: AppColors.textNavy,
            ),
          ),
          Container(
            height: 36,
            width: 1,
            color: const Color(0xFFCBD5E1),
          ),
          Expanded(
            child: _buildMetricItem(
              label: 'Mandatory',
              value: '${_currentSubject.requiredMinimumPercentage.toInt()}%',
              unit: 'minimum',
              valueColor: AppColors.brandRedDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem({
    required String label,
    required String value,
    required String unit,
    required Color valueColor,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: valueColor,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          unit,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildInsightCallout() {
    final message = _resolveInsightMessage();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFC7D2FE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline,
            size: 16,
            color: AppColors.brandRedDark,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                height: 1.4,
                color: Color(0xFF334155),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _resolveInsightMessage() {
    if (_currentSubject.insightMessage != null &&
        _currentSubject.insightMessage!.isNotEmpty) {
      return _currentSubject.insightMessage!;
    }

    if (_currentSubject.standing == AttendanceStanding.nearCutoff) {
      return '${_currentSubject.sessionsAboveMinimumRequirement} session above the warning margin. Attending the upcoming 3 sessions secures safe examination clearance.';
    } else if (_currentSubject.standing == AttendanceStanding.attention) {
      return 'Needs ${_currentSubject.sessionsRequiredToReachCutoff} consecutive attended sessions to reach 75% minimum clearance.';
    } else {
      return 'Well above minimum threshold. Up to ${_currentSubject.maximumPermissibleAbsences} absences permitted while maintaining ≥75%.';
    }
  }

  Widget _buildHistoryNavigationCta() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            key: const Key('view_attendance_history_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.textNavy,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => AttendanceHistoryScreen(
                    subject: _currentSubject,
                    studentId: widget.studentId,
                    repository: widget.repository,
                    webSocketService: widget.webSocketService,
                  ),
                ),
              );
            },
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View Attendance History',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Review date-wise present and absent logs',
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildPolicyCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: Color(0xFF1D4ED8),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MET IOM Policy Norms',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E3A8A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'MET Institute of Management policy requires a minimum 75% aggregate attendance per registered subject to be eligible to appear for Semester End Examinations (as per university guidelines).',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Color(0xFF334155),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDemonstrationNotice() {
    return Container(
      key: const Key('subject_detail_demo_notice'),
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
      key: const Key('subject_detail_refresh_error_banner'),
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
            key: const Key('subject_detail_refresh_retry_button'),
            onPressed: _refreshSubject,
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
      key: const Key('subject_detail_footer_disclaimer'),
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
