import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/services/file_download_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen allowing a teacher to inspect student submission details,
/// evaluate marks against max score, provide written feedback, and persist reviews.
class TeacherReviewSubmissionScreen extends StatefulWidget {
  final int assignmentId;
  final int studentProfileId;
  final TeacherAssignmentsRepository repository;
  final TeacherSubmissionRosterItem? initialRosterItem;
  final double? defaultMaxScore;
  final FileDownloadService fileDownloadService;

  const TeacherReviewSubmissionScreen({
    super.key,
    required this.assignmentId,
    required this.studentProfileId,
    this.repository = const MockTeacherAssignmentsRepository(),
    this.initialRosterItem,
    this.defaultMaxScore,
    this.fileDownloadService = const PlatformFileDownloadService(),
  });

  @override
  State<TeacherReviewSubmissionScreen> createState() =>
      _TeacherReviewSubmissionScreenState();
}

class _TeacherReviewSubmissionScreenState
    extends State<TeacherReviewSubmissionScreen> {
  late int _currentStudentProfileId;
  bool _isLoading = true;
  String? _errorMessage;
  TeacherStudentSubmissionDetail? _submissionDetail;

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _scoreController;
  late TextEditingController _feedbackController;
  bool _isSaving = false;
  String? _saveErrorMessage;
  bool _isDownloadingFile = false;

  @override
  void initState() {
    super.initState();
    _currentStudentProfileId = widget.studentProfileId;
    _scoreController = TextEditingController();
    _feedbackController = TextEditingController();
    _loadSubmissionDetail();
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _loadSubmissionDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _saveErrorMessage = null;
    });

    try {
      final detail = await widget.repository.getStudentSubmissionDetail(
        assignmentId: widget.assignmentId,
        studentProfileId: _currentStudentProfileId,
      );
      if (!mounted) return;

      setState(() {
        _submissionDetail = detail;
        _isLoading = false;
        if (detail.score != null) {
          final isWhole = detail.score! == detail.score!.truncateToDouble();
          _scoreController.text = isWhole
              ? detail.score!.toStringAsFixed(0)
              : detail.score!.toString();
        } else {
          _scoreController.text = '';
        }
        _feedbackController.text = detail.feedback ?? '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = _formatErrorMessage(e);
      });
    }
  }

  Future<void> _saveEvaluation() async {
    if (_isSaving) return;
    if (_submissionDetail == null) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final scoreText = _scoreController.text.trim();
    final double? parsedScore =
        scoreText.isNotEmpty ? double.tryParse(scoreText) : null;
    final feedbackText = _feedbackController.text.trim();

    setState(() {
      _isSaving = true;
      _saveErrorMessage = null;
    });

    final payload = ReviewSubmissionPayload(
      score: parsedScore,
      feedback: feedbackText.isNotEmpty ? feedbackText : null,
    );

    try {
      await widget.repository.reviewSubmission(
        assignmentId: widget.assignmentId,
        studentProfileId: _currentStudentProfileId,
        payload: payload,
      );

      if (!mounted) return;

      setState(() {
        _isSaving = false;
        _submissionDetail = _submissionDetail!.copyWith(
          score: parsedScore,
          feedback: feedbackText.isNotEmpty ? feedbackText : null,
          reviewedAt: DateTime.now(),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          key: Key('evaluation_saved_snackbar'),
          content: Text('Evaluation saved successfully!'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveErrorMessage = _formatErrorMessage(e);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('evaluation_error_snackbar'),
          content: Text(_saveErrorMessage ?? 'Failed to save evaluation.'),
          backgroundColor: AppColors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToNextStudent(int nextStudentProfileId) {
    setState(() {
      _currentStudentProfileId = nextStudentProfileId;
    });
    _loadSubmissionDetail();
  }

  Future<void> _handleDownloadSubmissionFile() async {
    if (_isDownloadingFile || _submissionDetail == null) return;
    setState(() => _isDownloadingFile = true);

    try {
      final downloaded = await widget.repository.downloadSubmissionFile(
        _submissionDetail!.submissionId,
      );
      final filename = downloaded.fileName ?? _submissionDetail!.fileName;
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ??
            _submissionDetail!.mimeType ??
            'application/octet-stream',
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: const Key('download_submission_file_success_snackbar'),
            content: Text('File downloaded successfully: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showDownloadError('Session expired. Please sign in again.');
    } on NotFoundException {
      _showDownloadError('The submitted file could not be found on the server.');
    } on ApiException catch (e) {
      _showDownloadError(e.message);
    } catch (e) {
      _showDownloadError('Failed to download file: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _isDownloadingFile = false);
      }
    }
  }

  void _showDownloadError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('download_submission_file_error_snackbar'),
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

  String _formatErrorMessage(dynamic e) {
    if (e is ApiException) {
      return e.message;
    }
    return e
        .toString()
        .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
        .replaceFirst(RegExp(r'^Exception:\s*'), '');
  }

  String _formatDateTime(DateTime dt) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Submission Evaluation',
          style: AppTypography.cardTitle.copyWith(color: AppColors.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        leading: IconButton(
          key: const Key('teacher_review_back_button'),
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(true),
        ),
        actions: [
          if (_submissionDetail?.nextStudentProfileId != null)
            TextButton.icon(
              key: const Key('next_student_button'),
              onPressed: _isSaving
                  ? null
                  : () => _navigateToNextStudent(
                      _submissionDetail!.nextStudentProfileId!),
              icon: const Text(
                'Next',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandRedDark,
                ),
              ),
              label: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: AppColors.brandRedDark,
              ),
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('teacher_review_loading'),
          color: AppColors.brandRedDark,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const Key('teacher_review_error_view'),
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
                'Unable to load submission detail',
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
                key: const Key('teacher_review_retry_button'),
                onPressed: _loadSubmissionDetail,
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

    final detail = _submissionDetail!;
    final effectiveMaxScore = detail.maxScore ?? widget.defaultMaxScore ?? 100.0;

    return RefreshIndicator(
      onRefresh: _loadSubmissionDetail,
      color: AppColors.brandRedDark,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStudentHeaderCard(detail),
              const SizedBox(height: 14),
              _buildSubmittedFileCard(detail),
              if (detail.studentNote != null &&
                  detail.studentNote!.isNotEmpty) ...[
                const SizedBox(height: 14),
                _buildStudentNoteCard(detail.studentNote!),
              ],
              const SizedBox(height: 18),
              _buildEvaluationFormCard(detail, effectiveMaxScore),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentHeaderCard(TeacherStudentSubmissionDetail detail) {
    return AppCard(
      key: const Key('student_info_card'),
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.brandRedLight,
                child: Text(
                  detail.fullName.isNotEmpty
                      ? detail.fullName.substring(0, 1).toUpperCase()
                      : 'S',
                  style: const TextStyle(
                    color: AppColors.brandRedDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.fullName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ID: ${detail.studentId} • Roll: ${detail.rollNumber}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (detail.programSemesterLabel.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        detail.programSemesterLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSubtle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PillBadge(
                    label: detail.isLate ? 'Late' : 'On-Time',
                    backgroundColor:
                        detail.isLate ? AppColors.amberLight : AppColors.greenLight,
                    textColor:
                        detail.isLate ? AppColors.amber : AppColors.green,
                    borderColor: detail.isLate
                        ? AppColors.amberBorder
                        : AppColors.greenBorder,
                    fontSize: 11,
                  ),
                  if (detail.isReviewed) ...[
                    const SizedBox(height: 4),
                    const PillBadge(
                      label: 'Graded',
                      backgroundColor: Color(0xFFEFF6FF),
                      textColor: Color(0xFF1D4ED8),
                      borderColor: Color(0xFFBFDBFE),
                      fontSize: 10,
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.divider),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.school_outlined,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${detail.courseCode} — ${detail.courseTitle}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textNavy,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.access_time_rounded,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                'Submitted: ${_formatDateTime(detail.submittedAt)}',
                style: const TextStyle(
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

  Widget _buildSubmittedFileCard(TeacherStudentSubmissionDetail detail) {
    return AppCard(
      key: const Key('submitted_file_card'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'SUBMITTED DOCUMENT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              if (detail.version > 1)
                PillBadge(
                  label: 'Version ${detail.version}',
                  backgroundColor: const Color(0xFFF1F5F9),
                  textColor: AppColors.textMuted,
                  fontSize: 10,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.brandRedLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.brandRedBorder),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.description_rounded,
                      color: AppColors.brandRedDark,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        detail.fileName,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${detail.formattedFileSize ?? 'Document'} • ${detail.mimeType ?? 'application/octet-stream'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('download_submission_file_button'),
              onPressed: _isDownloadingFile ? null : _handleDownloadSubmissionFile,
              icon: _isDownloadingFile
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        key: Key('download_submission_file_loading'),
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandRedDark),
                      ),
                    )
                  : const Icon(Icons.download_rounded, size: 16),
              label: Text(
                _isDownloadingFile ? 'Downloading file...' : 'Download Submitted File',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandRedDark,
                side: const BorderSide(color: AppColors.brandRedDark, width: 1.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentNoteCard(String note) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      backgroundColor: const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'STUDENT SUBMISSION NOTE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            note,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textBody,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvaluationFormCard(
    TeacherStudentSubmissionDetail detail,
    double maxScore,
  ) {
    return AppCard(
      key: const Key('evaluation_form_card'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'EVALUATION & MARKS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              Text(
                'Max: ${maxScore.toStringAsFixed(maxScore == maxScore.truncateToDouble() ? 0 : 1)} pts',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandRedDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const Key('review_score_input'),
            controller: _scoreController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Marks Awarded',
              hintText: 'e.g. 85',
              suffixText:
                  '/ ${maxScore.toStringAsFixed(maxScore == maxScore.truncateToDouble() ? 0 : 1)}',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.brandRedDark, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter marks obtained.';
              }
              final parsed = double.tryParse(value.trim());
              if (parsed == null) {
                return 'Please enter a valid numeric score.';
              }
              if (parsed < 0) {
                return 'Marks cannot be negative.';
              }
              if (parsed > maxScore) {
                return 'Marks cannot exceed maximum score of ${maxScore.toStringAsFixed(maxScore == maxScore.truncateToDouble() ? 0 : 1)}.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            key: const Key('review_feedback_input'),
            controller: _feedbackController,
            maxLines: 4,
            minLines: 3,
            decoration: InputDecoration(
              labelText: 'Written Feedback & Recommendations',
              hintText: 'Enter qualitative feedback, strengths and improvement areas...',
              alignLabelWithHint: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.brandRedDark, width: 1.5),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              key: const Key('save_evaluation_button'),
              onPressed: _isSaving ? null : _saveEvaluation,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRedDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Save Evaluation',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
