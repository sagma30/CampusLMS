import 'dart:async';
import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/attendance/attendance_overview_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/models/attendance_updated_event.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/my_courses_screen.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';
import 'package:frontend/src/features/dashboard/models/student_dashboard_data.dart';
import 'package:frontend/src/features/dashboard/student_dashboard_screen.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/repositories/study_materials_repository.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';
import 'package:frontend/src/features/profile/models/student_profile_model.dart';
import 'package:frontend/src/features/profile/repositories/student_profile_repository.dart';
import 'package:frontend/src/features/timetable/repositories/timetable_repository.dart';
import 'package:frontend/src/features/timetable/student_timetable_screen.dart';

/// Student Navigation Shell
/// Houses persistent Top App Bar and Bottom Navigation Bar.
/// Keeps tabs in memory using IndexedStack.
class StudentNavigationShell extends StatefulWidget {
  final String currentStudentId;
  final StudentProfileRepository profileRepository;
  final CoursesRepository coursesRepository;
  final StudyMaterialsRepository materialsRepository;
  final AssignmentsRepository assignmentsRepository;
  final AttendanceRepository attendanceRepository;
  final TimetableRepository timetableRepository;
  final WebSocketService? webSocketService;
  final VoidCallback? onSignOut;

  const StudentNavigationShell({
    super.key,
    this.currentStudentId = 'student-saniya',
    this.profileRepository = const MockStudentProfileRepository(),
    this.coursesRepository = const MockCoursesRepository(),
    this.materialsRepository = const MockStudyMaterialsRepository(),
    this.assignmentsRepository = const MockAssignmentsRepository(),
    this.attendanceRepository = const MockAttendanceRepository(),
    this.timetableRepository = const MockTimetableRepository(),
    this.webSocketService,
    this.onSignOut,
  });

  @override
  State<StudentNavigationShell> createState() => _StudentNavigationShellState();
}

class _StudentNavigationShellState extends State<StudentNavigationShell>
    with WidgetsBindingObserver {
  int _currentIndex = 0;
  bool _isProfileLoading = false;
  String? _profileErrorMessage;
  StudentProfile? _liveProfile;
  bool _isAttendanceLoading = false;
  String? _attendanceErrorMessage;
  AttendanceOverviewData? _liveAttendance;
  bool _isAssignmentsLoading = false;
  String? _assignmentsErrorMessage;
  List<AssignmentItem>? _liveAssignments;
  AssignmentSummaryData? _dashboardAssignment;
  int _pendingAssignmentsCount = 0;

  late final WebSocketService _webSocketService;
  StreamSubscription<AttendanceUpdatedEvent>? _attendanceEventSub;
  StreamSubscription<void>? _wsReconnectSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _webSocketService = widget.webSocketService ??
        (widget.attendanceRepository is HttpAttendanceRepository
            ? WebSocketService(
                tokenStorage:
                    (widget.attendanceRepository as HttpAttendanceRepository).tokenStorage,
              )
            : WebSocketService());

    _attendanceEventSub = _webSocketService.onAttendanceUpdated.listen((_) {
      if (mounted) {
        _loadDashboardAttendance();
      }
    });

    _wsReconnectSub = _webSocketService.onReconnected.listen((_) {
      if (mounted) {
        _loadDashboardAttendance();
      }
    });

    _webSocketService.connect();

    if (widget.profileRepository is MockStudentProfileRepository) {
      final mock = widget.profileRepository as MockStudentProfileRepository;
      if (!mock.shouldSimulateError && mock.simulatedDelay == Duration.zero) {
        _liveProfile = mock.customProfile ?? MockStudentProfileRepository.defaultMockProfile;
      }
    }
    if (widget.assignmentsRepository is MockAssignmentsRepository) {
      final mock = widget.assignmentsRepository as MockAssignmentsRepository;
      if (!mock.shouldSimulateError && mock.simulatedDelay == Duration.zero) {
        final all = mock.initialAssignments ?? MockAssignmentsRepository.defaultMockAssignments;
        final now = DateTime.now();
        final pending = all
            .where((a) => a.getStatus(now) == AssignmentStatus.pending)
            .toList()
          ..sort((a, b) => a.deadline.compareTo(b.deadline));
        _liveAssignments = all;
        _dashboardAssignment = pending.isNotEmpty
            ? AssignmentSummaryData.fromAssignmentItem(pending.first, now: now)
            : null;
        _pendingAssignmentsCount = pending.length;
      }
    }
    _loadDashboardProfile();
    _loadDashboardAttendance();
    _loadDashboardAssignments();
  }

  @override
  void didUpdateWidget(covariant StudentNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentStudentId != widget.currentStudentId ||
        oldWidget.profileRepository != widget.profileRepository) {
      _loadDashboardProfile();
    }
    if (oldWidget.currentStudentId != widget.currentStudentId ||
        oldWidget.attendanceRepository != widget.attendanceRepository) {
      _loadDashboardAttendance();
    }
    if (oldWidget.currentStudentId != widget.currentStudentId ||
        oldWidget.assignmentsRepository != widget.assignmentsRepository) {
      _loadDashboardAssignments();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _webSocketService.handleAppLifecycleState(state);
    if (state == AppLifecycleState.resumed && mounted) {
      _loadDashboardAttendance();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _attendanceEventSub?.cancel();
    _wsReconnectSub?.cancel();
    if (widget.webSocketService == null) {
      _webSocketService.dispose();
    }
    super.dispose();
  }

  Future<void> _loadDashboardProfile() async {
    setState(() {
      _isProfileLoading = true;
      _profileErrorMessage = null;
    });

    try {
      final profile = await widget.profileRepository.getStudentProfile();
      if (!mounted) return;
      setState(() {
        _liveProfile = profile;
        _isProfileLoading = false;
        _profileErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final String cleanMessage;
      if (e is ApiException) {
        cleanMessage = e.message;
      } else {
        cleanMessage = e
            .toString()
            .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
            .replaceFirst(RegExp(r'^Exception:\s*'), '');
      }

      setState(() {
        _isProfileLoading = false;
        _profileErrorMessage = cleanMessage.trim().isNotEmpty
            ? cleanMessage.trim()
            : 'Unable to load student profile';
      });
    }
  }

  Future<void> _loadDashboardAttendance() async {
    setState(() {
      _isAttendanceLoading = true;
      _attendanceErrorMessage = null;
    });

    try {
      final overview = await widget.attendanceRepository.getAttendanceOverview(
        studentId: widget.currentStudentId,
      );
      if (!mounted) return;
      setState(() {
        _liveAttendance = AttendanceOverviewData.fromStudentOverview(overview);
        _isAttendanceLoading = false;
        _attendanceErrorMessage = null;
      });

      // Register STOMP course attendance subscriptions for all enrolled subjects
      for (final subject in overview.subjects) {
        final numericId =
            int.tryParse(subject.courseOfferingId.replaceAll(RegExp(r'[^0-9]'), ''));
        if (numericId != null) {
          _webSocketService.subscribeToCourseAttendance(numericId);
        }
      }
    } catch (e) {
      if (!mounted) return;
      final String cleanMessage;
      if (e is AttendanceException) {
        cleanMessage = e.message;
      } else if (e is ApiException) {
        cleanMessage = e.message;
      } else {
        cleanMessage = e
            .toString()
            .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
            .replaceFirst(RegExp(r'^Exception:\s*'), '');
      }

      setState(() {
        _isAttendanceLoading = false;
        _attendanceErrorMessage = cleanMessage.trim().isNotEmpty
            ? cleanMessage.trim()
            : 'Unable to load attendance overview';
      });
    }
  }

  Future<void> _loadDashboardAssignments() async {
    setState(() {
      _isAssignmentsLoading = true;
      _assignmentsErrorMessage = null;
    });

    try {
      final assignments = await widget.assignmentsRepository.getAssignmentsOverview();
      if (!mounted) return;

      final now = DateTime.now();
      final pendingList = assignments
          .where((a) => a.getStatus(now) == AssignmentStatus.pending)
          .toList()
        ..sort((a, b) => a.deadline.compareTo(b.deadline));

      setState(() {
        _liveAssignments = assignments;
        _dashboardAssignment = pendingList.isNotEmpty
            ? AssignmentSummaryData.fromAssignmentItem(pendingList.first, now: now)
            : null;
        _pendingAssignmentsCount = pendingList.length;
        _isAssignmentsLoading = false;
        _assignmentsErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      final String cleanMessage;
      if (e is ApiException) {
        cleanMessage = e.message;
      } else {
        cleanMessage = e
            .toString()
            .replaceFirst(RegExp(r'^[A-Za-z_]+Exception:\s*'), '')
            .replaceFirst(RegExp(r'^Exception:\s*'), '');
      }

      setState(() {
        _isAssignmentsLoading = false;
        _assignmentsErrorMessage = cleanMessage.trim().isNotEmpty
            ? cleanMessage.trim()
            : 'Unable to load assignments';
      });
    }
  }

  Future<void> _handleMaterialsQuickAction() async {
    try {
      final courses = await widget.coursesRepository.getEnrolledCourses(
        studentId: widget.currentStudentId,
      );

      if (!mounted) return;

      if (courses.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No enrolled courses found for this student.'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      if (courses.length == 1) {
        final single = courses.first;
        _navigateToStudyMaterials(
          courseOfferingId: single.courseOfferingId,
          courseCode: single.courseCode,
          courseTitle: single.courseTitle,
        );
        return;
      }

      _showCourseSelectionSheet(courses);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load courses for study materials.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showCourseSelectionSheet(List<CourseEnrollment> courses) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Select Course for Materials',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: courses.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return ListTile(
                        key: Key('course_selection_item_${course.courseOfferingId}'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.brandRedLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.folder_outlined, color: AppColors.brandRedDark, size: 20),
                        ),
                        title: Text(
                          course.courseTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        subtitle: Text(
                          '${course.courseCode} • ${course.primaryTeacher}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _navigateToStudyMaterials(
                            courseOfferingId: course.courseOfferingId,
                            courseCode: course.courseCode,
                            courseTitle: course.courseTitle,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToStudyMaterials({
    required String courseOfferingId,
    required String courseCode,
    required String courseTitle,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudyMaterialsListScreen(
          courseOfferingId: courseOfferingId,
          courseCode: courseCode,
          courseTitle: courseTitle,
          repository: widget.materialsRepository,
        ),
      ),
    );
  }

  Future<void> _handleTasksQuickAction() async {
    try {
      final courses = await widget.coursesRepository.getEnrolledCourses(
        studentId: widget.currentStudentId,
      );

      if (!mounted) return;

      if (courses.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No enrolled courses found for this student.'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      if (courses.length == 1) {
        final single = courses.first;
        _navigateToAssignments(
          courseOfferingId: single.courseOfferingId,
          courseCode: single.courseCode,
          courseTitle: single.courseTitle,
        );
        return;
      }

      _showCourseSelectionSheetForAssignments(courses);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load courses for assignments.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showCourseSelectionSheetForAssignments(List<CourseEnrollment> courses) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Select Course for Assignments',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20, color: AppColors.textMuted),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: courses.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return ListTile(
                        key: Key('assignment_course_selection_item_${course.courseOfferingId}'),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: AppColors.cardBorder),
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEFCE8),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.assignment_outlined, color: Color(0xFFCA8A04), size: 20),
                        ),
                        title: Text(
                          course.courseTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                        subtitle: Text(
                          '${course.courseCode} • ${course.primaryTeacher}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        trailing: const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _navigateToAssignments(
                            courseOfferingId: course.courseOfferingId,
                            courseCode: course.courseCode,
                            courseTitle: course.courseTitle,
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _navigateToAssignments({
    required String courseOfferingId,
    required String courseCode,
    required String courseTitle,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourseAssignmentsListScreen(
          courseOfferingId: courseOfferingId,
          courseCode: courseCode,
          courseTitle: courseTitle,
          repository: widget.assignmentsRepository,
        ),
      ),
    );
  }

  Future<void> _handleUpcomingAssignmentSubmitTap() async {
    final targetId = _dashboardAssignment?.assignmentId;
    if (targetId == null || targetId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Assignment details are not currently available.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    try {
      final assignment = await widget.assignmentsRepository.getAssignmentDetails(
        assignmentId: targetId,
      );

      if (!mounted) return;

      if (assignment == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Assignment details are not currently available.'),
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AssignmentDetailScreen(
            assignment: assignment,
            repository: widget.assignmentsRepository,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Assignment details are not currently available.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleActivityItemTap(RecentActivityItem item) async {
    if (item.materialId != null) {
      try {
        final material = await widget.materialsRepository.getMaterialDetails(
          materialId: item.materialId!,
        );

        if (!mounted) return;

        if (material == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Study material details are not currently available.'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MaterialDetailScreen(
              material: material,
              courseCode: item.courseCode ?? 'MJ-302',
              courseTitle: item.courseTitle ?? 'UI/UX Design',
            ),
          ),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load study material details.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (item.assignmentId != null) {
      try {
        final assignment = await widget.assignmentsRepository.getAssignmentDetails(
          assignmentId: item.assignmentId!,
        );

        if (!mounted) return;

        if (assignment == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Assignment details are not currently available.'),
              duration: Duration(seconds: 2),
            ),
          );
          return;
        }

        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AssignmentDetailScreen(
              assignment: assignment,
              repository: widget.assignmentsRepository,
            ),
          ),
        );
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to load assignment details.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      return;
    }
  }

  Future<void> _navigateToAttendance() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AttendanceOverviewScreen(
          studentId: widget.currentStudentId,
          repository: widget.attendanceRepository,
          webSocketService: _webSocketService,
        ),
      ),
    );
    if (mounted) {
      _loadDashboardAttendance();
    }
  }

  void _navigateToTimetable() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => StudentTimetableScreen(
          studentId: widget.currentStudentId,
          repository: widget.timetableRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          StudentDashboardScreen(
            profile: _liveProfile?.toDashboardProfileData() ?? MockStudentDashboardData.profile,
            isProfileLoading: _isProfileLoading && _liveProfile == null,
            profileErrorMessage:
                _liveProfile == null ? _profileErrorMessage : null,
            onProfileRetry: _loadDashboardProfile,
            attendance: _liveAttendance ?? MockStudentDashboardData.attendance,
            isAttendanceLoading: _isAttendanceLoading && _liveAttendance == null,
            attendanceErrorMessage:
                _liveAttendance == null ? _attendanceErrorMessage : null,
            onAttendanceRetry: _loadDashboardAttendance,
            assignment: _dashboardAssignment,
            isAssignmentLoading: _isAssignmentsLoading && _liveAssignments == null,
            assignmentErrorMessage:
                _liveAssignments == null ? _assignmentsErrorMessage : null,
            onAssignmentRetry: _loadDashboardAssignments,
            pendingAssignmentsCount: _pendingAssignmentsCount,
            onQuickActionTap: (actionId) {
              if (actionId == 'courses') {
                setState(() {
                  _currentIndex = 1;
                });
              } else if (actionId == 'materials') {
                _handleMaterialsQuickAction();
              } else if (actionId == 'tasks') {
                _handleTasksQuickAction();
              } else if (actionId == 'attendance') {
                _navigateToAttendance();
              }
            },
            onScheduleTap: _navigateToTimetable,
            onAttendanceDetailsTap: _navigateToAttendance,
            onAssignmentSubmitTap: _handleUpcomingAssignmentSubmitTap,
            onActivityItemTap: (item) {
              _handleActivityItemTap(item);
            },
          ),
          MyCoursesScreen(
            studentId: widget.currentStudentId,
            repository: widget.coursesRepository,
            assignmentsRepository: widget.assignmentsRepository,
          ),
          _buildPlaceholderTab(
            key: const Key('events_tab_placeholder'),
            title: 'Timetable & Events',
            sprintBatch: 'Batch 3 Scope',
            icon: Icons.calendar_today_outlined,
          ),
          _buildPlaceholderTab(
            key: const Key('profile_tab_placeholder'),
            title: 'Student Profile & ID',
            sprintBatch: 'Batch 4 Scope',
            icon: Icons.person_outline,
            actionLabel: 'Sign Out / Return to Login',
            onAction: widget.onSignOut ?? () => Navigator.of(context).pop(),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  PreferredSizeWidget _buildTopAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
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
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // MET Logo emblem
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B0000),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'M',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        fontFamily: 'serif',
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Title and Subtitle
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Campus ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF8B0000),
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'LMS',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0E3D64),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'BCA SEM V • PORTAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0E3D64),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Search icon
                IconButton(
                  key: const Key('top_search_button'),
                  icon: const Icon(Icons.search, size: 22, color: Color(0xFF0E3D64)),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Search is preview only in Batch 1'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                // Notifications icon with unread badge
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    IconButton(
                      key: const Key('top_notifications_button'),
                      icon: const Icon(
                        Icons.notifications_outlined,
                        size: 22,
                        color: Color(0xFF0E3D64),
                      ),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Notifications preview in Batch 1'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF8B0000),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                // Student Avatar with Navy Ring
                GestureDetector(
                  key: const Key('top_avatar_button'),
                  onTap: () {
                    setState(() {
                      _currentIndex = 3; // Switch to profile tab
                    });
                  },
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF0E3D64), width: 2),
                      color: const Color(0xFFF1F5F9),
                    ),
                    child: Center(
                      child: Text(
                        _liveProfile != null
                            ? _liveProfile!.avatarInitial
                            : 'S',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0E3D64),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardBg,
        border: Border(
          top: BorderSide(color: AppColors.cardBorder, width: 1),
        ),
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.cardBg,
        selectedItemColor: const Color(0xFF8B0000),
        unselectedItemColor: AppColors.textMuted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
        elevation: 0,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school_rounded),
            label: 'Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_month_rounded),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderTab({
    required Key key,
    required String title,
    required String sprintBatch,
    required IconData icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      key: key,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.brandRedLight,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.brandRedBorder),
              ),
              child: Icon(icon, color: AppColors.brandRedDark, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                sprintBatch,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textNavy,
                ),
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
