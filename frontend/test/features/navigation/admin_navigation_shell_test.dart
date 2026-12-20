import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/models/attendance_deadline_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_attendance_deadline_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_academic_structure_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_attendance_deadline_screen.dart';
import 'package:frontend/src/features/navigation/admin_navigation_shell.dart';

class FakeAdminStudentRepo implements AdminStudentRepository {
  AdminOverviewMetrics overviewMetrics;
  List<CreatedStudentResponse> students;

  FakeAdminStudentRepo({
    this.overviewMetrics = const AdminOverviewMetrics(
      totalStudents: 120,
      activeStudents: 115,
      totalTeachers: 18,
    ),
    this.students = const [],
  });

  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async => overviewMetrics;

  @override
  Future<List<CreatedStudentResponse>> getStudents() async => students;

  @override
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async =>
      throw UnimplementedError();

  @override
  Future<CreatedStudentResponse> updateStudentStatus({
    required int studentProfileId,
    required bool isActive,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteStudent(int studentProfileId) async => throw UnimplementedError();
}

class FakeAdminTeacherRepo implements AdminTeacherRepository {
  List<AdminTeacherResponse> teachers;
  List<DepartmentItem> departments;

  FakeAdminTeacherRepo({
    this.teachers = const [],
    this.departments = const [],
  });

  @override
  Future<List<AdminTeacherResponse>> getTeachers() async => teachers;

  @override
  Future<AdminTeacherResponse> getTeacher(int id) async =>
      teachers.firstWhere((t) => t.id == id);

  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacherStatus({
    required int teacherProfileId,
    required bool isActive,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<DepartmentItem>> getDepartments() async => departments;
}

class FakeAdminAcademicStructureRepo implements AdminAcademicStructureRepository {
  List<AdminProgramModel> programs;
  List<AdminAcademicTermModel> terms;

  FakeAdminAcademicStructureRepo({
    this.programs = const [],
    this.terms = const [],
  });

  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => [];

  @override
  Future<List<AdminProgramModel>> getPrograms() async => programs;

  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminProgramModel> updateProgram({
    required int programId,
    required UpdateProgramRequest request,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteProgram(int programId) async => throw UnimplementedError();

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async => [];

  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async =>
      throw UnimplementedError();

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async => terms;

  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminAcademicTermModel> updateTermStatus({
    required int termId,
    required bool isActive,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<AdminCourseModel>> getCourses() async => [];

  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) async =>
      throw UnimplementedError();

  @override
  Future<AdminCourseModel> updateCourse({
    required int courseId,
    required UpdateCourseRequest request,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteCourse(int courseId) async => throw UnimplementedError();

  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async =>
      [];

  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) async =>
      throw UnimplementedError();

  @override
  Future<void> deleteCourseOffering(int offeringId) async => throw UnimplementedError();

  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async => [];

  @override
  Future<CourseTeacherModel> assignTeacherToOffering({
    required int offeringId,
    required AssignTeacherRequest request,
  }) async =>
      throw UnimplementedError();

  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({
    required int offeringId,
    required int teacherProfileId,
    required ReplaceTeacherRequest request,
  }) async =>
      throw UnimplementedError();

  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({
    required int offeringId,
    required int teacherProfileId,
    required bool isPrimary,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> removeTeacherFromOffering({
    required int offeringId,
    required int teacherProfileId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async => [];

  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async => [];

  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({
    required int offeringId,
    required EnrollStudentRequest request,
  }) async =>
      throw UnimplementedError();

  @override
  Future<void> removeEnrollmentFromOffering({
    required int offeringId,
    required int studentProfileId,
  }) async =>
      throw UnimplementedError();

  @override
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId) async => [];

  @override
  Future<List<AdminEnrollmentModel>> getEnrollments({
    int? offeringId,
    int? studentProfileId,
  }) async =>
      [];

  @override
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request) async =>
      throw UnimplementedError();

  @override
  Future<void> removeEnrollmentById(int enrollmentId) async => throw UnimplementedError();
}

class FakeAdminAttendanceDeadlineRepo implements AdminAttendanceDeadlineRepository {
  List<LectureSessionExtensionStatusModel> sessions;

  FakeAdminAttendanceDeadlineRepo({this.sessions = const []});

  @override
  Future<List<LectureSessionExtensionStatusModel>> getSessionsWithExtensionStatus() async => sessions;

  @override
  Future<LectureSessionExtensionStatusModel> getSessionExtensionStatus(int sessionId) async =>
      throw UnimplementedError();

  @override
  Future<AttendanceExtensionModel> grantExtension({
    required int sessionId,
    required GrantAttendanceExtensionRequest request,
  }) async =>
      throw UnimplementedError();
}

void main() {
  const sampleStudent = CreatedStudentResponse(
    id: 1,
    userId: 10,
    studentId: 'STU-2026-001',
    firstName: 'Aarav',
    lastName: 'Sharma',
    email: 'aarav.sharma@campuslms.edu',
    programCode: 'BCA',
    programName: 'Bachelor of Computer Applications',
    academicYear: '2026-2027',
    semesterNumber: 5,
    division: 'A',
    isActive: true,
  );

  const sampleTeacher = AdminTeacherResponse(
    id: 1,
    userId: 20,
    employeeId: 'TCH-2026-001',
    firstName: 'Dr. Suresh',
    lastName: 'Verma',
    email: 'suresh.verma@campuslms.edu',
    departmentCode: 'MCA',
    departmentName: 'Master of Computer Applications',
    qualification: 'Ph.D. in Computer Science',
    isActive: true,
  );

  Widget createShellWidget({
    VoidCallback? onSignOut,
    int initialIndex = 0,
    List<LectureSessionExtensionStatusModel> deadlineSessions = const [],
  }) {
    return MaterialApp(
      home: AdminNavigationShell(
        adminIdentifier: 'admin@campuslms.edu',
        studentRepository: FakeAdminStudentRepo(
          students: const [sampleStudent],
        ),
        teacherRepository: FakeAdminTeacherRepo(
          teachers: const [sampleTeacher],
        ),
        academicStructureRepository: FakeAdminAcademicStructureRepo(),
        attendanceDeadlineRepository: FakeAdminAttendanceDeadlineRepo(
          sessions: deadlineSessions,
        ),
        onSignOut: onSignOut,
        initialIndex: initialIndex,
      ),
    );
  }

  group('AdminNavigationShell Architecture & Tabs', () {
    testWidgets('Renders bottom navigation with 4 tabs and starts on Home (tab 0)',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Bottom Navigation items
      expect(find.byKey(const Key('admin_bottom_navigation_bar')), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('Academics'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Top App Bar Branding
      expect(find.text('Campus '), findsOneWidget);
      expect(find.text('LMS'), findsOneWidget);
      expect(find.text('MET INSTITUTE • ADMIN PORTAL'), findsOneWidget);
      expect(find.byKey(const Key('admin_top_avatar_button')), findsOneWidget);

      // Home Tab Contents
      expect(find.byKey(const Key('admin_home_tab_view')), findsOneWidget);
      expect(find.text('Institutional Control Panel'), findsOneWidget);
      expect(find.text('Institutional Overview'), findsOneWidget);
      expect(find.byKey(const Key('admin_metric_total_students')), findsOneWidget);
      expect(find.text('Quick Management Actions'), findsOneWidget);
      expect(find.text('Academic Policy & Governance'), findsOneWidget);
    });

    testWidgets('Switches to Users tab (tab 1) and shows student and faculty directories',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap on Users tab
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_users_tab_view')), findsOneWidget);
      expect(find.byKey(const Key('admin_directory_tab_students')), findsOneWidget);
      expect(find.byKey(const Key('admin_directory_tab_faculty')), findsOneWidget);

      // Student directory active by default
      expect(find.text('Aarav Sharma'), findsOneWidget);
      expect(find.textContaining('STU-2026-001'), findsOneWidget);

      // Switch to Faculty tab
      await tester.tap(find.byKey(const Key('admin_directory_tab_faculty')));
      await tester.pumpAndSettle();

      expect(find.text('Dr. Suresh Verma'), findsOneWidget);
      expect(find.textContaining('TCH-2026-001'), findsOneWidget);
    });

    testWidgets('Switches to Academics tab (tab 2) and renders Academic Hub cards',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap on Academics tab
      await tester.tap(find.text('Academics'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academics_tab_view')), findsOneWidget);
      expect(find.text('Academic Management Hub'), findsOneWidget);
      expect(find.text('Academic Structure & Catalog'), findsOneWidget);
      expect(find.text('Attendance Deadline Management'), findsOneWidget);
      expect(find.byKey(const Key('admin_navigate_academic_structure_button')), findsOneWidget);
      expect(find.byKey(const Key('admin_navigate_attendance_deadlines_button')), findsOneWidget);
    });

    testWidgets('Navigates to AdminAcademicStructureScreen from Academics tab',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget(initialIndex: 2));
      await tester.pumpAndSettle();

      // Tap View Academic Structure button
      final buttonFinder = find.byKey(const Key('admin_navigate_academic_structure_button'));
      await tester.ensureVisible(buttonFinder);
      await tester.pumpAndSettle();
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      // Verify AdminAcademicStructureScreen is pushed
      expect(find.byType(AdminAcademicStructureScreen), findsOneWidget);
      expect(find.text('Academic Structure'), findsWidgets);
    });

    testWidgets('Navigates to AdminAttendanceDeadlineScreen from Academics tab',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget(initialIndex: 2));
      await tester.pumpAndSettle();

      // Tap Manage Attendance Deadlines button
      final buttonFinder = find.byKey(const Key('admin_navigate_attendance_deadlines_button'));
      await tester.ensureVisible(buttonFinder);
      await tester.pumpAndSettle();
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      // Verify AdminAttendanceDeadlineScreen is pushed
      expect(find.byType(AdminAttendanceDeadlineScreen), findsOneWidget);
      expect(find.text('Attendance Deadline Extensions'), findsOneWidget);
    });

    testWidgets('Home tab quick actions jump to Users and Academics tabs',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap User Directories quick action
      await tester.tap(find.byKey(const Key('admin_home_action_users')));
      await tester.pumpAndSettle();

      // Verify now on Users tab
      expect(find.byKey(const Key('admin_users_tab_view')), findsOneWidget);

      // Return to Home
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_home_tab_view')), findsOneWidget);

      // Tap Academic Hub quick action
      await tester.tap(find.byKey(const Key('admin_home_action_academics')));
      await tester.pumpAndSettle();

      // Verify now on Academics tab
      expect(find.byKey(const Key('admin_academics_tab_view')), findsOneWidget);
    });

    testWidgets('Home tab attendance deadline quick action navigates to AdminAttendanceDeadlineScreen',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap Attendance Deadlines quick action
      final actionFinder = find.byKey(const Key('admin_home_action_attendance'));
      await tester.ensureVisible(actionFinder);
      await tester.pumpAndSettle();
      await tester.tap(actionFinder);
      await tester.pumpAndSettle();

      // Verify navigated to deadline extension screen
      expect(find.byType(AdminAttendanceDeadlineScreen), findsOneWidget);
    });

    testWidgets('Switches to Profile tab (tab 3) and displays administrator information',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap on Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_profile_tab_view')), findsOneWidget);
      expect(find.text('System Administrator'), findsOneWidget);
      expect(find.text('admin@campuslms.edu • Administrator Portal'), findsOneWidget);
      expect(find.text('MET Institute of Management'), findsOneWidget);
      expect(find.text('Institutional Administrator (ADMIN)'), findsOneWidget);
      expect(find.byKey(const Key('admin_profile_signout_button')), findsOneWidget);
    });

    testWidgets('Top bar avatar button switches directly to Profile tab',
        (WidgetTester tester) async {
      await tester.pumpWidget(createShellWidget());
      await tester.pumpAndSettle();

      // Tap top avatar
      await tester.tap(find.byKey(const Key('admin_top_avatar_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_profile_tab_view')), findsOneWidget);
    });

    testWidgets('Sign out button shows dialog and calls onSignOut on confirmation',
        (WidgetTester tester) async {
      bool signOutCalled = false;
      await tester.pumpWidget(createShellWidget(
        initialIndex: 3,
        onSignOut: () {
          signOutCalled = true;
        },
      ));
      await tester.pumpAndSettle();

      // Tap Sign Out button
      final signOutButton = find.byKey(const Key('admin_profile_signout_button'));
      await tester.ensureVisible(signOutButton);
      await tester.pumpAndSettle();
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();

      // Dialog is displayed
      expect(find.text('Sign Out'), findsNWidgets(2)); // Title and button
      expect(
        find.text('Are you sure you want to sign out from the Administrator Portal?'),
        findsOneWidget,
      );

      // Cancel dismisses dialog
      await tester.tap(find.byKey(const Key('admin_signout_cancel_button')));
      await tester.pumpAndSettle();
      expect(
        find.text('Are you sure you want to sign out from the Administrator Portal?'),
        findsNothing,
      );
      expect(signOutCalled, isFalse);

      // Tap Sign Out again and confirm
      await tester.ensureVisible(signOutButton);
      await tester.pumpAndSettle();
      await tester.tap(signOutButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('admin_signout_confirm_button')));
      await tester.pumpAndSettle();

      expect(signOutCalled, isTrue);
    });
  });
}
