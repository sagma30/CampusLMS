import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_student_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_student_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_create_student_screen.dart';

class MockAdminStudentRepo implements AdminStudentRepository {
  CreatedStudentResponse? responseToReturn;
  Exception? exceptionToThrow;
  CreateStudentRequest? lastRequest;
  int callCount = 0;
  Completer<CreatedStudentResponse>? delayCompleter;

  @override
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async {
    callCount++;
    lastRequest = request;

    if (delayCompleter != null) {
      return delayCompleter!.future;
    }

    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }

    return responseToReturn ??
        CreatedStudentResponse(
          id: 701,
          userId: 501,
          studentId: request.studentId,
          firstName: request.firstName,
          lastName: request.lastName,
          email: request.email,
          programCode: request.programCode,
          programName: 'Bachelor of Computer Applications',
          academicYear: request.academicYear,
          semesterNumber: request.semesterNumber,
          division: request.division,
          isActive: true,
          createdAt: DateTime.parse('2026-10-12T12:00:00Z'),
        );
  }

  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async {
    return const AdminOverviewMetrics(
      totalStudents: 10,
      totalTeachers: 2,
      activeStudents: 10,
    );
  }

  @override
  Future<List<CreatedStudentResponse>> getStudents() async {
    return const [];
  }

  @override
  Future<CreatedStudentResponse> updateStudentStatus({
    required int studentProfileId,
    required bool isActive,
  }) async {
    return CreatedStudentResponse(
      id: studentProfileId,
      userId: 1,
      studentId: 'STU-2026-001',
      firstName: 'Test',
      lastName: 'Student',
      email: 'test@campus.edu',
      programCode: 'MCA',
      programName: 'Sample Program',
      academicYear: '2026-2027',
      semesterNumber: 1,
      isActive: isActive,
    );
  }

  @override
  Future<void> deleteStudent(int studentProfileId) async {}
}

class MockAdminAcademicStructureRepo implements AdminAcademicStructureRepository {
  List<AdminProgramModel> programs = [
    const AdminProgramModel(
      id: 1,
      code: 'BCA',
      name: 'Bachelor of Computer Applications',
      degreeType: 'UNDERGRADUATE',
      totalSemesters: 6,
    ),
    const AdminProgramModel(
      id: 2,
      code: 'MCA',
      name: 'Master of Computer Applications',
      degreeType: 'POSTGRADUATE',
      totalSemesters: 4,
    ),
  ];

  List<AdminAcademicYearModel> academicYears = [
    const AdminAcademicYearModel(
      id: 1,
      name: '2026-2027',
      startDate: '2026-07-01',
      endDate: '2027-06-30',
      isCurrent: true,
    ),
    const AdminAcademicYearModel(
      id: 2,
      name: '2025-2026',
      startDate: '2025-07-01',
      endDate: '2026-06-30',
      isCurrent: false,
    ),
  ];

  List<AdminAcademicTermModel> terms = [
    const AdminAcademicTermModel(
      id: 101,
      programId: 1,
      programCode: 'BCA',
      academicYearId: 1,
      academicYearName: '2026-2027',
      semesterNumber: 5,
      isActive: true,
    ),
    const AdminAcademicTermModel(
      id: 102,
      programId: 1,
      programCode: 'BCA',
      academicYearId: 1,
      academicYearName: '2026-2027',
      semesterNumber: 6,
      isActive: true,
    ),
    const AdminAcademicTermModel(
      id: 103,
      programId: 2,
      programCode: 'MCA',
      academicYearId: 1,
      academicYearName: '2026-2027',
      semesterNumber: 1,
      isActive: true,
    ),
    const AdminAcademicTermModel(
      id: 104,
      programId: 1,
      programCode: 'BCA',
      academicYearId: 2,
      academicYearName: '2025-2026',
      semesterNumber: 3,
      isActive: true,
    ),
  ];

  Exception? exceptionToThrow;
  Completer<void>? delayCompleter;
  int getProgramsCallCount = 0;

  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => [];

  @override
  Future<List<AdminProgramModel>> getPrograms() async {
    getProgramsCallCount++;
    if (delayCompleter != null) await delayCompleter!.future;
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return programs;
  }

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async {
    if (delayCompleter != null) await delayCompleter!.future;
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return academicYears;
  }

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async {
    if (delayCompleter != null) await delayCompleter!.future;
    if (exceptionToThrow != null) throw exceptionToThrow!;
    return terms;
  }

  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async => throw UnimplementedError();
  @override
  Future<AdminProgramModel> updateProgram({required int programId, required UpdateProgramRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteProgram(int programId) async => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async => throw UnimplementedError();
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

void main() {
  late MockAdminStudentRepo mockStudentRepo;
  late MockAdminAcademicStructureRepo mockAcademicRepo;

  setUp(() {
    mockStudentRepo = MockAdminStudentRepo();
    mockAcademicRepo = MockAdminAcademicStructureRepo();
  });

  Widget createTestWidget({
    MockAdminStudentRepo? studentRepo,
    MockAdminAcademicStructureRepo? academicRepo,
  }) {
    return MaterialApp(
      home: AdminCreateStudentScreen(
        studentRepository: studentRepo ?? mockStudentRepo,
        academicStructureRepository: academicRepo ?? mockAcademicRepo,
      ),
    );
  }

  testWidgets('Renders all input fields and populates authoritative dropdowns with initial selection', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_student_id_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_first_name_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_last_name_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_email_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_password_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_division_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_create_student_submit_button')), findsOneWidget);

    // Dropdowns populated from authoritative repo
    expect(find.byKey(const Key('admin_program_dropdown')), findsOneWidget);
    expect(find.byKey(const Key('admin_academic_year_dropdown')), findsOneWidget);
    expect(find.byKey(const Key('admin_semester_dropdown')), findsOneWidget);

    // Initial selected values
    expect(find.text('BCA — Bachelor of Computer Applications'), findsOneWidget);
    expect(find.text('2026-2027 (Current)'), findsOneWidget);
    expect(find.text('Semester 5'), findsOneWidget);
  });

  testWidgets('Updates available semesters dynamically when changing program', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Verify initial state has BCA and Semester 5
    expect(find.text('BCA — Bachelor of Computer Applications'), findsOneWidget);
    expect(find.text('Semester 5'), findsOneWidget);

    // Open program dropdown
    await tester.ensureVisible(find.byKey(const Key('admin_program_dropdown')));
    await tester.tap(find.byKey(const Key('admin_program_dropdown')));
    await tester.pumpAndSettle();

    // Select MCA
    await tester.tap(find.text('MCA — Master of Computer Applications').last);
    await tester.pumpAndSettle();

    // Dependent semester dropdown automatically updates to MCA terms: Semester 1
    expect(find.text('MCA — Master of Computer Applications'), findsOneWidget);
    expect(find.text('Semester 1'), findsOneWidget);
    expect(find.text('Semester 5'), findsNothing);
  });

  testWidgets('Updates available semesters dynamically when changing academic year', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    // Open academic year dropdown
    await tester.ensureVisible(find.byKey(const Key('admin_academic_year_dropdown')));
    await tester.tap(find.byKey(const Key('admin_academic_year_dropdown')));
    await tester.pumpAndSettle();

    // Select 2025-2026
    await tester.tap(find.text('2025-2026').last);
    await tester.pumpAndSettle();

    // BCA in 2025-2026 has term 104 (Semester 3)
    expect(find.text('2025-2026'), findsOneWidget);
    expect(find.text('Semester 3'), findsOneWidget);
  });

  testWidgets('Displays loading indicator while academic structure data is loading', (WidgetTester tester) async {
    final completer = Completer<void>();
    mockAcademicRepo.delayCompleter = completer;

    await tester.pumpWidget(createTestWidget());
    await tester.pump(); // Render first frame

    expect(find.byKey(const Key('admin_academic_loading_indicator')), findsOneWidget);
    expect(find.text('Loading academic catalog...'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_academic_loading_indicator')), findsNothing);
    expect(find.byKey(const Key('admin_program_dropdown')), findsOneWidget);
  });

  testWidgets('Displays error banner and retry button when academic catalog fails to load', (WidgetTester tester) async {
    mockAcademicRepo.exceptionToThrow = const NetworkException('Failed to reach academic catalog service');

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to load academic catalog: Failed to reach academic catalog service'), findsOneWidget);
    expect(find.byKey(const Key('admin_academic_retry_button')), findsOneWidget);

    // Fix error and tap retry
    mockAcademicRepo.exceptionToThrow = null;
    await tester.ensureVisible(find.byKey(const Key('admin_academic_retry_button')));
    await tester.tap(find.byKey(const Key('admin_academic_retry_button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_academic_retry_button')), findsNothing);
    expect(find.byKey(const Key('admin_program_dropdown')), findsOneWidget);
    expect(mockAcademicRepo.getProgramsCallCount, equals(2));
  });

  testWidgets('Displays empty catalog warning if programs are empty', (WidgetTester tester) async {
    mockAcademicRepo.programs = [];

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    expect(find.textContaining('Academic catalog is incomplete'), findsOneWidget);
    expect(find.byKey(const Key('admin_program_dropdown')), findsNothing);
  });

  testWidgets('Validates required fields, email format, and password length', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_password_input')), '123'); // < 6 chars
    await tester.enterText(find.byKey(const Key('admin_email_input')), 'not-an-email');

    await tester.ensureVisible(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Student ID is required'), findsOneWidget);
    expect(find.text('First name is required'), findsOneWidget);
    expect(find.text('Last name is required'), findsOneWidget);
    expect(find.text('Enter a valid institutional email'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);

    expect(mockStudentRepo.callCount, equals(0));
  });

  testWidgets('Submits valid form with authoritative academicTermId and displays success summary', (WidgetTester tester) async {
    final completer = Completer<CreatedStudentResponse>();
    mockStudentRepo.delayCompleter = completer;

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_student_id_input')), 'STU-2026-003');
    await tester.enterText(find.byKey(const Key('admin_first_name_input')), 'Rohan');
    await tester.enterText(find.byKey(const Key('admin_last_name_input')), 'Verma');
    await tester.enterText(find.byKey(const Key('admin_email_input')), 'rohan.verma@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_password_input')), 'SecurePass123!');

    await tester.ensureVisible(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.pump(); // Start submission

    // Loading indicator is visible
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Complete async call
    completer.complete(CreatedStudentResponse(
      id: 701,
      userId: 501,
      studentId: 'STU-2026-003',
      firstName: 'Rohan',
      lastName: 'Verma',
      email: 'rohan.verma@campus.edu',
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      academicYear: '2026-2027',
      semesterNumber: 5,
      division: 'A',
      isActive: true,
      createdAt: DateTime.parse('2026-10-12T12:00:00Z'),
    ));

    await tester.pumpAndSettle(); // Finish submission

    // Success view rendered
    expect(find.text('Student Account Provisioned'), findsOneWidget);
    expect(find.byKey(const Key('created_student_name_text')), findsOneWidget);
    expect(find.text('Rohan Verma'), findsOneWidget);
    expect(find.text('STU-2026-003'), findsOneWidget);
    expect(find.text('rohan.verma@campus.edu'), findsOneWidget);
    expect(find.text('BCA — Bachelor of Computer Applications'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);

    // Security check: password never rendered
    expect(find.text('SecurePass123!'), findsNothing);

    // Verify repository call includes authoritative fields
    expect(mockStudentRepo.callCount, equals(1));
    expect(mockStudentRepo.lastRequest?.studentId, equals('STU-2026-003'));
    expect(mockStudentRepo.lastRequest?.programCode, equals('BCA'));
    expect(mockStudentRepo.lastRequest?.academicYear, equals('2026-2027'));
    expect(mockStudentRepo.lastRequest?.semesterNumber, equals(5));
    expect(mockStudentRepo.lastRequest?.academicTermId, equals(101));
  });

  testWidgets('Displays error banner when repository throws ConflictException', (WidgetTester tester) async {
    mockStudentRepo.exceptionToThrow =
        const ConflictException('Student ID is already registered: STU-2026-003');

    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_student_id_input')), 'STU-2026-003');
    await tester.enterText(find.byKey(const Key('admin_first_name_input')), 'Rohan');
    await tester.enterText(find.byKey(const Key('admin_last_name_input')), 'Verma');
    await tester.enterText(find.byKey(const Key('admin_email_input')), 'rohan.verma@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_password_input')), 'SecurePass123!');

    await tester.ensureVisible(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Student ID is already registered: STU-2026-003'), findsOneWidget);
  });

  testWidgets('Provision Another Student button resets form view', (WidgetTester tester) async {
    await tester.pumpWidget(createTestWidget());
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_student_id_input')), 'STU-2026-003');
    await tester.enterText(find.byKey(const Key('admin_first_name_input')), 'Rohan');
    await tester.enterText(find.byKey(const Key('admin_last_name_input')), 'Verma');
    await tester.enterText(find.byKey(const Key('admin_email_input')), 'rohan.verma@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_password_input')), 'SecurePass123!');

    await tester.ensureVisible(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_student_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Student Account Provisioned'), findsOneWidget);

    // Tap Provision Another Student
    await tester.ensureVisible(find.byKey(const Key('admin_provision_another_button')));
    await tester.tap(find.byKey(const Key('admin_provision_another_button')));
    await tester.pumpAndSettle();

    // Verify form is visible again and input controllers are cleared
    expect(find.byKey(const Key('admin_student_id_input')), findsOneWidget);
    expect(find.text('Rohan'), findsNothing);
  });
}
