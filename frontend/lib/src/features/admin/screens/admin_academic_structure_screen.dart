import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_curriculum_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_curriculum_detail_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Supported tabs in the Academic Structure Catalog screen.
enum AdminAcademicStructureTab { programs, terms, courses, offerings, curricula }

/// Fallback student repository when none is provided in isolated/test environments.
class _DefaultStudentRepoFallback implements AdminStudentRepository {
  @override
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async => throw UnimplementedError();
  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async => throw UnimplementedError();
  @override
  Future<List<CreatedStudentResponse>> getStudents() async => [];
  @override
  Future<CreatedStudentResponse> updateStudentStatus({required int studentProfileId, required bool isActive}) async => throw UnimplementedError();
  @override
  Future<void> deleteStudent(int studentProfileId) async => throw UnimplementedError();
}

/// Fallback faculty repository when none is provided in isolated/test environments.
class _DefaultTeacherRepoFallback implements AdminTeacherRepository {
  @override
  Future<List<AdminTeacherResponse>> getTeachers() async => [];
  @override
  Future<AdminTeacherResponse> getTeacher(int id) async => throw UnimplementedError();
  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async => throw UnimplementedError();
  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async => throw UnimplementedError();
  @override
  Future<AdminTeacherResponse> updateTeacherStatus({required int teacherProfileId, required bool isActive}) async => throw UnimplementedError();
  @override
  Future<List<DepartmentItem>> getDepartments() async => [];
}

/// Screen allowing administrators to inspect and manage the authoritative academic structure catalog:
/// degree programs, academic years, cohort academic terms, courses, course offerings, and faculty assignments.
class AdminAcademicStructureScreen extends StatefulWidget {
  final AdminAcademicStructureRepository repository;
  final AdminCurriculumRepository? curriculumRepository;
  final AdminTeacherRepository? teacherRepository;
  final AdminStudentRepository? studentRepository;

  const AdminAcademicStructureScreen({
    super.key,
    required this.repository,
    this.curriculumRepository,
    this.teacherRepository,
    this.studentRepository,
  });

  @override
  State<AdminAcademicStructureScreen> createState() => _AdminAcademicStructureScreenState();
}

class _AdminAcademicStructureScreenState extends State<AdminAcademicStructureScreen> {
  late final AdminTeacherRepository _teacherRepo;
  late final AdminStudentRepository _studentRepo;
  late final AdminCurriculumRepository _curriculumRepo;

  AdminAcademicStructureTab _selectedTab = AdminAcademicStructureTab.programs;

  bool _isLoading = true;
  String? _errorMessage;

  List<AdminDepartmentModel>? _departments;
  List<AdminProgramModel>? _programs;
  List<AdminAcademicYearModel>? _academicYears;
  List<AdminAcademicTermModel>? _terms;
  List<AdminCourseModel>? _courses;
  List<AdminCourseOfferingModel>? _offerings;
  List<AdminCurriculumSummaryModel>? _curricula;

  bool _showAcademicYearsSection = false;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  int? _offeringTermFilter;
  int? _offeringCourseFilter;

  String? _curriculumStatusFilter;
  int? _curriculumCourseFilter;

  @override
  void initState() {
    super.initState();
    if (widget.teacherRepository != null) {
      _teacherRepo = widget.teacherRepository!;
    } else if (widget.repository is HttpAdminAcademicStructureRepository) {
      final httpRepo = widget.repository as HttpAdminAcademicStructureRepository;
      _teacherRepo = HttpAdminTeacherRepository(
        apiClient: httpRepo.apiClient,
        tokenStorage: httpRepo.tokenStorage,
      );
    } else {
      _teacherRepo = _DefaultTeacherRepoFallback();
    }

    if (widget.studentRepository != null) {
      _studentRepo = widget.studentRepository!;
    } else if (widget.repository is HttpAdminAcademicStructureRepository) {
      final httpRepo = widget.repository as HttpAdminAcademicStructureRepository;
      _studentRepo = HttpAdminStudentRepository(
        apiClient: httpRepo.apiClient,
        tokenStorage: httpRepo.tokenStorage,
      );
    } else {
      _studentRepo = _DefaultStudentRepoFallback();
    }

    if (widget.curriculumRepository != null) {
      _curriculumRepo = widget.curriculumRepository!;
    } else if (widget.repository is AdminCurriculumRepository) {
      _curriculumRepo = widget.repository as AdminCurriculumRepository;
    } else if (widget.repository is HttpAdminAcademicStructureRepository) {
      final httpRepo = widget.repository as HttpAdminAcademicStructureRepository;
      _curriculumRepo = httpRepo;
    } else {
      _curriculumRepo = DefaultCurriculumRepoFallback();
    }

    _loadAllData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        widget.repository.getPrograms(),
        widget.repository.getAcademicYears(),
        widget.repository.getAcademicTerms(),
        widget.repository.getCourses(),
        widget.repository.getDepartments(),
        widget.repository.getCourseOfferings(),
        _curriculumRepo.getCurricula(),
      ]);

      if (!mounted) return;
      setState(() {
        _programs = results[0] as List<AdminProgramModel>;
        _academicYears = results[1] as List<AdminAcademicYearModel>;
        _terms = results[2] as List<AdminAcademicTermModel>;
        _courses = results[3] as List<AdminCourseModel>;
        _departments = results[4] as List<AdminDepartmentModel>;
        _offerings = results[5] as List<AdminCourseOfferingModel>;
        _curricula = results[6] as List<AdminCurriculumSummaryModel>;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Failed to load academic catalog: $e';
      });
    }
  }

  List<AdminProgramModel> get _filteredPrograms {
    final list = _programs ?? [];
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.trim().toLowerCase();
    return list.where((p) {
      return p.code.toLowerCase().contains(q) ||
          p.name.toLowerCase().contains(q) ||
          (p.departmentName ?? '').toLowerCase().contains(q) ||
          (p.departmentCode ?? '').toLowerCase().contains(q) ||
          p.degreeType.toLowerCase().contains(q);
    }).toList();
  }

  List<AdminAcademicTermModel> get _filteredTerms {
    final list = _terms ?? [];
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.trim().toLowerCase();
    return list.where((t) {
      return (t.programCode ?? '').toLowerCase().contains(q) ||
          (t.programName ?? '').toLowerCase().contains(q) ||
          (t.academicYearName ?? '').toLowerCase().contains(q) ||
          (t.termType ?? '').toLowerCase().contains(q) ||
          'semester ${t.semesterNumber}'.contains(q) ||
          'sem ${t.semesterNumber}'.contains(q);
    }).toList();
  }

  List<AdminCourseModel> get _filteredCourses {
    final list = _courses ?? [];
    if (_searchQuery.trim().isEmpty) return list;
    final q = _searchQuery.trim().toLowerCase();
    return list.where((c) {
      return c.code.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q) ||
          (c.departmentName ?? '').toLowerCase().contains(q) ||
          (c.departmentCode ?? '').toLowerCase().contains(q) ||
          (c.programCode ?? '').toLowerCase().contains(q) ||
          (c.programName ?? '').toLowerCase().contains(q) ||
          c.courseType.toLowerCase().contains(q);
    }).toList();
  }

  List<AdminCourseOfferingModel> get _filteredOfferings {
    var list = _offerings ?? [];
    if (_offeringTermFilter != null) {
      list = list.where((o) => o.academicTermId == _offeringTermFilter).toList();
    }
    if (_offeringCourseFilter != null) {
      list = list.where((o) => o.courseId == _offeringCourseFilter).toList();
    }
    if (_searchQuery.trim().isEmpty) return list;

    final q = _searchQuery.trim().toLowerCase();
    return list.where((o) {
      return o.courseCode.toLowerCase().contains(q) ||
          o.courseName.toLowerCase().contains(q) ||
          (o.programCode ?? '').toLowerCase().contains(q) ||
          (o.academicYearName ?? '').toLowerCase().contains(q) ||
          'sem ${o.semesterNumber}'.contains(q) ||
          'semester ${o.semesterNumber}'.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        color: AppColors.brandRed,
        onRefresh: _loadAllData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeaderCard(),
              const SizedBox(height: 12),
              _buildTabSwitch(),
              const SizedBox(height: 12),
              _buildSearchBar(),
              const SizedBox(height: 14),
              if (_isLoading)
                _buildLoadingState()
              else if (_errorMessage != null)
                _buildErrorState()
              else
                _buildCurrentTabContent(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.cardBg,
      elevation: 0,
      centerTitle: false,
      leading: IconButton(
        key: const Key('admin_academic_structure_back_button'),
        icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        onPressed: () => Navigator.of(context).pop(),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(color: AppColors.cardBorder, height: 1.0),
      ),
      title: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.brandRed,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Center(
                child: Text(
                  'MET',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 9,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Academic Structure',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                    letterSpacing: -0.2,
                  ),
                ),
                Text(
                  'Institutional Catalog',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.brandRed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    final programsCount = _programs?.length ?? 0;
    final yearsCount = _academicYears?.length ?? 0;
    final termsCount = _terms?.length ?? 0;
    final coursesCount = _courses?.length ?? 0;
    final offeringsCount = _offerings?.length ?? 0;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_tree_outlined,
                  color: AppColors.brandRed,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic Catalog',
                      style: AppTypography.cardTitle,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Programs, cohorts, courses, and active term offerings',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              PillBadge(
                key: const Key('admin_header_programs_count'),
                label: '$programsCount Programs',
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
              ),
              PillBadge(
                key: const Key('admin_header_years_count'),
                label: '$yearsCount Years',
                backgroundColor: AppColors.cardBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
              PillBadge(
                key: const Key('admin_header_terms_count'),
                label: '$termsCount Terms',
                backgroundColor: AppColors.cardBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
              PillBadge(
                key: const Key('admin_header_courses_count'),
                label: '$coursesCount Courses',
                backgroundColor: AppColors.greenLight,
                textColor: AppColors.green,
                borderColor: AppColors.greenBorder,
              ),
              PillBadge(
                key: const Key('admin_header_offerings_count'),
                label: '$offeringsCount Offerings',
                backgroundColor: AppColors.brandRedLight,
                textColor: AppColors.brandRedDark,
                borderColor: AppColors.brandRedBorder,
              ),
              PillBadge(
                key: const Key('admin_header_curricula_count'),
                label: '${_curricula?.length ?? 0} Curricula',
                backgroundColor: AppColors.cardBg,
                textColor: AppColors.textDark,
                borderColor: AppColors.cardBorder,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTabSwitch() {
    final int programsCount = _programs?.length ?? 0;
    final int termsCount = _terms?.length ?? 0;
    final int coursesCount = _courses?.length ?? 0;
    final int offeringsCount = _offerings?.length ?? 0;
    final int curriculaCount = _curricula?.length ?? 0;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTabButton(
              key: const Key('admin_academic_tab_programs'),
              label: 'Programs ($programsCount)',
              icon: Icons.school_outlined,
              tab: AdminAcademicStructureTab.programs,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              key: const Key('admin_academic_tab_terms'),
              label: 'Terms ($termsCount)',
              icon: Icons.calendar_today_outlined,
              tab: AdminAcademicStructureTab.terms,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              key: const Key('admin_academic_tab_courses'),
              label: 'Courses ($coursesCount)',
              icon: Icons.menu_book_outlined,
              tab: AdminAcademicStructureTab.courses,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              key: const Key('admin_academic_tab_offerings'),
              label: 'Offerings ($offeringsCount)',
              icon: Icons.layers_outlined,
              tab: AdminAcademicStructureTab.offerings,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildTabButton(
              key: const Key('admin_academic_tab_curricula'),
              label: 'Curricula ($curriculaCount)',
              icon: Icons.auto_stories_outlined,
              tab: AdminAcademicStructureTab.curricula,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton({
    required Key key,
    required String label,
    required IconData icon,
    required AdminAcademicStructureTab tab,
  }) {
    final bool isSelected = _selectedTab == tab;

    return GestureDetector(
      key: key,
      onTap: () {
        setState(() {
          _selectedTab = tab;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.brandRed : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 13,
              color: isSelected ? Colors.white : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.cardBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: const Key('admin_academic_search_input'),
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search catalog by code, title, or department...',
                hintStyle: TextStyle(fontSize: 13, color: AppColors.textMuted),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              style: const TextStyle(fontSize: 13, color: AppColors.textDark),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              key: const Key('admin_academic_search_clear_button'),
              onTap: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
              child: const Icon(Icons.close, size: 18, color: AppColors.textMuted),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      key: const Key('admin_academic_loading'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brandRed),
            ),
            SizedBox(height: 12),
            Text(
              'Loading academic catalog...',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      key: const Key('admin_academic_error_banner'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.redLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.redBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: AppColors.red, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Failed to load academic catalog',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.red,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _errorMessage ?? 'An unexpected error occurred.',
                  style: const TextStyle(fontSize: 12, color: AppColors.textDark),
                ),
                const SizedBox(height: 8),
                InkWell(
                  key: const Key('admin_academic_error_retry'),
                  onTap: _loadAllData,
                  child: const Text(
                    'Retry',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRed,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTabContent() {
    switch (_selectedTab) {
      case AdminAcademicStructureTab.programs:
        return _buildProgramsSection();
      case AdminAcademicStructureTab.terms:
        return _buildTermsSection();
      case AdminAcademicStructureTab.courses:
        return _buildCoursesSection();
      case AdminAcademicStructureTab.offerings:
        return _buildOfferingsSection();
      case AdminAcademicStructureTab.curricula:
        return _buildCurriculaSection();
    }
  }

  // =========================================================================
  // PROGRAMS TAB
  // =========================================================================

  Widget _buildProgramsSection() {
    final list = _filteredPrograms;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Degree Programs',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              key: const Key('admin_add_program_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'New Program',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _showCreateProgramDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          _buildEmptyState(
            key: const Key('admin_academic_empty_programs'),
            message: _searchQuery.isEmpty
                ? 'No degree programs found in the catalog.'
                : 'No programs match "$_searchQuery".',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final program = list[index];
              return AppCard(
                key: Key('admin_program_card_${program.code}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        PillBadge(
                          label: program.code,
                          backgroundColor: AppColors.brandRedLight,
                          textColor: AppColors.brandRedDark,
                          borderColor: AppColors.brandRedBorder,
                        ),
                        Row(
                          children: [
                            PillBadge(
                              label: program.degreeType,
                              backgroundColor: AppColors.cardBg,
                              textColor: AppColors.textMuted,
                              borderColor: AppColors.cardBorder,
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              key: Key('admin_edit_program_button_${program.code}'),
                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.brandRed),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: 'Edit Program',
                              onPressed: () => _showEditProgramDialog(context, program),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              key: Key('admin_delete_program_button_${program.code}'),
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: 'Delete Program',
                              onPressed: () => _confirmDeleteProgram(context, program),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      program.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.apartment_outlined, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Dept: ${program.departmentName ?? program.departmentCode ?? 'N/A'}',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.timelapse_outlined, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          '${program.totalSemesters} Semesters',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // =========================================================================
  // TERMS TAB
  // =========================================================================

  Widget _buildTermsSection() {
    final list = _filteredTerms;
    final years = _academicYears ?? [];
    final currentYear = years.where((y) => y.isCurrent).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                key: const Key('admin_add_term_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text(
                  'New Term',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                onPressed: () => _showCreateAcademicTermDialog(context),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton.icon(
              key: const Key('admin_manage_years_button'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textDark,
                side: const BorderSide(color: AppColors.cardBorder),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: Icon(
                _showAcademicYearsSection ? Icons.expand_less : Icons.calendar_month_outlined,
                size: 18,
                color: AppColors.brandRed,
              ),
              label: Text(
                'Years (${years.length})',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
              onPressed: () {
                setState(() {
                  _showAcademicYearsSection = !_showAcademicYearsSection;
                });
              },
            ),
          ],
        ),

        if (_showAcademicYearsSection) ...[
          const SizedBox(height: 12),
          _buildAcademicYearsCard(years, currentYear),
        ],

        const SizedBox(height: 14),

        if (list.isEmpty)
          _buildEmptyState(
            key: const Key('admin_academic_empty_terms'),
            message: _searchQuery.isEmpty
                ? 'No academic terms found in the catalog.'
                : 'No academic terms match "$_searchQuery".',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final term = list[index];

              return AppCard(
                key: Key('admin_term_card_${term.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: '${term.programCode ?? 'PROG'} • Sem ${term.semesterNumber ?? '?' }',
                              backgroundColor: AppColors.brandRedLight,
                              textColor: AppColors.brandRedDark,
                              borderColor: AppColors.brandRedBorder,
                            ),
                            if (term.termType != null) ...[
                              const SizedBox(width: 6),
                              PillBadge(
                                label: term.termType!,
                                backgroundColor: AppColors.cardBg,
                                textColor: AppColors.textMuted,
                                borderColor: AppColors.cardBorder,
                              ),
                            ],
                            if (term.isCurrentYear) ...[
                              const SizedBox(width: 6),
                              const PillBadge(
                                label: 'Current Year',
                                backgroundColor: AppColors.greenLight,
                                textColor: AppColors.green,
                                borderColor: AppColors.greenBorder,
                              ),
                            ],
                          ],
                        ),
                        PillBadge(
                          label: term.isActive ? 'Active' : 'Archived',
                          backgroundColor: term.isActive ? AppColors.greenLight : AppColors.canvasBg,
                          textColor: term.isActive ? AppColors.green : AppColors.textMuted,
                          borderColor: term.isActive ? AppColors.greenBorder : AppColors.cardBorder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      term.programName ?? 'Degree Program',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.date_range_outlined, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          '${term.startDate ?? 'TBD'} to ${term.endDate ?? 'TBD'}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                        const Spacer(),
                        OutlinedButton.icon(
                          key: Key('admin_term_status_toggle_${term.id}'),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: term.isActive ? AppColors.redBorder : AppColors.greenBorder),
                            foregroundColor: term.isActive ? AppColors.red : AppColors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            visualDensity: VisualDensity.compact,
                          ),
                          icon: Icon(
                            term.isActive ? Icons.archive_outlined : Icons.unarchive_outlined,
                            size: 14,
                          ),
                          label: Text(
                            term.isActive ? 'Archive Term' : 'Reactivate Term',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          ),
                          onPressed: () => _showToggleTermStatusDialog(context, term),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildAcademicYearsCard(List<AdminAcademicYearModel> years, AdminAcademicYearModel? currentYear) {
    return AppCard(
      key: const Key('admin_academic_years_manager_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.event_note_outlined, size: 18, color: AppColors.brandRed),
                  SizedBox(width: 8),
                  Text('Academic Years', style: AppTypography.cardTitle),
                ],
              ),
              ElevatedButton.icon(
                key: const Key('admin_add_academic_year_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                icon: const Icon(Icons.add, size: 14),
                label: const Text('Add Year', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                onPressed: () => _showCreateAcademicYearDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (years.isEmpty)
            const Text(
              'No academic years registered.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: years.length,
              separatorBuilder: (_, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final year = years[index];
                return Container(
                  key: Key('admin_academic_year_card_${year.id}'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: year.isCurrent ? AppColors.brandRedLight.withValues(alpha: 0.3) : AppColors.canvasBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: year.isCurrent ? AppColors.brandRedBorder : AppColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  year.name,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                                ),
                                if (year.isCurrent) ...[
                                  const SizedBox(width: 6),
                                  const PillBadge(
                                    label: 'Current Year',
                                    backgroundColor: AppColors.brandRed,
                                    textColor: Colors.white,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${year.startDate} to ${year.endDate}',
                              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      if (!year.isCurrent)
                        TextButton(
                          key: Key('admin_set_current_year_button_${year.id}'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.brandRed,
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => _confirmSetCurrentYear(context, year),
                          child: const Text('Set Current', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  // =========================================================================
  // COURSES TAB
  // =========================================================================

  Widget _buildCoursesSection() {
    final list = _filteredCourses;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Course Catalog',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              key: const Key('admin_add_course_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'New Course',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _showCreateCourseDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          _buildEmptyState(
            key: const Key('admin_academic_empty_courses'),
            message: _searchQuery.isEmpty
                ? 'No courses found in the catalog.'
                : 'No courses match "$_searchQuery".',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final course = list[index];
              final bool isLab = course.courseType.toUpperCase() == 'PRACTICAL';

              return AppCard(
                key: Key('admin_course_card_${course.code}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: course.code,
                              backgroundColor: AppColors.brandRedLight,
                              textColor: AppColors.brandRedDark,
                              borderColor: AppColors.brandRedBorder,
                            ),
                            const SizedBox(width: 6),
                            PillBadge(
                              label: course.courseType,
                              backgroundColor: isLab ? AppColors.greenLight : AppColors.cardBg,
                              textColor: isLab ? AppColors.green : AppColors.textDark,
                              borderColor: isLab ? AppColors.greenBorder : AppColors.cardBorder,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            PillBadge(
                              label: '${course.credits} Credits',
                              backgroundColor: AppColors.cardBg,
                              textColor: AppColors.textDark,
                              borderColor: AppColors.cardBorder,
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              key: Key('admin_edit_course_button_${course.code}'),
                              icon: const Icon(Icons.edit_outlined, size: 18, color: AppColors.brandRed),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: 'Edit Course',
                              onPressed: () => _showEditCourseDialog(context, course),
                            ),
                            const SizedBox(width: 6),
                            IconButton(
                              key: Key('admin_delete_course_button_${course.code}'),
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              tooltip: 'Delete Course',
                              onPressed: () => _confirmDeleteCourse(context, course),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      course.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.school_outlined, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Text(
                          course.programCode ?? 'Program',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.apartment_outlined, size: 14, color: AppColors.textMuted),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            course.departmentName ?? course.departmentCode ?? 'Department',
                            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // =========================================================================
  // COURSE OFFERINGS TAB
  // =========================================================================

  Widget _buildOfferingsSection() {
    final list = _filteredOfferings;
    final terms = _terms ?? [];
    final courses = _courses ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Cohort Offerings',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              key: const Key('admin_add_offering_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'New Offering',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _showCreateOfferingDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Filter Bar for Offerings
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.filter_list, size: 16, color: AppColors.textMuted),
                  SizedBox(width: 6),
                  Text('Filter Offerings', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      key: const Key('admin_offerings_term_filter_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Term',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      initialValue: _offeringTermFilter,
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('All Terms', overflow: TextOverflow.ellipsis)),
                        ...terms.map((t) => DropdownMenuItem<int?>(
                              value: t.id,
                              child: Text(t.displayName, overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _offeringTermFilter = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      key: const Key('admin_offerings_course_filter_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Course',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      initialValue: _offeringCourseFilter,
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('All Courses', overflow: TextOverflow.ellipsis)),
                        ...courses.map((c) => DropdownMenuItem<int?>(
                              value: c.id,
                              child: Text('${c.code} (${c.name})', overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _offeringCourseFilter = val;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        if (list.isEmpty)
          _buildEmptyState(
            key: const Key('admin_academic_empty_offerings'),
            message: _searchQuery.isEmpty && _offeringTermFilter == null && _offeringCourseFilter == null
                ? 'No course offerings registered yet.'
                : 'No course offerings match the active filters.',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final offering = list[index];

              return AppCard(
                key: Key('admin_offering_card_${offering.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: offering.courseCode,
                              backgroundColor: AppColors.brandRedLight,
                              textColor: AppColors.brandRedDark,
                              borderColor: AppColors.brandRedBorder,
                            ),
                            const SizedBox(width: 6),
                            PillBadge(
                              label: offering.courseType,
                              backgroundColor: AppColors.cardBg,
                              textColor: AppColors.textDark,
                              borderColor: AppColors.cardBorder,
                            ),
                            const SizedBox(width: 6),
                            PillBadge(
                              label: '${offering.credits} Cr',
                              backgroundColor: AppColors.greenLight,
                              textColor: AppColors.green,
                              borderColor: AppColors.greenBorder,
                            ),
                          ],
                        ),
                        IconButton(
                          key: Key('admin_delete_offering_button_${offering.id}'),
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Delete Offering',
                          onPressed: () => _confirmDeleteOffering(context, offering),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      offering.courseName,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.canvasBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${offering.programCode ?? 'Prog'} • Sem ${offering.semesterNumber ?? '?' } (${offering.academicYearName ?? ''})',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textDark),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          PillBadge(
                            label: offering.isTermActive ? 'Term Active' : 'Term Archived',
                            backgroundColor: offering.isTermActive ? AppColors.greenLight : AppColors.cardBg,
                            textColor: offering.isTermActive ? AppColors.green : AppColors.textMuted,
                            borderColor: offering.isTermActive ? AppColors.greenBorder : AppColors.cardBorder,
                          ),
                          const SizedBox(width: 6),
                          PillBadge(
                            key: Key('admin_offering_enrolled_badge_${offering.id}'),
                            label: offering.enrolledCount == 1 ? '1 ENROLLED' : '${offering.enrolledCount} ENROLLED',
                            backgroundColor: offering.enrolledCount > 0 ? AppColors.brandRedLight : AppColors.canvasBg,
                            textColor: offering.enrolledCount > 0 ? AppColors.brandRedDark : AppColors.textMuted,
                            borderColor: offering.enrolledCount > 0 ? AppColors.brandRedBorder : AppColors.cardBorder,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Official Curriculum Section
                    Container(
                      key: Key('admin_offering_curriculum_section_${offering.id}'),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: offering.curriculumId != null ? AppColors.greenLight : AppColors.cardBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: offering.curriculumId != null ? AppColors.greenBorder : AppColors.cardBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 16,
                            color: offering.curriculumId != null ? AppColors.green : AppColors.textMuted,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Official Curriculum',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: offering.curriculumId != null ? AppColors.green : AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    PillBadge(
                                      key: Key('admin_offering_curriculum_badge_${offering.id}'),
                                      label: offering.curriculumId != null ? 'BOUND' : 'UNBOUND',
                                      backgroundColor: offering.curriculumId != null ? AppColors.cardBg : AppColors.amberLight,
                                      textColor: offering.curriculumId != null ? AppColors.green : AppColors.amber,
                                      borderColor: offering.curriculumId != null ? AppColors.greenBorder : AppColors.amberBorder,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  offering.curriculumTitle != null
                                      ? offering.curriculumTitle!
                                      : (offering.curriculumId != null
                                          ? 'Curriculum #${offering.curriculumId}'
                                          : 'No official curriculum bound'),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: offering.curriculumId != null ? AppColors.textDark : AppColors.textMuted,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            key: Key('admin_offering_bind_curriculum_button_${offering.id}'),
                            style: OutlinedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              side: BorderSide(
                                color: offering.curriculumId != null ? AppColors.green : AppColors.brandRed,
                              ),
                              foregroundColor: offering.curriculumId != null ? AppColors.green : AppColors.brandRed,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            onPressed: () => _showBindCurriculumDialog(context, offering),
                            child: Text(
                              offering.curriculumId != null ? 'Change' : 'Bind Curriculum',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.person_pin_outlined, size: 16, color: AppColors.textDark),
                            const SizedBox(width: 6),
                            Text(
                              'Assigned Faculty (${offering.assignedTeachers.length})',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          key: Key('admin_assign_teacher_button_${offering.id}'),
                          icon: const Icon(Icons.person_add_alt_1_outlined, size: 15),
                          label: const Text('Assign Faculty', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.brandRed,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            visualDensity: VisualDensity.compact,
                          ),
                          onPressed: () => _showAssignTeacherDialog(context, offering),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (offering.assignedTeachers.isEmpty)
                      Container(
                        key: Key('admin_offering_no_teachers_${offering.id}'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.canvasBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Text(
                          'No faculty assigned to this offering yet. Assign a teacher to permit lecture creation and attendance.',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                        ),
                      )
                    else
                      Column(
                        children: offering.assignedTeachers.map((teacher) {
                          final String teacherDisplayName = teacher.teacherFullName ??
                              ('${teacher.teacherFirstName ?? ''} ${teacher.teacherLastName ?? ''}').trim();
                          final String displayInitial = teacherDisplayName.isNotEmpty
                              ? teacherDisplayName[0].toUpperCase()
                              : 'T';

                          return Container(
                            key: Key('admin_offering_teacher_item_${offering.id}_${teacher.teacherProfileId}'),
                            margin: const EdgeInsets.only(top: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: teacher.isPrimary ? AppColors.brandRedLight : AppColors.cardBorder,
                                  child: Text(
                                    displayInitial,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: teacher.isPrimary ? AppColors.brandRedDark : AppColors.textDark,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              teacherDisplayName.isNotEmpty ? teacherDisplayName : 'Faculty Instructor',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textDark,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          if (teacher.isPrimary)
                                            PillBadge(
                                              key: Key('admin_teacher_primary_badge_${offering.id}_${teacher.teacherProfileId}'),
                                              label: 'PRIMARY',
                                              backgroundColor: AppColors.brandRedLight,
                                              textColor: AppColors.brandRedDark,
                                              borderColor: AppColors.brandRedBorder,
                                            )
                                          else
                                            PillBadge(
                                              key: Key('admin_teacher_coteacher_badge_${offering.id}_${teacher.teacherProfileId}'),
                                              label: 'CO-TEACHER',
                                              backgroundColor: AppColors.canvasBg,
                                              textColor: AppColors.textMuted,
                                              borderColor: AppColors.cardBorder,
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'EMP: ${teacher.teacherEmployeeId ?? 'N/A'} • Dept: ${teacher.departmentCode ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  key: Key('admin_teacher_offering_menu_${offering.id}_${teacher.teacherProfileId}'),
                                  icon: const Icon(Icons.more_vert, size: 18, color: AppColors.textMuted),
                                  onSelected: (action) {
                                    if (action == 'make_primary') {
                                      _updatePrimaryStatus(offering, teacher, true);
                                    } else if (action == 'replace') {
                                      _showReplaceTeacherDialog(context, offering, teacher);
                                    } else if (action == 'remove') {
                                      _confirmRemoveTeacherAssignment(context, offering, teacher);
                                    }
                                  },
                                  itemBuilder: (ctx) => [
                                    if (!teacher.isPrimary)
                                      PopupMenuItem(
                                        key: Key('admin_teacher_action_make_primary_${offering.id}_${teacher.teacherProfileId}'),
                                        value: 'make_primary',
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        child: const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.star_outline, size: 16, color: AppColors.brandRed),
                                            SizedBox(width: 8),
                                            Flexible(
                                              child: Text('Set as Primary', overflow: TextOverflow.ellipsis),
                                            ),
                                          ],
                                        ),
                                      ),
                                    PopupMenuItem(
                                      key: Key('admin_teacher_action_replace_${offering.id}_${teacher.teacherProfileId}'),
                                      value: 'replace',
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.swap_horiz, size: 16, color: AppColors.textDark),
                                          SizedBox(width: 8),
                                          Flexible(
                                            child: Text('Replace Faculty', overflow: TextOverflow.ellipsis),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      key: Key('admin_teacher_action_remove_${offering.id}_${teacher.teacherProfileId}'),
                                      value: 'remove',
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.delete_outline, size: 16, color: AppColors.red),
                                          SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              'Remove Assignment',
                                              style: TextStyle(color: AppColors.red),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    const SizedBox(height: 12),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.school_outlined, size: 16, color: AppColors.textDark),
                            const SizedBox(width: 6),
                            Text(
                              'Student Enrollments (${offering.enrolledCount})',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (offering.enrolledCount > 0)
                              TextButton.icon(
                                key: Key('admin_view_enrollments_button_${offering.id}'),
                                icon: const Icon(Icons.list_alt, size: 15),
                                label: const Text('View All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.textDark,
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => _showManageEnrollmentsSheet(context, offering),
                              ),
                            TextButton.icon(
                              key: Key('admin_enroll_student_button_${offering.id}'),
                              icon: const Icon(Icons.person_add_outlined, size: 15),
                              label: const Text('Enroll Student', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.brandRed,
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                visualDensity: VisualDensity.compact,
                              ),
                              onPressed: () => _showEnrollStudentDialog(context, offering),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (offering.enrolledCount == 0)
                      Container(
                        key: Key('admin_offering_no_enrollments_${offering.id}'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.canvasBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: const Text(
                          'No students enrolled in this course offering yet.',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                        ),
                      )
                    else
                      Container(
                        key: Key('admin_offering_has_enrollments_${offering.id}'),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${offering.enrolledCount} active student${offering.enrolledCount == 1 ? '' : 's'} enrolled',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textDark),
                            ),
                            InkWell(
                              key: Key('admin_manage_enrollments_link_${offering.id}'),
                              onTap: () => _showManageEnrollmentsSheet(context, offering),
                              child: const Text(
                                'Manage Roster →',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.brandRed),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  // =========================================================================
  // CURRICULA TAB
  // =========================================================================

  List<AdminCurriculumSummaryModel> get _filteredCurricula {
    var list = _curricula ?? [];
    if (_curriculumStatusFilter != null && _curriculumStatusFilter!.isNotEmpty) {
      list = list.where((c) => c.status.toUpperCase() == _curriculumStatusFilter!.toUpperCase()).toList();
    }
    if (_curriculumCourseFilter != null) {
      list = list.where((c) => c.courseId == _curriculumCourseFilter).toList();
    }
    if (_searchQuery.trim().isEmpty) return list;

    final q = _searchQuery.trim().toLowerCase();
    return list.where((c) {
      return c.courseCode.toLowerCase().contains(q) ||
          c.courseName.toLowerCase().contains(q) ||
          c.title.toLowerCase().contains(q) ||
          c.schemeVersion.toLowerCase().contains(q) ||
          (c.departmentCode ?? '').toLowerCase().contains(q) ||
          'sem ${c.semesterNumber}'.contains(q);
    }).toList();
  }

  Widget _buildCurriculaSection() {
    final list = _filteredCurricula;
    final courses = _courses ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Course Curricula',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
            ),
            ElevatedButton.icon(
              key: const Key('admin_add_curriculum_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text(
                'New Curriculum',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _showCreateCurriculumDialog(context),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Filter Bar for Curricula
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.filter_list, size: 16, color: AppColors.textMuted),
                  SizedBox(width: 6),
                  Text(
                    'Filter Curricula',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String?>(
                      key: const Key('admin_curricula_status_filter_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Status',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      initialValue: _curriculumStatusFilter,
                      items: const [
                        DropdownMenuItem<String?>(value: null, child: Text('All Statuses')),
                        DropdownMenuItem<String?>(value: 'DRAFT', child: Text('Draft')),
                        DropdownMenuItem<String?>(value: 'PUBLISHED', child: Text('Published')),
                        DropdownMenuItem<String?>(value: 'ARCHIVED', child: Text('Archived')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _curriculumStatusFilter = val;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int?>(
                      key: const Key('admin_curricula_course_filter_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Filter by Course',
                        border: OutlineInputBorder(),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      initialValue: _curriculumCourseFilter,
                      items: [
                        const DropdownMenuItem<int?>(value: null, child: Text('All Courses', overflow: TextOverflow.ellipsis)),
                        ...courses.map((c) => DropdownMenuItem<int?>(
                              value: c.id,
                              child: Text('${c.code} (${c.name})', overflow: TextOverflow.ellipsis),
                            )),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _curriculumCourseFilter = val;
                        });
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        if (list.isEmpty)
          _buildEmptyState(
            key: const Key('admin_academic_empty_curricula'),
            message: _searchQuery.isEmpty && _curriculumStatusFilter == null && _curriculumCourseFilter == null
                ? 'No official course curricula registered yet.'
                : 'No course curricula match the active filters.',
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: list.length,
            separatorBuilder: (_, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final cur = list[index];

              Color badgeBg;
              Color badgeText;
              Color badgeBorder;

              if (cur.isPublished) {
                badgeBg = AppColors.greenLight;
                badgeText = AppColors.green;
                badgeBorder = AppColors.greenBorder;
              } else if (cur.isDraft) {
                badgeBg = AppColors.amberLight;
                badgeText = AppColors.amber;
                badgeBorder = AppColors.amberBorder;
              } else {
                badgeBg = AppColors.cardBg;
                badgeText = AppColors.textMuted;
                badgeBorder = AppColors.cardBorder;
              }

              return AppCard(
                key: Key('admin_curriculum_card_${cur.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: cur.courseCode,
                              backgroundColor: AppColors.brandRedLight,
                              textColor: AppColors.brandRedDark,
                              borderColor: AppColors.brandRedBorder,
                            ),
                            const SizedBox(width: 6),
                            PillBadge(
                              label: 'Sem ${cur.semesterNumber ?? '?' }',
                              backgroundColor: AppColors.cardBg,
                              textColor: AppColors.textDark,
                              borderColor: AppColors.cardBorder,
                            ),
                            const SizedBox(width: 6),
                            PillBadge(
                              key: Key('admin_curriculum_status_badge_${cur.id}'),
                              label: cur.status,
                              backgroundColor: badgeBg,
                              textColor: badgeText,
                              borderColor: badgeBorder,
                            ),
                          ],
                        ),
                        if (cur.isDraft)
                          IconButton(
                            key: Key('admin_delete_curriculum_button_${cur.id}'),
                            icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            tooltip: 'Delete Draft Curriculum',
                            onPressed: () => _confirmDeleteCurriculum(context, cur),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cur.title,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      cur.courseName,
                      style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        PillBadge(
                          label: 'Scheme: ${cur.schemeVersion}',
                          backgroundColor: AppColors.canvasBg,
                          textColor: AppColors.textDark,
                          borderColor: AppColors.cardBorder,
                        ),
                        PillBadge(
                          label: 'Rev ${cur.revisionNumber}',
                          backgroundColor: AppColors.canvasBg,
                          textColor: AppColors.textDark,
                          borderColor: AppColors.cardBorder,
                        ),
                        if (cur.totalPlannedLectures != null)
                          PillBadge(
                            label: '${cur.totalPlannedLectures} Lecture Hrs',
                            backgroundColor: AppColors.canvasBg,
                            textColor: AppColors.brandRedDark,
                            borderColor: AppColors.brandRedBorder,
                          ),
                        PillBadge(
                          label: '${cur.unitCount} Units • ${cur.topicCount} Topics',
                          backgroundColor: AppColors.canvasBg,
                          textColor: AppColors.textDark,
                          borderColor: AppColors.cardBorder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppColors.cardBorder),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (cur.publishedAt != null)
                          Text(
                            'Published ${cur.publishedAt!.toLocal().toString().split(' ')[0]}',
                            style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textMuted),
                          )
                        else
                          const Text(
                            'Draft (Not visible to students)',
                            style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.amber),
                          ),
                        ElevatedButton.icon(
                          key: Key('admin_curriculum_manage_button_${cur.id}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.brandRed,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            visualDensity: VisualDensity.compact,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          icon: const Icon(Icons.tune, size: 14),
                          label: const Text('Manage Curriculum', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                          onPressed: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => AdminCurriculumDetailScreen(
                                  curriculumId: cur.id,
                                  repository: _curriculumRepo,
                                ),
                              ),
                            );
                            _loadAllData();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildEmptyState({required Key key, required String message}) {
    return Container(
      key: key,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.layers_clear_outlined, size: 36, color: AppColors.textMuted),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // DIALOGS: PROGRAMS (CREATE, EDIT, DELETE)
  // =========================================================================

  void _showCreateProgramDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();

    final departments = _departments ?? [];
    int? selectedDepartmentId = departments.isNotEmpty ? departments.first.id : null;
    String selectedDegreeType = 'UNDERGRADUATE';
    int totalSemesters = 6;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('New Degree Program', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('create_program_code_input'),
                      controller: codeController,
                      decoration: const InputDecoration(
                        labelText: 'Program Code (e.g. BCA, MCA) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Program code is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_program_name_input'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Program Name *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Program name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_program_department_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Department *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDepartmentId,
                      items: departments.map((d) {
                        return DropdownMenuItem<int>(
                          value: d.id,
                          child: Text('${d.code} - ${d.name}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDepartmentId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const Key('create_program_degree_type_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Degree Type *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDegreeType,
                      items: const [
                        DropdownMenuItem(value: 'UNDERGRADUATE', child: Text('UNDERGRADUATE')),
                        DropdownMenuItem(value: 'POSTGRADUATE', child: Text('POSTGRADUATE')),
                        DropdownMenuItem(value: 'DIPLOMA', child: Text('DIPLOMA')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDegreeType = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_program_semesters_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Total Semesters *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: totalSemesters,
                      items: List.generate(12, (i) => i + 1).map((s) {
                        return DropdownMenuItem(value: s, child: Text('$s Semesters'));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            totalSemesters = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('create_program_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('create_program_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate() || selectedDepartmentId == null) return;
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = CreateProgramRequest(
                            code: codeController.text.trim(),
                            name: nameController.text.trim(),
                            departmentId: selectedDepartmentId!,
                            degreeType: selectedDegreeType,
                            totalSemesters: totalSemesters,
                          );
                          await widget.repository.createProgram(req);
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Degree program created successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Create Program'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditProgramDialog(BuildContext context, AdminProgramModel program) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: program.name);

    final departments = _departments ?? [];
    int? selectedDepartmentId = program.departmentId ?? (departments.isNotEmpty ? departments.first.id : null);
    String selectedDegreeType = program.degreeType;
    int totalSemesters = program.totalSemesters;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text('Edit Program: ${program.code}', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('edit_program_name_input'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Program Name *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Program name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('edit_program_department_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Department *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDepartmentId,
                      items: departments.map((d) {
                        return DropdownMenuItem<int>(
                          value: d.id,
                          child: Text('${d.code} - ${d.name}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDepartmentId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const Key('edit_program_degree_type_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Degree Type *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDegreeType,
                      items: const [
                        DropdownMenuItem(value: 'UNDERGRADUATE', child: Text('UNDERGRADUATE')),
                        DropdownMenuItem(value: 'POSTGRADUATE', child: Text('POSTGRADUATE')),
                        DropdownMenuItem(value: 'DIPLOMA', child: Text('DIPLOMA')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDegreeType = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('edit_program_semesters_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Total Semesters *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: totalSemesters,
                      items: List.generate(12, (i) => i + 1).map((s) {
                        return DropdownMenuItem(value: s, child: Text('$s Semesters'));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            totalSemesters = val;
                          });
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('edit_program_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('edit_program_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate() || selectedDepartmentId == null) return;
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = UpdateProgramRequest(
                            name: nameController.text.trim(),
                            departmentId: selectedDepartmentId!,
                            degreeType: selectedDegreeType,
                            totalSemesters: totalSemesters,
                          );
                          await widget.repository.updateProgram(
                            programId: program.id,
                            request: req,
                          );
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(content: Text('Program "${program.code}" updated successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteProgram(BuildContext context, AdminProgramModel program) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Program: ${program.code}', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to delete program "${program.code} - ${program.name}"?\n\n'
          'Deletion is strictly prohibited if any students, courses, or academic terms reference this program.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_delete_program_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_delete_program_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();

              try {
                await widget.repository.deleteProgram(program.id);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Program "${program.code}" deleted successfully.')),
                );
                _loadAllData();
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Cannot delete program: $e'), backgroundColor: AppColors.red),
                );
              }
            },
            child: const Text('Delete Program'),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // DIALOGS: COURSES (CREATE, EDIT, DELETE)
  // =========================================================================

  void _showCreateCourseDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final creditsController = TextEditingController(text: '4');

    final departments = _departments ?? [];
    final programs = _programs ?? [];

    int? selectedDepartmentId = departments.isNotEmpty ? departments.first.id : null;
    int? selectedProgramId = programs.isNotEmpty ? programs.first.id : null;
    String selectedCourseType = 'THEORY';

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('New Academic Course', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('create_course_code_input'),
                      controller: codeController,
                      decoration: const InputDecoration(
                        labelText: 'Course Code (e.g. BCA-501) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Course code is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_course_name_input'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Course Name *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Course name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_course_program_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Degree Program *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedProgramId,
                      items: programs.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text('${p.code} (${p.name})', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedProgramId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_course_department_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Department *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDepartmentId,
                      items: departments.map((d) {
                        return DropdownMenuItem<int>(
                          value: d.id,
                          child: Text('${d.code} - ${d.name}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDepartmentId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const Key('create_course_type_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Course Type *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedCourseType,
                      items: const [
                        DropdownMenuItem(value: 'THEORY', child: Text('THEORY')),
                        DropdownMenuItem(value: 'PRACTICAL', child: Text('PRACTICAL')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCourseType = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_course_credits_input'),
                      controller: creditsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Credits (0 - 30) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) {
                        final parsed = int.tryParse(val ?? '');
                        if (parsed == null || parsed < 0) return 'Credits must be >= 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('create_course_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('create_course_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate() ||
                            selectedDepartmentId == null ||
                            selectedProgramId == null) {
                          return;
                        }
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = CreateCourseRequest(
                            code: codeController.text.trim(),
                            name: nameController.text.trim(),
                            departmentId: selectedDepartmentId!,
                            programId: selectedProgramId!,
                            courseType: selectedCourseType,
                            credits: int.parse(creditsController.text.trim()),
                          );
                          await widget.repository.createCourse(req);
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Course created successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Create Course'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, AdminCourseModel course) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: course.name);
    final creditsController = TextEditingController(text: course.credits.toString());

    final departments = _departments ?? [];
    final programs = _programs ?? [];

    int? selectedDepartmentId = course.departmentId ?? (departments.isNotEmpty ? departments.first.id : null);
    int? selectedProgramId = course.programId ?? (programs.isNotEmpty ? programs.first.id : null);
    String selectedCourseType = course.courseType;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text('Edit Course: ${course.code}', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('edit_course_name_input'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Course Name *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Course name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('edit_course_program_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Degree Program *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedProgramId,
                      items: programs.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text('${p.code} (${p.name})', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedProgramId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('edit_course_department_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Department *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedDepartmentId,
                      items: departments.map((d) {
                        return DropdownMenuItem<int>(
                          value: d.id,
                          child: Text('${d.code} - ${d.name}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDepartmentId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      key: const Key('edit_course_type_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Course Type *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedCourseType,
                      items: const [
                        DropdownMenuItem(value: 'THEORY', child: Text('THEORY')),
                        DropdownMenuItem(value: 'PRACTICAL', child: Text('PRACTICAL')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCourseType = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('edit_course_credits_input'),
                      controller: creditsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Credits (0 - 30) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) {
                        final parsed = int.tryParse(val ?? '');
                        if (parsed == null || parsed < 0) return 'Credits must be >= 0';
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('edit_course_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('edit_course_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate() ||
                            selectedDepartmentId == null ||
                            selectedProgramId == null) {
                          return;
                        }
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = UpdateCourseRequest(
                            name: nameController.text.trim(),
                            departmentId: selectedDepartmentId!,
                            programId: selectedProgramId!,
                            courseType: selectedCourseType,
                            credits: int.parse(creditsController.text.trim()),
                          );
                          await widget.repository.updateCourse(
                            courseId: course.id,
                            request: req,
                          );
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(content: Text('Course "${course.code}" updated successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteCourse(BuildContext context, AdminCourseModel course) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete Course: ${course.code}', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to delete course "${course.code} - ${course.name}"?\n\n'
          'Deletion is strictly prohibited if course offerings exist for this course in any academic term.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_delete_course_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_delete_course_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();

              try {
                await widget.repository.deleteCourse(course.id);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Course "${course.code}" deleted successfully.')),
                );
                _loadAllData();
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Cannot delete course: $e'), backgroundColor: AppColors.red),
                );
              }
            },
            child: const Text('Delete Course'),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // DIALOGS: OFFERINGS (CREATE, DELETE)
  // =========================================================================

  void _showCreateOfferingDialog(BuildContext context) {
    final activeTerms = (_terms ?? []).where((t) => t.isActive).toList();
    final allCourses = _courses ?? [];

    int? selectedTermId = activeTerms.isNotEmpty ? activeTerms.first.id : null;
    int? selectedCourseId;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          // Resolve compatible courses: course program must match term program
          final selectedTerm = activeTerms.where((t) => t.id == selectedTermId).firstOrNull;
          final compatibleCourses = selectedTerm != null && selectedTerm.programId != null
              ? allCourses.where((c) => c.programId == selectedTerm.programId).toList()
              : allCourses;

          if (selectedCourseId != null && !compatibleCourses.any((c) => c.id == selectedCourseId)) {
            selectedCourseId = null;
          }
          if (selectedCourseId == null && compatibleCourses.isNotEmpty) {
            selectedCourseId = compatibleCourses.first.id;
          }

          return AlertDialog(
            title: const Text('New Course Offering', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (dialogError != null) ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.redBorder),
                      ),
                      child: Text(
                        dialogError!,
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (activeTerms.isEmpty)
                    const Text(
                      'No active academic terms available. Activate or create a term before offering courses.',
                      style: TextStyle(fontSize: 12, color: AppColors.red),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      key: const Key('create_offering_term_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Target Academic Term *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedTermId,
                      items: activeTerms.map((t) {
                        return DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(
                            '${t.displayName} (${t.academicYearName ?? ''})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedTermId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_offering_course_dropdown'),
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Course to Offer *',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        helperText: selectedTerm != null
                            ? 'Showing courses for ${selectedTerm.programCode ?? 'program'}'
                            : null,
                      ),
                      initialValue: selectedCourseId,
                      items: compatibleCourses.map((c) {
                        return DropdownMenuItem<int>(
                          value: c.id,
                          child: Text(
                            '${c.code} - ${c.name} (${c.credits} Cr)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCourseId = val;
                          });
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                key: const Key('create_offering_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('create_offering_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: (isSubmitting || selectedTermId == null || selectedCourseId == null)
                    ? null
                    : () async {
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = CreateCourseOfferingRequest(
                            courseId: selectedCourseId!,
                            academicTermId: selectedTermId!,
                          );
                          await widget.repository.createCourseOffering(req);
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Course offering created successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Create Offering'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeleteOffering(BuildContext context, AdminCourseOfferingModel offering) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Course Offering', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to delete the offering for "${offering.courseCode} - ${offering.courseName}"?\n\n'
          'Deletion is strictly prohibited if any students are enrolled, lecture sessions are scheduled, or teachers are assigned.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_delete_offering_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_delete_offering_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();

              try {
                await widget.repository.deleteCourseOffering(offering.id);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Course offering for "${offering.courseCode}" deleted successfully.')),
                );
                _loadAllData();
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Cannot delete course offering: $e'), backgroundColor: AppColors.red),
                );
              }
            },
            child: const Text('Delete Offering'),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // DIALOGS: CURRICULA & OFFERING CURRICULUM BINDING
  // =========================================================================

  Future<void> _showCreateCurriculumDialog(BuildContext context) async {
    final courses = _courses ?? [];
    final terms = _terms ?? [];
    if (courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No courses available. Please register a course first.')),
      );
      return;
    }

    int selectedCourseId = courses.first.id;
    int? selectedSemesterId;
    if (terms.isNotEmpty && terms.first.semesterId != null) {
      selectedSemesterId = terms.first.semesterId;
    }

    final schemeController = TextEditingController(text: '2026-v1');
    final titleController = TextEditingController();
    final overviewController = TextEditingController();

    // Map unique semester number -> semesterId from terms
    final Map<int, int> semesterMap = {};
    for (final t in terms) {
      if (t.semesterNumber != null && t.semesterId != null) {
        semesterMap[t.semesterNumber!] = t.semesterId!;
      }
    }
    // If no terms exist, provide fallback 1..8 with id = number
    if (semesterMap.isEmpty) {
      for (int i = 1; i <= 8; i++) {
        semesterMap[i] = i;
      }
    }

    selectedSemesterId ??= semesterMap.values.first;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) {
          final course = courses.firstWhere((c) => c.id == selectedCourseId, orElse: () => courses.first);
          if (titleController.text.isEmpty) {
            titleController.text = '${course.name} Official Syllabus';
          }

          return AlertDialog(
            backgroundColor: AppColors.cardBg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            title: const Text(
              'Create Draft Curriculum',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
            ),
            content: SizedBox(
              width: 440,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        key: const Key('admin_curriculum_dialog_course_dropdown'),
                        initialValue: selectedCourseId,
                        decoration: const InputDecoration(
                          labelText: 'Select Course *',
                          border: OutlineInputBorder(),
                        ),
                        isExpanded: true,
                        items: courses.map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Text('${c.code} - ${c.name}', overflow: TextOverflow.ellipsis),
                        )).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedCourseId = val;
                              final c = courses.firstWhere((item) => item.id == val);
                              titleController.text = '${c.name} Official Syllabus';
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        key: const Key('admin_curriculum_dialog_semester_dropdown'),
                        initialValue: selectedSemesterId,
                        decoration: const InputDecoration(
                          labelText: 'Semester *',
                          border: OutlineInputBorder(),
                        ),
                        isExpanded: true,
                        items: semesterMap.entries.map((e) => DropdownMenuItem(
                          value: e.value,
                          child: Text('Semester ${e.key}'),
                        )).toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedSemesterId = val;
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('admin_curriculum_dialog_scheme_input'),
                        controller: schemeController,
                        decoration: const InputDecoration(
                          labelText: 'Scheme Version (e.g. 2026-v1) *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Scheme version is required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('admin_curriculum_dialog_title_input'),
                        controller: titleController,
                        decoration: const InputDecoration(
                          labelText: 'Curriculum Title *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Title cannot be blank' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        key: const Key('admin_curriculum_dialog_overview_input'),
                        controller: overviewController,
                        decoration: const InputDecoration(
                          labelText: 'Syllabus Overview / Course Description *',
                          hintText: 'Detailed course scope, prerequisites, objectives, and evaluation outline',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Syllabus overview is required' : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('admin_curriculum_dialog_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    try {
                      final created = await _curriculumRepo.createCurriculum(
                        CreateCurriculumRequest(
                          courseId: selectedCourseId,
                          semesterId: selectedSemesterId!,
                          schemeVersion: schemeController.text.trim(),
                          title: titleController.text.trim(),
                          syllabusOverview: overviewController.text.trim(),
                        ),
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop();
                      _loadAllData();
                      if (context.mounted) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AdminCurriculumDetailScreen(
                              curriculumId: created.id,
                              repository: _curriculumRepo,
                            ),
                          ),
                        );
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(content: Text('Failed to create curriculum: $e'), backgroundColor: AppColors.red),
                        );
                      }
                    }
                  }
                },
                child: const Text('Create Draft'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _showBindCurriculumDialog(BuildContext context, AdminCourseOfferingModel offering) async {
    showDialog(
      context: context,
      builder: (dialogCtx) => FutureBuilder<List<AdminCurriculumSummaryModel>>(
        future: _curriculumRepo.getCurricula(courseId: offering.courseId, status: 'PUBLISHED'),
        builder: (ctx, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const AlertDialog(
              backgroundColor: AppColors.cardBg,
              content: SizedBox(
                height: 80,
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.brandRed),
                ),
              ),
            );
          }

          if (snapshot.hasError) {
            return AlertDialog(
              backgroundColor: AppColors.cardBg,
              title: const Text('Error Loading Curricula'),
              content: Text('Failed to load published curricula: ${snapshot.error}'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Close'),
                ),
              ],
            );
          }

          final allPublished = snapshot.data ?? [];
          final matching = allPublished.where((c) {
            if (offering.semesterNumber != null && c.semesterNumber != null) {
              return c.semesterNumber == offering.semesterNumber;
            }
            return true;
          }).toList();

          if (matching.isEmpty) {
            return AlertDialog(
              key: const Key('admin_bind_curriculum_empty_dialog'),
              backgroundColor: AppColors.cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              title: const Text(
                'No Published Curricula Found',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
              ),
              content: Text(
                'There are no PUBLISHED curricula for ${offering.courseCode} matching Semester ${offering.semesterNumber ?? '?' }.\n\n'
                'To bind a curriculum, navigate to the Curricula tab, create or edit a draft, validate it, and publish it first.',
                style: const TextStyle(fontSize: 13, color: AppColors.textDark, height: 1.4),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Close', style: TextStyle(color: AppColors.brandRed, fontWeight: FontWeight.w700)),
                ),
              ],
            );
          }

          int selectedCurriculumId = matching.first.id;

          return StatefulBuilder(
            builder: (innerCtx, setInnerState) {
              return AlertDialog(
                key: const Key('admin_bind_curriculum_dialog'),
                backgroundColor: AppColors.cardBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                title: Text(
                  'Bind Curriculum to ${offering.courseCode}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textDark),
                ),
                content: SizedBox(
                  width: 440,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select an authoritative published curriculum to bind to this course offering (Semester ${offering.semesterNumber ?? ''}):',
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 12),
                      ...matching.map((c) {
                        final isSelected = selectedCurriculumId == c.id;
                        return InkWell(
                          key: Key('admin_bind_curriculum_option_${c.id}'),
                          onTap: () {
                            setInnerState(() {
                              selectedCurriculumId = c.id;
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.brandRedLight : AppColors.canvasBg,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? AppColors.brandRed : AppColors.cardBorder,
                                width: isSelected ? 1.5 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                  color: isSelected ? AppColors.brandRed : AppColors.textMuted,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        c.title,
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected ? AppColors.brandRedDark : AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Scheme: ${c.schemeVersion} • Rev ${c.revisionNumber} • ${c.unitCount} units • ${c.totalPlannedLectures ?? 0} hrs',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
                  ),
                  ElevatedButton(
                    key: const Key('admin_bind_curriculum_confirm_button'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.brandRed,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      try {
                        await _curriculumRepo.bindCurriculumToOffering(
                          offeringId: offering.id,
                          curriculumId: selectedCurriculumId,
                        );
                        if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                        _loadAllData();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Curriculum bound successfully.'),
                              backgroundColor: AppColors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (dialogCtx.mounted) {
                          ScaffoldMessenger.of(dialogCtx).showSnackBar(
                            SnackBar(content: Text('Failed to bind curriculum: $e'), backgroundColor: AppColors.red),
                          );
                        }
                      }
                    },
                    child: const Text('Bind Curriculum'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteCurriculum(BuildContext context, AdminCurriculumSummaryModel cur) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text('Delete Draft Curriculum for ${cur.courseCode}?'),
        content: Text('Are you sure you want to delete "${cur.title}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: Key('admin_delete_curriculum_confirm_button_${cur.id}'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Draft'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _curriculumRepo.deleteCurriculum(cur.id);
        _loadAllData();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Draft curriculum deleted.')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete curriculum: $e'), backgroundColor: AppColors.red),
          );
        }
      }
    }
  }

  // =========================================================================
  // DIALOGS: ACADEMIC YEARS & TERMS
  // =========================================================================

  void _showCreateAcademicYearDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final startDateController = TextEditingController(text: '2027-07-01');
    final endDateController = TextEditingController(text: '2028-06-30');
    bool isCurrent = false;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: const Text('Add Academic Year', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      key: const Key('create_academic_year_name_input'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Year Name (e.g. 2027-2028) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_academic_year_start_date_input'),
                      controller: startDateController,
                      decoration: const InputDecoration(
                        labelText: 'Start Date (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Start date is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_academic_year_end_date_input'),
                      controller: endDateController,
                      decoration: const InputDecoration(
                        labelText: 'End Date (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'End date is required' : null,
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      key: const Key('create_academic_year_is_current_switch'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Designate as Current Year', style: TextStyle(fontSize: 13)),
                      value: isCurrent,
                      activeThumbColor: AppColors.brandRed,
                      onChanged: (val) {
                        setDialogState(() {
                          isCurrent = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('create_academic_year_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('create_academic_year_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = CreateAcademicYearRequest(
                            name: nameController.text.trim(),
                            startDate: startDateController.text.trim(),
                            endDate: endDateController.text.trim(),
                            isCurrent: isCurrent,
                          );
                          await widget.repository.createAcademicYear(req);
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Academic year created successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Create Year'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmSetCurrentYear(BuildContext context, AdminAcademicYearModel year) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Set Current Academic Year', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to designate "${year.name}" as the institutional current academic year?\n\n'
          'Any previously active current academic year will automatically be unmarked.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_set_current_year_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_set_current_year_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();

              try {
                await widget.repository.setCurrentAcademicYear(year.id);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Academic year "${year.name}" is now designated as the current year.')),
                );
                _loadAllData();
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Failed to set current academic year: $e'), backgroundColor: AppColors.red),
                );
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showCreateAcademicTermDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final startDateController = TextEditingController(text: '2026-07-15');
    final endDateController = TextEditingController(text: '2026-12-15');

    final programs = _programs ?? [];
    final years = _academicYears ?? [];

    int selectedProgramId = programs.isNotEmpty ? programs.first.id : 1;
    int selectedYearId = years.isNotEmpty ? years.first.id : 1;
    int selectedSemester = 1;
    bool isActive = true;

    bool isSubmitting = false;
    String? dialogError;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final selectedProgram = programs.where((p) => p.id == selectedProgramId).firstOrNull;
          final int maxSemesters = selectedProgram?.totalSemesters ?? 6;
          if (selectedSemester > maxSemesters) selectedSemester = maxSemesters;

          return AlertDialog(
            title: const Text('New Academic Term', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (dialogError != null) ...[
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.redBorder),
                        ),
                        child: Text(
                          dialogError!,
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    DropdownButtonFormField<int>(
                      key: const Key('create_term_program_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Program *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedProgramId,
                      items: programs.map((p) {
                        return DropdownMenuItem<int>(
                          value: p.id,
                          child: Text('${p.code} (${p.name})', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedProgramId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_term_academic_year_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Academic Year *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedYearId,
                      items: years.map((y) {
                        return DropdownMenuItem<int>(
                          value: y.id,
                          child: Text('${y.name}${y.isCurrent ? ' (Current)' : ''}', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedYearId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      key: const Key('create_term_semester_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Semester *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedSemester,
                      items: List.generate(maxSemesters, (i) => i + 1).map((s) {
                        final type = s % 2 != 0 ? 'ODD' : 'EVEN';
                        return DropdownMenuItem<int>(
                          value: s,
                          child: Text('Semester $s ($type)', overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedSemester = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_term_start_date_input'),
                      controller: startDateController,
                      decoration: const InputDecoration(
                        labelText: 'Start Date (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'Start date is required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      key: const Key('create_term_end_date_input'),
                      controller: endDateController,
                      decoration: const InputDecoration(
                        labelText: 'End Date (YYYY-MM-DD) *',
                        border: OutlineInputBorder(),
                        isDense: true,
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      validator: (val) => val == null || val.trim().isEmpty ? 'End date is required' : null,
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      key: const Key('create_term_is_active_switch'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Active term status', style: TextStyle(fontSize: 13)),
                      value: isActive,
                      activeThumbColor: AppColors.brandRed,
                      onChanged: (val) {
                        setDialogState(() {
                          isActive = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                key: const Key('create_term_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('create_term_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSubmitting
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          final req = CreateAcademicTermRequest(
                            programId: selectedProgramId,
                            academicYearId: selectedYearId,
                            semesterNumber: selectedSemester,
                            startDate: startDateController.text.trim(),
                            endDate: endDateController.text.trim(),
                            isActive: isActive,
                          );
                          await widget.repository.createAcademicTerm(req);
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Academic term created successfully.')),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString();
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Create Term'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showToggleTermStatusDialog(BuildContext context, AdminAcademicTermModel term) {
    final bool willArchive = term.isActive;
    final String actionTitle = willArchive ? 'Archive Term' : 'Reactivate Term';
    final String dialogTitle = willArchive ? 'Archive Academic Term' : 'Reactivate Academic Term';
    final String contentText = willArchive
        ? 'Are you sure you want to archive "${term.displayName}" for ${term.academicYearName}? Historical records, attendance entries, and student enrollments will be preserved.'
        : 'Are you sure you want to reactivate "${term.displayName}" for ${term.academicYearName}?';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(dialogTitle, style: AppTypography.cardTitle),
        content: Text(contentText, style: AppTypography.body),
        actions: [
          TextButton(
            key: const Key('admin_cancel_term_status_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_term_status_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: willArchive ? AppColors.brandRed : AppColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();
              try {
                await widget.repository.updateTermStatus(
                  termId: term.id,
                  isActive: !willArchive,
                );
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      willArchive
                          ? 'Academic term "${term.displayName}" archived.'
                          : 'Academic term "${term.displayName}" reactivated.',
                    ),
                  ),
                );
                _loadAllData();
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(content: Text('Failed to update term status: $e'), backgroundColor: AppColors.red),
                );
              }
            },
            child: Text(actionTitle),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // DIALOGS: TEACHER ASSIGNMENTS (ASSIGN, REPLACE, REMOVE, MAKE PRIMARY)
  // =========================================================================

  void _showAssignTeacherDialog(BuildContext context, AdminCourseOfferingModel offering) async {
    bool isSubmitting = false;
    String? dialogError;
    bool isLoadingTeachers = true;
    List<AdminTeacherResponse> teachers = [];
    int? selectedTeacherProfileId;
    bool isPrimary = offering.assignedTeachers.isEmpty;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          if (isLoadingTeachers) {
            _teacherRepo.getTeachers().then((list) {
              if (ctx.mounted) {
                setDialogState(() {
                  final assignedIds = offering.assignedTeachers.map((t) => t.teacherProfileId).toSet();
                  teachers = list.where((t) => t.isActive && !assignedIds.contains(t.id)).toList();
                  if (teachers.isNotEmpty) {
                    selectedTeacherProfileId = teachers.first.id;
                  }
                  isLoadingTeachers = false;
                });
              }
            }).catchError((err) {
              if (ctx.mounted) {
                setDialogState(() {
                  isLoadingTeachers = false;
                  dialogError = 'Failed to load faculty list: $err';
                });
              }
            });
          }

          return AlertDialog(
            title: Text('Assign Faculty: ${offering.courseCode}', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Assign an active faculty instructor to "${offering.courseName}" for Term ${offering.semesterNumber ?? '?'}.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: 12),
                  if (dialogError != null) ...[
                    Container(
                      key: const Key('admin_assign_teacher_dialog_error'),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.redBorder),
                      ),
                      child: Text(
                        dialogError!,
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (isLoadingTeachers)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (teachers.isEmpty)
                    Container(
                      key: const Key('admin_assign_teacher_no_candidates'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.canvasBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Text(
                        'No eligible active faculty available to assign (or all active teachers are already assigned to this offering).',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      key: const Key('admin_assign_teacher_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Faculty Member *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedTeacherProfileId,
                      items: teachers.map((t) {
                        return DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(
                            '[${t.employeeId}] ${t.fullName} (${t.departmentCode})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedTeacherProfileId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      key: const Key('admin_assign_teacher_primary_checkbox'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Designate as Primary Teacher', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: const Text('If checked, replaces any currently designated primary instructor.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      value: isPrimary,
                      activeColor: AppColors.brandRed,
                      onChanged: (val) {
                        setDialogState(() {
                          isPrimary = val ?? false;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                key: const Key('admin_assign_teacher_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('admin_assign_teacher_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: (isSubmitting || isLoadingTeachers || selectedTeacherProfileId == null)
                    ? null
                    : () async {
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          await widget.repository.assignTeacherToOffering(
                            offeringId: offering.id,
                            request: AssignTeacherRequest(
                              teacherProfileId: selectedTeacherProfileId!,
                              isPrimary: isPrimary,
                            ),
                          );
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Faculty assigned successfully to ${offering.courseCode}.'),
                              backgroundColor: AppColors.green,
                            ),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Assign Faculty'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReplaceTeacherDialog(
    BuildContext context,
    AdminCourseOfferingModel offering,
    CourseTeacherModel currentTeacher,
  ) async {
    bool isSubmitting = false;
    String? dialogError;
    bool isLoadingTeachers = true;
    List<AdminTeacherResponse> teachers = [];
    int? selectedNewTeacherProfileId;
    bool isPrimary = currentTeacher.isPrimary;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          if (isLoadingTeachers) {
            _teacherRepo.getTeachers().then((list) {
              if (ctx.mounted) {
                setDialogState(() {
                  final assignedIds = offering.assignedTeachers.map((t) => t.teacherProfileId).toSet();
                  teachers = list.where((t) => t.isActive && !assignedIds.contains(t.id)).toList();
                  if (teachers.isNotEmpty) {
                    selectedNewTeacherProfileId = teachers.first.id;
                  }
                  isLoadingTeachers = false;
                });
              }
            }).catchError((err) {
              if (ctx.mounted) {
                setDialogState(() {
                  isLoadingTeachers = false;
                  dialogError = 'Failed to load faculty list: $err';
                });
              }
            });
          }

          return AlertDialog(
            title: Text('Replace Faculty: ${currentTeacher.teacherFullName ?? currentTeacher.teacherEmployeeId}', style: AppTypography.cardTitle),
            content: SingleChildScrollView(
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
                          'Current Faculty: ${currentTeacher.teacherFullName ?? 'Teacher'} (${currentTeacher.teacherEmployeeId ?? 'N/A'})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Replacement is only permitted if historical lecture sessions and attendance records allow it safely without corrupting academic audits.',
                          style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (dialogError != null) ...[
                    Container(
                      key: const Key('admin_replace_teacher_dialog_error'),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.redBorder),
                      ),
                      child: Text(
                        dialogError!,
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (isLoadingTeachers)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (teachers.isEmpty)
                    Container(
                      key: const Key('admin_replace_teacher_no_candidates'),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.canvasBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Text(
                        'No other active faculty available to replace this instructor.',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                      ),
                    )
                  else ...[
                    DropdownButtonFormField<int>(
                      key: const Key('admin_replace_teacher_dropdown'),
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select New Faculty *',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      initialValue: selectedNewTeacherProfileId,
                      items: teachers.map((t) {
                        return DropdownMenuItem<int>(
                          value: t.id,
                          child: Text(
                            '[${t.employeeId}] ${t.fullName} (${t.departmentCode})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedNewTeacherProfileId = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    CheckboxListTile(
                      key: const Key('admin_replace_teacher_primary_checkbox'),
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Set as Primary Teacher', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      value: isPrimary,
                      activeColor: AppColors.brandRed,
                      onChanged: (val) {
                        setDialogState(() {
                          isPrimary = val ?? false;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                key: const Key('admin_replace_teacher_cancel_button'),
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                key: const Key('admin_replace_teacher_submit_button'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.brandRed,
                  foregroundColor: Colors.white,
                ),
                onPressed: (isSubmitting || isLoadingTeachers || selectedNewTeacherProfileId == null)
                    ? null
                    : () async {
                        setDialogState(() {
                          isSubmitting = true;
                          dialogError = null;
                        });

                        final navigator = Navigator.of(ctx);
                        final messenger = ScaffoldMessenger.of(context);

                        try {
                          await widget.repository.replaceTeacherInOffering(
                            offeringId: offering.id,
                            teacherProfileId: currentTeacher.teacherProfileId,
                            request: ReplaceTeacherRequest(
                              newTeacherProfileId: selectedNewTeacherProfileId!,
                              isPrimary: isPrimary,
                            ),
                          );
                          if (!mounted) return;
                          navigator.pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text('Faculty replaced successfully in ${offering.courseCode}.'),
                              backgroundColor: AppColors.green,
                            ),
                          );
                          _loadAllData();
                        } on ApiException catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.message;
                          });
                        } catch (e) {
                          setDialogState(() {
                            isSubmitting = false;
                            dialogError = e.toString().replaceFirst('Exception: ', '');
                          });
                        }
                      },
                child: isSubmitting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Replace Faculty'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmRemoveTeacherAssignment(
    BuildContext context,
    AdminCourseOfferingModel offering,
    CourseTeacherModel teacher,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove Faculty Assignment', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to remove "${teacher.teacherFullName ?? teacher.teacherEmployeeId}" from "${offering.courseCode} - ${offering.courseName}"?\n\n'
          'Removal is only allowed if no lecture sessions or attendance records have been conducted by this instructor. If historical academic records exist, removal will be rejected.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_remove_teacher_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_remove_teacher_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              navigator.pop();

              try {
                await widget.repository.removeTeacherFromOffering(
                  offeringId: offering.id,
                  teacherProfileId: teacher.teacherProfileId,
                );
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Faculty assignment removed from ${offering.courseCode}.'),
                    backgroundColor: AppColors.green,
                  ),
                );
                _loadAllData();
              } on ApiException catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(e.message),
                    backgroundColor: AppColors.red,
                    duration: const Duration(seconds: 4),
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Cannot remove faculty: $e'),
                    backgroundColor: AppColors.red,
                    duration: const Duration(seconds: 4),
                  ),
                );
              }
            },
            child: const Text('Remove Faculty'),
          ),
        ],
      ),
    );
  }

  void _updatePrimaryStatus(
    AdminCourseOfferingModel offering,
    CourseTeacherModel teacher,
    bool isPrimary,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.repository.updateTeacherPrimaryStatus(
        offeringId: offering.id,
        teacherProfileId: teacher.teacherProfileId,
        isPrimary: isPrimary,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text('Updated ${teacher.teacherFullName ?? 'faculty'} as primary instructor.'),
          backgroundColor: AppColors.green,
        ),
      );
      _loadAllData();
    } on ApiException catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.red),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to update primary status: $e'), backgroundColor: AppColors.red),
      );
    }
  }

  // =========================================================================
  // DIALOGS & SHEETS: STUDENT ENROLLMENT MANAGEMENT
  // =========================================================================

  void _showEnrollStudentDialog(BuildContext context, AdminCourseOfferingModel offering) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        return FutureBuilder<List<CreatedStudentResponse>>(
          future: _studentRepo.getStudents(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AlertDialog(
                content: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(width: 16),
                      Text('Loading eligible students...', style: TextStyle(fontSize: 13, color: AppColors.textDark)),
                    ],
                  ),
                ),
              );
            }

            if (snapshot.hasError) {
              return AlertDialog(
                title: const Text('Error Loading Students', style: AppTypography.cardTitle),
                content: Text(
                  'Failed to fetch students directory: ${snapshot.error}',
                  style: const TextStyle(fontSize: 13, color: AppColors.red),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Close'),
                  ),
                ],
              );
            }

            final allStudents = snapshot.data ?? [];
            final eligibleStudents = allStudents.where((s) => s.isActive).toList();

            return _EnrollStudentFormDialog(
              offering: offering,
              eligibleStudents: eligibleStudents,
              repository: widget.repository,
              onEnrolled: () {
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Student successfully enrolled in ${offering.courseCode}.'),
                    backgroundColor: AppColors.green,
                  ),
                );
                _loadAllData();
              },
            );
          },
        );
      },
    );
  }

  void _showManageEnrollmentsSheet(BuildContext context, AdminCourseOfferingModel offering) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _ManageEnrollmentsBottomSheet(
          offering: offering,
          repository: widget.repository,
          onEnrollmentChanged: () {
            _loadAllData();
          },
        );
      },
    );
  }
}

/// Modal dialog for enrolling an eligible student into a course offering with program & cohort checks.
class _EnrollStudentFormDialog extends StatefulWidget {
  final AdminCourseOfferingModel offering;
  final List<CreatedStudentResponse> eligibleStudents;
  final AdminAcademicStructureRepository repository;
  final VoidCallback onEnrolled;

  const _EnrollStudentFormDialog({
    required this.offering,
    required this.eligibleStudents,
    required this.repository,
    required this.onEnrolled,
  });

  @override
  State<_EnrollStudentFormDialog> createState() => _EnrollStudentFormDialogState();
}

class _EnrollStudentFormDialogState extends State<_EnrollStudentFormDialog> {
  int? _selectedStudentProfileId;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.eligibleStudents.isNotEmpty) {
      // Prefer student matching offering's program code if available
      final matching = widget.eligibleStudents.firstWhere(
        (s) => s.programCode == widget.offering.programCode,
        orElse: () => widget.eligibleStudents.first,
      );
      _selectedStudentProfileId = matching.id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedStudent = widget.eligibleStudents.where((s) => s.id == _selectedStudentProfileId).firstOrNull;
    final bool programMismatch = selectedStudent != null &&
        widget.offering.programCode != null &&
        selectedStudent.programCode.toUpperCase() != widget.offering.programCode!.toUpperCase();

    return AlertDialog(
      title: const Text('Enroll Student', style: AppTypography.cardTitle),
      content: SingleChildScrollView(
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
                    '${widget.offering.courseCode} - ${widget.offering.courseName}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${widget.offering.programCode ?? 'Program'} • Sem ${widget.offering.semesterNumber ?? '?' } (${widget.offering.academicYearName ?? ''}) • ${widget.offering.credits} Credits',
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (widget.eligibleStudents.isEmpty)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.canvasBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: const Text(
                  'No active registered students found in the system to enroll.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontStyle: FontStyle.italic),
                ),
              )
            else ...[
              const Text('Select Eligible Student', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                key: const Key('admin_enroll_student_dropdown'),
                initialValue: _selectedStudentProfileId,
                isExpanded: true,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  border: OutlineInputBorder(),
                ),
                items: widget.eligibleStudents.map((s) {
                  return DropdownMenuItem<int>(
                    value: s.id,
                    child: Text(
                      '${s.fullName} (${s.studentId} • ${s.programCode} Sem ${s.semesterNumber})',
                      style: const TextStyle(fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedStudentProfileId = val;
                    _errorMessage = null;
                  });
                },
              ),
              if (programMismatch) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brandRedLight,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.brandRedBorder),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded, size: 16, color: AppColors.brandRedDark),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Warning: Student is in ${selectedStudent.programCode}, while course is for ${widget.offering.programCode}. Enrollment will be rejected if programs do not match.',
                          style: const TextStyle(fontSize: 11, color: AppColors.brandRedDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                key: const Key('admin_enroll_dialog_error'),
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.redLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.redBorder),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, size: 16, color: AppColors.red),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('admin_cancel_enroll_student_button'),
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
        ),
        ElevatedButton(
          key: const Key('admin_submit_enroll_student_button'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandRed,
            foregroundColor: Colors.white,
          ),
          onPressed: (_isSubmitting || widget.eligibleStudents.isEmpty)
              ? null
              : () async {
                  if (_selectedStudentProfileId == null) {
                    setState(() {
                      _errorMessage = 'Please select a student to enroll.';
                    });
                    return;
                  }

                  setState(() {
                    _isSubmitting = true;
                    _errorMessage = null;
                  });

                  try {
                    await widget.repository.enrollStudentInOffering(
                      offeringId: widget.offering.id,
                      request: EnrollStudentRequest(
                        studentProfileId: _selectedStudentProfileId!,
                      ),
                    );
                    if (!mounted) return;
                    widget.onEnrolled();
                  } on ApiException catch (e) {
                    if (!mounted) return;
                    setState(() {
                      _isSubmitting = false;
                      _errorMessage = e.message;
                    });
                  } catch (e) {
                    if (!mounted) return;
                    setState(() {
                      _isSubmitting = false;
                      _errorMessage = e.toString().replaceFirst('Exception: ', '');
                    });
                  }
                },
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text('Enroll Student'),
        ),
      ],
    );
  }
}

/// Modal bottom sheet to view, manage, and safely remove enrollments from a course offering.
class _ManageEnrollmentsBottomSheet extends StatefulWidget {
  final AdminCourseOfferingModel offering;
  final AdminAcademicStructureRepository repository;
  final VoidCallback onEnrollmentChanged;

  const _ManageEnrollmentsBottomSheet({
    required this.offering,
    required this.repository,
    required this.onEnrollmentChanged,
  });

  @override
  State<_ManageEnrollmentsBottomSheet> createState() => _ManageEnrollmentsBottomSheetState();
}

class _ManageEnrollmentsBottomSheetState extends State<_ManageEnrollmentsBottomSheet> {
  late Future<List<AdminEnrollmentModel>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = widget.repository.getOfferingEnrollments(widget.offering.id);
    });
  }

  void _confirmRemoveEnrollment(BuildContext context, AdminEnrollmentModel enrollment) {
    showDialog(
      context: context,
      builder: (dialogCtx) {
        bool isDeleting = false;
        String? deleteError;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Confirm Enrollment Removal', style: AppTypography.cardTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to remove ${enrollment.studentFullName ?? 'this student'} (${enrollment.studentId ?? 'N/A'}) from ${widget.offering.courseCode}?',
                    style: const TextStyle(fontSize: 13, color: AppColors.textDark),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.canvasBg,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Text(
                      'Protection Rule: Removal is only permitted if the student has no recorded attendance or assignment submissions for this offering.',
                      style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.textMuted),
                    ),
                  ),
                  if (deleteError != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.redBorder),
                      ),
                      child: Text(
                        deleteError!,
                        style: const TextStyle(fontSize: 11, color: AppColors.red),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: isDeleting ? null : () => Navigator.of(dialogCtx).pop(),
                  child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
                ),
                ElevatedButton(
                  key: const Key('admin_confirm_remove_enrollment_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.red,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: isDeleting
                      ? null
                      : () async {
                          setDialogState(() {
                            isDeleting = true;
                            deleteError = null;
                          });

                          try {
                            await widget.repository.removeEnrollmentFromOffering(
                              offeringId: widget.offering.id,
                              studentProfileId: enrollment.studentProfileId,
                            );
                            if (!context.mounted) return;
                            Navigator.of(dialogCtx).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Removed ${enrollment.studentFullName ?? 'student'} from enrollment.'),
                                backgroundColor: AppColors.green,
                              ),
                            );
                            _load();
                            widget.onEnrollmentChanged();
                          } on ApiException catch (e) {
                            setDialogState(() {
                              isDeleting = false;
                              deleteError = e.message;
                            });
                          } catch (e) {
                            setDialogState(() {
                              isDeleting = false;
                              deleteError = e.toString().replaceFirst('Exception: ', '');
                            });
                          }
                        },
                  child: isDeleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Remove Enrollment'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.canvasBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 16,
        right: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: FutureBuilder<List<AdminEnrollmentModel>>(
        future: _future,
        builder: (context, snapshot) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Enrolled Students Roster',
                          style: AppTypography.cardTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.offering.courseCode} - ${widget.offering.courseName} (Offering #${widget.offering.id})',
                          style: AppTypography.caption,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppColors.cardBorder),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  key: Key('admin_enrollments_loading'),
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (snapshot.hasError)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.redLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.redBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Failed to load enrollments: ${snapshot.error}',
                          style: const TextStyle(fontSize: 12, color: AppColors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else if (snapshot.data == null || snapshot.data!.isEmpty)
                Container(
                  key: const Key('admin_enrollments_empty'),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.cardBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_outlined, color: AppColors.textMuted, size: 28),
                      SizedBox(height: 8),
                      Text(
                        'No students are currently enrolled in this course offering.',
                        style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: ListView.separated(
                    key: const Key('admin_offering_enrollments_list'),
                    shrinkWrap: true,
                    itemCount: snapshot.data!.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = snapshot.data![index];
                      final String displayName = item.studentFullName ?? 'Student';
                      final String initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : 'S';

                      return Container(
                        key: Key('admin_offering_enrollment_item_${item.studentProfileId}'),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.cardBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: AppColors.brandRedLight,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.brandRedDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textDark,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${item.studentId ?? 'N/A'} • ${item.studentEmail ?? ''}',
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            PillBadge(
                              label: item.status,
                              backgroundColor: item.status == 'ACTIVE' ? AppColors.greenLight : AppColors.cardBorder,
                              textColor: item.status == 'ACTIVE' ? AppColors.green : AppColors.textMuted,
                              borderColor: item.status == 'ACTIVE' ? AppColors.greenBorder : AppColors.cardBorder,
                            ),
                            IconButton(
                              key: Key('admin_remove_enrollment_button_${widget.offering.id}_${item.studentProfileId}'),
                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.red),
                              tooltip: 'Remove Enrollment',
                              onPressed: () => _confirmRemoveEnrollment(context, item),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

