import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Filter categories for course assignments.
enum AssignmentFilter {
  all,
  pending,
  submitted,
  closed;

  String get label {
    switch (this) {
      case AssignmentFilter.all:
        return 'All';
      case AssignmentFilter.pending:
        return 'Pending';
      case AssignmentFilter.submitted:
        return 'Submitted';
      case AssignmentFilter.closed:
        return 'Closed';
    }
  }
}

/// Screen displaying a filterable list of assignments for a specific course offering.
class CourseAssignmentsListScreen extends StatefulWidget {
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final AssignmentsRepository repository;
  final void Function(AssignmentItem)? onAssignmentTap;

  const CourseAssignmentsListScreen({
    super.key,
    required this.courseOfferingId,
    this.courseCode = 'MJ-302',
    this.courseTitle = 'UI/UX Design',
    this.repository = const MockAssignmentsRepository(),
    this.onAssignmentTap,
  });

  @override
  State<CourseAssignmentsListScreen> createState() =>
      _CourseAssignmentsListScreenState();
}

class _CourseAssignmentsListScreenState
    extends State<CourseAssignmentsListScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<AssignmentItem> _assignments = const [];
  AssignmentFilter _selectedFilter = AssignmentFilter.all;

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final items = await widget.repository.getAssignmentsForCourse(
        courseOfferingId: widget.courseOfferingId,
      );
      if (mounted) {
        setState(() {
          _assignments = items;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        final String message;
        if (e is ApiException) {
          message = e.message;
        } else {
          message = e
              .toString()
              .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
              .replaceFirst(RegExp(r'^Exception:\s*'), '');
        }
        setState(() {
          _errorMessage = message;
          _isLoading = false;
        });
      }
    }
  }

  List<AssignmentItem> get _filteredAssignments {
    switch (_selectedFilter) {
      case AssignmentFilter.all:
        return _assignments;
      case AssignmentFilter.pending:
        return _assignments
            .where((a) => a.getStatus() == AssignmentStatus.pending)
            .toList();
      case AssignmentFilter.submitted:
        return _assignments
            .where((a) =>
                a.getStatus() == AssignmentStatus.submitted ||
                a.getStatus() == AssignmentStatus.graded)
            .toList();
      case AssignmentFilter.closed:
        return _assignments
            .where((a) => a.getStatus() == AssignmentStatus.overdue)
            .toList();
    }
  }

  int _countForFilter(AssignmentFilter filter) {
    switch (filter) {
      case AssignmentFilter.all:
        return _assignments.length;
      case AssignmentFilter.pending:
        return _assignments
            .where((a) => a.getStatus() == AssignmentStatus.pending)
            .length;
      case AssignmentFilter.submitted:
        return _assignments
            .where((a) =>
                a.getStatus() == AssignmentStatus.submitted ||
                a.getStatus() == AssignmentStatus.graded)
            .length;
      case AssignmentFilter.closed:
        return _assignments
            .where((a) => a.getStatus() == AssignmentStatus.overdue)
            .length;
    }
  }

  String _formatDeadline(DateTime deadline) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final month = months[deadline.month - 1];
    final hour = deadline.hour % 12 == 0 ? 12 : deadline.hour % 12;
    final minute = deadline.minute.toString().padLeft(2, '0');
    final period = deadline.hour >= 12 ? 'PM' : 'AM';
    return '${deadline.day} $month ${deadline.year}, $hour:$minute $period';
  }

  String _relativeDeadline(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);
    if (diff.isNegative) {
      return 'Past Deadline';
    } else if (diff.inDays == 0) {
      return 'Due Today';
    } else if (diff.inDays == 1) {
      return 'Due Tomorrow';
    } else {
      return 'Due in ${diff.inDays} days';
    }
  }

  Color _getCardAccentColor(AssignmentItem item) {
    switch (item.getStatus()) {
      case AssignmentStatus.pending:
        return AppColors.brandRedDark;
      case AssignmentStatus.submitted:
        return AppColors.green;
      case AssignmentStatus.graded:
        return const Color(0xFF2563EB); // Slate Blue
      case AssignmentStatus.overdue:
        return AppColors.cardBorder;
    }
  }

  Widget _buildStatusBadge(AssignmentItem item) {
    switch (item.getStatus()) {
      case AssignmentStatus.pending:
        return PillBadge(
          label: _relativeDeadline(item.deadline),
          backgroundColor: AppColors.redLight,
          textColor: AppColors.brandRedDark,
          borderColor: AppColors.redBorder,
          leading: const Icon(
            Icons.access_time_rounded,
            size: 12,
            color: AppColors.brandRedDark,
          ),
          fontSize: 11,
        );
      case AssignmentStatus.submitted:
        return const PillBadge(
          label: 'Submitted',
          backgroundColor: AppColors.greenLight,
          textColor: AppColors.green,
          borderColor: Color(0xFFBBF7D0),
          leading: Icon(
            Icons.check_circle_outline_rounded,
            size: 12,
            color: AppColors.green,
          ),
          fontSize: 11,
        );
      case AssignmentStatus.graded:
        final scoreText = item.score != null && item.maxScore != null
            ? '${item.score!.toStringAsFixed(0)}/${item.maxScore!.toStringAsFixed(0)} pts'
            : 'Graded';
        return PillBadge(
          label: scoreText,
          backgroundColor: const Color(0xFFEFF6FF),
          textColor: const Color(0xFF2563EB),
          borderColor: const Color(0xFFBFDBFE),
          leading: const Icon(
            Icons.stars_rounded,
            size: 12,
            color: Color(0xFF2563EB),
          ),
          fontSize: 11,
        );
      case AssignmentStatus.overdue:
        return const PillBadge(
          label: 'Closed / Overdue',
          backgroundColor: Color(0xFFF1F5F9),
          textColor: AppColors.textMuted,
          borderColor: AppColors.cardBorder,
          leading: Icon(
            Icons.lock_clock_outlined,
            size: 12,
            color: AppColors.textMuted,
          ),
          fontSize: 11,
        );
    }
  }

  void _handleAssignmentTap(AssignmentItem item) {
    if (widget.onAssignmentTap != null) {
      widget.onAssignmentTap!(item);
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AssignmentDetailScreen(
          assignment: item,
          repository: widget.repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(56),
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
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  key: const Key('assignments_back_button'),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.textNavy,
                    size: 22,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Assignments',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      widget.courseCode,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRedDark,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: Key('assignments_loading_indicator'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandRedDark),
            ),
            SizedBox(height: 12),
            Text(
              'Loading assignments...',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const Key('assignments_error_view'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.redLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to Load Assignments',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                key: const Key('assignments_retry_button'),
                onPressed: _loadAssignments,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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

    final filtered = _filteredAssignments;

    return ListView(
      key: const PageStorageKey<String>('course_assignments_list_view'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      children: [
        _buildHeaderRow(),
        const SizedBox(height: 14),
        _buildFilterCarousel(),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          _buildEmptyView()
        else
          ...filtered.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildAssignmentCard(item),
              )),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildHeaderRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.courseTitle,
                style: AppTypography.pageTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              const Text(
                'Track deadlines, submission eligibility & grades',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
        if (widget.repository is MockAssignmentsRepository ||
            _assignments.any((a) => a.isDemonstrationData)) ...[
          const SizedBox(width: 8),
          const PillBadge(
            label: 'Demo Fixtures',
            backgroundColor: Color(0xFFFEF3C7),
            textColor: Color(0xFF92400E),
            borderColor: Color(0xFFFDE68A),
            fontSize: 10,
          ),
        ],
      ],
    );
  }

  Widget _buildFilterCarousel() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: AssignmentFilter.values.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = AssignmentFilter.values[index];
          final isSelected = _selectedFilter == filter;
          final count = _countForFilter(filter);

          return GestureDetector(
            key: Key('assignment_filter_${filter.name}'),
            onTap: () {
              setState(() {
                _selectedFilter = filter;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.brandRedDark : AppColors.cardBg,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isSelected
                      ? AppColors.brandRedDark
                      : AppColors.cardBorder,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    filter.label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textNavy,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withValues(alpha: 0.25)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isSelected ? Colors.white : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAssignmentCard(AssignmentItem item) {
    return GestureDetector(
      key: Key('assignment_card_${item.id}'),
      onTap: () => _handleAssignmentTap(item),
      behavior: HitTestBehavior.opaque,
      child: AppCard(
        leftAccentColor: _getCardAccentColor(item),
        padding: const EdgeInsets.all(16),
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
                      if (item.unitNumber != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            'UNIT ${item.unitNumber}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandRedDark,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusBadge(item),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.cardBorder, width: 1),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_outlined,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Deadline: ${_formatDeadline(item.deadline)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textNavy,
                      ),
                    ),
                  ),
                  if (item.maxScore != null) ...[
                    Container(
                      width: 1,
                      height: 12,
                      color: AppColors.cardBorder,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${item.maxScore!.toStringAsFixed(0)} pts',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brandRedDark,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (item.submission != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(
                    Icons.attachment_rounded,
                    size: 13,
                    color: AppColors.green,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${item.submission!.fileName} (${item.submission!.formattedFileSize})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.green,
                      ),
                    ),
                  ),
                  if (item.submission!.isReplaced)
                    Text(
                      '• v${item.submission!.version}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    final isFiltered = _selectedFilter != AssignmentFilter.all;

    return Center(
      key: isFiltered
          ? const Key('assignments_empty_filter_view')
          : const Key('assignments_empty_view'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_turned_in_outlined,
                color: AppColors.textMuted,
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isFiltered
                  ? 'No ${_selectedFilter.label} Assignments'
                  : 'No Assignments Yet',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              isFiltered
                  ? 'There are currently no assignments matching the "${_selectedFilter.label}" status.'
                  : 'Faculty has not published any assignments for this course offering yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
