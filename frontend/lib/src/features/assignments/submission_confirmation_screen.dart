import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';

/// Screen providing the final pre-submission verification and official
/// submission execution for student assignments.
/// Faithfully reproduces docs/ui-references/assignment-confirmation.png.
class SubmissionConfirmationScreen extends StatefulWidget {
  final AssignmentItem assignment;
  final DemoPickableFile selectedFile;
  final AssignmentsRepository repository;
  final String studentId;
  final VoidCallback? onSubmitComplete;

  const SubmissionConfirmationScreen({
    super.key,
    required this.assignment,
    required this.selectedFile,
    this.repository = const MockAssignmentsRepository(),
    this.studentId = 'student-saniya',
    this.onSubmitComplete,
  });

  @override
  State<SubmissionConfirmationScreen> createState() =>
      _SubmissionConfirmationScreenState();
}

class _SubmissionConfirmationScreenState
    extends State<SubmissionConfirmationScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _isSubmitting = false;
  String? _submissionError;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  bool get _isReplacement => widget.assignment.submission != null;

  IconData _iconForFormat(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) {
      return Icons.picture_as_pdf_rounded;
    } else if (lower.endsWith('.docx') || lower.endsWith('.doc')) {
      return Icons.description_rounded;
    } else if (lower.endsWith('.pptx') || lower.endsWith('.ppt')) {
      return Icons.slideshow_rounded;
    }
    return Icons.insert_drive_file_rounded;
  }

  Color _iconColorForFormat(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.pdf')) {
      return const Color(0xFFDC2626);
    } else if (lower.endsWith('.docx')) {
      return const Color(0xFF2563EB);
    } else if (lower.endsWith('.pptx') || lower.endsWith('.ppt')) {
      return const Color(0xFFD97706);
    }
    return const Color(0xFF64748B);
  }

  void _showDocumentPreviewDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Row(
            children: [
              Icon(
                _iconForFormat(widget.selectedFile.name),
                color: _iconColorForFormat(widget.selectedFile.name),
                size: 24,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Document Preview',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textNavy,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 6,
                              width: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFB91C1C),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 4,
                              width: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCBD5E1),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              height: 4,
                              width: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFFCBD5E1),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Expanded(
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.dashboard_outlined,
                                    color: Color(0xFF3B82F6),
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.selectedFile.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textNavy,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${widget.selectedFile.formattedSize} · ${widget.selectedFile.formatLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Artifact Integrity:',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textNavy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  '• Verified format compliance (PDF, DOCX, PPT, PPTX)\n'
                  '• Within maximum institutional size limit (20 MB)\n'
                  '• Ready for evaluation upon submission confirmation',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleSubmit() async {
    if (_isSubmitting) return;

    if (!widget.assignment.canSubmitOrReplace()) {
      setState(() {
        _submissionError =
            'Assignment deadline has passed. Submissions are strictly locked.';
      });
      return;
    }

    if (!AllowedSubmissionFormat.isSizeAllowed(widget.selectedFile.sizeBytes)) {
      setState(() {
        _submissionError =
            'Selected file exceeds the maximum permitted 20 MB limit (20,971,520 bytes).';
      });
      return;
    }

    if (!AllowedSubmissionFormat.isExtensionAllowed(widget.selectedFile.name)) {
      setState(() {
        _submissionError =
            'Unsupported file format. Only PDF, DOCX, PPT, and PPTX are accepted.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submissionError = null;
    });

    try {
      AssignmentSubmissionItem result;
      final note = _noteController.text.trim().isNotEmpty
          ? _noteController.text.trim()
          : null;

      if (_isReplacement) {
        result = await widget.repository.replaceSubmission(
          assignmentId: widget.assignment.id,
          studentId: widget.studentId,
          fileName: widget.selectedFile.name,
          fileSizeBytes: widget.selectedFile.sizeBytes,
          mimeType: widget.selectedFile.mimeType,
          fileBytes: widget.selectedFile.resolvedBytes,
          studentNote: note,
        );
      } else {
        result = await widget.repository.submitAssignment(
          assignmentId: widget.assignment.id,
          studentId: widget.studentId,
          fileName: widget.selectedFile.name,
          fileSizeBytes: widget.selectedFile.sizeBytes,
          mimeType: widget.selectedFile.mimeType,
          fileBytes: widget.selectedFile.resolvedBytes,
          studentNote: note,
        );
      }

      if (!mounted) return;

      if (widget.onSubmitComplete != null) {
        widget.onSubmitComplete!();
        return;
      }

      // Pop confirmation screen and submit screen back to AssignmentDetailScreen with success
      Navigator.of(context).pop(result);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submissionError = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submissionError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = widget.assignment.canSubmitOrReplace();
    final isSubmitEnabled = canSubmit && !_isSubmitting;

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAssignmentHeader(),
                    const SizedBox(height: 20),
                    _buildSelectedFileSection(),
                    const SizedBox(height: 20),
                    _buildDocumentPreviewSection(),
                    const SizedBox(height: 20),
                    _buildStudentNoteSection(),
                    const SizedBox(height: 24),
                    _buildReadyToSubmitPrompt(),
                    if (_submissionError != null) ...[
                      const SizedBox(height: 16),
                      _buildErrorBanner(),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildBottomActionBar(isSubmitEnabled),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.canvasBg,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        key: const Key('confirmation_back_button'),
        icon: const Icon(Icons.arrow_back, color: AppColors.textNavy),
        onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.brandRed,
              borderRadius: BorderRadius.circular(6),
            ),
            alignment: Alignment.center,
            child: const Text(
              'M',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Submission Confirmation',
            style: TextStyle(
              color: AppColors.textNavy,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              color: Colors.white,
              size: 18,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAssignmentHeader() {
    final unit = widget.assignment.unitNumber;
    final unitLabel = unit != null ? ' · Unit $unit' : '';
    final courseTag = '${widget.assignment.courseTitle}$unitLabel';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDBEAFE)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.school_outlined,
                size: 14,
                color: Color(0xFF1E40AF),
              ),
              const SizedBox(width: 6),
              Text(
                courseTag,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1E40AF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          widget.assignment.title,
          style: AppTypography.pageTitle,
        ),
      ],
    );
  }

  Widget _buildSelectedFileSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'SELECTED FILE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
                letterSpacing: 0.5,
              ),
            ),
            Row(
              children: const [
                Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF0F766E),
                  size: 14,
                ),
                SizedBox(width: 4),
                Text(
                  'Verified ready',
                  style: TextStyle(
                    color: Color(0xFF0F766E),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF6FF),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFDBEAFE)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                size: 14,
                color: Color(0xFF475569),
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
              Row(
                children: const [
                  Icon(
                    Icons.verified_outlined,
                    size: 14,
                    color: Color(0xFF1E40AF),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'Valid Format',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E40AF),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Container(
          key: const Key('confirmation_selected_file_card'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _iconColorForFormat(widget.selectedFile.name)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _iconForFormat(widget.selectedFile.name),
                  color: _iconColorForFormat(widget.selectedFile.name),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.selectedFile.name,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${widget.selectedFile.formattedSize} • ${widget.selectedFile.formatLabel} • Ready for upload',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.verified_rounded,
                color: Color(0xFF2563EB),
                size: 22,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentPreviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DOCUMENT PREVIEW',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('confirmation_document_preview_card'),
            borderRadius: BorderRadius.circular(16),
            onTap: _showDocumentPreviewDialog,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFE2E8F0),
                    Color(0xFFEFF6FF),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 140,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 7,
                          width: 60,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB91C1C),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 5,
                          width: 110,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          height: 5,
                          width: 85,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.dashboard_outlined,
                                color: Color(0xFF3B82F6),
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          height: 5,
                          width: 75,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.search_rounded,
                        size: 15,
                        color: AppColors.textMuted,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Tap to preview full layout',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStudentNoteSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NOTE FOR INSTRUCTOR (OPTIONAL)',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('confirmation_student_note_input'),
          controller: _noteController,
          enabled: !_isSubmitting,
          maxLines: 3,
          minLines: 2,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textNavy,
          ),
          decoration: InputDecoration(
            hintText: 'Add an optional note (e.g. key highlights, assumptions)...',
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReadyToSubmitPrompt() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Ready to submit?',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.textNavy,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Your file will be recorded as your official assignment submission.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textMuted,
            height: 1.3,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      key: const Key('confirmation_error_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _submissionError!,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(bool isSubmitEnabled) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.canvasBg,
        border: Border(
          top: BorderSide(
            color: const Color(0xFFE2E8F0).withValues(alpha: 0.8),
            width: 1.0,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              key: const Key('confirmation_submit_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isSubmitEnabled
                    ? AppColors.brandRed
                    : const Color(0xFFCBD5E1),
                elevation: isSubmitEnabled ? 1 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: isSubmitEnabled ? _handleSubmit : null,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.send_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Submit Assignment',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              key: const Key('confirmation_change_file_button'),
              style: OutlinedButton.styleFrom(
                backgroundColor: const Color(0xFFEFF6FF),
                side: const BorderSide(color: Color(0xFFDBEAFE)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.replay_rounded,
                    size: 18,
                    color: Color(0xFF1E3A8A),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Change file',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E3A8A),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
