import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/models/attendance_deadline_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_attendance_deadline_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen for administrators to review lecture session attendance deadlines
/// and grant exceptional deadline extensions to assigned teachers.
///
/// NOTE: In accordance with Campus LMS security principles, administrators can
/// ONLY extend deadlines for assigned teachers; they NEVER directly modify
/// student attendance records.
class AdminAttendanceDeadlineScreen extends StatefulWidget {
  final AdminAttendanceDeadlineRepository repository;

  const AdminAttendanceDeadlineScreen({
    super.key,
    required this.repository,
  });

  @override
  State<AdminAttendanceDeadlineScreen> createState() => _AdminAttendanceDeadlineScreenState();
}

class _AdminAttendanceDeadlineScreenState extends State<AdminAttendanceDeadlineScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<LectureSessionExtensionStatusModel> _sessions = [];
  String _filter = 'ALL'; // 'ALL', 'OVERDUE', 'EXTENDED'

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final sessions = await widget.repository.getSessionsWithExtensionStatus();
      if (!mounted) return;
      setState(() {
        _sessions = sessions;
        _isLoading = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e is ApiException ? e.message : 'Failed to load sessions: $e';
      });
    }
  }

  List<LectureSessionExtensionStatusModel> get _filteredSessions {
    if (_filter == 'OVERDUE') {
      return _sessions.where((s) => s.standardWindowClosed && !s.extensionActive).toList();
    } else if (_filter == 'EXTENDED') {
      return _sessions.where((s) => s.extensionActive).toList();
    }
    return _sessions;
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  void _showGrantExtensionDialog(LectureSessionExtensionStatusModel session) {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 3));
    TimeOfDay selectedTime = const TimeOfDay(hour: 23, minute: 59);
    final reasonController = TextEditingController();
    String? validationError;
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (_, setDialogState) {
            final DateTime combinedDeadline = DateTime(
              selectedDate.year,
              selectedDate.month,
              selectedDate.day,
              selectedTime.hour,
              selectedTime.minute,
            );

            final trimmedReason = reasonController.text.trim();
            final bool isReasonValid = trimmedReason.length >= 10;
            final bool isDeadlineValid = combinedDeadline.isAfter(DateTime.now()) &&
                combinedDeadline.isAfter(session.effectiveDeadline);

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: AppColors.brandRed),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Grant Attendance Extension',
                      style: AppTypography.cardTitle.copyWith(fontSize: 16),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 480,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.canvasBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${session.courseCode} — ${session.courseTitle}',
                              style: AppTypography.cardTitle.copyWith(fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Session Date: ${_formatDate(session.sessionDate)} (${session.startTime} - ${session.endTime})',
                              style: AppTypography.caption,
                            ),
                            Text(
                              'Teacher: ${session.teacherName ?? "Not assigned"}',
                              style: AppTypography.caption,
                            ),
                            Text(
                              'Current Effective Deadline: ${_formatDateTime(session.effectiveDeadline)}',
                              style: AppTypography.caption.copyWith(
                                color: session.canSubmit ? AppColors.green : AppColors.brandRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'New Extended Deadline (must be in future & after current deadline):',
                        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('extension_date_picker_button'),
                              icon: const Icon(Icons.calendar_today, size: 16),
                              label: Text(_formatDate(selectedDate)),
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: selectedDate,
                                        firstDate: DateTime.now(),
                                        lastDate: DateTime.now().add(const Duration(days: 90)),
                                      );
                                      if (picked != null) {
                                        setDialogState(() {
                                          selectedDate = picked;
                                        });
                                      }
                                    },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const Key('extension_time_picker_button'),
                              icon: const Icon(Icons.access_time, size: 16),
                              label: Text('${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}'),
                              onPressed: isSubmitting
                                  ? null
                                  : () async {
                                      final picked = await showTimePicker(
                                        context: context,
                                        initialTime: selectedTime,
                                      );
                                      if (picked != null) {
                                        setDialogState(() {
                                          selectedTime = picked;
                                        });
                                      }
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Mandatory Administrative Reason (min 10 characters):',
                        style: AppTypography.body.copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        key: const Key('extension_reason_input'),
                        controller: reasonController,
                        maxLines: 3,
                        enabled: !isSubmitting,
                        decoration: InputDecoration(
                          hintText: 'e.g. Medical emergency reported with hospital certificate.',
                          border: const OutlineInputBorder(),
                          errorText: validationError,
                          counterText: '${reasonController.text.trim().length}/10 chars minimum',
                        ),
                        onChanged: (_) => setDialogState(() {}),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.shield_outlined, size: 16, color: Color(0xFF92400E)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Audit Principle: Only the assigned teacher can submit attendance. Admin never directly edits student attendance.',
                                style: AppTypography.caption.copyWith(color: const Color(0xFF92400E), fontSize: 11),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  key: const Key('cancel_extension_dialog_button'),
                  onPressed: isSubmitting ? null : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  key: const Key('submit_grant_extension_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: (!isReasonValid || !isDeadlineValid || isSubmitting)
                      ? null
                      : () async {
                          setDialogState(() {
                            isSubmitting = true;
                            validationError = null;
                          });

                          try {
                            await widget.repository.grantExtension(
                              sessionId: session.lectureSessionId,
                              request: GrantAttendanceExtensionRequest(
                                extendedDeadline: combinedDeadline,
                                reason: trimmedReason,
                              ),
                            );
                            if (!dialogCtx.mounted) return;
                            Navigator.of(dialogCtx).pop();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Attendance deadline extension successfully granted'),
                                backgroundColor: AppColors.green,
                              ),
                            );
                            _loadSessions();
                          } catch (e) {
                            setDialogState(() {
                              isSubmitting = false;
                              validationError = e is ApiException ? e.message : 'Failed to grant extension: $e';
                            });
                          }
                        },
                  child: isSubmitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Grant Extension'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showExtensionHistoryDialog(LectureSessionExtensionStatusModel session) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: Text(
            'Extension Audit History',
            style: AppTypography.cardTitle.copyWith(fontSize: 16),
          ),
          content: SizedBox(
            width: 480,
            child: session.extensionHistory.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No extensions granted for this session yet.'),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: session.extensionHistory.length,
                    separatorBuilder: (_, _) => const Divider(height: 16),
                    itemBuilder: (context, index) {
                      final ext = session.extensionHistory[index];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Granted by: ${ext.grantedByUserName}',
                                style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                              ),
                              if (ext.isCurrentlyActive)
                                const PillBadge(
                                  label: 'ACTIVE',
                                  backgroundColor: Color(0xFFEFF6FF),
                                  textColor: Color(0xFF1D4ED8),
                                  borderColor: Color(0xFFBFDBFE),
                                ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Granted At: ${_formatDateTime(ext.createdAt)}',
                            style: AppTypography.caption,
                          ),
                          Text(
                            'Extended Deadline: ${_formatDateTime(ext.extendedDeadline)}',
                            style: AppTypography.caption.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Reason: "${ext.reason}"',
                            style: AppTypography.caption.copyWith(
                              fontStyle: FontStyle.italic,
                              color: AppColors.textNavy,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Attendance Deadline Extensions',
          style: AppTypography.pageTitle.copyWith(fontSize: 18),
        ),
        backgroundColor: AppColors.cardBg,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textNavy),
            onPressed: _loadSessions,
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.cardBorder),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('admin_deadline_loading_indicator'),
          color: AppColors.brandRed,
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: AppColors.brandRed),
              const SizedBox(height: 16),
              Text('Unable to Load Sessions', style: AppTypography.cardTitle),
              const SizedBox(height: 8),
              Text(_errorMessage!, textAlign: TextAlign.center, style: AppTypography.caption),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadSessions,
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.brandRed),
                child: const Text('Retry', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    final filtered = _filteredSessions;

    return RefreshIndicator(
      color: AppColors.brandRed,
      onRefresh: _loadSessions,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildPolicySummaryCard(),
          const SizedBox(height: 14),
          _buildFilterChips(),
          const SizedBox(height: 14),
          if (filtered.isEmpty)
            _buildEmptyView()
          else
            ...filtered.map(_buildSessionCard),
        ],
      ),
    );
  }

  Widget _buildPolicySummaryCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.brandRed, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Administrative Extension Policy',
                  style: AppTypography.body.copyWith(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  'Normal teacher submission window is 7 days. Exceptional extensions can be granted here with a mandatory reason. Administrators do not directly edit attendance records.',
                  style: AppTypography.caption.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Row(
      children: [
        _buildFilterChip('ALL', 'All (${_sessions.length})'),
        const SizedBox(width: 8),
        _buildFilterChip(
          'OVERDUE',
          'Overdue (${_sessions.where((s) => s.standardWindowClosed && !s.extensionActive).length})',
        ),
        const SizedBox(width: 8),
        _buildFilterChip(
          'EXTENDED',
          'Extended (${_sessions.where((s) => s.extensionActive).length})',
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final bool isSelected = _filter == value;
    return ChoiceChip(
      key: Key('deadline_filter_chip_$value'),
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.brandRed,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textNavy,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      backgroundColor: AppColors.cardBg,
      side: BorderSide(
        color: isSelected ? AppColors.brandRed : AppColors.cardBorder,
      ),
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _filter = value;
          });
        }
      },
    );
  }

  Widget _buildSessionCard(LectureSessionExtensionStatusModel session) {
    final bool isExtended = session.extensionActive;
    final bool isOverdue = session.standardWindowClosed && !isExtended;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        key: Key('admin_lecture_session_card_${session.lectureSessionId}'),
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
                      session.courseCode,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.brandRed,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      session.courseTitle,
                      style: AppTypography.cardTitle,
                    ),
                  ],
                ),
              ),
              if (isExtended)
                const PillBadge(
                  label: 'EXTENDED',
                  backgroundColor: Color(0xFFEFF6FF),
                  textColor: Color(0xFF1D4ED8),
                  borderColor: Color(0xFFBFDBFE),
                )
              else if (isOverdue)
                const PillBadge(
                  label: 'OVERDUE',
                  backgroundColor: AppColors.redLight,
                  textColor: AppColors.red,
                  borderColor: AppColors.redBorder,
                )
              else
                const PillBadge(
                  label: 'NORMAL',
                  backgroundColor: AppColors.greenLight,
                  textColor: AppColors.green,
                  borderColor: AppColors.greenBorder,
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.cardBorder),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                'Teacher: ${session.teacherName ?? "Not assigned"}',
                style: AppTypography.caption.copyWith(fontWeight: FontWeight.w500),
              ),
              const Spacer(),
              const Icon(Icons.calendar_today_outlined, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(_formatDate(session.sessionDate), style: AppTypography.caption),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.schedule, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                'Standard Deadline: ${_formatDate(session.standardDeadline)}',
                style: AppTypography.caption,
              ),
              const Spacer(),
              Text(
                'Effective: ${_formatDateTime(session.effectiveDeadline)}',
                style: AppTypography.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: session.canSubmit ? AppColors.green : AppColors.brandRed,
                ),
              ),
            ],
          ),
          if (session.currentReason != null && session.currentReason!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Active Reason: "${session.currentReason}"',
                style: AppTypography.caption.copyWith(
                  color: const Color(0xFF1E40AF),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (session.extensionHistory.isNotEmpty)
                TextButton.icon(
                  key: Key('view_history_button_${session.lectureSessionId}'),
                  icon: const Icon(Icons.history, size: 16),
                  label: Text('History (${session.extensionHistory.length})'),
                  onPressed: () => _showExtensionHistoryDialog(session),
                ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                key: Key('grant_extension_button_${session.lectureSessionId}'),
                icon: const Icon(Icons.timer, size: 16),
                label: Text(isExtended ? 'Extend Further' : 'Grant Extension'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                onPressed: () => _showGrantExtensionDialog(session),
              ),
            ],
          ),
        ],
      ),
    ));
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            const Icon(Icons.check_circle_outline, size: 48, color: AppColors.textMuted),
            const SizedBox(height: 12),
            Text('No sessions match filter', style: AppTypography.cardTitle),
            const SizedBox(height: 4),
            Text('Switch filter to view other sessions.', style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}

