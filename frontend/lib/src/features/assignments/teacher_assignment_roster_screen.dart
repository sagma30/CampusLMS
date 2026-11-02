import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/services/file_download_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_review_submission_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen displaying the student submission roster and grading overview for an assignment.
class TeacherAssignmentRosterScreen extends StatefulWidget {
  final TeacherAssignmentSummaryItem assignment;
  final TeacherAssignmentsRepository repository;
  final FileDownloadService fileDownloadService;

  const TeacherAssignmentRosterScreen({
    super.key,
    required this.assignment,
    this.repository = const MockTeacherAssignmentsRepository(),
    this.fileDownloadService = const PlatformFileDownloadService(),
  });

  @override
  State<TeacherAssignmentRosterScreen> createState() =>
      _TeacherAssignmentRosterScreenState();
}

class _TeacherAssignmentRosterScreenState
    extends State<TeacherAssignmentRosterScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<TeacherSubmissionRosterItem> _roster = [];
  AssignmentStatusBreakdown? _breakdown;

  String _searchQuery = '';
  String _activeFilter = 'ALL'; // ALL, SUBMITTED, PENDING, EVALUATED, LATE
  final TextEditingController _searchController = TextEditingController();
  bool _isDownloadingReference = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final rosterFuture =
          widget.repository.getAssignmentSubmissions(widget.assignment.id);
      final breakdownFuture =
          widget.repository.getAssignmentStatusBreakdown(widget.assignment.id);

      final results = await Future.wait([
        rosterFuture,
        breakdownFuture.catchError((_) => AssignmentStatusBreakdown(
              assignmentId: widget.assignment.id,
              assignmentTitle: widget.assignment.title,
              courseCode: widget.assignment.courseCode,
              courseTitle: widget.assignment.courseTitle,
              termBatchLabel: '',
              totalEnrolled: widget.assignment.enrolledCount,
              submittedCount: widget.assignment.submittedCount,
              pendingCount: widget.assignment.pendingCount,
              reviewedCount: 0,
              submissionPercentage: widget.assignment.completionPercentage,
              onTimeRatePercentage: 100,
              deadline: widget.assignment.deadline,
            )),
      ]);

      if (!mounted) return;

      setState(() {
        _roster = results[0] as List<TeacherSubmissionRosterItem>;
        _breakdown = results[1] as AssignmentStatusBreakdown;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _formatErrorMessage(e);
      });
    }
  }

  Future<void> _openStudentReview(TeacherSubmissionRosterItem student) async {
    if (!student.isSubmitted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This student has not submitted any work yet.'),
          backgroundColor: AppColors.textNavy,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final bool? refreshed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TeacherReviewSubmissionScreen(
          assignmentId: widget.assignment.id,
          studentProfileId: student.studentProfileId,
          repository: widget.repository,
          initialRosterItem: student,
          defaultMaxScore: widget.assignment.maxScore,
          fileDownloadService: widget.fileDownloadService,
        ),
      ),
    );

    if (refreshed == true && mounted) {
      await _loadData();
    }
  }

  Future<void> _handleDownloadReferenceFile() async {
    if (_isDownloadingReference) return;
    setState(() => _isDownloadingReference = true);

    try {
      final downloaded =
          await widget.repository.downloadReferenceFile(widget.assignment.id);
      final filename = downloaded.fileName ??
          widget.assignment.referenceFileName ??
          'Assignment_${widget.assignment.id}_Spec.pdf';
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ?? 'application/pdf',
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: Key(
                'download_roster_reference_success_${widget.assignment.id}'),
            content: Text('Downloaded: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showReferenceError('Session expired. Please sign in again.');
    } on NotFoundException {
      _showReferenceError('Reference attachment not found on server.');
    } on ApiException catch (e) {
      _showReferenceError(e.message);
    } catch (e) {
      _showReferenceError(
          'Failed to download reference attachment: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isDownloadingReference = false);
      }
    }
  }

  void _showReferenceError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: Key('download_roster_reference_error_${widget.assignment.id}'),
        content: Text(message),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: _handleDownloadReferenceFile,
        ),
      ),
    );
  }

  String _formatErrorMessage(dynamic e) {
    if (e is ApiException) {
      return e.message;
    }
    return e
        .toString()
        .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
        .replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  String _formatDeadline(DateTime dt) {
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
      'Dec',
    ];
    final month = months[dt.month - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final year = dt.year;

    final hour24 = dt.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final ampm = hour24 >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');

    return '$month $day, $year • $hour12:$minute $ampm';
  }

  String _formatTime(DateTime dt) {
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
      'Dec',
    ];
    final month = months[dt.month - 1];
    final day = dt.day.toString().padLeft(2, '0');
    final hour24 = dt.hour;
    final hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24);
    final ampm = hour24 >= 12 ? 'PM' : 'AM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$month $day, $hour12:$minute $ampm';
  }

  List<TeacherSubmissionRosterItem> _getFilteredRoster() {
    return _roster.where((item) {
      // Search query filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = item.fullName.toLowerCase().contains(q);
        final matchesStudentId = item.studentId.toLowerCase().contains(q);
        final matchesRoll = item.rollNumber.toLowerCase().contains(q);
        if (!matchesName && !matchesStudentId && !matchesRoll) {
          return false;
        }
      }

      // Status pill filter
      switch (_activeFilter) {
        case 'SUBMITTED':
          return item.isSubmitted;
        case 'PENDING':
          return item.isPending;
        case 'EVALUATED':
          return item.isEvaluated;
        case 'LATE':
          return item.isLate;
        case 'ALL':
        default:
          return true;
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Submission Roster',
          style: AppTypography.cardTitle.copyWith(color: AppColors.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          key: const Key('teacher_roster_back_button'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('teacher_roster_loading'),
          color: AppColors.brandRedDark,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const Key('teacher_roster_error_view'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppColors.red,
              ),
              const SizedBox(height: 12),
              Text(
                'Unable to load submission roster',
                style: AppTypography.cardTitle,
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('teacher_roster_retry_button'),
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final filteredRoster = _getFilteredRoster();
    final lateCount = _roster.where((i) => i.isLate).length;
    final totalStudents = _breakdown?.totalEnrolled ?? _roster.length;
    final submittedCount = _roster.where((i) => i.isSubmitted).length;
    final pendingCount = totalStudents - submittedCount;

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.brandRedDark,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          _buildHeaderAssignmentCard(),
          const SizedBox(height: 14),
          _buildSummaryMetrics(
            total: totalStudents,
            submitted: submittedCount,
            pending: pendingCount > 0 ? pendingCount : 0,
            lateCount: lateCount,
          ),
          const SizedBox(height: 16),
          _buildSearchAndFilters(),
          const SizedBox(height: 14),
          _buildRosterList(filteredRoster),
        ],
      ),
    );
  }

  Widget _buildHeaderAssignmentCard() {
    return AppCard(
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: widget.assignment.courseCode,
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
                fontSize: 11,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.assignment.courseTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.assignment.title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.event_outlined,
                size: 13,
                color: AppColors.textMuted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  'Deadline: ${_formatDeadline(widget.assignment.deadline)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                'Max: ${widget.assignment.maxScore.toStringAsFixed(widget.assignment.maxScore == widget.assignment.maxScore.truncateToDouble() ? 0 : 1)} pts',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandRedDark,
                ),
              ),
            ],
          ),
          if (widget.assignment.hasReferenceFile) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.attachment_rounded,
                  size: 14,
                  color: AppColors.brandRedDark,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.assignment.referenceFileName ??
                        'Reference Attachment',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textNavy,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  key: Key(
                      'download_roster_reference_${widget.assignment.id}'),
                  onTap: _isDownloadingReference
                      ? null
                      : _handleDownloadReferenceFile,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.brandRedLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.brandRedBorder),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_isDownloadingReference)
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.brandRedDark),
                            ),
                          )
                        else
                          const Icon(Icons.download_rounded,
                              size: 14, color: AppColors.brandRedDark),
                        const SizedBox(width: 4),
                        const Text(
                          'Download',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brandRedDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryMetrics({
    required int total,
    required int submitted,
    required int pending,
    required int lateCount,
  }) {
    return Row(
      children: [
        _buildMetricBox('Total', total.toString(), AppColors.textNavy, const Color(0xFFF1F5F9)),
        const SizedBox(width: 8),
        _buildMetricBox('Submitted', submitted.toString(), AppColors.green, AppColors.greenLight),
        const SizedBox(width: 8),
        _buildMetricBox('Pending', pending.toString(), AppColors.amber, AppColors.amberLight),
        const SizedBox(width: 8),
        _buildMetricBox('Late', lateCount.toString(), AppColors.red, AppColors.redLight),
      ],
    );
  }

  Widget _buildMetricBox(
      String label, String value, Color textColor, Color bgColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.cardBorder, width: 0.5),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const Key('teacher_roster_search_field'),
          controller: _searchController,
          onChanged: (val) {
            setState(() {
              _searchQuery = val.trim();
            });
          },
          decoration: InputDecoration(
            hintText: 'Search by student name or roll number...',
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSubtle),
            prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.textMuted),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                  )
                : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.brandRedDark, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildFilterChip('All', 'ALL', 'roster_filter_all'),
              const SizedBox(width: 8),
              _buildFilterChip('Submitted', 'SUBMITTED', 'roster_filter_submitted'),
              const SizedBox(width: 8),
              _buildFilterChip('Pending', 'PENDING', 'roster_filter_pending'),
              const SizedBox(width: 8),
              _buildFilterChip('Evaluated', 'EVALUATED', 'roster_filter_evaluated'),
              const SizedBox(width: 8),
              _buildFilterChip('Late', 'LATE', 'roster_filter_late'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String filterKey, String widgetKey) {
    final isSelected = _activeFilter == filterKey;
    return GestureDetector(
      key: Key(widgetKey),
      onTap: () {
        setState(() {
          _activeFilter = filterKey;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandRedDark : Colors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: isSelected ? AppColors.brandRedDark : AppColors.cardBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textNavy,
          ),
        ),
      ),
    );
  }

  Widget _buildRosterList(List<TeacherSubmissionRosterItem> students) {
    if (students.isEmpty) {
      return Center(
        key: const Key('teacher_roster_empty_view'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.person_search_outlined,
                size: 36,
                color: AppColors.textSubtle,
              ),
              const SizedBox(height: 8),
              Text(
                'No Students Found',
                style: AppTypography.cardTitle.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 4),
              const Text(
                'No submissions or enrolled students match the active filter.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: students.map((student) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildStudentCard(student),
        );
      }).toList(),
    );
  }

  Widget _buildStudentCard(TeacherSubmissionRosterItem student) {
    final statusColor = student.isSubmitted ? AppColors.green : AppColors.amber;
    final statusBg =
        student.isSubmitted ? AppColors.greenLight : AppColors.amberLight;
    final statusBorder =
        student.isSubmitted ? AppColors.greenBorder : AppColors.amberBorder;

    return AppCard(
      key: Key('teacher_roster_student_card_${student.studentProfileId}'),
      leftAccentColor:
          student.isSubmitted ? AppColors.green : AppColors.cardBorder,
      padding: const EdgeInsets.all(14),
      onTap: () => _openStudentReview(student),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: student.isSubmitted
                    ? const Color(0xFFEFF6FF)
                    : const Color(0xFFF1F5F9),
                child: Text(
                  student.firstName.isNotEmpty
                      ? student.firstName.substring(0, 1).toUpperCase()
                      : 'S',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: student.isSubmitted
                        ? const Color(0xFF1D4ED8)
                        : AppColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Roll: ${student.rollNumber.isNotEmpty ? student.rollNumber : student.studentId}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PillBadge(
                    label: student.isSubmitted ? 'Submitted' : 'Not Submitted',
                    backgroundColor: statusBg,
                    textColor: statusColor,
                    borderColor: statusBorder,
                    fontSize: 10,
                  ),
                  if (student.isLate) ...[
                    const SizedBox(height: 4),
                    const PillBadge(
                      label: 'Late',
                      backgroundColor: AppColors.redLight,
                      textColor: AppColors.red,
                      borderColor: AppColors.redBorder,
                      fontSize: 9,
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (student.isSubmitted) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.divider),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.attachment_rounded,
                  size: 13,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    student.fileName ?? 'Uploaded File',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textNavy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (student.submittedAt != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    _formatTime(student.submittedAt!),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ],
          if (student.isEvaluated) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.stars_rounded,
                    size: 14,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    student.score != null
                        ? 'Evaluated: ${student.score!.toStringAsFixed(student.score == student.score!.truncateToDouble() ? 0 : 1)} / ${widget.assignment.maxScore.toStringAsFixed(widget.assignment.maxScore == widget.assignment.maxScore.truncateToDouble() ? 0 : 1)} pts'
                        : 'Evaluated',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1D4ED8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
