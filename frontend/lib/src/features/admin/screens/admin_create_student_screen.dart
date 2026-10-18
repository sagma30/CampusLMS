import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Fallback academic structure repository when none is provided in legacy/isolated environments.
class _FallbackAdminAcademicStructureRepository implements AdminAcademicStructureRepository {
  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => [];

  @override
  Future<List<AdminProgramModel>> getPrograms() async => [
        const AdminProgramModel(
          id: 1,
          code: 'BCA',
          name: 'Bachelor of Computer Applications',
          degreeType: 'UNDERGRADUATE',
          totalSemesters: 6,
        ),
      ];

  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async => throw UnimplementedError();
  @override
  Future<AdminProgramModel> updateProgram({required int programId, required UpdateProgramRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteProgram(int programId) async => throw UnimplementedError();

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async => [
        const AdminAcademicYearModel(
          id: 1,
          name: '2026-2027',
          startDate: '2026-07-01',
          endDate: '2027-06-30',
          isCurrent: true,
        ),
      ];

  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async => throw UnimplementedError();

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async => [
        const AdminAcademicTermModel(
          id: 1,
          programId: 1,
          programCode: 'BCA',
          academicYearId: 1,
          academicYearName: '2026-2027',
          semesterNumber: 5,
          isActive: true,
        ),
      ];

  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicTermModel> updateTermStatus({required int termId, required bool isActive}) async => throw UnimplementedError();
  @override
  Future<List<AdminCourseModel>> getCourses() async => [];
  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) async => throw UnimplementedError();
  @override
  Future<AdminCourseModel> updateCourse({required int courseId, required UpdateCourseRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteCourse(int courseId) async => throw UnimplementedError();
  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async => [];
  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) async => throw UnimplementedError();
  @override
  Future<void> deleteCourseOffering(int offeringId) async => throw UnimplementedError();
  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async => [];
  @override
  Future<CourseTeacherModel> assignTeacherToOffering({required int offeringId, required AssignTeacherRequest request}) async => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({required int offeringId, required int teacherProfileId, required ReplaceTeacherRequest request}) async => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({required int offeringId, required int teacherProfileId, required bool isPrimary}) async => throw UnimplementedError();
  @override
  Future<void> removeTeacherFromOffering({required int offeringId, required int teacherProfileId}) async => throw UnimplementedError();
  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async => [];
  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({required int offeringId, required EnrollStudentRequest request}) async => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentFromOffering({required int offeringId, required int studentProfileId}) async => throw UnimplementedError();
  @override
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId) async => [];
  @override
  Future<List<AdminEnrollmentModel>> getEnrollments({int? offeringId, int? studentProfileId}) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request) async => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentById(int enrollmentId) async => throw UnimplementedError();
}

/// Screen allowing administrators to provision new student accounts and authoritative academic profiles.
class AdminCreateStudentScreen extends StatefulWidget {
  final AdminStudentRepository studentRepository;
  final AdminAcademicStructureRepository? academicStructureRepository;

  const AdminCreateStudentScreen({
    super.key,
    required this.studentRepository,
    this.academicStructureRepository,
  });

  @override
  State<AdminCreateStudentScreen> createState() => _AdminCreateStudentScreenState();
}

class _AdminCreateStudentScreenState extends State<AdminCreateStudentScreen> {
  final _formKey = GlobalKey<FormState>();

  late final AdminAcademicStructureRepository _academicRepo;

  final _studentIdController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _divisionController = TextEditingController(text: 'A');

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  CreatedStudentResponse? _createdStudent;

  // Authoritative Academic Structure State
  bool _isLoadingAcademicData = true;
  String? _academicDataError;
  List<AdminProgramModel> _programs = [];
  List<AdminAcademicYearModel> _academicYears = [];
  List<AdminAcademicTermModel> _terms = [];

  String? _selectedProgramCode;
  String? _selectedAcademicYear;
  int? _selectedSemesterNumber;
  int? _selectedTermId;

  @override
  void initState() {
    super.initState();
    if (widget.academicStructureRepository != null) {
      _academicRepo = widget.academicStructureRepository!;
    } else if (widget.studentRepository is HttpAdminStudentRepository) {
      final httpRepo = widget.studentRepository as HttpAdminStudentRepository;
      _academicRepo = HttpAdminAcademicStructureRepository(
        apiClient: httpRepo.apiClient,
        tokenStorage: httpRepo.tokenStorage,
      );
    } else {
      _academicRepo = _FallbackAdminAcademicStructureRepository();
    }
    _loadAcademicData();
  }

  @override
  void dispose() {
    _studentIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _divisionController.dispose();
    super.dispose();
  }

  Future<void> _loadAcademicData() async {
    setState(() {
      _isLoadingAcademicData = true;
      _academicDataError = null;
    });

    try {
      final results = await Future.wait([
        _academicRepo.getPrograms(),
        _academicRepo.getAcademicYears(),
        _academicRepo.getAcademicTerms(),
      ]);

      if (!mounted) return;

      final programs = results[0] as List<AdminProgramModel>;
      final academicYears = results[1] as List<AdminAcademicYearModel>;
      final terms = results[2] as List<AdminAcademicTermModel>;

      setState(() {
        _programs = programs;
        _academicYears = academicYears;
        _terms = terms;
        _isLoadingAcademicData = false;

        // Auto-select initial program if current selection is invalid
        if (_programs.isNotEmpty &&
            (_selectedProgramCode == null ||
                !_programs.any((p) => p.code == _selectedProgramCode))) {
          _selectedProgramCode = _programs.first.code;
        }

        // Auto-select initial academic year (current year preferred)
        if (_academicYears.isNotEmpty &&
            (_selectedAcademicYear == null ||
                !_academicYears.any((y) => y.name == _selectedAcademicYear))) {
          final currentYear = _academicYears.firstWhere(
            (y) => y.isCurrent,
            orElse: () => _academicYears.first,
          );
          _selectedAcademicYear = currentYear.name;
        }

        // Recompute semester selection based on selected program and academic year
        _updateAvailableSemesters();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingAcademicData = false;
        _academicDataError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  List<AdminAcademicTermModel> get _availableTerms {
    if (_selectedProgramCode == null || _selectedAcademicYear == null) {
      return [];
    }
    final filtered = _terms.where((term) {
      final matchesProgram = term.programCode == _selectedProgramCode;
      final matchesYear = term.academicYearName == _selectedAcademicYear;
      return matchesProgram && matchesYear && term.isActive;
    }).toList();
    filtered.sort((a, b) => (a.semesterNumber ?? 0).compareTo(b.semesterNumber ?? 0));
    return filtered;
  }

  void _updateAvailableSemesters() {
    final available = _availableTerms;
    if (available.isEmpty) {
      _selectedSemesterNumber = null;
      _selectedTermId = null;
    } else {
      final matchingTerm = available.where((t) => t.id == _selectedTermId).firstOrNull ??
          available.where((t) => t.semesterNumber == _selectedSemesterNumber).firstOrNull;
      if (matchingTerm != null) {
        _selectedSemesterNumber = matchingTerm.semesterNumber;
        _selectedTermId = matchingTerm.id;
      } else {
        _selectedSemesterNumber = available.first.semesterNumber;
        _selectedTermId = available.first.id;
      }
    }
  }

  void _onProgramChanged(String? newProgramCode) {
    if (newProgramCode == _selectedProgramCode) return;
    setState(() {
      _selectedProgramCode = newProgramCode;
      _updateAvailableSemesters();
    });
  }

  void _onAcademicYearChanged(String? newYear) {
    if (newYear == _selectedAcademicYear) return;
    setState(() {
      _selectedAcademicYear = newYear;
      _updateAvailableSemesters();
    });
  }

  void _onSemesterChanged(int? termId) {
    setState(() {
      _selectedTermId = termId;
      final selectedTerm = _availableTerms.where((t) => t.id == termId).firstOrNull;
      _selectedSemesterNumber = selectedTerm?.semesterNumber;
    });
  }

  void _resetFormForNextStudent() {
    setState(() {
      _studentIdController.clear();
      _firstNameController.clear();
      _lastNameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _divisionController.text = 'A';
      _errorMessage = null;
      _createdStudent = null;
    });
  }

  Future<void> _submitForm() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedProgramCode == null || _selectedProgramCode!.isEmpty) {
      setState(() {
        _errorMessage = 'Academic program selection is required.';
      });
      return;
    }

    if (_selectedAcademicYear == null || _selectedAcademicYear!.isEmpty) {
      setState(() {
        _errorMessage = 'Academic year selection is required.';
      });
      return;
    }

    if (_selectedSemesterNumber == null || _selectedTermId == null) {
      setState(() {
        _errorMessage = 'An active semester / academic term selection is required.';
      });
      return;
    }

    final request = CreateStudentRequest(
      studentId: _studentIdController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      programCode: _selectedProgramCode!,
      academicYear: _selectedAcademicYear!,
      semesterNumber: _selectedSemesterNumber!,
      academicTermId: _selectedTermId,
      division: _divisionController.text.trim().isNotEmpty
          ? _divisionController.text.trim()
          : null,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await widget.studentRepository.createStudent(request);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _createdStudent = response;
      });
    } on ConflictException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } on BadRequestException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } on ForbiddenException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } on NetworkException catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.message;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: AppBar(
        backgroundColor: AppColors.brandRed,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Provision Student Account',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: _createdStudent != null
              ? _buildSuccessView(_createdStudent!)
              : _buildFormView(),
        ),
      ),
    );
  }

  Widget _buildFormView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Subtitle & Guidance
        const AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Student Account Enrollment',
                style: AppTypography.cardTitle,
              ),
              SizedBox(height: 4),
              Text(
                'Create initial credentials and link the student to an authoritative academic program and active term.',
                style: AppTypography.body,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Error Banner
        if (_errorMessage != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.redLight,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.redBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.error_outline, color: AppColors.red, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: AppColors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close, color: AppColors.red, size: 18),
                  onPressed: () => setState(() => _errorMessage = null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],

        // Form Card
        AppCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Account Credentials & Profile',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: 16),

                // Student ID Input
                _buildInputField(
                  controller: _studentIdController,
                  keyName: 'admin_student_id_input',
                  label: 'Student ID / Enrollment Number',
                  hint: 'e.g., STU-2026-003',
                  prefixIcon: Icons.badge_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Student ID is required';
                    }
                    if (val.trim().length > 50) {
                      return 'Student ID cannot exceed 50 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // First and Last Names
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _firstNameController,
                        keyName: 'admin_first_name_input',
                        label: 'First Name',
                        hint: 'e.g., Rohan',
                        prefixIcon: Icons.person_outline,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'First name is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _lastNameController,
                        keyName: 'admin_last_name_input',
                        label: 'Last Name',
                        hint: 'e.g., Verma',
                        prefixIcon: Icons.person_outline,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Last name is required';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Email Input
                _buildInputField(
                  controller: _emailController,
                  keyName: 'admin_email_input',
                  label: 'Institutional Email',
                  hint: 'e.g., rohan.verma@campus.edu',
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Email is required';
                    }
                    final email = val.trim();
                    if (!email.contains('@') || !email.contains('.')) {
                      return 'Enter a valid institutional email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Temporary Password Input
                _buildInputField(
                  controller: _passwordController,
                  keyName: 'admin_password_input',
                  label: 'Initial Temporary Password',
                  hint: 'Min 6 characters',
                  prefixIcon: Icons.lock_outline,
                  obscureText: _obscurePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty) {
                      return 'Initial password is required';
                    }
                    if (val.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                const Divider(color: AppColors.divider),
                const SizedBox(height: 16),

                const Text(
                  'Academic Program & Cohort',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: 16),

                // Academic Catalog Loading & Error States
                if (_isLoadingAcademicData) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(
                            key: Key('admin_academic_loading_indicator'),
                            strokeWidth: 2,
                            color: AppColors.brandRed,
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Loading academic catalog...',
                            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (_academicDataError != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.redLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.redBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.red, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Failed to load academic catalog: $_academicDataError',
                            style: const TextStyle(color: AppColors.red, fontSize: 13),
                          ),
                        ),
                        TextButton(
                          key: const Key('admin_academic_retry_button'),
                          onPressed: _loadAcademicData,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ] else if (_programs.isEmpty || _academicYears.isEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.amberLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.amberBorder),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: AppColors.amber, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Academic catalog is incomplete. Please configure programs and academic years before provisioning students.',
                            style: TextStyle(color: AppColors.amber, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ] else ...[
                  // Authoritative Program Dropdown
                  _buildProgramDropdown(),
                  const SizedBox(height: 14),

                  // Authoritative Academic Year and Semester / Term Dropdowns
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildAcademicYearDropdown(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: _buildSemesterDropdown(),
                      ),
                    ],
                  ),
                  if (_availableTerms.isEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'No active academic terms configured for $_selectedProgramCode in $_selectedAcademicYear.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                ],

                // Optional Division
                _buildInputField(
                  controller: _divisionController,
                  keyName: 'admin_division_input',
                  label: 'Division / Section (Optional)',
                  hint: 'e.g., A, B',
                  prefixIcon: Icons.group_work_outlined,
                ),
                const SizedBox(height: 24),

                // Submit Button
                ElevatedButton(
                  key: const Key('admin_create_student_submit_button'),
                  onPressed: (_isSubmitting || _isLoadingAcademicData) ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandRed,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.brandRed.withValues(alpha: 0.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Provision Student Account',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgramDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Academic Program',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: const Key('admin_program_dropdown'),
          child: DropdownButtonFormField<String>(
            key: ValueKey('program_select_$_selectedProgramCode'),
            initialValue: _selectedProgramCode,
            isExpanded: true,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.school_outlined, color: AppColors.textMuted, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.brandRed, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.red, width: 1.2),
              ),
            ),
            items: _programs.map((program) {
              return DropdownMenuItem<String>(
                value: program.code,
                child: Text(
                  '${program.code} — ${program.name}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: _onProgramChanged,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Program is required';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAcademicYearDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Academic Year',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: const Key('admin_academic_year_dropdown'),
          child: DropdownButtonFormField<String>(
            key: ValueKey('year_select_$_selectedAcademicYear'),
            initialValue: _selectedAcademicYear,
            isExpanded: true,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.calendar_today_outlined, color: AppColors.textMuted, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.brandRed, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.red, width: 1.2),
              ),
            ),
            items: _academicYears.map((year) {
              final label = year.isCurrent ? '${year.name} (Current)' : year.name;
              return DropdownMenuItem<String>(
                value: year.name,
                child: Text(label, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: _onAcademicYearChanged,
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Year is required';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSemesterDropdown() {
    final availableTerms = _availableTerms;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Semester / Term',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 6),
        KeyedSubtree(
          key: const Key('admin_semester_dropdown'),
          child: DropdownButtonFormField<int>(
            key: ValueKey('term_select_${_selectedProgramCode}_${_selectedAcademicYear}_$_selectedTermId'),
            initialValue: _selectedTermId,
            isExpanded: true,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            hint: const Text('Select term', style: TextStyle(fontSize: 13, color: AppColors.textSubtle)),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.numbers_outlined, color: AppColors.textMuted, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.brandRed, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.red, width: 1.2),
              ),
            ),
            items: availableTerms.map((term) {
              final label = 'Semester ${term.semesterNumber ?? '-'}${term.termType != null ? ' (${term.termType})' : ''}';
              return DropdownMenuItem<int>(
                value: term.id,
                child: Text(label, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: _onSemesterChanged,
            validator: (val) {
              if (availableTerms.isEmpty) {
                return 'No active term';
              }
              if (val == null) {
                return 'Semester required';
              }
              return null;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSuccessView(CreatedStudentResponse student) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Success Announcement Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.greenLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.greenBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.green,
                size: 48,
              ),
              const SizedBox(height: 12),
              const Text(
                'Student Account Provisioned',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'The student credentials and academic enrollment have been committed to the institution database.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textBody,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Non-Sensitive Summary Card
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Enrolled Student Summary',
                    style: AppTypography.cardTitle,
                  ),
                  PillBadge(
                    label: student.isActive ? 'ACTIVE' : 'INACTIVE',
                    backgroundColor: student.isActive
                        ? AppColors.greenLight
                        : AppColors.redLight,
                    textColor: student.isActive
                        ? AppColors.green
                        : AppColors.red,
                  ),
                ],
              ),
              const Divider(color: AppColors.divider, height: 24),

              _buildSummaryRow(
                label: 'Student Name',
                value: student.fullName,
                keyName: 'created_student_name_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Student ID',
                value: student.studentId,
                keyName: 'created_student_id_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Email',
                value: student.email,
                keyName: 'created_student_email_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Program',
                value: student.programName.isNotEmpty
                    ? '${student.programCode} — ${student.programName}'
                    : student.programCode,
                keyName: 'created_student_academic_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Academic Term',
                value: '${student.academicYear} • Semester ${student.semesterNumber}${student.division != null && student.division!.isNotEmpty ? ' (${student.division})' : ''}',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'User ID / Profile ID',
                value: 'UID #${student.userId} / PID #${student.id}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Action Buttons
        ElevatedButton(
          key: const Key('admin_provision_another_button'),
          onPressed: _resetFormForNextStudent,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandRed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Provision Another Student',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),

        OutlinedButton(
          key: const Key('admin_return_dashboard_button'),
          onPressed: () => Navigator.of(context).pop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.brandRedDark,
            side: const BorderSide(color: AppColors.brandRed),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Return to Admin Dashboard',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryRow({
    required String label,
    required String value,
    String? keyName,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            key: keyName != null ? Key(keyName) : null,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String keyName,
    required String label,
    required String hint,
    IconData? prefixIcon,
    Widget? suffixIcon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          key: Key(keyName),
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: AppColors.textDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13, color: AppColors.textSubtle),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: AppColors.textMuted, size: 20)
                : null,
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.cardBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.brandRed, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.red, width: 1.2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.red, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
