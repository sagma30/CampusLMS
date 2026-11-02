import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/services/document_picker_service.dart';
import 'package:frontend/src/core/services/file_download_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/assignment_submit_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen displaying in-depth assignment details, task requirements,
/// submission guidelines, and submission status.
/// Faithfully reproduces docs/ui-references/assignment-detail.png.
class AssignmentDetailScreen extends StatefulWidget {
  final AssignmentItem assignment;
  final AssignmentsRepository repository;
  final VoidCallback? onSubmitTap;
  final List<DemoPickableFile>? availableFiles;
  final DocumentPickerService documentPicker;
  final FileDownloadService fileDownloadService;

  const AssignmentDetailScreen({
    super.key,
    required this.assignment,
    this.repository = const MockAssignmentsRepository(),
    this.onSubmitTap,
    this.availableFiles,
    this.documentPicker = const NativeDocumentPickerService(),
    this.fileDownloadService = const PlatformFileDownloadService(),
  });

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  late AssignmentItem _assignment;
  bool _isDownloadingReference = false;
  bool _isDownloadingSubmission = false;
  final Set<int> _downloadingHistoryIds = {};
  List<StudentSubmissionHistoryItem> _historyList = [];

  @override
  void initState() {
    super.initState();
    _assignment = widget.assignment;
    _refreshAssignmentDetails();
  }

  Future<void> _refreshAssignmentDetails() async {
    try {
      final updated = await widget.repository.getAssignmentDetails(
        assignmentId: _assignment.id,
      );
      if (updated != null && mounted) {
        setState(() {
          _assignment = updated;
        });
      }
    } catch (_) {
      // Retain existing _assignment if detail refresh fails or is offline
    }

    if (_assignment.submission != null) {
      try {
        final history = await widget.repository.getSubmissionHistory(
          assignmentId: _assignment.id,
        );
        if (mounted) {
          setState(() {
            _historyList = history;
          });
        }
      } catch (_) {
        // History is optional or may not be present
      }
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  String _formatFullDate(DateTime dateTime) {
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
    final month = months[dateTime.month - 1];
    return '${dateTime.day} $month ${dateTime.year} · ${_formatTime(dateTime)}';
  }

  String _relativeDeadlineText(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);
    if (diff.isNegative) {
      return 'Closed';
    } else if (diff.inDays == 0) {
      return 'Today · ${_formatTime(deadline)}';
    } else if (diff.inDays == 1) {
      return 'Tomorrow · ${_formatTime(deadline)}';
    } else {
      return 'In ${diff.inDays} days · ${_formatTime(deadline)}';
    }
  }

  Future<void> _handleSubmitAction() async {
    if (widget.onSubmitTap != null) {
      widget.onSubmitTap!();
      return;
    }

    if (!_assignment.canSubmitOrReplace()) {
      return;
    }

    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => AssignmentSubmitScreen(
          assignment: _assignment,
          repository: widget.repository,
          availableFiles: widget.availableFiles,
          documentPicker: widget.documentPicker,
        ),
      ),
    );

    if (result != null && mounted) {
      final updated = await widget.repository.getAssignmentDetails(
        assignmentId: _assignment.id,
      );
      if (updated != null && mounted) {
        setState(() {
          _assignment = updated;
        });

        final isReplacement = updated.submission?.isReplaced ?? false;
        final message = isReplacement
            ? 'Submission replaced successfully (v${updated.submission?.version ?? 2})'
            : 'Assignment submitted successfully!';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF0F766E),
          ),
        );
      }
    }
  }

  Future<void> _handleDownloadReferenceFile() async {
    if (_isDownloadingReference) return;
    setState(() => _isDownloadingReference = true);

    try {
      final downloaded = await widget.repository.downloadReferenceFile(
        assignmentId: _assignment.id,
      );
      final filename = downloaded.fileName ??
          _assignment.referenceAttachmentName ??
          'Reference_Assignment_${_assignment.id}.pdf';
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ?? 'application/pdf',
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('download_reference_file_success_snackbar'),
            content: Text('Downloaded: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showReferenceDownloadError('Session expired. Please sign in again.');
    } on NotFoundException {
      _showReferenceDownloadError('Reference file not found on server.');
    } on ApiException catch (e) {
      _showReferenceDownloadError(e.message);
    } catch (e) {
      _showReferenceDownloadError(
          'Failed to download reference attachment: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isDownloadingReference = false);
      }
    }
  }

  void _showReferenceDownloadError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('download_reference_file_error_snackbar'),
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

  Future<void> _handleDownloadSubmissionFile() async {
    if (_isDownloadingSubmission || _assignment.submission == null) return;
    setState(() => _isDownloadingSubmission = true);

    try {
      final downloaded = await widget.repository.downloadSubmissionFile(
        assignmentId: _assignment.id,
      );
      final filename =
          downloaded.fileName ?? _assignment.submission!.fileName;
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ?? _assignment.submission!.mimeType,
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('download_current_submission_success_snackbar'),
            content: Text('Downloaded: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showSubmissionDownloadError('Session expired. Please sign in again.');
    } on NotFoundException {
      _showSubmissionDownloadError('Submitted file not found on server.');
    } on ApiException catch (e) {
      _showSubmissionDownloadError(e.message);
    } catch (e) {
      _showSubmissionDownloadError(
          'Failed to download submission: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isDownloadingSubmission = false);
      }
    }
  }

  void _showSubmissionDownloadError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('download_current_submission_error_snackbar'),
        content: Text(message),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: _handleDownloadSubmissionFile,
        ),
      ),
    );
  }

  Future<void> _handleDownloadHistoricalSubmissionFile(
      StudentSubmissionHistoryItem historyItem) async {
    if (_downloadingHistoryIds.contains(historyItem.historyId)) return;
    setState(() => _downloadingHistoryIds.add(historyItem.historyId));

    try {
      final downloaded =
          await widget.repository.downloadHistoricalSubmissionFile(
        assignmentId: _assignment.id,
        historyId: historyItem.historyId,
      );
      final filename = downloaded.fileName ?? historyItem.fileName;
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ??
            historyItem.mimeType ??
            'application/octet-stream',
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: Key('download_history_file_success_${historyItem.historyId}'),
            content: Text('Downloaded: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showHistoryDownloadError(
          historyItem, 'Session expired. Please sign in again.');
    } on NotFoundException {
      _showHistoryDownloadError(
          historyItem, 'Historical submission version not found on server.');
    } on ApiException catch (e) {
      _showHistoryDownloadError(historyItem, e.message);
    } catch (e) {
      _showHistoryDownloadError(
          historyItem, 'Failed to download version: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _downloadingHistoryIds.remove(historyItem.historyId));
      }
    }
  }

  void _showHistoryDownloadError(
      StudentSubmissionHistoryItem historyItem, String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: Key('download_history_file_error_${historyItem.historyId}'),
        content: Text(message),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: () => _handleDownloadHistoricalSubmissionFile(historyItem),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = _assignment.getStatus();
    final canSubmit = _assignment.canSubmitOrReplace();

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                children: [
                  _buildBreadcrumbRow(context),
                  const SizedBox(height: 12),
                  _buildCourseHeader(),
                  const SizedBox(height: 8),
                  Text(
                    _assignment.title,
                    style: AppTypography.pageTitle,
                  ),
                  const SizedBox(height: 12),
                  _buildStatusAndDeadlineRow(status),
                  const SizedBox(height: 16),
                  _buildTaskOverviewCard(),
                  const SizedBox(height: 16),
                  _buildSubmissionRequirementsCard(),
                  const SizedBox(height: 16),
                  _buildArtifactOrSubmissionCard(status),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            _buildBottomActionBar(status, canSubmit),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar(BuildContext context) {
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
                  key: const Key('assignment_detail_back_button'),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.textNavy,
                    size: 22,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 4),
                // MET Logo square emblem matching visual reference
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
                        fontSize: 16,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Assignment Detail',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreadcrumbRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        GestureDetector(
          key: const Key('assignment_detail_breadcrumb_back'),
          onTap: () => Navigator.of(context).pop(),
          behavior: HitTestBehavior.opaque,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back,
                size: 14,
                color: AppColors.brandRedDark,
              ),
              SizedBox(width: 4),
              Text(
                'Assignments',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.brandRedDark,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Text(
            'MET INSTITUTE OF MANAGEMENT · LMS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xFF2563EB),
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourseHeader() {
    final unitString = _assignment.unitNumber != null
        ? ' · Unit ${_assignment.unitNumber}'
        : '';

    return Row(
      children: [
        const Icon(
          Icons.school_outlined,
          size: 16,
          color: AppColors.textNavy,
        ),
        const SizedBox(width: 6),
        Text(
          '${_assignment.courseTitle}$unitString',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textNavy,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusAndDeadlineRow(AssignmentStatus status) {
    Widget statusBadge;
    switch (status) {
      case AssignmentStatus.pending:
        statusBadge = const PillBadge(
          label: 'Pending',
          backgroundColor: Color(0xFFFEE2E2),
          textColor: Color(0xFF991B1B),
          borderColor: Color(0xFFFECACA),
          leading: Icon(
            Icons.circle,
            size: 6,
            color: Color(0xFFDC2626),
          ),
          fontSize: 11,
        );
      case AssignmentStatus.submitted:
        statusBadge = const PillBadge(
          label: 'Submitted',
          backgroundColor: Color(0xFFDCFCE7),
          textColor: Color(0xFF166534),
          borderColor: Color(0xFFBBF7D0),
          leading: Icon(
            Icons.check_circle_outline_rounded,
            size: 12,
            color: Color(0xFF16A34A),
          ),
          fontSize: 11,
        );
      case AssignmentStatus.graded:
        final scoreText = _assignment.score != null && _assignment.maxScore != null
            ? 'Graded · ${_assignment.score!.toStringAsFixed(0)}/${_assignment.maxScore!.toStringAsFixed(0)} pts'
            : 'Graded';
        statusBadge = PillBadge(
          label: scoreText,
          backgroundColor: const Color(0xFFEFF6FF),
          textColor: const Color(0xFF1D4ED8),
          borderColor: const Color(0xFFBFDBFE),
          leading: const Icon(
            Icons.stars_rounded,
            size: 12,
            color: Color(0xFF2563EB),
          ),
          fontSize: 11,
        );
      case AssignmentStatus.overdue:
        statusBadge = const PillBadge(
          label: 'Closed / Overdue',
          backgroundColor: Color(0xFFF1F5F9),
          textColor: Color(0xFF475569),
          borderColor: AppColors.cardBorder,
          leading: Icon(
            Icons.lock_clock_outlined,
            size: 12,
            color: Color(0xFF475569),
          ),
          fontSize: 11,
        );
    }

    return Row(
      children: [
        statusBadge,
        const SizedBox(width: 8),
        PillBadge(
          label: _relativeDeadlineText(_assignment.deadline),
          backgroundColor: const Color(0xFFFEF2F2),
          textColor: const Color(0xFF991B1B),
          borderColor: const Color(0xFFFEE2E2),
          leading: const Icon(
            Icons.access_time_rounded,
            size: 12,
            color: Color(0xFFDC2626),
          ),
          fontSize: 11,
        ),
      ],
    );
  }

  Widget _buildTaskOverviewCard() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TASK OVERVIEW',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(
                Icons.assignment_outlined,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _assignment.description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textDark,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          // Core Deliverables nested box matching visual reference
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF2F6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Core Deliverables',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                _buildDeliverableItem('5 core mobile wireframe screens'),
                const SizedBox(height: 6),
                _buildDeliverableItem('Annotation of primary user actions'),
                if (_assignment.referenceAttachmentName != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.attachment_rounded,
                          size: 16,
                          color: AppColors.brandRedDark,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _assignment.referenceAttachmentName!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textDark,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (_assignment.referenceAttachmentSize != null)
                                Text(
                                  _assignment.referenceAttachmentSize!,
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          key: const Key('download_reference_file_button'),
                          onPressed: _isDownloadingReference
                              ? null
                              : _handleDownloadReferenceFile,
                          icon: _isDownloadingReference
                              ? const SizedBox(
                                  width: 12,
                                  height: 12,
                                  child: CircularProgressIndicator(
                                    key: Key('download_reference_file_loading'),
                                    strokeWidth: 1.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.brandRedDark),
                                  ),
                                )
                              : const Icon(Icons.download_rounded, size: 14),
                          label: Text(
                            _isDownloadingReference
                                ? 'Downloading...'
                                : 'Download',
                            style: const TextStyle(fontSize: 11),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.brandRedDark,
                            side: const BorderSide(
                                color: AppColors.brandRedDark, width: 1),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeliverableItem(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          size: 15,
          color: Color(0xFF2563EB),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF334155),
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmissionRequirementsCard() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'SUBMISSION REQUIREMENTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              Icon(
                Icons.description_outlined,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              // Accepted Formats box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Accepted Formats',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'PDF · DOCX · PPT',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'PPTX included',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              // Max File Limit box
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2F6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Max File Limit',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '20 MB',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Single file upload',
                        style: TextStyle(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildArtifactOrSubmissionCard(AssignmentStatus status) {
    if (status == AssignmentStatus.submitted ||
        (status == AssignmentStatus.graded && _assignment.submission != null)) {
      final sub = _assignment.submission!;
      return AppCard(
        leftAccentColor: AppColors.green,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.green,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Submitted Artifact',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const Spacer(),
                if (sub.isReplaced)
                  PillBadge(
                    label: 'Version ${sub.version}',
                    backgroundColor: const Color(0xFFF1F5F9),
                    textColor: AppColors.textMuted,
                    fontSize: 10,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              sub.fileName,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${sub.formattedFileSize} · Submitted ${_formatFullDate(sub.submittedAt)}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                key: const Key('download_current_submission_button'),
                onPressed: _isDownloadingSubmission
                    ? null
                    : _handleDownloadSubmissionFile,
                icon: _isDownloadingSubmission
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          key: Key('download_current_submission_loading'),
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.brandRedDark),
                        ),
                      )
                    : const Icon(Icons.download_rounded, size: 16),
                label: Text(
                  _isDownloadingSubmission
                      ? 'Downloading file...'
                      : 'Download Submitted File',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandRedDark,
                  side: const BorderSide(
                      color: AppColors.brandRedDark, width: 1.2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                ),
              ),
            ),
            if (_historyList.isNotEmpty) ...[
              const SizedBox(height: 14),
              const Divider(height: 1, color: AppColors.divider),
              const SizedBox(height: 10),
              const Text(
                'PREVIOUS SUBMISSIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              ..._historyList.map((hist) {
                final isDownloadingThis =
                    _downloadingHistoryIds.contains(hist.historyId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.history_rounded,
                          size: 16, color: AppColors.textMuted),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hist.fileName,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textNavy,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${hist.formattedFileSize} • Replaced ${_formatFullDate(hist.replacedAt ?? hist.submittedAt)}',
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        key: Key('download_history_file_${hist.historyId}'),
                        tooltip: 'Download version',
                        icon: isDownloadingThis
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.brandRedDark),
                                ),
                              )
                            : const Icon(Icons.download_rounded,
                                size: 18, color: AppColors.brandRedDark),
                        onPressed: isDownloadingThis
                            ? null
                            : () =>
                                _handleDownloadHistoricalSubmissionFile(hist),
                      ),
                    ],
                  ),
                );
              }),
            ],
            if (status == AssignmentStatus.graded && _assignment.feedback != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBFDBFE), width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Faculty Feedback',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D4ED8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _assignment.feedback!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1E293B),
                        height: 1.35,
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

    if (status == AssignmentStatus.overdue) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFECACA), width: 1),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.lock_clock_outlined,
              color: AppColors.red,
              size: 24,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Submissions Closed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.red,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'The deadline for this assignment has expired. Submissions are locked.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7F1D1D),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Default Pending state: upload dropzone card matching visual reference
    return GestureDetector(
      key: const Key('assignment_detail_dropzone_card'),
      onTap: _handleSubmitAction,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F4F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFDFE7F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                color: Color(0xFF2563EB),
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tap to attach completed artifact',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Supports PDF or slide presentation decks',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(AssignmentStatus status, bool canSubmit) {
    String buttonText = 'Submit Assignment →';
    bool isButtonEnabled = true;

    if (status == AssignmentStatus.submitted && canSubmit) {
      buttonText = 'Replace Submission';
    } else if (!canSubmit) {
      buttonText = 'Submission Closed · Deadline Passed';
      isButtonEnabled = false;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          key: const Key('assignment_detail_submit_button'),
          onPressed: isButtonEnabled ? _handleSubmitAction : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandRedDark,
            disabledBackgroundColor: const Color(0xFFE2E8F0),
            foregroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFF94A3B8),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: Text(
            buttonText,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
