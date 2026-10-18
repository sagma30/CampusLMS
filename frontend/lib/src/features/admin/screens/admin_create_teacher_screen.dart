import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/theme/app_colors.dart';
import 'package:frontend/src/core/theme/app_typography.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/shared/widgets/app_card.dart';
import 'package:frontend/src/shared/widgets/pill_badge.dart';

/// Screen allowing administrators to provision new faculty (teacher) accounts.
class AdminCreateTeacherScreen extends StatefulWidget {
  final AdminTeacherRepository teacherRepository;

  const AdminCreateTeacherScreen({
    super.key,
    required this.teacherRepository,
  });

  @override
  State<AdminCreateTeacherScreen> createState() => _AdminCreateTeacherScreenState();
}

class _AdminCreateTeacherScreenState extends State<AdminCreateTeacherScreen> {
  final _formKey = GlobalKey<FormState>();

  final _employeeIdController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _qualificationController = TextEditingController();

  List<DepartmentItem> _departments = [];
  String? _selectedDepartmentCode;
  bool _isLoadingDepartments = true;
  String? _departmentsLoadError;

  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorMessage;
  AdminTeacherResponse? _createdTeacher;

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  @override
  void dispose() {
    _employeeIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _qualificationController.dispose();
    super.dispose();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _isLoadingDepartments = true;
      _departmentsLoadError = null;
    });

    try {
      final depts = await widget.teacherRepository.getDepartments();
      if (!mounted) return;
      setState(() {
        _departments = depts;
        _isLoadingDepartments = false;
        if (depts.isNotEmpty && _selectedDepartmentCode == null) {
          _selectedDepartmentCode = depts.first.code;
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDepartments = false;
        _departmentsLoadError = 'Failed to load departments from database.';
      });
    }
  }

  void _resetFormForNextTeacher() {
    setState(() {
      _employeeIdController.clear();
      _firstNameController.clear();
      _lastNameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _qualificationController.clear();
      _errorMessage = null;
      _createdTeacher = null;
      if (_departments.isNotEmpty) {
        _selectedDepartmentCode = _departments.first.code;
      }
    });
  }

  Future<void> _submitForm() async {
    setState(() {
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDepartmentCode == null || _selectedDepartmentCode!.isEmpty) {
      setState(() {
        _errorMessage = 'Please select a valid academic department.';
      });
      return;
    }

    final request = CreateTeacherRequest(
      employeeId: _employeeIdController.text.trim(),
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      departmentCode: _selectedDepartmentCode!,
      qualification: _qualificationController.text.trim().isNotEmpty
          ? _qualificationController.text.trim()
          : null,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      final response = await widget.teacherRepository.createTeacher(request);
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _createdTeacher = response;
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
          'Provision Faculty Account',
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
          child: _createdTeacher != null
              ? _buildSuccessView(_createdTeacher!)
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
                'Faculty Account Provisioning',
                style: AppTypography.cardTitle,
              ),
              SizedBox(height: 4),
              Text(
                'Create initial credentials and assign academic department and qualifications for new faculty members.',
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
                  'Account Credentials & Identity',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: 16),

                // Employee ID Input
                _buildInputField(
                  controller: _employeeIdController,
                  keyName: 'admin_teacher_id_input',
                  label: 'Employee ID / Faculty Code',
                  hint: 'e.g., TCH-2026-002',
                  prefixIcon: Icons.badge_outlined,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Employee ID is required';
                    }
                    if (val.trim().length > 50) {
                      return 'Employee ID cannot exceed 50 characters';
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
                        keyName: 'admin_teacher_first_name_input',
                        label: 'First Name',
                        hint: 'e.g., Anita',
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
                        keyName: 'admin_teacher_last_name_input',
                        label: 'Last Name',
                        hint: 'e.g., Sharma',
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
                  keyName: 'admin_teacher_email_input',
                  label: 'Institutional Email',
                  hint: 'e.g., anita.sharma@campus.edu',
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

                // Initial Password Input
                _buildInputField(
                  controller: _passwordController,
                  keyName: 'admin_teacher_password_input',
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
                  'Department & Academic Qualification',
                  style: AppTypography.sectionTitle,
                ),
                const SizedBox(height: 16),

                // Department Dropdown
                _buildDepartmentDropdown(),
                const SizedBox(height: 14),

                // Qualification Input
                _buildInputField(
                  controller: _qualificationController,
                  keyName: 'admin_teacher_qualification_input',
                  label: 'Qualification (Optional)',
                  hint: 'e.g., Ph.D. in Computer Science, M.Tech',
                  prefixIcon: Icons.school_outlined,
                ),
                const SizedBox(height: 24),

                // Submit Button
                ElevatedButton(
                  key: const Key('admin_create_teacher_submit_button'),
                  onPressed: _isSubmitting ? null : _submitForm,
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
                          'Provision Faculty Account',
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

  Widget _buildDepartmentDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Academic Department',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textBody,
          ),
        ),
        const SizedBox(height: 6),
        if (_isLoadingDepartments)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.brandRed),
                ),
                SizedBox(width: 10),
                Text('Loading departments from database...', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
          )
        else if (_departmentsLoadError != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  _departmentsLoadError!,
                  style: const TextStyle(fontSize: 12, color: AppColors.red),
                ),
              ),
              TextButton(
                onPressed: _loadDepartments,
                child: const Text('Retry'),
              ),
            ],
          )
        else
          DropdownButtonFormField<String>(
            key: const Key('admin_teacher_department_dropdown'),
            initialValue: _selectedDepartmentCode,
            style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              prefixIcon: const Icon(Icons.domain_outlined, color: AppColors.textMuted, size: 20),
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
            ),
            items: _departments.map((dept) {
              return DropdownMenuItem<String>(
                value: dept.code,
                child: Text('${dept.code} — ${dept.name}'),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedDepartmentCode = val;
              });
            },
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Department is required';
              }
              return null;
            },
          ),
      ],
    );
  }

  Widget _buildSuccessView(AdminTeacherResponse teacher) {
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
                'Faculty Account Provisioned',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'The faculty credentials and department assignment have been committed to the institution database.',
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
                    'Enrolled Faculty Summary',
                    style: AppTypography.cardTitle,
                  ),
                  PillBadge(
                    label: teacher.isActive ? 'ACTIVE' : 'INACTIVE',
                    backgroundColor: teacher.isActive
                        ? AppColors.greenLight
                        : AppColors.redLight,
                    textColor: teacher.isActive
                        ? AppColors.green
                        : AppColors.red,
                  ),
                ],
              ),
              const Divider(color: AppColors.divider, height: 24),

              _buildSummaryRow(
                label: 'Faculty Name',
                value: teacher.fullName,
                keyName: 'created_teacher_name_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Employee ID',
                value: teacher.employeeId,
                keyName: 'created_teacher_id_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Email',
                value: teacher.email,
                keyName: 'created_teacher_email_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Department',
                value: teacher.departmentName.isNotEmpty
                    ? '${teacher.departmentCode} — ${teacher.departmentName}'
                    : teacher.departmentCode,
                keyName: 'created_teacher_dept_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'Qualification',
                value: teacher.qualification != null && teacher.qualification!.isNotEmpty
                    ? teacher.qualification!
                    : 'Not specified',
                keyName: 'created_teacher_qual_text',
              ),
              const SizedBox(height: 10),

              _buildSummaryRow(
                label: 'User ID / Profile ID',
                value: 'UID #${teacher.userId} / PID #${teacher.id}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Action Buttons
        ElevatedButton(
          key: const Key('admin_provision_another_teacher_button'),
          onPressed: _resetFormForNextTeacher,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.brandRed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Provision Another Faculty',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 10),

        OutlinedButton(
          key: const Key('admin_return_dashboard_teacher_button'),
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
