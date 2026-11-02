import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';

/// Modal dialog allowing a teacher to create a new lecture session.
/// On successful creation, pops with the created [TeacherLectureSession].
class TeacherCreateLectureDialog extends StatefulWidget {
  final TeacherAttendanceRepository repository;

  const TeacherCreateLectureDialog({
    super.key,
    required this.repository,
  });

  @override
  State<TeacherCreateLectureDialog> createState() => _TeacherCreateLectureDialogState();
}

class _TeacherCreateLectureDialogState extends State<TeacherCreateLectureDialog> {
  bool _isLoadingCourses = true;
  bool _isSubmitting = false;
  String? _loadError;
  String? _submitError;

  List<TeacherCourseOption> _courseOptions = [];
  TeacherCourseOption? _selectedCourse;

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadAssignedCourses();
  }

  Future<void> _loadAssignedCourses() async {
    setState(() {
      _isLoadingCourses = true;
      _loadError = null;
    });

    try {
      final courses = await widget.repository.getAssignedCourseOfferings();
      if (!mounted) return;
      setState(() {
        _courseOptions = courses;
        if (courses.isNotEmpty) {
          _selectedCourse = courses.first;
        }
        _isLoadingCourses = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCourses = false;
        _loadError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  bool _isTimeValid() {
    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    return startMinutes < endMinutes;
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }

  String _displayTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '${hour.toString().padLeft(2, '0')}:$minute $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandRed,
              onPrimary: Colors.white,
              onSurface: AppColors.textNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandRed,
              onPrimary: Colors.white,
              onSurface: AppColors.textNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _startTime = picked;
      });
    }
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _endTime,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.brandRed,
              onPrimary: Colors.white,
              onSurface: AppColors.textNavy,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && mounted) {
      setState(() {
        _endTime = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedCourse == null) {
      setState(() {
        _submitError = 'Please select a course offering.';
      });
      return;
    }

    if (!_isTimeValid()) {
      setState(() {
        _submitError = 'Start time must be strictly before end time.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final payload = CreateLectureSessionPayload(
        courseOfferingId: _selectedCourse!.courseOfferingId,
        sessionDate: _formatDate(_selectedDate),
        startTime: _formatTimeOfDay(_startTime),
        endTime: _formatTimeOfDay(_endTime),
      );

      final session = await widget.repository.createLectureSession(payload);
      if (!mounted) return;
      Navigator.of(context).pop(session);
    } on ConflictException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.message;
      });
    } on ForbiddenException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.message;
      });
    } on BadRequestException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.message;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _submitError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      key: const Key('teacher_create_lecture_dialog'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(18),
        constraints: const BoxConstraints(maxWidth: 480),
        child: _isLoadingCourses
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      key: Key('create_lecture_loading_courses'),
                      color: AppColors.brandRed,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Loading assigned subjects...',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                    ),
                  ],
                ),
              )
            : _loadError != null
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 36, color: AppColors.brandRed),
                      const SizedBox(height: 12),
                      const Text(
                        'Failed to Load Courses',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textNavy),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _loadError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            key: const Key('create_lecture_cancel_button'),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandRed,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _loadAssignedCourses,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ],
                  )
                : _courseOptions.isEmpty
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.school_outlined, size: 36, color: AppColors.textMuted),
                          const SizedBox(height: 12),
                          const Text(
                            'No Assigned Courses Found',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textNavy),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'You do not have any active course offerings assigned for this semester.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 20),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              key: const Key('create_lecture_cancel_button'),
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Close'),
                            ),
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.brandRedLight,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.add_task_rounded, color: AppColors.brandRed, size: 20),
                                      ),
                                      const SizedBox(width: 12),
                                      const Expanded(
                                        child: Text(
                                          'New Lecture Session',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.textNavy,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 1, color: AppColors.cardBorder),
                            const SizedBox(height: 16),

                            // Error banner if any
                            if (_submitError != null) ...[
                              Container(
                                key: const Key('create_lecture_error_banner'),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEE2E2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFFCA5A5)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline, size: 18, color: Color(0xFFDC2626)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        _submitError!,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: Color(0xFF991B1B),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Course Selection
                            const Text(
                              'Subject / Course Offering',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<TeacherCourseOption>(
                              key: const Key('create_lecture_course_dropdown'),
                              value: _selectedCourse,
                              isExpanded: true,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: AppColors.cardBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(color: AppColors.cardBorder),
                                ),
                              ),
                              items: _courseOptions.map((c) {
                                return DropdownMenuItem<TeacherCourseOption>(
                                  value: c,
                                  child: Text(
                                    '${c.courseCode} · ${c.courseTitle} (${c.enrolledCount} enrolled)',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedCourse = val;
                                });
                              },
                            ),
                            const SizedBox(height: 16),

                            // Date Selection
                            const Text(
                              'Session Date',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              key: const Key('create_lecture_date_button'),
                              borderRadius: BorderRadius.circular(8),
                              onTap: _pickDate,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppColors.cardBorder),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _formatDate(_selectedDate),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textNavy,
                                      ),
                                    ),
                                    const Icon(Icons.calendar_today_outlined, size: 18, color: AppColors.textMuted),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Time Slot Row
                            Row(
                              children: [
                                // Start Time
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Start Time',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        key: const Key('create_lecture_start_time_button'),
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: _pickStartTime,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: AppColors.cardBorder),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _displayTime(_startTime),
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textNavy,
                                                ),
                                              ),
                                              const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textMuted),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // End Time
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'End Time',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textNavy,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      InkWell(
                                        key: const Key('create_lecture_end_time_button'),
                                        borderRadius: BorderRadius.circular(8),
                                        onTap: _pickEndTime,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(color: AppColors.cardBorder),
                                          ),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _displayTime(_endTime),
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textNavy,
                                                ),
                                              ),
                                              const Icon(Icons.access_time_rounded, size: 16, color: AppColors.textMuted),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Actions
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  key: const Key('create_lecture_cancel_button'),
                                  onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
                                  child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton.icon(
                                  key: const Key('create_lecture_submit_button'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.brandRed,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    elevation: 0,
                                  ),
                                  onPressed: _isSubmitting ? null : _submit,
                                  icon: _isSubmitting
                                      ? const SizedBox(
                                          width: 14,
                                          height: 14,
                                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                        )
                                      : const Icon(Icons.arrow_forward_rounded, size: 14),
                                  label: Text(
                                    _isSubmitting ? 'Creating...' : 'Create & Mark Roster',
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
      ),
    );
  }
}
