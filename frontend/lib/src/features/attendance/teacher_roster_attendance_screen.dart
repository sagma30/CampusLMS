import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/attendance/models/teacher_attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen for loading student roster and recording/correcting attendance for a lecture session.
class TeacherRosterAttendanceScreen extends StatefulWidget {
  final int lectureSessionId;
  final String courseCode;
  final String courseTitle;
  final TeacherAttendanceRepository repository;

  const TeacherRosterAttendanceScreen({
    super.key,
    required this.lectureSessionId,
    required this.courseCode,
    required this.courseTitle,
    required this.repository,
  });

  @override
  State<TeacherRosterAttendanceScreen> createState() => _TeacherRosterAttendanceScreenState();
}

class _TeacherRosterAttendanceScreenState extends State<TeacherRosterAttendanceScreen> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  Exception? _lastException;
  TeacherLectureRoster? _roster;

  // Key: studentProfileId, Value: 'PRESENT' or 'ABSENT'
  final Map<int, String> _attendanceSelections = {};
  final TextEditingController _correctionReasonController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadRoster();
  }

  @override
  void dispose() {
    _correctionReasonController.dispose();
    super.dispose();
  }

  Future<void> _loadRoster() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _lastException = null;
    });

    try {
      final roster = await widget.repository.getLectureRoster(widget.lectureSessionId);
      if (!mounted) return;

      // Initialize selections from currentStatus if present
      final Map<int, String> initialSelections = {};
      for (final student in roster.students) {
        if (student.currentStatus != null && student.currentStatus!.isNotEmpty) {
          initialSelections[student.studentProfileId] = student.currentStatus!.toUpperCase();
        }
      }

      setState(() {
        _roster = roster;
        _attendanceSelections.addAll(initialSelections);
        _isLoading = false;
      });
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
        _lastException = e;
      });
    } on ForbiddenException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
        _lastException = e;
      });
    } on NetworkException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
        _lastException = e;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
        _lastException = e;
      });
    }
  }

  void _markAll(String status) {
    if (_isSubmitting || _roster == null) return;
    setState(() {
      for (final student in _roster!.students) {
        _attendanceSelections[student.studentProfileId] = status;
      }
    });
  }

  Future<void> _submitAttendance() async {
    if (_isSubmitting || _roster == null) return;

    if (_attendanceSelections.length < _roster!.students.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please mark attendance for all ${_roster!.students.length} students (${_roster!.students.length - _attendanceSelections.length} unmarked).',
          ),
          backgroundColor: AppColors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final records = _attendanceSelections.entries
          .map((e) => AttendanceSubmissionItem(
                studentProfileId: e.key,
                status: e.value,
              ))
          .toList();

      final result = await widget.repository.submitAttendance(
        lectureSessionId: widget.lectureSessionId,
        records: records,
        correctionReason: _correctionReasonController.text.trim().isNotEmpty
            ? _correctionReasonController.text.trim()
            : null,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          key: const Key('attendance_submit_success_snackbar'),
          content: Text(
            '${result.message} (${result.presentCount} Present, ${result.absentCount} Absent)',
          ),
          backgroundColor: AppColors.green,
          duration: const Duration(seconds: 3),
        ),
      );

      Navigator.of(context).pop(true);
    } on ConflictException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Correction Expired', e.message);
    } on ForbiddenException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Access Denied', e.message);
    } on UnauthorizedException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Session Expired', e.message);
    } on BadRequestException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Validation Error', e.message);
    } on NetworkException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Network Error', e.message);
    } on ServerException catch (e) {
      if (!mounted) return;
      _showErrorDialog('Server Error', e.message);
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog('Error', 'Unable to record attendance: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: AppTypography.cardTitle),
        content: Text(message, style: AppTypography.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK', style: TextStyle(color: AppColors.brandRed)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Mark Attendance',
          style: AppTypography.pageTitle.copyWith(fontSize: 18),
        ),
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textNavy),
          onPressed: () => Navigator.of(context).pop(),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      body: _buildBody(),
      bottomNavigationBar: _roster != null && _roster!.students.isNotEmpty
          ? _buildBottomActionBar()
          : null,
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('teacher_roster_loading_indicator'),
          color: AppColors.brandRed,
        ),
      );
    }

    if (_errorMessage != null) {
      return _buildErrorView();
    }

    if (_roster == null || _roster!.students.isEmpty) {
      return _buildEmptyRosterView();
    }

    return RefreshIndicator(
      color: AppColors.brandRed,
      onRefresh: _loadRoster,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          _buildLectureHeaderCard(),
          const SizedBox(height: 14),
          _buildQuickActionButtons(),
          const SizedBox(height: 14),
          _buildRosterListHeader(),
          const SizedBox(height: 8),
          ..._roster!.students.map(_buildStudentRow),
          const SizedBox(height: 16),
          _buildCorrectionReasonField(),
          const SizedBox(height: 80), // Padding for sticky bottom bar
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildLectureHeaderCard() {
    final roster = _roster!;

    return AppCard(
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
                    Text(
                      roster.courseCode,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brandRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      roster.courseTitle,
                      style: AppTypography.cardTitle,
                    ),
                  ],
                ),
              ),
              PillBadge(
                label: roster.sessionStatus,
                backgroundColor: AppColors.greenLight,
                textColor: AppColors.green,
                borderColor: AppColors.greenBorder,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                '${roster.sessionDate.year}-${roster.sessionDate.month.toString().padLeft(2, '0')}-${roster.sessionDate.day.toString().padLeft(2, '0')}',
                style: AppTypography.caption,
              ),
              const SizedBox(width: 16),
              const Icon(Icons.access_time, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Text(
                '${roster.startTime} - ${roster.endTime}',
                style: AppTypography.caption,
              ),
            ],
          ),
          if (roster.extensionActive) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('attendance_extension_active_banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBFDBFE)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.verified_outlined, size: 18, color: Color(0xFF1D4ED8)),
                      const SizedBox(width: 8),
                      Text(
                        'Administrative Extension Active',
                        style: AppTypography.cardTitle.copyWith(
                          fontSize: 13,
                          color: const Color(0xFF1D4ED8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Deadline extended until ${roster.effectiveDeadline != null ? _formatDateTime(roster.effectiveDeadline!) : 'Authorized Extension'}.',
                    style: AppTypography.caption.copyWith(color: const Color(0xFF1E40AF)),
                  ),
                  if (roster.extensionReason != null && roster.extensionReason!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Reason: ${roster.extensionReason}',
                      style: AppTypography.caption.copyWith(
                        color: const Color(0xFF374151),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ] else if (!roster.canSubmit) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('attendance_window_expired_banner'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.amberBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.amberBorder),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Correction Window Expired — Standard 7-day submission window has closed. Contact an administrator for an exceptional extension.',
                      style: AppTypography.caption.copyWith(color: AppColors.amber),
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

  Widget _buildQuickActionButtons() {
    final bool canSubmit = _roster?.canSubmit ?? true;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('mark_all_present_button'),
            icon: const Icon(Icons.check_circle_outline, size: 18, color: AppColors.green),
            label: const Text('Mark All Present', style: TextStyle(color: AppColors.green)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.greenBorder),
              backgroundColor: AppColors.greenLight,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: canSubmit ? () => _markAll('PRESENT') : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('mark_all_absent_button'),
            icon: const Icon(Icons.cancel_outlined, size: 18, color: AppColors.red),
            label: const Text('Mark All Absent', style: TextStyle(color: AppColors.red)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.redBorder),
              backgroundColor: AppColors.redLight,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: canSubmit ? () => _markAll('ABSENT') : null,
          ),
        ),
      ],
    );
  }

  Widget _buildRosterListHeader() {
    final int presentCount = _attendanceSelections.values.where((v) => v == 'PRESENT').length;
    final int absentCount = _attendanceSelections.values.where((v) => v == 'ABSENT').length;
    final int totalCount = _roster!.students.length;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Student Roster ($totalCount)',
          style: AppTypography.cardTitle.copyWith(fontSize: 15),
        ),
        Text(
          '$presentCount Present • $absentCount Absent',
          style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildStudentRow(TeacherRosterStudent student) {
    final String? currentSelection = _attendanceSelections[student.studentProfileId];
    final bool canSubmit = _roster?.canSubmit ?? true;

    return Container(
      key: Key('student_roster_row_${student.studentProfileId}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.canvasBg,
            child: Text(
              student.firstName.isNotEmpty ? student.firstName[0].toUpperCase() : 'S',
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textNavy),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.fullName,
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  student.studentId,
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              ChoiceChip(
                key: Key('present_chip_${student.studentProfileId}'),
                label: const Text('P'),
                selected: currentSelection == 'PRESENT',
                selectedColor: AppColors.green,
                labelStyle: TextStyle(
                  color: currentSelection == 'PRESENT' ? Colors.white : AppColors.textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                backgroundColor: AppColors.canvasBg,
                side: BorderSide(
                  color: currentSelection == 'PRESENT' ? AppColors.green : AppColors.cardBorder,
                ),
                onSelected: canSubmit
                    ? (selected) {
                        if (selected) {
                          setState(() {
                            _attendanceSelections[student.studentProfileId] = 'PRESENT';
                          });
                        }
                      }
                    : null,
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                key: Key('absent_chip_${student.studentProfileId}'),
                label: const Text('A'),
                selected: currentSelection == 'ABSENT',
                selectedColor: AppColors.red,
                labelStyle: TextStyle(
                  color: currentSelection == 'ABSENT' ? Colors.white : AppColors.textNavy,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                backgroundColor: AppColors.canvasBg,
                side: BorderSide(
                  color: currentSelection == 'ABSENT' ? AppColors.red : AppColors.cardBorder,
                ),
                onSelected: canSubmit
                    ? (selected) {
                        if (selected) {
                          setState(() {
                            _attendanceSelections[student.studentProfileId] = 'ABSENT';
                          });
                        }
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCorrectionReasonField() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Correction Reason (Optional)',
            style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          TextField(
            key: const Key('correction_reason_input'),
            controller: _correctionReasonController,
            maxLines: 2,
            maxLength: 255,
            decoration: const InputDecoration(
              hintText: 'Enter reason if correcting an earlier attendance entry...',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar() {
    final int presentCount = _attendanceSelections.values.where((v) => v == 'PRESENT').length;
    final int absentCount = _attendanceSelections.values.where((v) => v == 'ABSENT').length;
    final int totalCount = _roster!.students.length;
    final int unmarkedCount = totalCount - _attendanceSelections.length;

    final bool canSubmit = _roster?.canSubmit ?? true;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(top: BorderSide(color: AppColors.cardBorder, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$presentCount Present • $absentCount Absent',
                    style: AppTypography.body.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (!canSubmit)
                    Text(
                      'Correction window closed',
                      style: AppTypography.caption.copyWith(color: AppColors.amber),
                    )
                  else if (unmarkedCount > 0)
                    Text(
                      '$unmarkedCount student(s) unmarked',
                      style: AppTypography.caption.copyWith(color: AppColors.amber),
                    )
                  else
                    Text(
                      'Ready to submit',
                      style: AppTypography.caption.copyWith(color: AppColors.green),
                    ),
                ],
              ),
            ),
            ElevatedButton(
              key: const Key('teacher_submit_attendance_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: (_isSubmitting || !canSubmit) ? null : _submitAttendance,
              child: _isSubmitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit Attendance'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _lastException is UnauthorizedException
                  ? Icons.lock_clock_outlined
                  : (_lastException is ForbiddenException
                      ? Icons.gpp_bad_outlined
                      : Icons.error_outline),
              size: 48,
              color: AppColors.brandRed,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to Load Roster',
              style: AppTypography.cardTitle,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'An unexpected error occurred.',
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              key: const Key('teacher_roster_retry_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
              ),
              onPressed: _loadRoster,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRosterView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.people_outline, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 16),
            Text('No Enrolled Students', style: AppTypography.cardTitle),
            const SizedBox(height: 8),
            Text(
              'There are no actively enrolled students in this course offering.',
              textAlign: TextAlign.center,
              style: AppTypography.caption,
            ),
          ],
        ),
      ),
    );
  }
}
