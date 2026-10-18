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

class MockAdminStudentRepo implements AdminStudentRepository {
  List<CreatedStudentResponse> students = [
    const CreatedStudentResponse(
      id: 10,
      userId: 100,
      studentId: 'STU001',
      firstName: 'Alice',
      lastName: 'Johnson',
      email: 'alice@campus.edu',
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      academicYear: '2026-2027',
      semesterNumber: 5,
      isActive: true,
    ),
    const CreatedStudentResponse(
      id: 11,
      userId: 101,
      studentId: 'STU002',
      firstName: 'Bob',
      lastName: 'Smith',
      email: 'bob@campus.edu',
      programCode: 'MCA',
      programName: 'Master of Computer Applications',
      academicYear: '2026-2027',
      semesterNumber: 1,
      isActive: true,
    ),
  ];

  Exception? getStudentsExceptionToThrow;

  @override
  Future<List<CreatedStudentResponse>> getStudents() async {
    if (getStudentsExceptionToThrow != null) throw getStudentsExceptionToThrow!;
    return students;
  }

  @override
  Future<CreatedStudentResponse> createStudent(CreateStudentRequest request) async => throw UnimplementedError();
  @override
  Future<AdminOverviewMetrics> getOverviewMetrics() async => throw UnimplementedError();
  @override
  Future<CreatedStudentResponse> updateStudentStatus({required int studentProfileId, required bool isActive}) async => throw UnimplementedError();
  @override
  Future<void> deleteStudent(int studentProfileId) async => throw UnimplementedError();
}

class MockAdminTeacherRepo implements AdminTeacherRepository {
  List<AdminTeacherResponse> teachers = [
    const AdminTeacherResponse(
      id: 5,
      userId: 50,
      employeeId: 'FAC001',
      firstName: 'Alan',
      lastName: 'Turing',
      email: 'alan@campus.edu',
      departmentCode: 'IT',
      departmentName: 'Information Technology',
      isActive: true,
    ),
    const AdminTeacherResponse(
      id: 6,
      userId: 51,
      employeeId: 'FAC002',
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@campus.edu',
      departmentCode: 'IT',
      departmentName: 'Information Technology',
      isActive: true,
    ),
  ];

  @override
  Future<List<AdminTeacherResponse>> getTeachers() async => teachers;

  @override
  Future<AdminTeacherResponse> getTeacher(int id) async => teachers.firstWhere((t) => t.id == id);

  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacherStatus({required int teacherProfileId, required bool isActive}) async => throw UnimplementedError();

  @override
  Future<List<DepartmentItem>> getDepartments() async => [];
}

class MockAdminAcademicStructureRepo implements AdminAcademicStructureRepository {
  List<AdminDepartmentModel>? departmentsToReturn;
  List<AdminProgramModel>? programsToReturn;
  List<AdminAcademicYearModel>? yearsToReturn;
  List<AdminAcademicTermModel>? termsToReturn;
  List<AdminCourseModel>? coursesToReturn;
  List<AdminCourseOfferingModel>? offeringsToReturn;

  Exception? programsExceptionToThrow;
  Exception? yearsExceptionToThrow;
  Exception? termsExceptionToThrow;
  Exception? coursesExceptionToThrow;

  int getProgramsCallCount = 0;
  int getAcademicYearsCallCount = 0;
  int getAcademicTermsCallCount = 0;
  int getCoursesCallCount = 0;
  int getCourseOfferingsCallCount = 0;

  CreateAcademicYearRequest? lastCreatedYearRequest;
  CreateAcademicTermRequest? lastCreatedTermRequest;
  int? lastSetCurrentYearId;
  int? lastUpdatedTermId;
  bool? lastUpdatedTermStatus;

  CreateProgramRequest? lastCreatedProgramRequest;
  UpdateProgramRequest? lastUpdatedProgramRequest;
  int? lastUpdatedProgramId;
  int? lastDeletedProgramId;

  CreateCourseRequest? lastCreatedCourseRequest;
  UpdateCourseRequest? lastUpdatedCourseRequest;
  int? lastUpdatedCourseId;
  int? lastDeletedCourseId;

  CreateCourseOfferingRequest? lastCreatedOfferingRequest;
  int? lastDeletedOfferingId;

  @override
  Future<List<AdminDepartmentModel>> getDepartments() async {
    return departmentsToReturn ??
        [
          const AdminDepartmentModel(
            id: 1,
            code: 'IT',
            name: 'Department of Information Technology',
          ),
        ];
  }

  @override
  Future<List<AdminProgramModel>> getPrograms() async {
    getProgramsCallCount++;
    if (programsExceptionToThrow != null) throw programsExceptionToThrow!;
    return programsToReturn ?? [];
  }

  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async {
    lastCreatedProgramRequest = request;
    final created = AdminProgramModel(
      id: 99,
      code: request.code,
      name: request.name,
      degreeType: request.degreeType,
      departmentId: request.departmentId,
      departmentCode: 'IT',
      departmentName: 'Department of Information Technology',
      totalSemesters: request.totalSemesters,
    );
    programsToReturn = [...?programsToReturn, created];
    return created;
  }

  @override
  Future<AdminProgramModel> updateProgram({
    required int programId,
    required UpdateProgramRequest request,
  }) async {
    lastUpdatedProgramId = programId;
    lastUpdatedProgramRequest = request;
    final existing = programsToReturn?.firstWhere((p) => p.id == programId);
    final updated = AdminProgramModel(
      id: programId,
      code: existing?.code ?? 'UPD',
      name: request.name,
      degreeType: request.degreeType,
      departmentId: request.departmentId,
      departmentCode: existing?.departmentCode ?? 'IT',
      departmentName: existing?.departmentName ?? 'Department of Information Technology',
      totalSemesters: request.totalSemesters,
    );
    programsToReturn = programsToReturn?.map((p) => p.id == programId ? updated : p).toList();
    return updated;
  }

  @override
  Future<void> deleteProgram(int programId) async {
    lastDeletedProgramId = programId;
    programsToReturn = programsToReturn?.where((p) => p.id != programId).toList();
  }

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async {
    getAcademicYearsCallCount++;
    if (yearsExceptionToThrow != null) throw yearsExceptionToThrow!;
    return yearsToReturn ?? [];
  }

  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async {
    lastCreatedYearRequest = request;
    final created = AdminAcademicYearModel(
      id: 99,
      name: request.name,
      startDate: request.startDate,
      endDate: request.endDate,
      isCurrent: request.isCurrent,
    );
    yearsToReturn = [...?yearsToReturn, created];
    return created;
  }

  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async {
    lastSetCurrentYearId = id;
    final current = yearsToReturn?.firstWhere((y) => y.id == id);
    return current ??
        AdminAcademicYearModel(
          id: id,
          name: 'Year $id',
          startDate: '2026-07-01',
          endDate: '2027-06-30',
          isCurrent: true,
        );
  }

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async {
    getAcademicTermsCallCount++;
    if (termsExceptionToThrow != null) throw termsExceptionToThrow!;
    return termsToReturn ?? [];
  }

  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) async {
    lastCreatedTermRequest = request;
    final created = AdminAcademicTermModel(
      id: 88,
      programId: request.programId,
      programCode: 'BCA',
      academicYearId: request.academicYearId,
      academicYearName: '2026-2027',
      semesterNumber: request.semesterNumber,
      termType: request.semesterNumber % 2 != 0 ? 'ODD' : 'EVEN',
      startDate: request.startDate,
      endDate: request.endDate,
      isActive: request.isActive,
    );
    termsToReturn = [...?termsToReturn, created];
    return created;
  }

  @override
  Future<AdminAcademicTermModel> updateTermStatus({
    required int termId,
    required bool isActive,
  }) async {
    lastUpdatedTermId = termId;
    lastUpdatedTermStatus = isActive;
    final term = termsToReturn?.firstWhere((t) => t.id == termId);
    return term != null
        ? AdminAcademicTermModel(
            id: term.id,
            programCode: term.programCode,
            academicYearName: term.academicYearName,
            semesterNumber: term.semesterNumber,
            startDate: term.startDate,
            endDate: term.endDate,
            isActive: isActive,
          )
        : AdminAcademicTermModel(id: termId, isActive: isActive);
  }

  @override
  Future<List<AdminCourseModel>> getCourses() async {
    getCoursesCallCount++;
    if (coursesExceptionToThrow != null) throw coursesExceptionToThrow!;
    return coursesToReturn ?? [];
  }

  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) async {
    lastCreatedCourseRequest = request;
    final created = AdminCourseModel(
      id: 99,
      code: request.code,
      name: request.name,
      courseType: request.courseType,
      credits: request.credits,
      departmentId: request.departmentId,
      programId: request.programId,
      departmentCode: 'IT',
      programCode: 'BCA',
    );
    coursesToReturn = [...?coursesToReturn, created];
    return created;
  }

  @override
  Future<AdminCourseModel> updateCourse({
    required int courseId,
    required UpdateCourseRequest request,
  }) async {
    lastUpdatedCourseId = courseId;
    lastUpdatedCourseRequest = request;
    final existing = coursesToReturn?.firstWhere((c) => c.id == courseId);
    final updated = AdminCourseModel(
      id: courseId,
      code: existing?.code ?? 'CRS',
      name: request.name,
      courseType: request.courseType,
      credits: request.credits,
      departmentId: request.departmentId,
      programId: request.programId,
      departmentCode: existing?.departmentCode ?? 'IT',
      programCode: existing?.programCode ?? 'BCA',
    );
    coursesToReturn = coursesToReturn?.map((c) => c.id == courseId ? updated : c).toList();
    return updated;
  }

  @override
  Future<void> deleteCourse(int courseId) async {
    lastDeletedCourseId = courseId;
    coursesToReturn = coursesToReturn?.where((c) => c.id != courseId).toList();
  }

  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async {
    getCourseOfferingsCallCount++;
    var list = offeringsToReturn ?? [];
    if (termId != null) {
      list = list.where((o) => o.academicTermId == termId).toList();
    }
    if (courseId != null) {
      list = list.where((o) => o.courseId == courseId).toList();
    }
    return list;
  }

  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) async {
    lastCreatedOfferingRequest = request;
    final created = AdminCourseOfferingModel(
      id: 77,
      courseId: request.courseId,
      courseCode: 'CS101',
      courseName: 'Introduction to Programming',
      courseType: 'CORE',
      credits: 4,
      academicTermId: request.academicTermId,
      academicYearName: '2026-2027',
      semesterNumber: 1,
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      isTermActive: true,
      termStartDate: '2026-07-01',
      termEndDate: '2026-12-15',
    );
    offeringsToReturn = [...?offeringsToReturn, created];
    return created;
  }

  @override
  Future<void> deleteCourseOffering(int offeringId) async {
    lastDeletedOfferingId = offeringId;
    offeringsToReturn = offeringsToReturn?.where((o) => o.id != offeringId).toList();
  }

  int getOfferingTeachersCallCount = 0;
  List<CourseTeacherModel>? offeringTeachersToReturn;
  AssignTeacherRequest? lastAssignTeacherRequest;
  ReplaceTeacherRequest? lastReplaceTeacherRequest;
  int? lastAssignedOfferingId;
  int? lastReplacedOfferingId;
  int? lastReplacedTeacherProfileId;
  int? lastRemovedOfferingId;
  int? lastRemovedTeacherProfileId;
  int? lastPrimaryUpdatedOfferingId;
  int? lastPrimaryUpdatedTeacherProfileId;
  bool? lastPrimaryUpdatedStatus;
  Exception? assignTeacherExceptionToThrow;
  Exception? removeTeacherExceptionToThrow;

  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async {
    getOfferingTeachersCallCount++;
    return offeringTeachersToReturn ?? [];
  }

  @override
  Future<CourseTeacherModel> assignTeacherToOffering({
    required int offeringId,
    required AssignTeacherRequest request,
  }) async {
    lastAssignedOfferingId = offeringId;
    lastAssignTeacherRequest = request;
    if (assignTeacherExceptionToThrow != null) throw assignTeacherExceptionToThrow!;
    final created = CourseTeacherModel(
      id: 999,
      courseOfferingId: offeringId,
      teacherProfileId: request.teacherProfileId,
      teacherFullName: 'Dr. Jane Smith',
      teacherEmployeeId: 'FAC001',
      departmentCode: 'IT',
      isPrimary: request.isPrimary,
      assignedAt: DateTime.now(),
    );
    offeringTeachersToReturn = [...?offeringTeachersToReturn, created];
    return created;
  }

  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({
    required int offeringId,
    required int teacherProfileId,
    required ReplaceTeacherRequest request,
  }) async {
    lastReplacedOfferingId = offeringId;
    lastReplacedTeacherProfileId = teacherProfileId;
    lastReplaceTeacherRequest = request;
    final updated = CourseTeacherModel(
      id: 998,
      courseOfferingId: offeringId,
      teacherProfileId: request.newTeacherProfileId,
      teacherFullName: 'Dr. Alan Turing',
      teacherEmployeeId: 'FAC002',
      departmentCode: 'IT',
      isPrimary: request.isPrimary ?? false,
      assignedAt: DateTime.now(),
    );
    return updated;
  }

  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({
    required int offeringId,
    required int teacherProfileId,
    required bool isPrimary,
  }) async {
    lastPrimaryUpdatedOfferingId = offeringId;
    lastPrimaryUpdatedTeacherProfileId = teacherProfileId;
    lastPrimaryUpdatedStatus = isPrimary;
    return CourseTeacherModel(
      id: 997,
      courseOfferingId: offeringId,
      teacherProfileId: teacherProfileId,
      teacherFullName: 'Dr. Jane Smith',
      isPrimary: isPrimary,
      assignedAt: DateTime.now(),
    );
  }

  @override
  Future<void> removeTeacherFromOffering({
    required int offeringId,
    required int teacherProfileId,
  }) async {
    lastRemovedOfferingId = offeringId;
    lastRemovedTeacherProfileId = teacherProfileId;
    if (removeTeacherExceptionToThrow != null) throw removeTeacherExceptionToThrow!;
    offeringTeachersToReturn = offeringTeachersToReturn?.where((t) => t.teacherProfileId != teacherProfileId).toList();
  }

  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async => [];

  int getOfferingEnrollmentsCallCount = 0;
  List<AdminEnrollmentModel>? offeringEnrollmentsToReturn;
  EnrollStudentRequest? lastEnrollStudentRequest;
  int? lastEnrolledOfferingId;
  int? lastRemovedEnrollmentOfferingId;
  int? lastRemovedEnrollmentStudentProfileId;
  Exception? enrollStudentExceptionToThrow;
  Exception? removeEnrollmentExceptionToThrow;

  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async {
    getOfferingEnrollmentsCallCount++;
    return offeringEnrollmentsToReturn ?? [];
  }

  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({
    required int offeringId,
    required EnrollStudentRequest request,
  }) async {
    lastEnrolledOfferingId = offeringId;
    lastEnrollStudentRequest = request;
    if (enrollStudentExceptionToThrow != null) throw enrollStudentExceptionToThrow!;
    final created = AdminEnrollmentModel(
      id: 888,
      courseOfferingId: offeringId,
      studentProfileId: request.studentProfileId,
      studentId: 'STU-001',
      studentFullName: 'Alice Johnson',
      studentEmail: 'alice@campus.edu',
      status: 'ACTIVE',
      enrolledAt: DateTime.now(),
    );
    offeringEnrollmentsToReturn = [...?offeringEnrollmentsToReturn, created];
    return created;
  }

  @override
  Future<void> removeEnrollmentFromOffering({
    required int offeringId,
    required int studentProfileId,
  }) async {
    lastRemovedEnrollmentOfferingId = offeringId;
    lastRemovedEnrollmentStudentProfileId = studentProfileId;
    if (removeEnrollmentExceptionToThrow != null) throw removeEnrollmentExceptionToThrow!;
    offeringEnrollmentsToReturn = offeringEnrollmentsToReturn
        ?.where((e) => e.studentProfileId != studentProfileId)
        .toList();
  }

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
  late MockAdminAcademicStructureRepo mockRepo;
  late MockAdminTeacherRepo mockTeacherRepo;
  late MockAdminStudentRepo mockStudentRepo;

  final samplePrograms = [
    const AdminProgramModel(
      id: 1,
      code: 'BCA',
      name: 'Bachelor of Computer Applications',
      degreeType: 'UNDERGRADUATE',
      departmentId: 1,
      departmentCode: 'IT',
      departmentName: 'Department of Information Technology',
      totalSemesters: 6,
    ),
    const AdminProgramModel(
      id: 2,
      code: 'MCA',
      name: 'Master of Computer Applications',
      degreeType: 'POSTGRADUATE',
      departmentId: 1,
      departmentCode: 'IT',
      departmentName: 'Department of Information Technology',
      totalSemesters: 4,
    ),
  ];

  final sampleYears = [
    const AdminAcademicYearModel(
      id: 20,
      name: '2026-2027',
      startDate: '2026-07-01',
      endDate: '2027-06-30',
      isCurrent: true,
    ),
    const AdminAcademicYearModel(
      id: 21,
      name: '2025-2026',
      startDate: '2025-07-01',
      endDate: '2026-06-30',
      isCurrent: false,
    ),
  ];

  final sampleTerms = [
    const AdminAcademicTermModel(
      id: 10,
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      academicYearId: 20,
      academicYearName: '2026-2027',
      isCurrentYear: true,
      semesterNumber: 5,
      termType: 'ODD',
      startDate: '2026-07-01',
      endDate: '2026-12-15',
      isActive: true,
    ),
    const AdminAcademicTermModel(
      id: 11,
      programId: 2,
      programCode: 'MCA',
      programName: 'Master of Computer Applications',
      academicYearId: 20,
      academicYearName: '2026-2027',
      isCurrentYear: true,
      semesterNumber: 1,
      termType: 'ODD',
      startDate: '2026-07-01',
      endDate: '2026-12-15',
      isActive: false,
    ),
  ];

  final sampleCourses = [
    const AdminCourseModel(
      id: 20,
      code: 'BCA-101',
      name: 'Programming in C',
      departmentId: 1,
      departmentCode: 'IT',
      departmentName: 'Department of Information Technology',
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      courseType: 'THEORY',
      credits: 4,
    ),
    const AdminCourseModel(
      id: 21,
      code: 'BCA-102L',
      name: 'C Programming Lab',
      departmentId: 1,
      departmentCode: 'IT',
      departmentName: 'Department of Information Technology',
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      courseType: 'PRACTICAL',
      credits: 2,
    ),
  ];

  final sampleOfferings = [
    const AdminCourseOfferingModel(
      id: 50,
      courseId: 20,
      courseCode: 'BCA-101',
      courseName: 'Programming in C',
      courseType: 'THEORY',
      credits: 4,
      academicTermId: 10,
      academicYearName: '2026-2027',
      semesterNumber: 5,
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      isTermActive: true,
      termStartDate: '2026-07-01',
      termEndDate: '2026-12-15',
    ),
  ];

  setUp(() {
    mockRepo = MockAdminAcademicStructureRepo();
    mockTeacherRepo = MockAdminTeacherRepo();
    mockStudentRepo = MockAdminStudentRepo();
    mockRepo.programsToReturn = samplePrograms;
    mockRepo.yearsToReturn = sampleYears;
    mockRepo.termsToReturn = sampleTerms;
    mockRepo.coursesToReturn = sampleCourses;
    mockRepo.offeringsToReturn = sampleOfferings;
  });

  Widget buildTestWidget({
    AdminTeacherRepository? teacherRepo,
    AdminStudentRepository? studentRepo,
  }) {
    return MaterialApp(
      home: AdminAcademicStructureScreen(
        repository: mockRepo,
        teacherRepository: teacherRepo ?? mockTeacherRepo,
        studentRepository: studentRepo ?? mockStudentRepo,
      ),
    );
  }

  group('AdminAcademicStructureScreen Widget Tests', () {
    testWidgets('Renders top app bar, header cards, and 4 tab buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Academic Structure'), findsOneWidget);
      expect(find.text('Institutional Catalog'), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_structure_back_button')), findsOneWidget);

      expect(find.text('Academic Catalog'), findsOneWidget);
      expect(find.text('2 Programs'), findsOneWidget);
      expect(find.text('2 Years'), findsOneWidget);
      expect(find.text('2 Terms'), findsOneWidget);
      expect(find.text('2 Courses'), findsOneWidget);
      expect(find.text('1 Offerings'), findsOneWidget);

      expect(find.byKey(const Key('admin_academic_tab_programs')), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_tab_terms')), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_tab_courses')), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_tab_offerings')), findsOneWidget);
    });

    testWidgets('Displays Programs tab content by default with details', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_program_card_BCA')), findsOneWidget);
      expect(find.text('Bachelor of Computer Applications'), findsOneWidget);
      expect(find.text('6 Semesters'), findsOneWidget);
      expect(find.text('UNDERGRADUATE'), findsOneWidget);

      expect(find.byKey(const Key('admin_program_card_MCA')), findsOneWidget);
      expect(find.text('Master of Computer Applications'), findsOneWidget);
      expect(find.text('4 Semesters'), findsOneWidget);
      expect(find.text('POSTGRADUATE'), findsOneWidget);
    });

    testWidgets('Creates new program via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_program_button')));
      await tester.pumpAndSettle();

      expect(find.text('New Program'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('create_program_code_input')), 'BBA');
      await tester.enterText(find.byKey(const Key('create_program_name_input')), 'Bachelor of Business Administration');

      await tester.tap(find.byKey(const Key('create_program_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastCreatedProgramRequest?.code, equals('BBA'));
      expect(mockRepo.lastCreatedProgramRequest?.name, equals('Bachelor of Business Administration'));
    });

    testWidgets('Edits program via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_edit_program_button_BCA')));
      await tester.pumpAndSettle();

      expect(find.text('Edit Program: BCA'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('edit_program_name_input')), 'BCA Honors');
      await tester.tap(find.byKey(const Key('edit_program_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastUpdatedProgramId, equals(1));
      expect(mockRepo.lastUpdatedProgramRequest?.name, equals('BCA Honors'));
    });

    testWidgets('Deletes program with confirmation dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_delete_program_button_BCA')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Program: BCA'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_confirm_delete_program_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastDeletedProgramId, equals(1));
    });

    testWidgets('Switches to Terms tab and renders academic terms and action buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_terms')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_add_term_button')), findsOneWidget);
      expect(find.byKey(const Key('admin_manage_years_button')), findsOneWidget);

      expect(find.byKey(const Key('admin_term_card_10')), findsOneWidget);
      expect(find.byKey(const Key('admin_term_card_11')), findsOneWidget);
      expect(find.text('BCA • Sem 5'), findsOneWidget);
      expect(find.text('MCA • Sem 1'), findsOneWidget);
      expect(find.text('Current Year'), findsNWidgets(2));
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Archived'), findsOneWidget);

      expect(find.byKey(const Key('admin_term_status_toggle_10')), findsOneWidget);
      expect(find.text('Archive Term'), findsOneWidget);
      expect(find.byKey(const Key('admin_term_status_toggle_11')), findsOneWidget);
      expect(find.text('Reactivate Term'), findsOneWidget);
    });

    testWidgets('Toggles Academic Years manager card and sets current year', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_terms')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academic_years_manager_card')), findsNothing);

      await tester.tap(find.byKey(const Key('admin_manage_years_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academic_years_manager_card')), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_year_card_20')), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_year_card_21')), findsOneWidget);
      expect(find.byKey(const Key('admin_set_current_year_button_21')), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_set_current_year_button_21')));
      await tester.pumpAndSettle();

      expect(find.text('Set Current Academic Year'), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_confirm_set_current_year_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastSetCurrentYearId, equals(21));
    });

    testWidgets('Creates academic year via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_terms')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_manage_years_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_academic_year_button')));
      await tester.pumpAndSettle();

      expect(find.text('Add Academic Year'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('create_academic_year_name_input')), '2027-2028');
      await tester.enterText(find.byKey(const Key('create_academic_year_start_date_input')), '2027-07-01');
      await tester.enterText(find.byKey(const Key('create_academic_year_end_date_input')), '2028-06-30');

      await tester.tap(find.byKey(const Key('create_academic_year_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastCreatedYearRequest?.name, equals('2027-2028'));
    });

    testWidgets('Creates academic term via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_terms')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_term_button')));
      await tester.pumpAndSettle();

      expect(find.text('New Academic Term'), findsOneWidget);
      expect(find.byKey(const Key('create_term_program_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('create_term_academic_year_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('create_term_semester_dropdown')), findsOneWidget);

      await tester.tap(find.byKey(const Key('create_term_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastCreatedTermRequest?.programId, equals(1));
    });

    testWidgets('Archives academic term with confirmation dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_terms')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_term_status_toggle_10')));
      await tester.pumpAndSettle();

      expect(find.text('Archive Academic Term'), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_confirm_term_status_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastUpdatedTermId, equals(10));
      expect(mockRepo.lastUpdatedTermStatus, isFalse);
    });

    testWidgets('Switches to Courses tab and renders courses with credits & types', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_courses')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_course_card_BCA-101')), findsOneWidget);
      expect(find.text('Programming in C'), findsOneWidget);
      expect(find.text('4 Credits'), findsOneWidget);
      expect(find.text('THEORY'), findsOneWidget);

      expect(find.byKey(const Key('admin_course_card_BCA-102L')), findsOneWidget);
      expect(find.text('C Programming Lab'), findsOneWidget);
      expect(find.text('2 Credits'), findsOneWidget);
      expect(find.text('PRACTICAL'), findsOneWidget);
    });

    testWidgets('Creates new course via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_courses')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_course_button')));
      await tester.pumpAndSettle();

      expect(find.text('New Academic Course'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('create_course_code_input')), 'BCA-103');
      await tester.enterText(find.byKey(const Key('create_course_name_input')), 'Data Structures');
      await tester.enterText(find.byKey(const Key('create_course_credits_input')), '3');

      await tester.tap(find.byKey(const Key('create_course_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastCreatedCourseRequest?.code, equals('BCA-103'));
      expect(mockRepo.lastCreatedCourseRequest?.name, equals('Data Structures'));
      expect(mockRepo.lastCreatedCourseRequest?.credits, equals(3));
    });

    testWidgets('Edits course via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_courses')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_edit_course_button_BCA-101')));
      await tester.pumpAndSettle();

      expect(find.text('Edit Course: BCA-101'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('edit_course_name_input')), 'Advanced Programming in C');
      await tester.tap(find.byKey(const Key('edit_course_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastUpdatedCourseId, equals(20));
      expect(mockRepo.lastUpdatedCourseRequest?.name, equals('Advanced Programming in C'));
    });

    testWidgets('Deletes course with confirmation dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_courses')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_delete_course_button_BCA-101')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Course: BCA-101'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_confirm_delete_course_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastDeletedCourseId, equals(20));
    });

    testWidgets('Switches to Offerings tab and renders course offerings and action buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_add_offering_button')), findsOneWidget);
      expect(find.byKey(const Key('admin_offerings_term_filter_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('admin_offerings_course_filter_dropdown')), findsOneWidget);
      expect(find.text('BCA-101'), findsWidgets);
      expect(find.text('Programming in C'), findsWidgets);
    });

    testWidgets('Creates new course offering via dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_add_offering_button')));
      await tester.pumpAndSettle();

      expect(find.text('New Course Offering'), findsOneWidget);
      expect(find.byKey(const Key('create_offering_term_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('create_offering_course_dropdown')), findsOneWidget);

      await tester.tap(find.byKey(const Key('create_offering_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastCreatedOfferingRequest?.academicTermId, equals(10));
      expect(mockRepo.lastCreatedOfferingRequest?.courseId, equals(20));
    });

    testWidgets('Deletes course offering with confirmation dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_delete_offering_button_50')));
      await tester.pumpAndSettle();

      expect(find.text('Delete Course Offering'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_confirm_delete_offering_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastDeletedOfferingId, equals(50));
    });

    testWidgets('Filters programs list via search input and clear button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_program_card_BCA')), findsOneWidget);
      expect(find.byKey(const Key('admin_program_card_MCA')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('admin_academic_search_input')), 'MCA');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_program_card_BCA')), findsNothing);
      expect(find.byKey(const Key('admin_program_card_MCA')), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_academic_search_clear_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_program_card_BCA')), findsOneWidget);
      expect(find.byKey(const Key('admin_program_card_MCA')), findsOneWidget);
    });

    testWidgets('Displays empty state when search query matches nothing', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('admin_academic_search_input')), 'NonExistentProgram');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academic_empty_programs')), findsOneWidget);
      expect(find.text('No programs match "NonExistentProgram".'), findsOneWidget);
    });

    testWidgets('Displays error banner and recovers on retry', (tester) async {
      mockRepo.programsExceptionToThrow = const ServerException('Backend unavailable');

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academic_error_banner')), findsOneWidget);
      expect(find.text('Backend unavailable'), findsOneWidget);
      expect(find.byKey(const Key('admin_academic_error_retry')), findsOneWidget);

      mockRepo.programsExceptionToThrow = null;
      await tester.tap(find.byKey(const Key('admin_academic_error_retry')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_academic_error_banner')), findsNothing);
      expect(find.byKey(const Key('admin_program_card_BCA')), findsOneWidget);
    });

    testWidgets('Back button pops navigation', (tester) async {
      bool popped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AdminAcademicStructureScreen(repository: mockRepo),
                  ),
                );
                popped = true;
              },
              child: const Text('Open Screen'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Screen'));
      await tester.pumpAndSettle();

      expect(find.text('Academic Structure'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_academic_structure_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Open Screen'), findsOneWidget);
    });

    testWidgets('Pull-to-refresh re-fetches academic data', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final initialCalls = mockRepo.getProgramsCallCount;
      expect(initialCalls, equals(1));

      await tester.fling(find.byType(SingleChildScrollView), const Offset(0.0, 300.0), 1000.0);
      await tester.pumpAndSettle();

      expect(mockRepo.getProgramsCallCount, greaterThan(initialCalls));
    });

    testWidgets('Offering card displays empty state when no teachers assigned', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_offering_card_50')), findsOneWidget);
      expect(find.byKey(const Key('admin_offering_no_teachers_50')), findsOneWidget);
      expect(find.text('No faculty assigned to this offering yet. Assign a teacher to permit lecture creation and attendance.'), findsOneWidget);
      expect(find.byKey(const Key('admin_assign_teacher_button_50')), findsOneWidget);
    });

    testWidgets('Offering card displays assigned teachers with PRIMARY and CO-TEACHER badges', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          assignedTeachers: [
            CourseTeacherModel(
              id: 1,
              courseOfferingId: 50,
              teacherProfileId: 5,
              teacherEmployeeId: 'FAC001',
              teacherFullName: 'Dr. Alan Turing',
              departmentCode: 'IT',
              isPrimary: true,
            ),
            CourseTeacherModel(
              id: 2,
              courseOfferingId: 50,
              teacherProfileId: 6,
              teacherEmployeeId: 'FAC002',
              teacherFullName: 'Dr. Ada Lovelace',
              departmentCode: 'IT',
              isPrimary: false,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_offering_card_50')), findsOneWidget);
      expect(find.text('Assigned Faculty (2)'), findsOneWidget);
      expect(find.text('Dr. Alan Turing'), findsOneWidget);
      expect(find.text('Dr. Ada Lovelace'), findsOneWidget);
      expect(find.byKey(const Key('admin_teacher_primary_badge_50_5')), findsOneWidget);
      expect(find.byKey(const Key('admin_teacher_coteacher_badge_50_6')), findsOneWidget);
    });

    testWidgets('Assigning a faculty member opens dialog and calls assignTeacherToOffering', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_assign_teacher_button_50')));
      await tester.pumpAndSettle();

      expect(find.text('Assign Faculty: BCA-101'), findsOneWidget);
      expect(find.byKey(const Key('admin_assign_teacher_dropdown')), findsOneWidget);
      expect(find.byKey(const Key('admin_assign_teacher_primary_checkbox')), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_assign_teacher_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastAssignedOfferingId, equals(50));
      expect(mockRepo.lastAssignTeacherRequest, isNotNull);
      expect(mockRepo.lastAssignTeacherRequest!.teacherProfileId, equals(5));
      expect(find.text('Faculty assigned successfully to BCA-101.'), findsOneWidget);
    });

    testWidgets('Handling conflict error in assign teacher dialog displays error banner', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.assignTeacherExceptionToThrow = const ConflictException('Faculty member is already assigned to this offering');

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_assign_teacher_button_50')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_assign_teacher_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_assign_teacher_dialog_error')), findsOneWidget);
      expect(find.text('Faculty member is already assigned to this offering'), findsOneWidget);
    });

    testWidgets('Set as Primary menu action updates status via repository', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          assignedTeachers: [
            CourseTeacherModel(
              id: 2,
              courseOfferingId: 50,
              teacherProfileId: 6,
              teacherEmployeeId: 'FAC002',
              teacherFullName: 'Dr. Ada Lovelace',
              departmentCode: 'IT',
              isPrimary: false,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_teacher_offering_menu_50_6')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_teacher_action_make_primary_50_6')), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_teacher_action_make_primary_50_6')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastPrimaryUpdatedOfferingId, equals(50));
      expect(mockRepo.lastPrimaryUpdatedTeacherProfileId, equals(6));
      expect(mockRepo.lastPrimaryUpdatedStatus, isTrue);
    });

    testWidgets('Replace faculty opens dialog and calls replaceTeacherInOffering', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          assignedTeachers: [
            CourseTeacherModel(
              id: 1,
              courseOfferingId: 50,
              teacherProfileId: 5,
              teacherEmployeeId: 'FAC001',
              teacherFullName: 'Dr. Alan Turing',
              departmentCode: 'IT',
              isPrimary: true,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_teacher_offering_menu_50_5')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_teacher_action_replace_50_5')), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_teacher_action_replace_50_5')));
      await tester.pumpAndSettle();

      expect(find.text('Replace Faculty: Dr. Alan Turing'), findsOneWidget);
      expect(find.byKey(const Key('admin_replace_teacher_dropdown')), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_replace_teacher_submit_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastReplacedOfferingId, equals(50));
      expect(mockRepo.lastReplacedTeacherProfileId, equals(5));
      expect(mockRepo.lastReplaceTeacherRequest, isNotNull);
      expect(find.text('Faculty replaced successfully in BCA-101.'), findsOneWidget);
    });

    testWidgets('Remove faculty assignment displays confirmation dialog and calls removeTeacherFromOffering', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          assignedTeachers: [
            CourseTeacherModel(
              id: 1,
              courseOfferingId: 50,
              teacherProfileId: 5,
              teacherEmployeeId: 'FAC001',
              teacherFullName: 'Dr. Alan Turing',
              departmentCode: 'IT',
              isPrimary: true,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_teacher_offering_menu_50_5')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_teacher_action_remove_50_5')), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_teacher_action_remove_50_5')));
      await tester.pumpAndSettle();

      expect(find.text('Remove Faculty Assignment'), findsOneWidget);
      expect(find.textContaining('historical academic records exist'), findsOneWidget);

      await tester.tap(find.byKey(const Key('admin_confirm_remove_teacher_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastRemovedOfferingId, equals(50));
      expect(mockRepo.lastRemovedTeacherProfileId, equals(5));
      expect(find.text('Faculty assignment removed from BCA-101.'), findsOneWidget);
    });

    testWidgets('Remove faculty assignment failure on conflict displays error SnackBar', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.removeTeacherExceptionToThrow = const ConflictException(
        'Cannot remove teacher: 4 lecture sessions and 50 attendance records exist.',
      );

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          assignedTeachers: [
            CourseTeacherModel(
              id: 1,
              courseOfferingId: 50,
              teacherProfileId: 5,
              teacherEmployeeId: 'FAC001',
              teacherFullName: 'Dr. Alan Turing',
              departmentCode: 'IT',
              isPrimary: true,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_teacher_offering_menu_50_5')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_teacher_action_remove_50_5')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_confirm_remove_teacher_button')));
      await tester.pumpAndSettle();

      expect(find.text('Cannot remove teacher: 4 lecture sessions and 50 attendance records exist.'), findsOneWidget);
    });

    testWidgets('Renders Student Enrollments section and enrolledCount badge on offering card', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          enrolledCount: 3,
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_offering_enrolled_badge_50')), findsOneWidget);
      expect(find.text('3 ENROLLED'), findsOneWidget);
      expect(find.text('Student Enrollments (3)'), findsOneWidget);
      expect(find.byKey(const Key('admin_enroll_student_button_50')), findsOneWidget);
      expect(find.byKey(const Key('admin_view_enrollments_button_50')), findsOneWidget);
    });

    testWidgets('Opens Enroll Student dialog, selects student, and submits enrollment successfully', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          programCode: 'BCA',
          enrolledCount: 0,
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      // Tap Enroll Student button
      await tester.tap(find.byKey(const Key('admin_enroll_student_button_50')));
      await tester.pumpAndSettle();

      // Dialog opens
      expect(find.text('Enroll Student'), findsWidgets);
      expect(find.text('BCA-101 - Programming in C'), findsOneWidget);
      expect(find.byKey(const Key('admin_enroll_student_dropdown')), findsOneWidget);

      // Submit enrollment
      await tester.tap(find.byKey(const Key('admin_submit_enroll_student_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastEnrolledOfferingId, equals(50));
      expect(mockRepo.lastEnrollStudentRequest?.studentProfileId, equals(10));
      expect(find.text('Student successfully enrolled in BCA-101.'), findsOneWidget);
    });

    testWidgets('Shows error in Enroll Student dialog when backend returns error', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.enrollStudentExceptionToThrow = const ConflictException(
        'Student STU001 is already actively enrolled in offering 50.',
      );

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          programCode: 'BCA',
          enrolledCount: 0,
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_enroll_student_button_50')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_submit_enroll_student_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_enroll_dialog_error')), findsOneWidget);
      expect(find.text('Student STU001 is already actively enrolled in offering 50.'), findsOneWidget);
    });

    testWidgets('Opens Manage Enrollments sheet, displays roster, and handles removal', (tester) async {
      tester.view.physicalSize = const Size(1000, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      mockRepo.offeringEnrollmentsToReturn = [
        const AdminEnrollmentModel(
          id: 101,
          courseOfferingId: 50,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          credits: 4,
          studentProfileId: 10,
          studentId: 'STU001',
          studentFullName: 'Alice Johnson',
          studentEmail: 'alice@campus.edu',
          status: 'ACTIVE',
        ),
      ];

      mockRepo.offeringsToReturn = [
        const AdminCourseOfferingModel(
          id: 50,
          courseId: 20,
          courseCode: 'BCA-101',
          courseName: 'Programming in C',
          courseType: 'THEORY',
          credits: 4,
          academicTermId: 10,
          enrolledCount: 1,
        ),
      ];

      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_view_enrollments_button_50')));
      await tester.pumpAndSettle();

      expect(find.text('Enrolled Students Roster'), findsOneWidget);
      expect(find.byKey(const Key('admin_offering_enrollment_item_10')), findsOneWidget);
      expect(find.text('Alice Johnson'), findsOneWidget);

      // Tap remove button
      await tester.tap(find.byKey(const Key('admin_remove_enrollment_button_50_10')));
      await tester.pumpAndSettle();

      expect(find.text('Confirm Enrollment Removal'), findsOneWidget);

      // Confirm removal
      await tester.tap(find.byKey(const Key('admin_confirm_remove_enrollment_button')));
      await tester.pumpAndSettle();

      expect(mockRepo.lastRemovedEnrollmentOfferingId, equals(50));
      expect(mockRepo.lastRemovedEnrollmentStudentProfileId, equals(10));
      expect(find.text('Removed Alice Johnson from enrollment.'), findsOneWidget);
    });
  });
}
