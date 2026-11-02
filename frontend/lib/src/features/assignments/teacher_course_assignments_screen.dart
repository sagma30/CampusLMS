import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/services/file_download_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/models/teacher_assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/assignments/teacher_assignment_roster_screen.dart';
import 'package:frontend/src/features/assignments/teacher_create_assignment_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen displaying teacher course offerings and their associated assignment summaries.
class TeacherCourseAssignmentsScreen extends StatefulWidget {
  final TeacherAssignmentsRepository repository;
  final int? initialCourseOfferingId;
  final FileDownloadService fileDownloadService;

  const TeacherCourseAssignmentsScreen({
    super.key,
    this.repository = const MockTeacherAssignmentsRepository(),
    this.initialCourseOfferingId,
    this.fileDownloadService = const PlatformFileDownloadService(),
  });

  @override
  State<TeacherCourseAssignmentsScreen> createState() =>
      _TeacherCourseAssignmentsScreenState();
}

class _TeacherCourseAssignmentsScreenState
    extends State<TeacherCourseAssignmentsScreen> {
  bool _isLoadingCourses = true;
  String? _coursesError;
  List<TeacherCourseOfferingItem> _courses = [];
  TeacherCourseOfferingItem? _selectedCourse;

  bool _isLoadingAssignments = false;
  String? _assignmentsError;
  List<TeacherAssignmentSummaryItem> _assignments = [];
  final Set<int> _downloadingAssignmentIds = {};

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoadingCourses = true;
      _coursesError = null;
    });

    try {
      final courses = await widget.repository.getAssignedCourses();
      if (!mounted) return;

      TeacherCourseOfferingItem? initialCourse;
      if (courses.isNotEmpty) {
        if (widget.initialCourseOfferingId != null) {
          initialCourse = courses.firstWhere(
            (c) => c.courseOfferingId == widget.initialCourseOfferingId,
            orElse: () => courses.first,
          );
        } else {
          initialCourse = courses.first;
        }
      }

      setState(() {
        _courses = courses;
        _selectedCourse = initialCourse;
        _isLoadingCourses = false;
      });

      if (initialCourse != null) {
        await _loadAssignmentsForCourse(initialCourse.courseOfferingId);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingCourses = false;
        _coursesError = _formatErrorMessage(e);
      });
    }
  }

  Future<void> _loadAssignmentsForCourse(int courseOfferingId) async {
    setState(() {
      _isLoadingAssignments = true;
      _assignmentsError = null;
    });

    try {
      final items =
          await widget.repository.getCourseAssignments(courseOfferingId);
      if (!mounted) return;
      setState(() {
        _assignments = items;
        _isLoadingAssignments = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingAssignments = false;
        _assignmentsError = _formatErrorMessage(e);
      });
    }
  }

  Future<void> _openCreateAssignmentScreen() async {
    if (_selectedCourse == null) return;
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TeacherCreateAssignmentScreen(
          course: _selectedCourse!,
          repository: widget.repository,
        ),
      ),
    );

    if (created == true && mounted) {
      await _loadAssignmentsForCourse(_selectedCourse!.courseOfferingId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assignment created successfully.'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _openAssignmentRoster(TeacherAssignmentSummaryItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TeacherAssignmentRosterScreen(
          assignment: item,
          repository: widget.repository,
        ),
      ),
    );

    if (mounted && _selectedCourse != null) {
      await _loadAssignmentsForCourse(_selectedCourse!.courseOfferingId);
    }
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

  void _onCourseSelected(TeacherCourseOfferingItem course) {
    if (_selectedCourse?.courseOfferingId == course.courseOfferingId) return;
    setState(() {
      _selectedCourse = course;
    });
    _loadAssignmentsForCourse(course.courseOfferingId);
  }

  Future<void> _handleDownloadReferenceFile(
      TeacherAssignmentSummaryItem item) async {
    if (_downloadingAssignmentIds.contains(item.id)) return;
    setState(() => _downloadingAssignmentIds.add(item.id));

    try {
      final downloaded =
          await widget.repository.downloadReferenceFile(item.id);
      final filename = downloaded.fileName ??
          item.referenceFileName ??
          'Assignment_${item.id}_Spec.pdf';
      final savedPath = await widget.fileDownloadService.saveFile(
        fileName: filename,
        bytes: downloaded.bytes,
        mimeType: downloaded.contentType ?? 'application/pdf',
      );

      if (!mounted) return;
      if (savedPath != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            key: Key('download_teacher_reference_success_${item.id}'),
            content: Text('Downloaded: $filename'),
            backgroundColor: AppColors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on UnauthorizedException {
      _showDownloadReferenceError(
          item, 'Session expired. Please sign in again.');
    } on NotFoundException {
      _showDownloadReferenceError(
          item, 'Reference specification attachment not found on server.');
    } on ApiException catch (e) {
      _showDownloadReferenceError(item, e.message);
    } catch (e) {
      _showDownloadReferenceError(
          item, 'Failed to download reference attachment: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() => _downloadingAssignmentIds.remove(item.id));
      }
    }
  }

  void _showDownloadReferenceError(
      TeacherAssignmentSummaryItem item, String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: Key('download_teacher_reference_error_${item.id}'),
        content: Text(message),
        backgroundColor: AppColors.red,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: () => _handleDownloadReferenceFile(item),
        ),
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        title: Text(
          'Assignments & Coursework',
          style: AppTypography.cardTitle.copyWith(color: AppColors.textDark),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: AppColors.textDark),
        actions: [
          if (_selectedCourse != null)
            IconButton(
              key: const Key('appbar_create_assignment_button'),
              icon: const Icon(Icons.add_rounded, color: AppColors.brandRedDark),
              tooltip: 'Create Assignment',
              onPressed: _openCreateAssignmentScreen,
            ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoadingCourses) {
      return const Center(
        child: CircularProgressIndicator(
          key: Key('teacher_assignments_loading_indicator'),
          color: AppColors.brandRedDark,
        ),
      );
    }

    if (_coursesError != null) {
      return Center(
        key: const Key('teacher_assignments_error_view'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.red,
              ),
              const SizedBox(height: 12),
              Text(
                'Failed to load courses',
                style: AppTypography.cardTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                _coursesError!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('teacher_assignments_retry_button'),
                onPressed: _loadCourses,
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

    if (_courses.isEmpty) {
      return Center(
        key: const Key('teacher_no_courses_view'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.menu_book_outlined,
                size: 48,
                color: AppColors.textSubtle,
              ),
              const SizedBox(height: 12),
              Text(
                'No Assigned Courses Found',
                style: AppTypography.cardTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'You are not currently assigned to teach any active course offerings.',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                key: const Key('teacher_assignments_retry_button'),
                onPressed: _loadCourses,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Refresh'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandRedDark,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (_selectedCourse != null) {
          await _loadAssignmentsForCourse(_selectedCourse!.courseOfferingId);
        } else {
          await _loadCourses();
        }
      },
      color: AppColors.brandRedDark,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          _buildCourseSelector(),
          const SizedBox(height: 16),
          if (_selectedCourse != null) ...[
            _buildCourseHeaderCard(_selectedCourse!),
            const SizedBox(height: 20),
            _buildAssignmentsSection(),
          ],
        ],
      ),
    );
  }

  Widget _buildCourseSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR COURSE OFFERINGS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          child: ListView.separated(
            key: const Key('teacher_course_selector'),
            scrollDirection: Axis.horizontal,
            itemCount: _courses.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final course = _courses[index];
              final isSelected =
                  course.courseOfferingId == _selectedCourse?.courseOfferingId;

              return GestureDetector(
                key: Key('course_chip_${course.courseOfferingId}'),
                onTap: () => _onCourseSelected(course),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color:
                        isSelected ? AppColors.brandRedDark : AppColors.cardBg,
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
                        course.courseCode,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textNavy,
                        ),
                      ),
                      if (course.isPrimary) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white.withValues(alpha: 0.25)
                                : const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            'Lead',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFF1D4ED8),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCourseHeaderCard(TeacherCourseOfferingItem course) {
    return AppCard(
      leftAccentColor: AppColors.brandRedDark,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: course.courseCode,
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
                fontSize: 11,
              ),
              const Spacer(),
              const Icon(Icons.people_outline,
                  size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${course.enrolledCount} enrolled',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            course.courseTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${course.programName} • ${course.termName}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssignmentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'COURSE ASSIGNMENTS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '${_assignments.length}',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const Spacer(),
            ElevatedButton.icon(
              key: const Key('create_assignment_button'),
              onPressed: _openCreateAssignmentScreen,
              icon: const Icon(Icons.add_rounded, size: 16),
              label: const Text('Create Assignment'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRedDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                textStyle:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildAssignmentsListContent(),
      ],
    );
  }

  Widget _buildAssignmentsListContent() {
    if (_isLoadingAssignments) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: CircularProgressIndicator(
            key: Key('teacher_course_assignments_loading'),
            color: AppColors.brandRedDark,
          ),
        ),
      );
    }

    if (_assignmentsError != null) {
      return Center(
        key: const Key('teacher_course_assignments_error_view'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 36,
                color: AppColors.red,
              ),
              const SizedBox(height: 8),
              Text(
                'Unable to load assignments',
                style: AppTypography.cardTitle.copyWith(fontSize: 14),
              ),
              const SizedBox(height: 4),
              Text(
                _assignmentsError!,
                style:
                    const TextStyle(fontSize: 12, color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                key: const Key('teacher_course_assignments_retry'),
                onPressed: () {
                  if (_selectedCourse != null) {
                    _loadAssignmentsForCourse(
                        _selectedCourse!.courseOfferingId);
                  }
                },
                icon: const Icon(Icons.refresh_rounded, size: 14),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_assignments.isEmpty) {
      return Center(
        key: const Key('teacher_assignments_empty_view'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 40,
                color: AppColors.textSubtle,
              ),
              const SizedBox(height: 10),
              Text(
                'No Assignments Created',
                style: AppTypography.cardTitle.copyWith(fontSize: 15),
              ),
              const SizedBox(height: 4),
              const Text(
                'No coursework has been created for this course offering yet.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                key: const Key('empty_create_assignment_button'),
                onPressed: _openCreateAssignmentScreen,
                icon: const Icon(Icons.add_rounded, size: 16),
                label: const Text('Create Assignment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: _assignments.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _buildAssignmentItemCard(item),
        );
      }).toList(),
    );
  }

  Widget _buildAssignmentItemCard(TeacherAssignmentSummaryItem item) {
    final statusColor = item.isActive ? AppColors.green : AppColors.textMuted;
    final statusBg =
        item.isActive ? AppColors.greenLight : const Color(0xFFF1F5F9);
    final statusBorder =
        item.isActive ? AppColors.greenBorder : AppColors.cardBorder;

    return AppCard(
      key: Key('teacher_assignment_card_${item.id}'),
      leftAccentColor: item.isActive ? AppColors.green : AppColors.cardBorder,
      padding: const EdgeInsets.all(16),
      onTap: () => _openAssignmentRoster(item),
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
                          item.unitTitle?.isNotEmpty == true
                              ? 'UNIT ${item.unitNumber} • ${item.unitTitle}'
                              : 'UNIT ${item.unitNumber}',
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
              PillBadge(
                label: item.status.toUpperCase(),
                backgroundColor: statusBg,
                textColor: statusColor,
                borderColor: statusBorder,
                fontSize: 10,
              ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 6),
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
          ],
          const SizedBox(height: 14),
          // Submission Stats Bar
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.cardBorder, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Submissions: ${item.submittedCount} / ${item.enrolledCount}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      '${item.completionPercentage}%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textNavy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: item.enrolledCount > 0
                        ? (item.submittedCount / item.enrolledCount)
                            .clamp(0.0, 1.0)
                        : 0.0,
                    minHeight: 6,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      item.completionPercentage == 100
                          ? AppColors.green
                          : AppColors.brandRedDark,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${item.pendingCount} pending review / submission',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      'Max: ${item.maxScore.toStringAsFixed(item.maxScore.truncateToDouble() == item.maxScore ? 0 : 1)} pts',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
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
                  'Deadline: ${_formatDeadline(item.deadline)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (item.hasReferenceFile) ...[
                const SizedBox(width: 8),
                InkWell(
                  key: Key('download_teacher_reference_${item.id}'),
                  onTap: _downloadingAssignmentIds.contains(item.id)
                      ? null
                      : () => _handleDownloadReferenceFile(item),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.brandRedLight,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: AppColors.brandRedBorder, width: 0.8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_downloadingAssignmentIds.contains(item.id))
                          const SizedBox(
                            width: 10,
                            height: 10,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.brandRedDark),
                            ),
                          )
                        else
                          const Icon(
                            Icons.download_rounded,
                            size: 12,
                            color: AppColors.brandRedDark,
                          ),
                        const SizedBox(width: 4),
                        Text(
                          item.referenceFileName ?? 'Attachment',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.brandRedDark,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
