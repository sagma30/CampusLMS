import 'package:flutter/material.dart';
import 'package:frontend/src/core/services/document_picker_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/assignments/submission_confirmation_screen.dart';

/// Callback signature when user completes file selection and taps Continue.
typedef OnSubmitContinueCallback = void Function(DemoPickableFile selectedFile);

/// Screen providing file selection, format/size validation, and preparation for
/// assignment submission confirmation.
/// Faithfully reproduces docs/ui-references/assignment-submit.png.
class AssignmentSubmitScreen extends StatefulWidget {
  final AssignmentItem assignment;
  final AssignmentsRepository repository;
  final List<DemoPickableFile>? availableFiles;
  final DemoPickableFile? initialSelectedFile;
  final OnSubmitContinueCallback? onContinue;
  final DocumentPickerService documentPicker;

  const AssignmentSubmitScreen({
    super.key,
    required this.assignment,
    this.repository = const MockAssignmentsRepository(),
    this.availableFiles,
    this.initialSelectedFile,
    this.onContinue,
    this.documentPicker = const NativeDocumentPickerService(),
  });

  @override
  State<AssignmentSubmitScreen> createState() => _AssignmentSubmitScreenState();
}

class _AssignmentSubmitScreenState extends State<AssignmentSubmitScreen> {
  DemoPickableFile? _selectedFile;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _selectedFile = widget.initialSelectedFile;
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  String _deadlineInfo(DateTime deadline) {
    final now = DateTime.now();
    final diff = deadline.difference(now);
    if (diff.isNegative) {
      return 'Deadline passed · Closed';
    } else if (diff.inDays == 0) {
      return 'Due today · ${_formatTime(deadline)}';
    } else if (diff.inDays == 1) {
      return 'Due tomorrow · ${_formatTime(deadline)}';
    } else {
      return 'Due in ${diff.inDays} days · ${_formatTime(deadline)}';
    }
  }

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
      return const Color(0xFFDC2626); // Red
    } else if (lower.endsWith('.docx')) {
      return const Color(0xFF2563EB); // Blue
    } else if (lower.endsWith('.pptx') || lower.endsWith('.ppt')) {
      return const Color(0xFFD97706); // Amber/Orange
    }
    return const Color(0xFF64748B); // Slate
  }

  void _openFileChooser() {
    final files = widget.availableFiles ?? DemoPickableFile.sampleFiles;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Choose a File to Upload',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                    ),
                    IconButton(
                      key: const Key('file_chooser_close_button'),
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(modalContext).pop(),
                    ),
                  ],
                ),
                const Text(
                  'Select a document from device storage. Allowed formats: PDF, DOCX, PPT, PPTX (Max 20 MB).',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 16),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    itemCount: files.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final item = files[index];
                      final isFormatOk = item.isFormatAllowed;
                      final isSizeOk = item.isSizeAllowed;
                      final isValid = isFormatOk && isSizeOk;

                      return ListTile(
                        key: Key('mock_file_option_${item.name}'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _iconColorForFormat(item.name)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            _iconForFormat(item.name),
                            color: _iconColorForFormat(item.name),
                            size: 22,
                          ),
                        ),
                        title: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textNavy,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Row(
                          children: [
                            Text(
                              item.formattedSize,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!isFormatOk)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Unsupported format',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFB91C1C),
                                  ),
                                ),
                              )
                            else if (!isSizeOk)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Exceeds 20 MB limit',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFB91C1C),
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Valid format',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: isValid
                            ? const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF94A3B8),
                              )
                            : const Icon(
                                Icons.error_outline_rounded,
                                color: Color(0xFFEF4444),
                                size: 20,
                              ),
                        onTap: () {
                          Navigator.of(modalContext).pop();
                          _handleFileSelection(item);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
    );
  }

  void _handleFileSelection(DemoPickableFile file) {
    if (!file.isFormatAllowed) {
      setState(() {
        _validationError =
            'File "${file.name}" has an unsupported format. Allowed formats: PDF, DOCX, PPT, PPTX.';
      });
      return;
    }

    if (!file.isSizeAllowed) {
      setState(() {
        _validationError =
            'File "${file.name}" (${file.formattedSize}) exceeds the maximum 20 MB limit.';
      });
      return;
    }

    setState(() {
      _selectedFile = file;
      _validationError = null;
    });
  }

  Future<void> _handleChooseFile() async {
    if (widget.availableFiles != null && widget.availableFiles!.isNotEmpty) {
      _openFileChooser();
      return;
    }

    try {
      final doc = await widget.documentPicker.pickDocument(
        allowedExtensions: const ['pdf', 'docx', 'pptx', 'ppt'],
      );
      if (doc == null) {
        // Selection cancelled by user; retain current state cleanly
        return;
      }
      _handleSelectedDocument(doc);
    } catch (e) {
      if (mounted) {
        setState(() {
          _validationError = e is DocumentPickerException
              ? e.message
              : 'Failed to access selected file. Please try again.';
        });
      }
    }
  }

  void _handleSelectedDocument(SelectedDocument doc) {
    if (!doc.isFormatAllowed) {
      setState(() {
        _validationError =
            'File "${doc.name}" has an unsupported format. Allowed formats: PDF, DOCX, PPT, PPTX.';
      });
      return;
    }

    if (!doc.isSizeAllowed) {
      setState(() {
        _validationError =
            'File "${doc.name}" (${doc.formattedSize}) exceeds the maximum 20 MB limit.';
      });
      return;
    }

    setState(() {
      _selectedFile = doc.toPickableFile();
      _validationError = null;
    });
  }

  void _clearSelectedFile() {
    setState(() {
      _selectedFile = null;
      _validationError = null;
    });
  }

  Future<void> _handleContinue() async {
    if (_selectedFile == null) return;
    if (!widget.assignment.canSubmitOrReplace()) return;

    if (widget.onContinue != null) {
      widget.onContinue!(_selectedFile!);
      return;
    }

    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => SubmissionConfirmationScreen(
          assignment: widget.assignment,
          selectedFile: _selectedFile!,
          repository: widget.repository,
        ),
      ),
    );

    if (result != null && mounted) {
      Navigator.of(context).pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = widget.assignment.canSubmitOrReplace();
    final isContinueEnabled = _selectedFile != null && canSubmit;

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
                    const SizedBox(height: 24),
                    _buildUploadDocumentSection(canSubmit),
                    if (_validationError != null) ...[
                      const SizedBox(height: 12),
                      _buildValidationErrorBanner(),
                    ],
                    if (_selectedFile != null) ...[
                      const SizedBox(height: 24),
                      _buildSelectedSubmissionSection(),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
            _buildBottomActionBar(isContinueEnabled),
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
        key: const Key('assignment_submit_back_button'),
        icon: const Icon(Icons.arrow_back, color: AppColors.textNavy),
        onPressed: () => Navigator.of(context).pop(),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: const [
              Text(
                'MET INSTITUTE OF MANAGEMENT',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'Submit Assignment',
                style: TextStyle(
                  color: AppColors.textNavy,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentHeader() {
    final unit = widget.assignment.unitNumber;
    final unitLabel = unit != null ? ' · Unit $unit' : '';
    final courseTag = '${widget.assignment.courseCode}$unitLabel';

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
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.access_time_rounded,
              size: 15,
              color: AppColors.brandRed,
            ),
            const SizedBox(width: 6),
            Text(
              _deadlineInfo(widget.assignment.deadline),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.brandRed,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUploadDocumentSection(bool canSubmit) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Upload Document',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textNavy,
          ),
        ),
        const SizedBox(height: 12),
        Material(
          color: Colors.transparent,
          child: InkWell(
            key: const Key('assignment_upload_dropzone'),
            borderRadius: BorderRadius.circular(16),
            onTap: canSubmit ? _handleChooseFile : null,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9), // Soft blue-tinted dropzone
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1.2,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.cloud_upload_outlined,
                      size: 28,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Choose a file to upload',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap to browse your device or cloud storage',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2E8F0).withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Allowed: PDF, PPT, PPTX, DOCX (Max 20 MB)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildValidationErrorBanner() {
    return Container(
      key: const Key('submit_validation_error_banner'),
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
              _validationError!,
              style: const TextStyle(
                color: Color(0xFF991B1B),
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
            ),
          ),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(
              Icons.close_rounded,
              size: 18,
              color: Color(0xFF991B1B),
            ),
            onPressed: () {
              setState(() {
                _validationError = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedSubmissionSection() {
    final file = _selectedFile!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Selected Submission',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textNavy,
              ),
            ),
            Row(
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0D9488),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Ready to submit',
                  style: TextStyle(
                    color: Color(0xFF0F766E),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          key: const Key('selected_submission_card'),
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
                  color: _iconColorForFormat(file.name).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _iconForFormat(file.name),
                  color: _iconColorForFormat(file.name),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.name,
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
                      '${file.formattedSize} · ${file.formatLabel}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                key: const Key('change_selected_file_button'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 36),
                ),
                onPressed: _handleChooseFile,
                icon: const Icon(
                  Icons.swap_horiz_rounded,
                  size: 18,
                  color: Color(0xFF1E3A8A),
                ),
                label: const Text(
                  'Change',
                  style: TextStyle(
                    color: Color(0xFF1E3A8A),
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              IconButton(
                key: const Key('delete_selected_file_button'),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: Color(0xFF64748B),
                ),
                onPressed: _clearSelectedFile,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(bool isContinueEnabled) {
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
              key: const Key('submit_continue_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isContinueEnabled
                    ? AppColors.brandRed
                    : const Color(0xFFCBD5E1),
                elevation: isContinueEnabled ? 1 : 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: isContinueEnabled ? _handleContinue : null,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Continue',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              key: const Key('submit_cancel_button'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF475569),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
