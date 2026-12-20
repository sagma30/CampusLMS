import 'package:flutter/material.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/theme/app_scroll_behavior.dart';
import 'package:frontend/src/features/auth/forgot_password_screen.dart';
import 'package:frontend/src/features/auth/login_screen.dart';
import 'package:frontend/src/features/auth/models/auth_models.dart';
import 'package:frontend/src/features/auth/otp_verification_screen.dart';
import 'package:frontend/src/features/auth/password_reset_success_screen.dart';
import 'package:frontend/src/features/auth/reset_password_screen.dart';
import 'package:frontend/src/features/auth/services/auth_api_service.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/attendance/repositories/teacher_attendance_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_attendance_deadline_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/navigation/admin_navigation_shell.dart';
import 'package:frontend/src/features/navigation/teacher_navigation_shell.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/assignments/repositories/teacher_assignments_repository.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';
import 'package:frontend/src/features/navigation/student_navigation_shell.dart';
import 'package:frontend/src/features/profile/repositories/student_profile_repository.dart';
import 'package:frontend/src/features/profile/repositories/teacher_profile_repository.dart';

void main() {
  runApp(const CampusLmsApp());
}

class CampusLmsApp extends StatelessWidget {
  final AuthApiService? authApiService;

  const CampusLmsApp({super.key, this.authApiService});

  @override
  Widget build(BuildContext context) {
    final AuthApiService authService = authApiService ?? AuthApiService();

    return MaterialApp(
      title: 'Campus LMS',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: Builder(
        builder: (BuildContext context) {
          return LoginScreen(
            onSignIn: (String identifier, String password) async {
              final LoginResponseModel response = await authService.login(
                identifier: identifier,
                password: password,
              );

              if (!context.mounted) return;

              if (response.role == UserRole.student) {
                final String studentId = response.identifier.isNotEmpty
                    ? response.identifier
                    : identifier;
                final webSocketService = WebSocketService(
                  tokenStorage: authService.tokenStorage,
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StudentNavigationShell(
                      currentStudentId: studentId,
                      webSocketService: webSocketService,
                      profileRepository: HttpStudentProfileRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      attendanceRepository: HttpAttendanceRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      coursesRepository: HttpCoursesRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      assignmentsRepository: HttpAssignmentsRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      onSignOut: () {
                        webSocketService.disconnect();
                        authService.logout();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                );
              } else if (response.role == UserRole.teacher) {
                final String teacherId = response.identifier.isNotEmpty
                    ? response.identifier
                    : identifier;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TeacherNavigationShell(
                      teacherIdentifier: teacherId,
                      attendanceRepository: HttpTeacherAttendanceRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      assignmentsRepository: HttpTeacherAssignmentsRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      profileRepository: HttpTeacherProfileRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      onSignOut: () {
                        authService.logout();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                );
              } else if (response.role == UserRole.admin) {
                final String adminId = response.identifier.isNotEmpty
                    ? response.identifier
                    : identifier;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AdminNavigationShell(
                      adminIdentifier: adminId,
                      studentRepository: HttpAdminStudentRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      teacherRepository: HttpAdminTeacherRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      academicStructureRepository: HttpAdminAcademicStructureRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      attendanceDeadlineRepository: HttpAdminAttendanceDeadlineRepository(
                        apiClient: authService.apiClient,
                        tokenStorage: authService.tokenStorage,
                      ),
                      onSignOut: () {
                        authService.logout();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                );
              } else {
                _showRoleNotSupportedDialog(
                  context,
                  roleName: response.rawRole,
                  portalType: 'Staff',
                );
              }
            },
            onForgotPassword: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ForgotPasswordScreen(
                    onSendCode: (String email) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => OtpVerificationScreen(
                            email: email,
                            // Note: Resend callback for preview interaction; does not claim an OTP was dispatched.
                            onResendCode: () {},
                            // Note: Navigation serves as UI preview only; does not claim backend verified authentication.
                            onVerifyCode: (String otp) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ResetPasswordScreen(
                                    email: email,
                                    // Note: Navigation serves as UI preview only; does not claim backend password modification.
                                    onResetPassword: (String newPassword) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => PasswordResetSuccessScreen(
                                            onBackToSignIn: () {
                                              Navigator.of(context).popUntil((route) => route.isFirst);
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showRoleNotSupportedDialog(
    BuildContext context, {
    required String roleName,
    required String portalType,
  }) {
    showDialog<void>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          key: const Key('role_not_supported_dialog'),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            '$portalType Portal Notice',
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
          ),
          content: Text(
            '$roleName portal is currently in development for mobile.\n\nCampus LMS mobile currently supports Student accounts. Please access your account through the administrative/faculty web portal.',
            style: const TextStyle(fontSize: 14, color: Color(0xFF475569), height: 1.4),
          ),
          actions: [
            TextButton(
              key: const Key('role_not_supported_ok_button'),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'OK',
                style: TextStyle(color: Color(0xFFA61B25), fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}
