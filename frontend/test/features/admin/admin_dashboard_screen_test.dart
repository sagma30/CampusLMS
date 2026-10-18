import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_academic_structure_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_create_student_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_dashboard_screen.dart';

class MockAdminStudentRepo implements AdminStudentRepository {
  CreatedStudentResponse? responseToReturn;
  Exception? exceptionToThrow;

  AdminOverviewMetrics? overviewMetricsToReturn;
  Exception? overviewExceptionToThrow;

  List<CreatedStudentResponse>? studentsToReturn;
  Exception? studentsExceptionToThrow;

  int getOverviewMetricsCallCount = 0;
  int getStudentsCallCount = 0;
  int updateStudentStatusCallCount = 0;
  int? lastUpdateStudentProfileId;
  bool? lastUpdateIsActive;
  Exception? updateStudentStatusExceptionToThrow;

  @override
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async {
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return responseToReturn ??
        CreatedStudentResponse(
          id: 1,
          userId: 1,
          studentId: request.studentId,
          firstName: request.firstName,
          lastName: request.lastName,
          email: request.email,
          programCode: request.programCode,
          programName: 'Sample Program',
          academicYear: request.academicYear,
          semesterNumber: request.semesterNumber,
          division: request.division,
          isActive: true,
        );
  }

  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async {
    getOverviewMetricsCallCount++;
    if (overviewExceptionToThrow != null) {
      throw overviewExceptionToThrow!;
    }
    return overviewMetricsToReturn ??
        const AdminOverviewMetrics(
          totalStudents: 25,
          totalTeachers: 6,
          activeStudents: 24,
        );
  }

  @override
  Future<List<CreatedStudentResponse>> getStudents() async {
    getStudentsCallCount++;
    if (studentsExceptionToThrow != null) {
      throw studentsExceptionToThrow!;
    }
    return studentsToReturn ??
        const [
          CreatedStudentResponse(
            id: 101,
            userId: 201,
            studentId: 'STU-2026-001',
            firstName: 'Aarav',
            lastName: 'Sharma',
            email: 'aarav.sharma@campus.edu',
            programCode: 'MCA',
            programName: 'Master of Computer Applications',
            academicYear: '2026-2027',
            semesterNumber: 1,
            division: 'A',
            isActive: true,
          ),
        ];
  }

  @override
  Future<CreatedStudentResponse> updateStudentStatus({
    required int studentProfileId,
    required bool isActive,
  }) async {
    updateStudentStatusCallCount++;
    lastUpdateStudentProfileId = studentProfileId;
    lastUpdateIsActive = isActive;
    if (updateStudentStatusExceptionToThrow != null) {
      throw updateStudentStatusExceptionToThrow!;
    }
    return CreatedStudentResponse(
      id: studentProfileId,
      userId: 201,
      studentId: 'STU-2026-001',
      firstName: 'Aarav',
      lastName: 'Sharma',
      email: 'aarav.sharma@campus.edu',
      programCode: 'MCA',
      programName: 'Master of Computer Applications',
      academicYear: '2026-2027',
      semesterNumber: 1,
      division: 'A',
      isActive: isActive,
    );
  }

  int deleteStudentCallCount = 0;
  int? lastDeleteStudentProfileId;
  Exception? deleteStudentExceptionToThrow;

  @override
  Future<void> deleteStudent(int studentProfileId) async {
    deleteStudentCallCount++;
    lastDeleteStudentProfileId = studentProfileId;
    if (deleteStudentExceptionToThrow != null) {
      throw deleteStudentExceptionToThrow!;
    }
  }
}

class MockAdminTeacherRepo implements AdminTeacherRepository {
  List<AdminTeacherResponse>? teachersToReturn;
  Exception? teachersExceptionToThrow;
  int getTeachersCallCount = 0;

  int updateTeacherCallCount = 0;
  int? lastUpdateTeacherId;
  UpdateTeacherRequest? lastUpdateRequest;
  Exception? updateTeacherExceptionToThrow;

  int updateTeacherStatusCallCount = 0;
  int? lastUpdateTeacherProfileId;
  bool? lastUpdateIsActive;
  Exception? updateTeacherStatusExceptionToThrow;

  List<DepartmentItem> departmentsToReturn = const [
    DepartmentItem(id: 1, code: 'CS', name: 'Computer Science'),
    DepartmentItem(id: 2, code: 'IT', name: 'Information Technology'),
  ];

  @override
  Future<List<AdminTeacherResponse>> getTeachers() async {
    getTeachersCallCount++;
    if (teachersExceptionToThrow != null) {
      throw teachersExceptionToThrow!;
    }
    return teachersToReturn ??
        const [
          AdminTeacherResponse(
            id: 201,
            userId: 301,
            employeeId: 'TCH-2026-001',
            firstName: 'Priya',
            lastName: 'Sharma',
            email: 'priya.sharma@campus.edu',
            departmentCode: 'CS',
            departmentName: 'Computer Science',
            qualification: 'Ph.D. in Computer Science',
            isActive: true,
          ),
        ];
  }

  @override
  Future<AdminTeacherResponse> getTeacher(int id) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async {
    updateTeacherCallCount++;
    lastUpdateTeacherId = id;
    lastUpdateRequest = request;
    if (updateTeacherExceptionToThrow != null) {
      throw updateTeacherExceptionToThrow!;
    }
    return AdminTeacherResponse(
      id: id,
      userId: 301,
      employeeId: 'TCH-2026-001',
      firstName: request.firstName,
      lastName: request.lastName,
      email: 'priya.sharma@campus.edu',
      departmentCode: request.departmentCode,
      departmentName: request.departmentCode == 'CS' ? 'Computer Science' : 'Information Technology',
      qualification: request.qualification,
      isActive: true,
    );
  }

  @override
  Future<AdminTeacherResponse> updateTeacherStatus({
    required int teacherProfileId,
    required bool isActive,
  }) async {
    updateTeacherStatusCallCount++;
    lastUpdateTeacherProfileId = teacherProfileId;
    lastUpdateIsActive = isActive;
    if (updateTeacherStatusExceptionToThrow != null) {
      throw updateTeacherStatusExceptionToThrow!;
    }
    return AdminTeacherResponse(
      id: teacherProfileId,
      userId: 301,
      employeeId: 'TCH-2026-001',
      firstName: 'Priya',
      lastName: 'Sharma',
      email: 'priya.sharma@campus.edu',
      departmentCode: 'CS',
      departmentName: 'Computer Science',
      qualification: 'Ph.D.',
      isActive: isActive,
    );
  }

  @override
  Future<List<DepartmentItem>> getDepartments() async => departmentsToReturn;
}

class MockAdminAcademicStructureRepo implements AdminAcademicStructureRepository {
  List<CourseTeacherModel> teacherOfferingsToReturn = [];
  Exception? teacherOfferingsExceptionToThrow;
  int getTeacherOfferingsCallCount = 0;
  int? lastGetTeacherOfferingsProfileId;

  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async {
    getTeacherOfferingsCallCount++;
    lastGetTeacherOfferingsProfileId = teacherProfileId;
    if (teacherOfferingsExceptionToThrow != null) {
      throw teacherOfferingsExceptionToThrow!;
    }
    return teacherOfferingsToReturn;
  }

  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => [];
  @override
  Future<List<AdminProgramModel>> getPrograms() async => [];
  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) => throw UnimplementedError();
  @override
  Future<AdminProgramModel> updateProgram({required int programId, required UpdateProgramRequest request}) => throw UnimplementedError();
  @override
  Future<void> deleteProgram(int programId) => throw UnimplementedError();
  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async => [];
  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) => throw UnimplementedError();
  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async => [];
  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) => throw UnimplementedError();
  @override
  Future<AdminAcademicTermModel> updateTermStatus({required int termId, required bool isActive}) => throw UnimplementedError();
  @override
  Future<List<AdminCourseModel>> getCourses() async => [];
  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) => throw UnimplementedError();
  @override
  Future<AdminCourseModel> updateCourse({required int courseId, required UpdateCourseRequest request}) => throw UnimplementedError();
  @override
  Future<void> deleteCourse(int courseId) => throw UnimplementedError();
  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async => [];
  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) => throw UnimplementedError();
  @override
  Future<void> deleteCourseOffering(int offeringId) => throw UnimplementedError();
  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async => [];
  @override
  Future<CourseTeacherModel> assignTeacherToOffering({required int offeringId, required AssignTeacherRequest request}) => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({required int offeringId, required int teacherProfileId, required ReplaceTeacherRequest request}) => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({required int offeringId, required int teacherProfileId, required bool isPrimary}) => throw UnimplementedError();
  @override
  Future<void> removeTeacherFromOffering({required int offeringId, required int teacherProfileId}) => throw UnimplementedError();

  List<AdminEnrollmentModel> studentEnrollmentsToReturn = [];
  Exception? studentEnrollmentsExceptionToThrow;
  int getStudentEnrollmentsCallCount = 0;
  int? lastGetStudentEnrollmentsProfileId;

  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({required int offeringId, required EnrollStudentRequest request}) => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentFromOffering({required int offeringId, required int studentProfileId}) => throw UnimplementedError();
  @override
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId) async {
    getStudentEnrollmentsCallCount++;
    lastGetStudentEnrollmentsProfileId = studentProfileId;
    if (studentEnrollmentsExceptionToThrow != null) {
      throw studentEnrollmentsExceptionToThrow!;
    }
    return studentEnrollmentsToReturn;
  }
  @override
  Future<List<AdminEnrollmentModel>> getEnrollments({int? offeringId, int? studentProfileId}) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request) => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentById(int enrollmentId) => throw UnimplementedError();
}

void main() {
  late MockAdminStudentRepo mockRepository;
  late MockAdminTeacherRepo mockTeacherRepository;
  late MockAdminAcademicStructureRepo mockAcademicRepository;

  setUp(() {
    mockRepository = MockAdminStudentRepo();
    mockTeacherRepository = MockAdminTeacherRepo();
    mockAcademicRepository = MockAdminAcademicStructureRepo();
  });

  Widget createTestWidget({
    String adminIdentifier = 'admin@campus.edu',
    VoidCallback? onSignOut,
    AdminTeacherRepository? teacherRepository,
    AdminAcademicStructureRepository? academicStructureRepository,
  }) {
    return MaterialApp(
      home: AdminDashboardScreen(
        adminIdentifier: adminIdentifier,
        studentRepository: mockRepository,
        teacherRepository: teacherRepository ?? mockTeacherRepository,
        academicStructureRepository: academicStructureRepository ?? mockAcademicRepository,
        onSignOut: onSignOut,
      ),
    );
  }

  testWidgets('AdminDashboardScreen renders header, identity, and governance notice', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Top branding
    expect(find.text('Campus LMS'), findsOneWidget);
    expect(find.text('Administrator Portal'), findsOneWidget);
    expect(find.byKey(const Key('admin_sign_out_button')), findsOneWidget);

    // Welcome banner & identity
    expect(find.text('Institution Administration'), findsOneWidget);
    expect(find.text('ADMIN'), findsOneWidget);
    expect(find.text('Signed in as admin@campus.edu'), findsOneWidget);

    // Provisioning section
    expect(find.text('Student Provisioning'), findsOneWidget);
    expect(find.byKey(const Key('admin_provision_student_button')), findsOneWidget);

    // Policy & governance notice regarding attendance prohibition
    expect(find.text('Academic Policy & Governance'), findsOneWidget);
    expect(
      find.textContaining('Attendance records are exclusively managed by authorized course faculty'),
      findsOneWidget,
    );
  });

  testWidgets('Displays live overview KPI metrics correctly', (WidgetTester tester) async {
    mockRepository.overviewMetricsToReturn = const AdminOverviewMetrics(
      totalStudents: 30,
      totalTeachers: 8,
      activeStudents: 28,
    );

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // KPI cards
    expect(find.byKey(const Key('admin_metric_total_students')), findsOneWidget);
    expect(find.byKey(const Key('admin_metric_active_students')), findsOneWidget);
    expect(find.byKey(const Key('admin_metric_total_teachers')), findsOneWidget);

    expect(find.text('30'), findsOneWidget);
    expect(find.text('28'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('Total Students'), findsOneWidget);
    expect(find.text('Active Students'), findsOneWidget);
    expect(find.text('Total Faculty'), findsOneWidget);
  });

  testWidgets('Displays registered students directory with details and status badge', (WidgetTester tester) async {
    mockRepository.studentsToReturn = const [
      CreatedStudentResponse(
        id: 101,
        userId: 201,
        studentId: 'STU-2026-001',
        firstName: 'Aarav',
        lastName: 'Sharma',
        email: 'aarav.sharma@campus.edu',
        programCode: 'MCA',
        programName: 'Master of Computer Applications',
        academicYear: '2026-2027',
        semesterNumber: 1,
        division: 'A',
        isActive: true,
      ),
      CreatedStudentResponse(
        id: 102,
        userId: 202,
        studentId: 'STU-2026-002',
        firstName: 'Diya',
        lastName: 'Patel',
        email: 'diya.patel@campus.edu',
        programCode: 'BCA',
        programName: 'Bachelor of Computer Applications',
        academicYear: '2026-2027',
        semesterNumber: 3,
        division: 'B',
        isActive: false,
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Registered Students'), findsOneWidget);
    expect(find.text('2 Students'), findsOneWidget);

    // First student
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('STU-2026-001 • aarav.sharma@campus.edu'), findsOneWidget);
    expect(find.text('MCA • Sem 1 • Div A'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);

    // Second student
    expect(find.text('Diya Patel'), findsOneWidget);
    expect(find.text('STU-2026-002 • diya.patel@campus.edu'), findsOneWidget);
    expect(find.text('BCA • Sem 3 • Div B'), findsOneWidget);
    expect(find.text('INACTIVE'), findsOneWidget);
  });

  testWidgets('Displays overview error state with working retry button', (WidgetTester tester) async {
    mockRepository.overviewExceptionToThrow = Exception('Network timeout');

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_overview_error')), findsOneWidget);
    expect(find.textContaining('Failed to load overview metrics'), findsOneWidget);
    expect(find.byKey(const Key('admin_overview_retry_button')), findsOneWidget);

    // Now clear the error and tap retry
    mockRepository.overviewExceptionToThrow = null;
    mockRepository.overviewMetricsToReturn = const AdminOverviewMetrics(
      totalStudents: 15,
      totalTeachers: 3,
      activeStudents: 15,
    );

    await tester.tap(find.byKey(const Key('admin_overview_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_overview_error')), findsNothing);
    expect(find.text('15'), findsNWidgets(2)); // Total and Active
    expect(find.text('3'), findsOneWidget); // Faculty
  });

  testWidgets('Displays student directory error state with working retry button', (WidgetTester tester) async {
    mockRepository.studentsExceptionToThrow = Exception('Server error 500');

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_students_error')), findsOneWidget);
    expect(find.textContaining('Failed to load registered students'), findsOneWidget);
    expect(find.byKey(const Key('admin_students_retry_button')), findsOneWidget);

    // Clear error and retry
    mockRepository.studentsExceptionToThrow = null;
    await tester.ensureVisible(find.byKey(const Key('admin_students_retry_button')));
    await tester.tap(find.byKey(const Key('admin_students_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_students_error')), findsNothing);
    expect(find.text('Aarav Sharma'), findsOneWidget);
  });

  testWidgets('Displays empty state when student list is empty', (WidgetTester tester) async {
    mockRepository.studentsToReturn = [];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_students_empty')), findsOneWidget);
    expect(find.text('No registered students found'), findsOneWidget);
    expect(find.text('0 Students'), findsOneWidget);
  });

  testWidgets('Refreshes metrics and student list after returning from student provisioning', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final initialOverviewCalls = mockRepository.getOverviewMetricsCallCount;
    final initialStudentCalls = mockRepository.getStudentsCallCount;

    // Navigate to student creation screen
    await tester.tap(find.byKey(const Key('admin_provision_student_button')));
    await tester.pumpAndSettle();

    expect(find.byType(AdminCreateStudentScreen), findsOneWidget);

    // Pop back from student creation screen
    final NavigatorState navigator = tester.state(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle();

    // Verify back on AdminDashboardScreen and reload was invoked
    expect(find.byType(AdminDashboardScreen), findsOneWidget);
    expect(mockRepository.getOverviewMetricsCallCount, greaterThan(initialOverviewCalls));
    expect(mockRepository.getStudentsCallCount, greaterThan(initialStudentCalls));
  });

  testWidgets('Tapping Sign Out button triggers confirmation dialog and callback', (WidgetTester tester) async {
    bool signedOut = false;
    await tester.pumpWidget(createTestWidget(
      onSignOut: () => signedOut = true,
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('admin_sign_out_button')));
    await tester.pumpAndSettle();

    expect(find.text('Sign Out'), findsNWidgets(2)); // Title and button
    expect(find.text('Are you sure you want to sign out from the Administrator Portal?'), findsOneWidget);

    await tester.tap(find.byKey(const Key('admin_confirm_signout_button')));
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
  });

  testWidgets('Deactivating an active student prompts confirmation and updates status', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Verify student is active initially
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);

    // Open student action menu
    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Active student should show Deactivate Account option
    expect(find.text('Deactivate Account'), findsOneWidget);
    await tester.tap(find.text('Deactivate Account'));
    await tester.pumpAndSettle();

    // Confirmation dialog should appear
    expect(find.text('Deactivate Student Account'), findsOneWidget);
    expect(
      find.textContaining('Are you sure you want to deactivate the account for Aarav Sharma (STU-2026-001)?'),
      findsOneWidget,
    );
    expect(find.textContaining('academic records, enrollments, and attendance history will be preserved'), findsOneWidget);

    // Tap confirm button in dialog
    await tester.tap(find.byKey(const Key('admin_confirm_status_button')));
    await tester.pumpAndSettle();

    // Verify repository was called with correct parameters
    expect(mockRepository.updateStudentStatusCallCount, equals(1));
    expect(mockRepository.lastUpdateStudentProfileId, equals(101));
    expect(mockRepository.lastUpdateIsActive, isFalse);
  });

  testWidgets('Reactivating an inactive student prompts confirmation and updates status', (WidgetTester tester) async {
    mockRepository.studentsToReturn = const [
      CreatedStudentResponse(
        id: 102,
        userId: 202,
        studentId: 'STU-2026-002',
        firstName: 'Diya',
        lastName: 'Patel',
        email: 'diya.patel@campus.edu',
        programCode: 'BCA',
        programName: 'Bachelor of Computer Applications',
        academicYear: '2026-2027',
        semesterNumber: 3,
        division: 'B',
        isActive: false,
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.text('Diya Patel'), findsOneWidget);
    expect(find.text('INACTIVE'), findsOneWidget);

    // Open menu for inactive student
    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-002'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Inactive student should show Reactivate Account option
    expect(find.text('Reactivate Account'), findsOneWidget);
    await tester.tap(find.text('Reactivate Account'));
    await tester.pumpAndSettle();

    // Confirmation dialog should appear
    expect(find.text('Reactivate Student Account'), findsOneWidget);
    expect(
      find.textContaining('Are you sure you want to reactivate the account for Diya Patel (STU-2026-002)?'),
      findsOneWidget,
    );

    // Confirm reactivation
    await tester.tap(find.byKey(const Key('admin_confirm_status_button')));
    await tester.pumpAndSettle();

    expect(mockRepository.updateStudentStatusCallCount, equals(1));
    expect(mockRepository.lastUpdateStudentProfileId, equals(102));
    expect(mockRepository.lastUpdateIsActive, isTrue);
  });

  testWidgets('Canceling confirmation dialog does not update student status', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deactivate Account'));
    await tester.pumpAndSettle();

    expect(find.text('Deactivate Student Account'), findsOneWidget);

    // Tap cancel
    await tester.tap(find.byKey(const Key('admin_cancel_status_button')));
    await tester.pumpAndSettle();

    // Verify dialog dismissed and no update was made
    expect(find.text('Deactivate Student Account'), findsNothing);
    expect(mockRepository.updateStudentStatusCallCount, equals(0));
  });

  testWidgets('Displays error message when updating student status fails', (WidgetTester tester) async {
    mockRepository.updateStudentStatusExceptionToThrow = const BadRequestException('Failed to update student account status');

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Deactivate Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('admin_confirm_status_button')));
    await tester.pumpAndSettle();

    // Error banner should be visible
    expect(find.byKey(const Key('admin_action_error_banner')), findsOneWidget);
    expect(find.text('Failed to update student account status'), findsWidgets);
  });

  testWidgets('Delete student menu item displays confirmation dialog, and cancel dismisses it', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Verify Delete Student Account is visible
    expect(find.text('Delete Student Account'), findsOneWidget);
    await tester.tap(find.text('Delete Student Account'));
    await tester.pumpAndSettle();

    // Verify confirmation dialog contents
    expect(find.text('Permanent Student Deletion'), findsOneWidget);
    expect(find.textContaining('Aarav Sharma (STU-2026-001)'), findsOneWidget);
    expect(find.textContaining('This action cannot be undone'), findsOneWidget);
    expect(find.textContaining('must be deactivated instead'), findsOneWidget);

    // Cancel deletion
    await tester.tap(find.byKey(const Key('admin_cancel_delete_student_button')));
    await tester.pumpAndSettle();

    expect(find.text('Permanent Student Deletion'), findsNothing);
    expect(mockRepository.deleteStudentCallCount, equals(0));
  });

  testWidgets('Confirming permanent delete calls repository, shows success snackbar, and reloads dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final initialOverviewCalls = mockRepository.getOverviewMetricsCallCount;
    final initialStudentCalls = mockRepository.getStudentsCallCount;

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Student Account'));
    await tester.pumpAndSettle();

    // Confirm deletion
    await tester.tap(find.byKey(const Key('admin_confirm_delete_student_button')));
    await tester.pumpAndSettle();

    expect(mockRepository.deleteStudentCallCount, equals(1));
    expect(mockRepository.lastDeleteStudentProfileId, equals(101));
    expect(find.text('Student STU-2026-001 permanently deleted.'), findsOneWidget);
    expect(mockRepository.getOverviewMetricsCallCount, greaterThan(initialOverviewCalls));
    expect(mockRepository.getStudentsCallCount, greaterThan(initialStudentCalls));
  });

  testWidgets('ConflictException during delete displays error banner and conflict snackbar', (WidgetTester tester) async {
    mockRepository.deleteStudentExceptionToThrow = const ConflictException(
      "Cannot delete student 'STU-2026-001' because academic course enrollments exist. Use account deactivation instead.",
    );

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete Student Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('admin_confirm_delete_student_button')));
    await tester.pumpAndSettle();

    expect(mockRepository.deleteStudentCallCount, equals(1));
    expect(find.byKey(const Key('admin_action_error_banner')), findsOneWidget);
    expect(
      find.textContaining('because academic course enrollments exist. Use account deactivation instead.'),
      findsWidgets,
    );
  });

  testWidgets('Directory switch allows switching to Faculty tab and viewing faculty directory', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Initially on Students tab
    expect(find.text('Registered Students'), findsOneWidget);
    expect(find.byKey(const Key('admin_provision_student_button')), findsOneWidget);

    // Tap Faculty tab in directory switch
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    // Now on Faculty tab
    expect(find.text('Faculty Directory'), findsOneWidget);
    expect(find.text('Faculty Provisioning'), findsOneWidget);
    expect(find.byKey(const Key('admin_provision_teacher_button')), findsOneWidget);
    expect(find.text('Registered Students'), findsNothing);
  });

  testWidgets('Displays faculty cards with name, employee ID, email, department, qualification, and status', (WidgetTester tester) async {
    mockTeacherRepository.teachersToReturn = const [
      AdminTeacherResponse(
        id: 201,
        userId: 301,
        employeeId: 'TCH-2026-001',
        firstName: 'Priya',
        lastName: 'Sharma',
        email: 'priya.sharma@campus.edu',
        departmentCode: 'CS',
        departmentName: 'Computer Science',
        qualification: 'Ph.D. in Computer Science',
        isActive: true,
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    // Verify faculty card details
    expect(find.text('Priya Sharma'), findsOneWidget);
    expect(find.text('TCH-2026-001 • priya.sharma@campus.edu'), findsOneWidget);
    expect(find.text('CS — Computer Science'), findsOneWidget);
    expect(find.text('Ph.D. in Computer Science'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
  });

  testWidgets('Opening edit faculty dialog updates permitted fields while keeping employee ID and email immutable', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    // Open faculty menu
    final menuFinder = find.byKey(const Key('admin_teacher_menu_TCH-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Tap Edit Details
    await tester.tap(find.text('Edit Details'));
    await tester.pumpAndSettle();

    // Verify dialog title and immutable notice
    expect(find.text('Edit Faculty Details'), findsOneWidget);
    expect(find.textContaining('Employee ID: TCH-2026-001'), findsOneWidget);
    expect(find.textContaining('Email: priya.sharma@campus.edu'), findsOneWidget);
    expect(find.textContaining('immutable'), findsOneWidget);

    // Edit last name and qualification
    final lastNameFinder = find.byKey(const Key('admin_edit_teacher_last_name_input'));
    await tester.enterText(lastNameFinder, 'Verma');
    final qualFinder = find.byKey(const Key('admin_edit_teacher_qualification_input'));
    await tester.enterText(qualFinder, 'Ph.D. & Postdoc');

    // Save changes
    await tester.tap(find.byKey(const Key('admin_confirm_edit_teacher_button')));
    await tester.pumpAndSettle();

    expect(mockTeacherRepository.updateTeacherCallCount, equals(1));
    expect(mockTeacherRepository.lastUpdateTeacherId, equals(201));
    expect(mockTeacherRepository.lastUpdateRequest?.lastName, equals('Verma'));
    expect(mockTeacherRepository.lastUpdateRequest?.qualification, equals('Ph.D. & Postdoc'));
  });

  testWidgets('Deactivating faculty account prompts confirmation and updates status to inactive', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    // Open faculty menu
    final menuFinder = find.byKey(const Key('admin_teacher_menu_TCH-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Tap Deactivate Account
    await tester.tap(find.text('Deactivate Account'));
    await tester.pumpAndSettle();

    // Verify confirmation dialog
    expect(find.text('Deactivate Faculty Account'), findsOneWidget);
    expect(find.textContaining('Are you sure you want to deactivate the account for Priya Sharma (TCH-2026-001)?'), findsOneWidget);

    // Confirm
    await tester.tap(find.byKey(const Key('admin_confirm_teacher_status_button')));
    await tester.pumpAndSettle();

    expect(mockTeacherRepository.updateTeacherStatusCallCount, equals(1));
    expect(mockTeacherRepository.lastUpdateTeacherProfileId, equals(201));
    expect(mockTeacherRepository.lastUpdateIsActive, isFalse);
  });

  testWidgets('Reactivating inactive faculty account updates status to active', (WidgetTester tester) async {
    mockTeacherRepository.teachersToReturn = const [
      AdminTeacherResponse(
        id: 202,
        userId: 302,
        employeeId: 'TCH-2026-002',
        firstName: 'Anil',
        lastName: 'Deshmukh',
        email: 'anil.deshmukh@campus.edu',
        departmentCode: 'IT',
        departmentName: 'Information Technology',
        qualification: 'M.Tech',
        isActive: false,
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    expect(find.text('Anil Deshmukh'), findsOneWidget);
    expect(find.text('INACTIVE'), findsOneWidget);

    // Open menu for inactive teacher
    final menuFinder = find.byKey(const Key('admin_teacher_menu_TCH-2026-002'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    // Should show Reactivate Account option
    expect(find.text('Reactivate Account'), findsOneWidget);
    await tester.tap(find.text('Reactivate Account'));
    await tester.pumpAndSettle();

    expect(find.text('Reactivate Faculty Account'), findsOneWidget);
    await tester.tap(find.byKey(const Key('admin_confirm_teacher_status_button')));
    await tester.pumpAndSettle();

    expect(mockTeacherRepository.updateTeacherStatusCallCount, equals(1));
    expect(mockTeacherRepository.lastUpdateTeacherProfileId, equals(202));
    expect(mockTeacherRepository.lastUpdateIsActive, isTrue);
  });

  testWidgets('Displays faculty directory empty state', (WidgetTester tester) async {
    mockTeacherRepository.teachersToReturn = [];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_teachers_empty')), findsOneWidget);
    expect(find.text('No registered faculty members found'), findsOneWidget);
  });

  testWidgets('Displays faculty directory error state with working retry button', (WidgetTester tester) async {
    mockTeacherRepository.teachersExceptionToThrow = const ServerException('Server error', 500);

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_teachers_error')), findsOneWidget);

    // Fix error and retry
    mockTeacherRepository.teachersExceptionToThrow = null;
    final retryFinder = find.byKey(const Key('admin_teachers_retry_button'));
    await tester.ensureVisible(retryFinder);
    await tester.tap(retryFinder);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_teachers_list')), findsOneWidget);
    expect(find.text('Priya Sharma'), findsOneWidget);
  });

  testWidgets('Tapping Academic Structure card button navigates to AdminAcademicStructureScreen', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final navButtonFinder = find.byKey(const Key('admin_navigate_academic_structure_button'));
    await tester.ensureVisible(navButtonFinder);
    expect(navButtonFinder, findsOneWidget);

    await tester.tap(navButtonFinder);
    await tester.pumpAndSettle();

    expect(find.byType(AdminAcademicStructureScreen), findsOneWidget);
    expect(find.text('Academic Structure'), findsOneWidget);
    expect(find.text('Institutional Catalog'), findsOneWidget);
  });

  testWidgets('Tapping Assigned Subjects opens modal bottom sheet and displays courses', (WidgetTester tester) async {
    mockAcademicRepository.teacherOfferingsToReturn = [
      const CourseTeacherModel(
        id: 501,
        courseOfferingId: 401,
        courseCode: 'CS101',
        courseName: 'Data Structures',
        teacherProfileId: 201,
        teacherEmployeeId: 'TCH-2026-001',
        teacherFullName: 'Priya Sharma',
        isPrimary: true,
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Switch to Faculty tab
    final facultyTabFinder = find.byKey(const Key('admin_directory_tab_faculty'));
    await tester.ensureVisible(facultyTabFinder);
    await tester.tap(facultyTabFinder);
    await tester.pumpAndSettle();

    // Open menu on first teacher
    final menuFinder = find.byKey(const Key('admin_teacher_menu_TCH-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    expect(find.text('Assigned Subjects'), findsOneWidget);
    await tester.tap(find.text('Assigned Subjects'));
    await tester.pumpAndSettle();

    // Bottom sheet should be visible with teacher details and assigned courses
    expect(find.text('Assigned Subjects'), findsWidgets);
    expect(find.textContaining('Priya Sharma (TCH-2026-001)'), findsOneWidget);
    expect(find.text('CS101 - Data Structures'), findsOneWidget);
    expect(mockAcademicRepository.getTeacherOfferingsCallCount, equals(1));
    expect(mockAcademicRepository.lastGetTeacherOfferingsProfileId, equals(201));
  });

  testWidgets('Tapping Enrolled Courses opens modal bottom sheet and displays enrolled courses', (WidgetTester tester) async {
    mockAcademicRepository.studentEnrollmentsToReturn = [
      const AdminEnrollmentModel(
        id: 701,
        courseOfferingId: 401,
        courseCode: 'CS101',
        courseName: 'Data Structures',
        credits: 4,
        studentProfileId: 101,
        studentId: 'STU-2026-001',
        studentFullName: 'Aarav Patel',
        status: 'ACTIVE',
      ),
    ];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Student tab is selected by default, find first student menu
    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    expect(find.text('Enrolled Courses'), findsOneWidget);
    await tester.tap(find.text('Enrolled Courses'));
    await tester.pumpAndSettle();

    // Bottom sheet should be visible with student details and enrolled courses
    expect(find.text('Enrolled Courses'), findsWidgets);
    expect(find.textContaining('Aarav Sharma (STU-2026-001)'), findsOneWidget);
    expect(find.text('CS101 - Data Structures'), findsOneWidget);
    expect(mockAcademicRepository.getStudentEnrollmentsCallCount, equals(1));
    expect(mockAcademicRepository.lastGetStudentEnrollmentsProfileId, equals(101));
  });

  testWidgets('Shows empty state when student has no enrolled courses', (WidgetTester tester) async {
    mockAcademicRepository.studentEnrollmentsToReturn = [];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const Key('admin_student_menu_STU-2026-001'));
    await tester.ensureVisible(menuFinder);
    await tester.tap(menuFinder);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enrolled Courses'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_student_enrollments_empty')), findsOneWidget);
    expect(find.text('No courses currently enrolled for this student.'), findsOneWidget);
  });
}
