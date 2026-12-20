import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_academic_structure_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_create_student_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_create_teacher_screen.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Supported directory tabs in the Administrator Portal.
enum AdminDirectoryTab { students, faculty }

/// View modes for AdminDashboardScreen.
enum AdminDashboardViewMode {
  /// Full standalone dashboard with its own Scaffold, AppBar, and all sections.
  full,

  /// Tab 0: Greeting, Institutional Metrics, Useful Quick Actions, and Governance Summary.
  home,

  /// Tab 1: Student & Faculty Directories with Provisioning and Account Controls.
  users,
}

/// Fallback dummy teacher repo when none is supplied (e.g. in legacy tests).
class _NoOpAdminTeacherRepository implements AdminTeacherRepository {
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
  @override
  Future<List<DepartmentItem>> getDepartments() async => [];
}

/// Fallback dummy academic structure repo when none is supplied (e.g. in legacy tests).
class _NoOpAdminAcademicStructureRepository implements AdminAcademicStructureRepository {
  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => [];
  @override
  Future<List<AdminProgramModel>> getPrograms() async => [];
  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async => throw UnimplementedError();
  @override
  Future<AdminProgramModel> updateProgram({required int programId, required UpdateProgramRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteProgram(int programId) async => throw UnimplementedError();
  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async => [];
  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async => throw UnimplementedError();
  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async => [];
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

/// Administrator Dashboard Screen.
/// Provides institutional overview metrics, student & faculty directories, provisioning, and governance.
class AdminDashboardScreen extends StatefulWidget {
  final String adminIdentifier;
  final AdminStudentRepository studentRepository;
  final AdminTeacherRepository? teacherRepository;
  final AdminAcademicStructureRepository? academicStructureRepository;
  final VoidCallback? onSignOut;
  final AdminDashboardViewMode viewMode;
  final ValueChanged<int>? onNavigateToTab;
  final VoidCallback? onNavigateToAttendanceDeadlines;

  const AdminDashboardScreen({
    super.key,
    required this.adminIdentifier,
    required this.studentRepository,
    this.teacherRepository,
    this.academicStructureRepository,
    this.onSignOut,
    this.viewMode = AdminDashboardViewMode.full,
    this.onNavigateToTab,
    this.onNavigateToAttendanceDeadlines,
  });

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminTeacherRepository _teacherRepo;
  late final AdminAcademicStructureRepository _academicStructureRepo;

  AdminDirectoryTab _selectedTab = AdminDirectoryTab.students;

  bool _isLoadingOverview = true;
  bool _isLoadingStudents = true;
  bool _isLoadingTeachers = true;
  String? _overviewError;
  String? _studentsError;
  String? _teachersError;
  String? _actionError;

  AdminOverviewMetrics? _metrics;
  List<CreatedStudentResponse>? _students;
  List<AdminTeacherResponse>? _teachers;
  List<DepartmentItem> _departments = [];

  @override
  void initState() {
    super.initState();
    if (widget.teacherRepository != null) {
      _teacherRepo = widget.teacherRepository!;
    } else if (widget.studentRepository is HttpAdminStudentRepository) {
      final httpStudentRepo = widget.studentRepository as HttpAdminStudentRepository;
      _teacherRepo = HttpAdminTeacherRepository(
        apiClient: httpStudentRepo.apiClient,
        tokenStorage: httpStudentRepo.tokenStorage,
      );
    } else {
      _teacherRepo = _NoOpAdminTeacherRepository();
    }

    if (widget.academicStructureRepository != null) {
      _academicStructureRepo = widget.academicStructureRepository!;
    } else if (widget.studentRepository is HttpAdminStudentRepository) {
      final httpStudentRepo = widget.studentRepository as HttpAdminStudentRepository;
      _academicStructureRepo = HttpAdminAcademicStructureRepository(
        apiClient: httpStudentRepo.apiClient,
        tokenStorage: httpStudentRepo.tokenStorage,
      );
    } else {
      _academicStructureRepo = _NoOpAdminAcademicStructureRepository();
    }

    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (widget.viewMode == AdminDashboardViewMode.home) {
      setState(() {
        _isLoadingOverview = true;
        _overviewError = null;
      });
      await _fetchOverviewMetrics();
      return;
    }

    if (widget.viewMode == AdminDashboardViewMode.users) {
      setState(() {
        _isLoadingStudents = true;
        _isLoadingTeachers = true;
        _studentsError = null;
        _teachersError = null;
      });
      await Future.wait([
        _fetchStudents(),
        _fetchTeachers(),
        _fetchDepartments(),
      ]);
      return;
    }

    setState(() {
      _isLoadingOverview = true;
      _isLoadingStudents = true;
      _isLoadingTeachers = true;
      _overviewError = null;
      _studentsError = null;
      _teachersError = null;
    });

    await Future.wait([
      _fetchOverviewMetrics(),
      _fetchStudents(),
      _fetchTeachers(),
      _fetchDepartments(),
    ]);
  }

  Future<void> _fetchOverviewMetrics() async {
    setState(() {
      _isLoadingOverview = true;
      _overviewError = null;
    });
    try {
      final metrics = await widget.studentRepository.getOverviewMetrics();
      if (!mounted) return;
      setState(() {
        _metrics = metrics;
        _isLoadingOverview = false;
        _overviewError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _metrics = null;
        _isLoadingOverview = false;
        _overviewError = 'Failed to load overview metrics: $e';
      });
    }
  }

  Future<void> _fetchStudents() async {
    setState(() {
      _isLoadingStudents = true;
      _studentsError = null;
    });
    try {
      final students = await widget.studentRepository.getStudents();
      if (!mounted) return;
      setState(() {
        _students = students;
        _isLoadingStudents = false;
        _studentsError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _students = null;
        _isLoadingStudents = false;
        _studentsError = 'Failed to load registered students: $e';
      });
    }
  }

  Future<void> _fetchTeachers() async {
    setState(() {
      _isLoadingTeachers = true;
      _teachersError = null;
    });
    try {
      final teachers = await _teacherRepo.getTeachers();
      if (!mounted) return;
      setState(() {
        _teachers = teachers;
        _isLoadingTeachers = false;
        _teachersError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _teachers = null;
        _isLoadingTeachers = false;
        _teachersError = 'Failed to load faculty directory: $e';
      });
    }
  }

  Future<void> _fetchDepartments() async {
    try {
      final depts = await _teacherRepo.getDepartments();
      if (!mounted) return;
      setState(() {
        _departments = depts;
      });
    } catch (_) {
      // Departments fetch failure will be handled inside forms if needed
    }
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out', style: AppTypography.cardTitle),
        content: const Text('Are you sure you want to sign out from the Administrator Portal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_signout_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              widget.onSignOut?.call();
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _showStatusConfirmationDialog(BuildContext context, CreatedStudentResponse student) {
    final bool willDeactivate = student.isActive;
    final String actionTitle = willDeactivate ? 'Deactivate Account' : 'Reactivate Account';
    final String dialogTitle = willDeactivate ? 'Deactivate Student Account' : 'Reactivate Student Account';
    final String contentText = willDeactivate
        ? 'Are you sure you want to deactivate the account for ${student.fullName} (${student.studentId})? The student will not be able to sign in, but academic records, enrollments, and attendance history will be preserved.'
        : 'Are you sure you want to reactivate the account for ${student.fullName} (${student.studentId})? The student will regain access to their portal.';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(dialogTitle, style: AppTypography.cardTitle),
        content: Text(contentText, style: AppTypography.body),
        actions: [
          TextButton(
            key: const Key('admin_cancel_status_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_status_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: willDeactivate ? AppColors.brandRed : AppColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              _updateStudentStatus(student, !willDeactivate);
            },
            child: Text(actionTitle),
          ),
        ],
      ),
    );
  }

  Future<void> _updateStudentStatus(CreatedStudentResponse student, bool newStatus) async {
    setState(() {
      _actionError = null;
    });

    try {
      await widget.studentRepository.updateStudentStatus(
        studentProfileId: student.id,
        isActive: newStatus,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Account for ${student.studentId} reactivated successfully.'
                : 'Account for ${student.studentId} deactivated successfully.',
          ),
          backgroundColor: newStatus ? AppColors.green : AppColors.textDark,
        ),
      );
      _loadDashboardData();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = e.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _actionError = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  void _showDeleteStudentConfirmationDialog(BuildContext context, CreatedStudentResponse student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Permanent Student Deletion', style: AppTypography.cardTitle),
        content: Text(
          'Are you sure you want to permanently delete the student account for ${student.fullName} (${student.studentId})?\n\n'
          'This action cannot be undone. Permanent deletion is permitted only for eligible accounts with no linked academic history.\n\n'
          'Accounts with active or past course enrollments, attendance records, or assignment submissions cannot be deleted and must be deactivated instead.',
          style: AppTypography.body,
        ),
        actions: [
          TextButton(
            key: const Key('admin_cancel_delete_student_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_delete_student_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brandRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteStudent(student);
            },
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteStudent(CreatedStudentResponse student) async {
    setState(() {
      _actionError = null;
    });

    try {
      await widget.studentRepository.deleteStudent(student.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Student ${student.studentId} permanently deleted.'),
          backgroundColor: AppColors.brandRedDark,
        ),
      );
      _loadDashboardData();
    } on ConflictException catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = e.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.red,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = e.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _actionError = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  void _showTeacherStatusConfirmationDialog(BuildContext context, AdminTeacherResponse teacher) {
    final bool willDeactivate = teacher.isActive;
    final String actionTitle = willDeactivate ? 'Deactivate Account' : 'Reactivate Account';
    final String dialogTitle = willDeactivate ? 'Deactivate Faculty Account' : 'Reactivate Faculty Account';
    final String contentText = willDeactivate
        ? 'Are you sure you want to deactivate the account for ${teacher.fullName} (${teacher.employeeId})? The faculty member will not be able to sign in, but all assigned courses, attendance sessions, and academic records will be preserved.'
        : 'Are you sure you want to reactivate the account for ${teacher.fullName} (${teacher.employeeId})? The faculty member will regain access to their portal.';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(dialogTitle, style: AppTypography.cardTitle),
        content: Text(contentText, style: AppTypography.body),
        actions: [
          TextButton(
            key: const Key('admin_cancel_teacher_status_button'),
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            key: const Key('admin_confirm_teacher_status_button'),
            style: ElevatedButton.styleFrom(
              backgroundColor: willDeactivate ? AppColors.brandRed : AppColors.green,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              _updateTeacherStatus(teacher, !willDeactivate);
            },
            child: Text(actionTitle),
          ),
        ],
      ),
    );
  }

  Future<void> _updateTeacherStatus(AdminTeacherResponse teacher, bool newStatus) async {
    setState(() {
      _actionError = null;
    });

    try {
      await _teacherRepo.updateTeacherStatus(
        teacherProfileId: teacher.id,
        isActive: newStatus,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newStatus
                ? 'Faculty account for ${teacher.employeeId} reactivated successfully.'
                : 'Faculty account for ${teacher.employeeId} deactivated successfully.',
          ),
          backgroundColor: newStatus ? AppColors.green : AppColors.textDark,
        ),
      );
      _loadDashboardData();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _actionError = e.message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: AppColors.red,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _actionError = msg;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.red,
        ),
      );
    }
  }

  void _showEditTeacherDialog(BuildContext context, AdminTeacherResponse teacher) {
    final formKey = GlobalKey<FormState>();
    final firstNameController = TextEditingController(text: teacher.firstName);
    final lastNameController = TextEditingController(text: teacher.lastName);
    final qualificationController = TextEditingController(text: teacher.qualification ?? '');
    String selectedDept = teacher.departmentCode;
    bool isSaving = false;
    String? dialogError;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Faculty Details', style: AppTypography.cardTitle),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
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
                          'Employee ID: ${teacher.employeeId}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textDark),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Email: ${teacher.email}',
                          style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Note: Employee ID and Email are immutable.',
                          style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppColors.brandRed),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  if (dialogError != null) ...[
                    Text(
                      dialogError!,
                      style: const TextStyle(color: AppColors.red, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // First Name
                  TextFormField(
                    key: const Key('admin_edit_teacher_first_name_input'),
                    controller: firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'First Name',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'First name is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Last Name
                  TextFormField(
                    key: const Key('admin_edit_teacher_last_name_input'),
                    controller: lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Last Name',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Last name is required';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  // Department Dropdown
                  if (_departments.isNotEmpty)
                    DropdownButtonFormField<String>(
                      key: const Key('admin_edit_teacher_dept_dropdown'),
                      initialValue: _departments.any((d) => d.code == selectedDept) ? selectedDept : _departments.first.code,
                      decoration: const InputDecoration(
                        labelText: 'Department',
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      items: _departments.map((d) {
                        return DropdownMenuItem<String>(
                          value: d.code,
                          child: Text('${d.code} — ${d.name}'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedDept = val;
                          });
                        }
                      },
                    )
                  else
                    TextFormField(
                      initialValue: selectedDept,
                      decoration: const InputDecoration(
                        labelText: 'Department Code',
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      ),
                      onChanged: (val) => selectedDept = val.trim(),
                    ),
                  const SizedBox(height: 10),

                  // Qualification
                  TextFormField(
                    key: const Key('admin_edit_teacher_qualification_input'),
                    controller: qualificationController,
                    decoration: const InputDecoration(
                      labelText: 'Qualification (Optional)',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              key: const Key('admin_cancel_edit_teacher_button'),
              onPressed: isSaving ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              key: const Key('admin_confirm_edit_teacher_button'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
              ),
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() {
                        isSaving = true;
                        dialogError = null;
                      });

                      try {
                        await _teacherRepo.updateTeacher(
                          teacher.id,
                          UpdateTeacherRequest(
                            firstName: firstNameController.text.trim(),
                            lastName: lastNameController.text.trim(),
                            departmentCode: selectedDept,
                            qualification: qualificationController.text.trim().isNotEmpty
                                ? qualificationController.text.trim()
                                : null,
                          ),
                        );
                        if (!context.mounted) return;
                        Navigator.of(ctx).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Details for ${teacher.employeeId} updated successfully.'),
                            backgroundColor: AppColors.green,
                          ),
                        );
                        _loadDashboardData();
                      } on ApiException catch (e) {
                        setDialogState(() {
                          isSaving = false;
                          dialogError = e.message;
                        });
                      } catch (e) {
                        setDialogState(() {
                          isSaving = false;
                          dialogError = e.toString().replaceFirst('Exception: ', '');
                        });
                      }
                    },
              child: isSaving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToCreateStudent(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminCreateStudentScreen(
          studentRepository: widget.studentRepository,
          academicStructureRepository: _academicStructureRepo,
        ),
      ),
    );
    if (mounted) {
      _loadDashboardData();
    }
  }

  Future<void> _navigateToCreateTeacher(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminCreateTeacherScreen(
          teacherRepository: _teacherRepo,
        ),
      ),
    );
    if (mounted) {
      _loadDashboardData();
    }
  }

  Future<void> _navigateToAcademicStructure(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminAcademicStructureScreen(
          repository: _academicStructureRepo,
          teacherRepository: _teacherRepo,
          studentRepository: widget.studentRepository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.viewMode == AdminDashboardViewMode.home) {
      return SafeArea(
        child: SingleChildScrollView(
          key: const Key('admin_home_tab_view'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreetingHeader(),
              const SizedBox(height: 16),
              _buildOverviewMetricsSection(),
              const SizedBox(height: 16),
              _buildHomeQuickActionsSection(),
              const SizedBox(height: 16),
              _buildGovernancePolicyCard(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    }

    if (widget.viewMode == AdminDashboardViewMode.users) {
      return SafeArea(
        child: SingleChildScrollView(
          key: const Key('admin_users_tab_view'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDirectorySwitch(),
              const SizedBox(height: 16),
              if (_selectedTab == AdminDirectoryTab.students) ...[
                _buildStudentProvisioningCard(context),
                const SizedBox(height: 16),
                _buildRegisteredStudentsSection(),
              ] else ...[
                _buildTeacherProvisioningCard(context),
                const SizedBox(height: 16),
                _buildRegisteredTeachersSection(),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.canvasBg,
      appBar: _buildTopAppBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreetingHeader(),
              const SizedBox(height: 16),
              _buildOverviewMetricsSection(),
              const SizedBox(height: 16),
              if (_selectedTab == AdminDirectoryTab.students) ...[
                _buildStudentProvisioningCard(context),
                const SizedBox(height: 16),
                _buildDirectorySwitch(),
                const SizedBox(height: 16),
                _buildRegisteredStudentsSection(),
              ] else ...[
                _buildTeacherProvisioningCard(context),
                const SizedBox(height: 16),
                _buildDirectorySwitch(),
                const SizedBox(height: 16),
                _buildRegisteredTeachersSection(),
              ],
              const SizedBox(height: 16),
              _buildAcademicStructureCard(context),
              const SizedBox(height: 16),
              _buildGovernancePolicyCard(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHomeQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick Management Actions',
          style: AppTypography.cardTitle,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildHomeActionTile(
                key: const Key('admin_home_action_users'),
                icon: Icons.people_outline,
                title: 'User Directories',
                subtitle: 'Manage students & faculty',
                color: AppColors.brandRed,
                bgColor: AppColors.brandRedLight,
                onTap: () => widget.onNavigateToTab?.call(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildHomeActionTile(
                key: const Key('admin_home_action_academics'),
                icon: Icons.school_outlined,
                title: 'Academic Hub',
                subtitle: 'Catalog & offerings',
                color: AppColors.textNavy,
                bgColor: const Color(0xFFF1F5F9),
                onTap: () => widget.onNavigateToTab?.call(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildHomeActionTile(
                key: const Key('admin_home_action_attendance'),
                icon: Icons.event_available_outlined,
                title: 'Attendance Deadlines',
                subtitle: '7-day policy & extensions',
                color: AppColors.green,
                bgColor: AppColors.greenLight,
                onTap: () {
                  if (widget.onNavigateToAttendanceDeadlines != null) {
                    widget.onNavigateToAttendanceDeadlines!();
                  } else {
                    widget.onNavigateToTab?.call(2);
                  }
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildHomeActionTile(
                key: const Key('admin_home_action_add_student'),
                icon: Icons.person_add_outlined,
                title: 'Enroll Student',
                subtitle: 'Provision new account',
                color: AppColors.textDark,
                bgColor: const Color(0xFFF8FAFC),
                onTap: () => _navigateToCreateStudent(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHomeActionTile({
    required Key key,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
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
    );
  }

  Widget _buildAcademicStructureCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_tree_outlined,
                  color: AppColors.brandRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Academic Structure & Catalog',
                      style: AppTypography.cardTitle,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Browse curriculum programs, academic terms & courses',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Inspect authoritative college programs, active academic terms and cohort semesters, and registered courses.',
            style: AppTypography.body,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              key: const Key('admin_navigate_academic_structure_button'),
              onPressed: () => _navigateToAcademicStructure(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.brandRedDark,
                side: const BorderSide(color: AppColors.brandRedBorder),
                backgroundColor: AppColors.brandRedLight,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.account_tree_outlined, size: 18),
              label: const Text(
                'View Academic Structure →',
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

  PreferredSizeWidget _buildTopAppBar(BuildContext context) {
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
                // Project Logo emblem
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.brandRedLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.brandRedBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/met_logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: AppColors.brandRedDark,
                        child: const Center(
                          child: Text(
                            'M',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Campus LMS',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      'Administrator Portal',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brandRed,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  key: const Key('admin_sign_out_button'),
                  icon: const Icon(Icons.logout, color: AppColors.textMuted, size: 22),
                  tooltip: 'Sign Out',
                  onPressed: () => _showSignOutDialog(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.admin_panel_settings,
                color: AppColors.brandRed,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Institution Administration',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandRed,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.brandRedDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Institutional Control Panel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Signed in as ${widget.adminIdentifier}',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewMetricsSection() {
    if (_isLoadingOverview) {
      return Container(
        key: const Key('admin_overview_loading'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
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
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brandRed),
              ),
              SizedBox(height: 8),
              Text(
                'Loading institutional metrics...',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    if (_overviewError != null) {
      return Container(
        key: const Key('admin_overview_error'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.redLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.redBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: AppColors.red, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _overviewError!,
                style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600),
              ),
            ),
            TextButton(
              key: const Key('admin_overview_retry_button'),
              onPressed: _fetchOverviewMetrics,
              child: const Text('Retry', style: TextStyle(color: AppColors.brandRedDark)),
            ),
          ],
        ),
      );
    }

    final metrics = _metrics ?? const AdminOverviewMetrics(totalStudents: 0, totalTeachers: 0, activeStudents: 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Institutional Overview',
          style: AppTypography.cardTitle,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricCard(
                key: const Key('admin_metric_total_students'),
                label: 'Total Students',
                value: '${metrics.totalStudents}',
                icon: Icons.people_outline,
                iconColor: AppColors.brandRed,
                iconBg: AppColors.brandRedLight,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                key: const Key('admin_metric_active_students'),
                label: 'Active Students',
                value: '${metrics.activeStudents}',
                icon: Icons.check_circle_outline,
                iconColor: AppColors.green,
                iconBg: AppColors.greenLight,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricCard(
                key: const Key('admin_metric_total_teachers'),
                label: 'Total Faculty',
                value: '${metrics.totalTeachers}',
                icon: Icons.school_outlined,
                iconColor: AppColors.brandRedDark,
                iconBg: AppColors.brandRedLight,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required Key key,
    required String label,
    required String value,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildDirectorySwitch() {
    final int studentCount = _students?.length ?? _metrics?.totalStudents ?? 0;
    final int facultyCount = _teachers?.length ?? _metrics?.totalTeachers ?? 0;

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
            child: GestureDetector(
              key: const Key('admin_directory_tab_students'),
              onTap: () {
                setState(() {
                  _selectedTab = AdminDirectoryTab.students;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == AdminDirectoryTab.students
                      ? AppColors.brandRed
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.school_outlined,
                      size: 16,
                      color: _selectedTab == AdminDirectoryTab.students
                          ? Colors.white
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Students ($studentCount)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _selectedTab == AdminDirectoryTab.students
                            ? Colors.white
                            : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: GestureDetector(
              key: const Key('admin_directory_tab_faculty'),
              onTap: () {
                setState(() {
                  _selectedTab = AdminDirectoryTab.faculty;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: _selectedTab == AdminDirectoryTab.faculty
                      ? AppColors.brandRed
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.badge_outlined,
                      size: 16,
                      color: _selectedTab == AdminDirectoryTab.faculty
                          ? Colors.white
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Faculty ($facultyCount)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _selectedTab == AdminDirectoryTab.faculty
                            ? Colors.white
                            : AppColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentProvisioningCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_add_alt_1_outlined,
                  color: AppColors.brandRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Student Provisioning',
                      style: AppTypography.cardTitle,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Onboard and enroll new students',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Create initial credentials for new students and assign them to an academic program, academic year, and semester cohort.',
            style: AppTypography.body,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('admin_provision_student_button'),
              onPressed: () => _navigateToCreateStudent(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Provision New Student',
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

  Widget _buildTeacherProvisioningCard(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brandRedLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_add_outlined,
                  color: AppColors.brandRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Faculty Provisioning',
                      style: AppTypography.cardTitle,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Onboard new faculty & academic instructors',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Create credentials for new instructors, assign them to academic departments, and register initial qualifications.',
            style: AppTypography.body,
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              key: const Key('admin_provision_teacher_button'),
              onPressed: () => _navigateToCreateTeacher(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Provision New Faculty',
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

  Widget _buildRegisteredStudentsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Registered Students',
              style: AppTypography.cardTitle,
            ),
            if (_students != null && !_isLoadingStudents)
              PillBadge(
                label: '${_students!.length} Students',
                backgroundColor: AppColors.cardBg,
                textColor: AppColors.textBody,
                borderColor: AppColors.cardBorder,
              ),
          ],
        ),
        if (_actionError != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const Key('admin_action_error_banner'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.redLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.redBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _actionError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.red,
                    ),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close, color: AppColors.red, size: 16),
                  onPressed: () => setState(() => _actionError = null),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        _buildStudentsContent(),
      ],
    );
  }

  Widget _buildStudentsContent() {
    if (_isLoadingStudents) {
      return Container(
        key: const Key('admin_students_loading'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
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
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brandRed),
              ),
              SizedBox(height: 10),
              Text(
                'Loading student directory...',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    if (_studentsError != null) {
      return Container(
        key: const Key('admin_students_error'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.redLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.redBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _studentsError!,
                    style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              key: const Key('admin_students_retry_button'),
              onPressed: _fetchStudents,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Retry', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      );
    }

    final students = _students;
    if (students == null || students.isEmpty) {
      return Container(
        key: const Key('admin_students_empty'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.people_outline, color: AppColors.textSubtle, size: 36),
              SizedBox(height: 8),
              Text(
                'No registered students found',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Provision a new student to begin populating cohorts.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const Key('admin_students_list'),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: students.length,
        separatorBuilder: (_, index) => const Divider(
          height: 1,
          thickness: 1,
          color: AppColors.divider,
        ),
        itemBuilder: (context, index) {
          final student = students[index];
          final String initial = student.firstName.isNotEmpty
              ? student.firstName[0].toUpperCase()
              : (student.lastName.isNotEmpty ? student.lastName[0].toUpperCase() : 'S');
          final String divisionStr = (student.division != null && student.division!.trim().isNotEmpty)
              ? ' • Div ${student.division!.trim()}'
              : '';
          final String cohortInfo = '${student.programCode} • Sem ${student.semesterNumber}$divisionStr';

          return Padding(
            key: Key('admin_student_item_${student.studentId}'),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.brandRedLight,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRedDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.fullName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${student.studentId} • ${student.email}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        cohortInfo,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textBody,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PillBadge(
                  label: student.isActive ? 'ACTIVE' : 'INACTIVE',
                  backgroundColor: student.isActive ? AppColors.greenLight : AppColors.redLight,
                  textColor: student.isActive ? AppColors.green : AppColors.red,
                  borderColor: student.isActive ? AppColors.greenBorder : AppColors.redBorder,
                ),
                const SizedBox(width: 4),
                PopupMenuButton<String>(
                  key: Key('admin_student_menu_${student.studentId}'),
                  constraints: const BoxConstraints(minWidth: 180, maxWidth: 300),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textMuted),
                  tooltip: 'Account Actions',
                  onSelected: (value) {
                    if (value == 'view_enrollments') {
                      _showStudentEnrollmentsModal(context, student);
                    } else if (value == 'toggle_status') {
                      _showStatusConfirmationDialog(context, student);
                    } else if (value == 'delete_student') {
                      _showDeleteStudentConfirmationDialog(context, student);
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem<String>(
                      key: Key('admin_student_action_enrollments_${student.studentId}'),
                      value: 'view_enrollments',
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.school_outlined, size: 18, color: AppColors.brandRed),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Enrolled Courses',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    if (student.isActive)
                      PopupMenuItem<String>(
                        key: Key('admin_student_action_deactivate_${student.studentId}'),
                        value: 'toggle_status',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_off_outlined, size: 18, color: AppColors.red),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Deactivate Account',
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      PopupMenuItem<String>(
                        key: Key('admin_student_action_reactivate_${student.studentId}'),
                        value: 'toggle_status',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline, size: 18, color: AppColors.green),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Reactivate Account',
                                style: TextStyle(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      key: Key('admin_student_action_delete_${student.studentId}'),
                      value: 'delete_student',
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.delete_forever_outlined, size: 18, color: AppColors.red),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Delete Student Account',
                              style: TextStyle(
                                color: AppColors.red,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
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
        },
      ),
    );
  }

  Widget _buildRegisteredTeachersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Faculty Directory',
              style: AppTypography.cardTitle,
            ),
            if (_teachers != null && !_isLoadingTeachers)
              PillBadge(
                label: '${_teachers!.length} Faculty',
                backgroundColor: AppColors.cardBg,
                textColor: AppColors.textBody,
                borderColor: AppColors.cardBorder,
              ),
          ],
        ),
        if (_actionError != null) ...[
          const SizedBox(height: 10),
          Container(
            key: const Key('admin_teacher_action_error_banner'),
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.redLight,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.redBorder),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.red, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _actionError!,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.red,
                    ),
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close, color: AppColors.red, size: 16),
                  onPressed: () => setState(() => _actionError = null),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 10),
        _buildTeachersContent(),
      ],
    );
  }

  Widget _buildTeachersContent() {
    if (_isLoadingTeachers) {
      return Container(
        key: const Key('admin_teachers_loading'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32),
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
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.brandRed),
              ),
              SizedBox(height: 10),
              Text(
                'Loading faculty directory...',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    if (_teachersError != null) {
      return Container(
        key: const Key('admin_teachers_error'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.redLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.redBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error_outline, color: AppColors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _teachersError!,
                    style: const TextStyle(fontSize: 12, color: AppColors.red, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              key: const Key('admin_teachers_retry_button'),
              onPressed: _fetchTeachers,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.brandRed,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Retry', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      );
    }

    final teachers = _teachers;
    if (teachers == null || teachers.isEmpty) {
      return Container(
        key: const Key('admin_teachers_empty'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.badge_outlined, color: AppColors.textSubtle, size: 36),
              SizedBox(height: 8),
              Text(
                'No registered faculty members found',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Provision new faculty to assign course offerings.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      key: const Key('admin_teachers_list'),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: teachers.length,
        separatorBuilder: (_, index) => const Divider(
          height: 1,
          thickness: 1,
          color: AppColors.divider,
        ),
        itemBuilder: (context, index) {
          final teacher = teachers[index];
          final String initial = teacher.firstName.isNotEmpty
              ? teacher.firstName[0].toUpperCase()
              : (teacher.lastName.isNotEmpty ? teacher.lastName[0].toUpperCase() : 'T');
          final String deptInfo = teacher.departmentName.isNotEmpty
              ? '${teacher.departmentCode} — ${teacher.departmentName}'
              : teacher.departmentCode;
          final String qualInfo = teacher.qualification != null && teacher.qualification!.isNotEmpty
              ? teacher.qualification!
              : 'Qualification not specified';

          return Padding(
            key: Key('admin_teacher_item_${teacher.employeeId}'),
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: AppColors.brandRedLight,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brandRedDark,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        teacher.fullName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${teacher.employeeId} • ${teacher.email}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        deptInfo,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brandRedDark,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        qualInfo,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                PillBadge(
                  label: teacher.isActive ? 'ACTIVE' : 'INACTIVE',
                  backgroundColor: teacher.isActive ? AppColors.greenLight : AppColors.redLight,
                  textColor: teacher.isActive ? AppColors.green : AppColors.red,
                  borderColor: teacher.isActive ? AppColors.greenBorder : AppColors.redBorder,
                ),
                const SizedBox(width: 4),
                PopupMenuButton<String>(
                  key: Key('admin_teacher_menu_${teacher.employeeId}'),
                  constraints: const BoxConstraints(minWidth: 180, maxWidth: 300),
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textMuted),
                  tooltip: 'Faculty Actions',
                  onSelected: (value) {
                    if (value == 'edit_details') {
                      _showEditTeacherDialog(context, teacher);
                    } else if (value == 'toggle_status') {
                      _showTeacherStatusConfirmationDialog(context, teacher);
                    } else if (value == 'view_offerings') {
                      _showTeacherOfferingsModal(context, teacher);
                    }
                  },
                  itemBuilder: (ctx) => [
                    PopupMenuItem<String>(
                      key: Key('admin_teacher_action_view_offerings_${teacher.employeeId}'),
                      value: 'view_offerings',
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.menu_book_outlined, size: 18, color: AppColors.textDark),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Assigned Subjects',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem<String>(
                      key: Key('admin_teacher_action_edit_${teacher.employeeId}'),
                      value: 'edit_details',
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: AppColors.textDark),
                          SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Edit Details',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (teacher.isActive)
                      PopupMenuItem<String>(
                        key: Key('admin_teacher_action_deactivate_${teacher.employeeId}'),
                        value: 'toggle_status',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_off_outlined, size: 18, color: AppColors.red),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Deactivate Account',
                                style: TextStyle(
                                  color: AppColors.red,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      PopupMenuItem<String>(
                        key: Key('admin_teacher_action_reactivate_${teacher.employeeId}'),
                        value: 'toggle_status',
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.person_outline, size: 18, color: AppColors.green),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                'Reactivate Account',
                                style: TextStyle(
                                  color: AppColors.green,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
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
        },
      ),
    );
  }

  void _showTeacherOfferingsModal(BuildContext context, AdminTeacherResponse teacher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.canvasBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            top: 20,
            left: 16,
            right: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: FutureBuilder<List<CourseTeacherModel>>(
            future: _academicStructureRepo.getTeacherOfferings(teacher.id),
            builder: (context, snapshot) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Assigned Subjects',
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${teacher.fullName} (${teacher.employeeId})',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.cardBorder),
                  const SizedBox(height: 12),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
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
                      child: Text(
                        'Failed to load assigned subjects: ${snapshot.error}',
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    )
                  else if (snapshot.data == null || snapshot.data!.isEmpty)
                    Container(
                      key: const Key('admin_teacher_offerings_empty'),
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
                          Icon(Icons.layers_clear_outlined, color: AppColors.textMuted, size: 28),
                          SizedBox(height: 8),
                          Text(
                            'No subjects currently assigned to this faculty member.',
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
                        key: const Key('admin_teacher_offerings_list'),
                        shrinkWrap: true,
                        itemCount: snapshot.data!.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = snapshot.data![index];
                          return Container(
                            key: Key('admin_teacher_offering_item_${item.id}'),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandRedLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book_outlined,
                                    size: 18,
                                    color: AppColors.brandRedDark,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.courseCode ?? 'Course'} - ${item.courseName ?? ''}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Offering #${item.courseOfferingId} • Dept: ${item.departmentCode ?? teacher.departmentCode}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                PillBadge(
                                  label: item.isPrimary ? 'PRIMARY' : 'CO-TEACHER',
                                  backgroundColor: item.isPrimary ? AppColors.brandRedLight : AppColors.canvasBg,
                                  textColor: item.isPrimary ? AppColors.brandRedDark : AppColors.textMuted,
                                  borderColor: item.isPrimary ? AppColors.brandRedBorder : AppColors.cardBorder,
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
      },
    );
  }

  void _showStudentEnrollmentsModal(BuildContext context, CreatedStudentResponse student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.canvasBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          padding: EdgeInsets.only(
            top: 20,
            left: 16,
            right: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: FutureBuilder<List<AdminEnrollmentModel>>(
            future: _academicStructureRepo.getStudentEnrollments(student.id),
            builder: (context, snapshot) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Enrolled Courses',
                            style: AppTypography.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${student.fullName} (${student.studentId})',
                            style: AppTypography.caption,
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1, color: AppColors.cardBorder),
                  const SizedBox(height: 12),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Padding(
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
                      child: Text(
                        'Failed to load enrolled courses: ${snapshot.error}',
                        style: const TextStyle(fontSize: 12, color: AppColors.red),
                      ),
                    )
                  else if (snapshot.data == null || snapshot.data!.isEmpty)
                    Container(
                      key: const Key('admin_student_enrollments_empty'),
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
                            'No courses currently enrolled for this student.',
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
                        key: const Key('admin_student_enrollments_list'),
                        shrinkWrap: true,
                        itemCount: snapshot.data!.length,
                        separatorBuilder: (_, index) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = snapshot.data![index];
                          return Container(
                            key: Key('admin_student_enrollment_item_${item.id}'),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.cardBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.brandRedLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.school_outlined,
                                    size: 18,
                                    color: AppColors.brandRedDark,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${item.courseCode ?? 'Course'} - ${item.courseName ?? ''}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Offering #${item.courseOfferingId} • Credits: ${item.credits ?? 'N/A'}',
                                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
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
      },
    );
  }

  Widget _buildGovernancePolicyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            color: AppColors.textMuted,
            size: 22,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Academic Policy & Governance',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Attendance records are exclusively managed by authorized course faculty within the 7-day correction window. Direct administrator attendance alteration is prohibited.',
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
