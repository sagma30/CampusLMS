import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/services/document_picker_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen allowing an authorized teacher to create a new assignment for an assigned course offering.
class TeacherCreateAssignmentScreen extends StatefulWidget {
  final TeacherCourseOfferingItem course;
  final TeacherAssignmentsRepository repository;
  final List<DemoPickableFile>? availableReferenceFiles;
  final DocumentPickerService documentPicker;

  const TeacherCreateAssignmentScreen({
    super.key,
    required this.course,
    required this.repository,
    this.availableReferenceFiles,
    this.documentPicker = const NativeDocumentPickerService(),
  });

  @override
  State<TeacherCreateAssignmentScreen> createState() =>
      _TeacherCreateAssignmentScreenState();
}

class _TeacherCreateAssignmentScreenState
    extends State<TeacherCreateAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _unitController;
  late final TextEditingController _maxScoreController;

  DateTime? _selectedDeadlineDate;
  TimeOfDay? _selectedDeadlineTime;
  String? _deadlineNumberError;

  DemoPickableFile? _selectedReferenceFile;
  String? _fileValidationError;

  bool _isSubmitting = false;
  String? _serverErrorMessage;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
    _unitController = TextEditingController();
    _maxScoreController = TextEditingController(text: '100');

    // Default deadline to 7 days from now at 11:59 PM
    final defaultDate = DateTime.now().add(const Duration(days: 7));
    _selectedDeadlineDate =
        DateTime(defaultDate.year, defaultDate.month, defaultDate.day);
    _selectedDeadlineTime = const TimeOfDay(hour: 23, minute: 59);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _unitController.dispose();
    _maxScoreController.dispose();
    super.dispose();
  }

  DateTime? get _resolvedDeadline {
    if (_selectedDeadlineDate == null || _selectedDeadlineTime == null) {
      return null;
    }
    return DateTime(
      _selectedDeadlineDate!.year,
      _selectedDeadlineDate!.month,
      _selectedDeadlineDate!.day,
      _selectedDeadlineTime!.hour,
      _selectedDeadlineTime!.minute,
    );
  }

  String _formatDate(DateTime date) {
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
    return '${months[date.month - 1]} ${date.day.toString().padLeft(2, '0')}, ${date.year}';
  }

  String _formatTime(TimeOfDay time) {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final period = time.period == DayPeriod.pm ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDeadlineDate ?? now.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandRedDark,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDeadlineDate = picked;
        _deadlineNumberError = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final initial =
        _selectedDeadlineTime ?? const TimeOfDay(hour: 23, minute: 59);
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandRedDark,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDeadlineTime = picked;
        _deadlineNumberError = null;
      });
    }
  }

  void _showFileSelectionModal() {
    final files = widget.availableReferenceFiles ?? DemoPickableFile.sampleFiles;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SafeArea(
            child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Select Reference Document',
                    style: AppTypography.cardTitle,
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Permitted: PDF, DOCX, PPT, PPTX • Max 20 MB',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 16),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: files.length,
                  separatorBuilder: (context, index) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final file = files[index];
                    final isAllowed = file.isValid;

                    return ListTile(
                      key: Key('sample_file_${file.name}'),
                      leading: Icon(
                        isAllowed
                            ? Icons.description_outlined
                            : Icons.warning_amber_rounded,
                        color:
                            isAllowed ? AppColors.brandRedDark : AppColors.red,
                      ),
                      title: Text(
                        file.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        '${file.formatLabel} • ${file.formattedSize}',
                        style: TextStyle(
                          fontSize: 11,
                          color:
                              isAllowed ? AppColors.textMuted : AppColors.red,
                        ),
                      ),
                      trailing: isAllowed
                          ? const Icon(Icons.chevron_right, size: 18)
                          : const PillBadge(
                              label: 'Invalid',
                              backgroundColor: AppColors.redLight,
                              textColor: AppColors.red,
                              fontSize: 10,
                            ),
                      onTap: () {
                        Navigator.of(ctx).pop();
                        _onFileSelected(file);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  void _onFileSelected(DemoPickableFile file) {
    setState(() {
      _selectedReferenceFile = file;
      if (!file.isFormatAllowed) {
        _fileValidationError =
            'File extension is not permitted. Supported: PDF, DOCX, PPT, PPTX.';
      } else if (!file.isSizeAllowed) {
        _fileValidationError =
            'File size exceeds 20 MB limit. Provided: ${file.formattedSize}.';
      } else {
        _fileValidationError = null;
      }
    });
  }

  Future<void> _handleAttachFile() async {
    if (widget.availableReferenceFiles != null &&
        widget.availableReferenceFiles!.isNotEmpty) {
      _showFileSelectionModal();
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
      _onDocumentSelected(doc);
    } catch (e) {
      if (mounted) {
        setState(() {
          _fileValidationError = e is DocumentPickerException
              ? e.message
              : 'Failed to access selected document. Please try again.';
        });
      }
    }
  }

  void _onDocumentSelected(SelectedDocument doc) {
    setState(() {
      _selectedReferenceFile = doc.toPickableFile();
      if (!doc.isFormatAllowed) {
        _fileValidationError =
            'File extension is not permitted. Supported: PDF, DOCX, PPT, PPTX.';
      } else if (!doc.isSizeAllowed) {
        _fileValidationError =
            'File size exceeds 20 MB limit. Provided: ${doc.formattedSize}.';
      } else {
        _fileValidationError = null;
      }
    });
  }

  void _removeSelectedFile() {
    setState(() {
      _selectedReferenceFile = null;
      _fileValidationError = null;
    });
  }

  Future<void> _submitForm() async {
    setState(() {
      _serverErrorMessage = null;
      _deadlineNumberError = null;
    });

    final isFormValid = _formKey.currentState?.validate() ?? false;

    // Validate deadline
    final deadline = _resolvedDeadline;
    if (deadline == null) {
      setState(() {
        _deadlineNumberError = 'Submission deadline is required.';
      });
      return;
    }

    if (!deadline.isAfter(DateTime.now())) {
      setState(() {
        _deadlineNumberError = 'Submission deadline must be in the future.';
      });
      return;
    }

    // Validate file if present
    if (_selectedReferenceFile != null && !_selectedReferenceFile!.isValid) {
      setState(() {
        if (!_selectedReferenceFile!.isFormatAllowed) {
          _fileValidationError =
              'File extension is not permitted. Supported: PDF, DOCX, PPT, PPTX.';
        } else {
          _fileValidationError =
              'File size exceeds 20 MB limit. Provided: ${_selectedReferenceFile!.formattedSize}.';
        }
      });
      return;
    }

    if (!isFormValid) {
      return;
    }

    final double maxScore = double.tryParse(_maxScoreController.text) ?? 100.0;
    final int? unitNumber = int.tryParse(_unitController.text.trim());

    final payload = CreateAssignmentPayload(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isNotEmpty
          ? _descriptionController.text.trim()
          : null,
      deadline: deadline,
      maxScore: maxScore,
      curriculumUnitId: unitNumber,
      referenceFile: _selectedReferenceFile,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.repository.createAssignment(
        courseOfferingId: widget.course.courseOfferingId,
        payload: payload,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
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
        _isSubmitting = false;
        _serverErrorMessage = message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Create Assignment',
          style: AppTypography.cardTitle.copyWith(color: AppColors.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textDark),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            children: [
              _buildCourseContextCard(),
              const SizedBox(height: 16),
              if (_serverErrorMessage != null) ...[
                _buildErrorBanner(),
                const SizedBox(height: 16),
              ],
              _buildFormFields(),
              const SizedBox(height: 20),
              _buildReferenceFileSection(),
              const SizedBox(height: 28),
              _buildSubmitButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseContextCard() {
    return AppCard(
      padding: const EdgeInsets.all(14),
      leftAccentColor: AppColors.brandRedDark,
      child: Row(
        children: [
          PillBadge(
            label: widget.course.courseCode,
            backgroundColor: AppColors.brandRedLight,
            textColor: AppColors.brandRedDark,
            borderColor: AppColors.brandRedBorder,
            fontSize: 11,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.course.courseTitle,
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
                  '${widget.course.programName} • ${widget.course.termName}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBanner() {
    return Container(
      key: const Key('create_assignment_error_banner'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.red,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _serverErrorMessage!,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormFields() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Assignment Title
          const Text(
            'Assignment Title *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('assignment_title_input'),
            controller: _titleController,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: 'e.g. Assignment 1: Relational Database Design',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSubtle),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Assignment title is required.';
              }
              if (value.trim().length > 200) {
                return 'Title must not exceed 200 characters.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),

          // 2. Instructions / Description
          const Text(
            'Instructions / Description',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            key: const Key('assignment_description_input'),
            controller: _descriptionController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText:
                  'Provide assignment guidelines, submission requirements, and learning objectives...',
              hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSubtle),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
            ),
          ),
          const SizedBox(height: 16),

          // 3. Unit Number & Max Score Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Unit / Module #',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('assignment_unit_input'),
                      controller: _unitController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'e.g. 1',
                        hintStyle: const TextStyle(
                            fontSize: 13, color: AppColors.textSubtle),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.brandRedDark, width: 1.5),
                        ),
                      ),
                      validator: (value) {
                        if (value != null && value.trim().isNotEmpty) {
                          final parsed = int.tryParse(value.trim());
                          if (parsed == null || parsed <= 0) {
                            return 'Enter valid unit';
                          }
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Max Score *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('assignment_max_score_input'),
                      controller: _maxScoreController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration: InputDecoration(
                        hintText: '100',
                        hintStyle: const TextStyle(
                            fontSize: 13, color: AppColors.textSubtle),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.cardBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppColors.cardBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                              color: AppColors.brandRedDark, width: 1.5),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Required';
                        }
                        final parsed = double.tryParse(value.trim());
                        if (parsed == null || parsed <= 0) {
                          return 'Must be > 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // 4. Submission Deadline Picker
          const Text(
            'Submission Deadline *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textNavy,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  key: const Key('assignment_deadline_date_button'),
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 16, color: AppColors.brandRedDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedDeadlineDate != null
                                ? _formatDate(_selectedDeadlineDate!)
                                : 'Select Date',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  key: const Key('assignment_deadline_time_button'),
                  onTap: _pickTime,
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.access_time_rounded,
                            size: 16, color: AppColors.brandRedDark),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedDeadlineTime != null
                                ? _formatTime(_selectedDeadlineTime!)
                                : 'Select Time',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_deadlineNumberError != null) ...[
            const SizedBox(height: 6),
            Text(
              _deadlineNumberError!,
              style: const TextStyle(fontSize: 12, color: AppColors.red),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildReferenceFileSection() {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.attach_file,
                  size: 18, color: AppColors.brandRedDark),
              const SizedBox(width: 6),
              const Text(
                'Reference Document (Optional)',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textNavy,
                ),
              ),
              const Spacer(),
              const PillBadge(
                label: 'Max 20 MB',
                backgroundColor: Color(0xFFF1F5F9),
                textColor: AppColors.textMuted,
                fontSize: 10,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Attach problem specifications, rubric, or assignment materials. Supported formats: PDF, DOCX, PPT, PPTX.',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted, height: 1.4),
          ),
          const SizedBox(height: 12),
          if (_selectedReferenceFile == null) ...[
            OutlinedButton.icon(
              key: const Key('assignment_attach_file_button'),
              onPressed: _handleAttachFile,
              icon: const Icon(Icons.upload_file_outlined, size: 16),
              label: const Text('Attach Reference Document'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandRedDark,
                side: const BorderSide(color: AppColors.brandRedDark),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _fileValidationError != null
                    ? AppColors.redLight
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _fileValidationError != null
                      ? AppColors.redBorder
                      : AppColors.cardBorder,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _fileValidationError != null
                        ? Icons.error_outline_rounded
                        : Icons.description_outlined,
                    color: _fileValidationError != null
                        ? AppColors.red
                        : AppColors.brandRedDark,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _selectedReferenceFile!.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_selectedReferenceFile!.formatLabel} • ${_selectedReferenceFile!.formattedSize}',
                          style: TextStyle(
                            fontSize: 11,
                            color: _fileValidationError != null
                                ? AppColors.red
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: const Key('assignment_remove_file_button'),
                    icon: const Icon(Icons.close,
                        size: 18, color: AppColors.textMuted),
                    onPressed: _removeSelectedFile,
                    tooltip: 'Remove Attachment',
                  ),
                ],
              ),
            ),
            if (_fileValidationError != null) ...[
              const SizedBox(height: 6),
              Text(
                _fileValidationError!,
                style: const TextStyle(fontSize: 12, color: AppColors.red),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      key: const Key('create_assignment_submit_button'),
      onPressed: _isSubmitting ? null : _submitForm,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.brandRedDark,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(100),
        ),
        disabledBackgroundColor: AppColors.brandRedDark.withValues(alpha: 0.6),
      ),
      child: _isSubmitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                key: Key('create_assignment_submitting_indicator'),
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Text(
              'Publish Assignment',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
    );
  }
}
