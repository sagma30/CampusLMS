import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/courses/course_overview_screen.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen listing all enrolled courses for the authenticated or injected student.
/// Supports loading, empty, error (with retry), and success states.
class MyCoursesScreen extends StatefulWidget {
  final String studentId;
  final CoursesRepository repository;
  final AssignmentsRepository assignmentsRepository;
  final ValueChanged<CourseEnrollment>? onCourseSelected;

  const MyCoursesScreen({
    super.key,
    this.studentId = 'student-saniya',
    this.repository = const MockCoursesRepository(),
    this.assignmentsRepository = const MockAssignmentsRepository(),
    this.onCourseSelected,
  });

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<CourseEnrollment> _courses = const [];
  int _selectedFilterIndex = 0; // 0: All, 1: Needs Attention, 2: Labs & Practicals

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void didUpdateWidget(covariant MyCoursesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.studentId != widget.studentId) {
      _loadCourses();
    }
  }

  Future<void> _loadCourses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final courses = await widget.repository.getEnrolledCourses(
        studentId: widget.studentId,
      );
      if (mounted) {
        setState(() {
          _courses = courses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceFirst('Exception: ', '');
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _navigateToCourseOverview(CourseEnrollment course) async {
    widget.onCourseSelected?.call(course);

    try {
      final courseDetail = await widget.repository.getCourseDetails(
        courseOfferingId: course.courseOfferingId,
      );

      if (!mounted) return;

      if (courseDetail != null) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CourseOverviewScreen(
              courseDetail: courseDetail,
              assignmentsRepository: widget.assignmentsRepository,
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to load course details. Please try again.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: Key('courses_loading_indicator'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandRedDark),
            ),
            SizedBox(height: 12),
            Text(
              'Loading enrolled courses...',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const Key('courses_error_view'),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.redLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.red,
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Unable to Load Courses',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                key: const Key('courses_retry_button'),
                onPressed: _loadCourses,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRedDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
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
        key: const Key('courses_empty_view'),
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
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.brandRedBorder),
                ),
                child: const Icon(
                  Icons.school_outlined,
                  color: AppColors.brandRedDark,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Enrolled Courses Found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'You are currently not enrolled in any academic courses for this term. Please verify your enrollment status with the academic office.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                key: const Key('courses_empty_refresh_button'),
                onPressed: _loadCourses,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brandRedDark,
                  side: const BorderSide(color: AppColors.brandRedDark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                child: const Text('Refresh Enrollments'),
              ),
            ],
          ),
        ),
      );
    }

    // Filter courses based on selected tab
    List<CourseEnrollment> displayedCourses = _courses;
    if (_selectedFilterIndex == 1) {
      // Needs attention: e.g. low lectures conducted or first courses
      displayedCourses = _courses.where((c) => c.conductedLectures < 15).toList();
      if (displayedCourses.isEmpty && _courses.isNotEmpty) {
        displayedCourses = [_courses.first];
      }
    } else if (_selectedFilterIndex == 2) {
      // Labs & Practicals
      displayedCourses = _courses.where((c) => c.courseCode.contains('P') || c.courseTitle.toLowerCase().contains('lab')).toList();
    }

    // Success State
    return ListView(
      key: const PageStorageKey<String>('student_my_courses_list'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        _buildFilterTabs(),
        const SizedBox(height: 16),
        ...displayedCourses.map((course) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildCourseCard(course),
            )),
      ],
    );
  }

  Widget _buildHeader() {
    final term = _courses.isNotEmpty ? _courses.first.termName : 'Academic Term';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'My Courses',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1C1B1B),
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'MET Institute of Management • $term',
                style: AppTypography.caption.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        PillBadge(
          key: const Key('course_count_badge'),
          label: '${_courses.length} Courses',
          backgroundColor: AppColors.brandRedLight,
          textColor: const Color(0xFF8B0000),
          borderColor: AppColors.brandRedBorder,
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE2E8F0)),
            color: Colors.white,
          ),
          child: const Center(
            child: Icon(Icons.tune, size: 16, color: Color(0xFF64748B)),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterTabs() {
    final tabs = [
      'All (${_courses.length})',
      'Needs Attention',
      'Labs & Practicals',
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = _selectedFilterIndex == index;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedFilterIndex = index;
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF8B0000) : Colors.white,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF8B0000) : const Color(0xFFCBD5E1),
                  ),
                ),
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : const Color(0xFF475569),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCourseCard(CourseEnrollment course) {
    final isLab = course.courseCode.contains('P') || course.courseTitle.toLowerCase().contains('lab');

    return AppCard(
      key: Key('course_card_${course.courseCode}'),
      leftAccentColor: const Color(0xFF8B0000),
      padding: const EdgeInsets.all(16),
      onTap: () => _navigateToCourseOverview(course),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PillBadge(
                label: course.courseCode,
                backgroundColor: AppColors.brandRedLight,
                textColor: const Color(0xFF8B0000),
                borderColor: AppColors.brandRedBorder,
                fontSize: 10,
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: '${course.credits} Credits',
                backgroundColor: const Color(0xFFF1F5F9),
                textColor: const Color(0xFF0E3D64),
                fontSize: 10,
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF94A3B8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            course.courseTitle,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1B1B),
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0E3D64), width: 1),
                ),
                child: Center(
                  child: Text(
                    course.primaryTeacher.isNotEmpty ? course.primaryTeacher[0] : 'T',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF0E3D64),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  course.primaryTeacher,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF334155),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                course.totalLecturesPlanned != null
                    ? '${course.conductedLectures} / ${course.totalLecturesPlanned} L'
                    : '${course.conductedLectures} Conducted',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Stitch Status Footer Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isLab ? const Color(0xFFF0FDF4) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isLab ? const Color(0xFFBBF7D0) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Text(
              isLab ? 'Practical Lab • Bi-weekly Sessions' : 'Core Course • Lectures Active',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isLab ? const Color(0xFF15803D) : const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
