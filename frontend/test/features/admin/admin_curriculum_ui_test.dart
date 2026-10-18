import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:frontend/src/features/admin/repositories/admin_curriculum_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_academic_structure_screen.dart';
import 'package:frontend/src/features/admin/screens/admin_curriculum_detail_screen.dart';

class MockCurriculumRepo implements AdminCurriculumRepository {
  List<AdminCurriculumSummaryModel> curricula = [
    const AdminCurriculumSummaryModel(
      id: 1,
      courseId: 10,
      courseCode: 'BCA-501',
      courseName: 'Core Java & Advanced Programming',
      semesterNumber: 5,
      schemeVersion: '2024-CBCS',
      revisionNumber: 1,
      title: 'BCA 5th Semester Core Java Official Syllabus',
      status: 'DRAFT',
      totalPlannedLectures: 40,
      unitCount: 1,
      topicCount: 2,
    ),
    const AdminCurriculumSummaryModel(
      id: 2,
      courseId: 20,
      courseCode: 'MCA-101',
      courseName: 'Advanced Data Structures',
      semesterNumber: 1,
      schemeVersion: '2023-CBCS',
      revisionNumber: 1,
      title: 'MCA 1st Semester Advanced Data Structures',
      status: 'PUBLISHED',
      totalPlannedLectures: 45,
      unitCount: 5,
      topicCount: 20,
    ),
  ];

  AdminCurriculumDetailModel detailModel = const AdminCurriculumDetailModel(
    id: 1,
    courseId: 10,
    courseCode: 'BCA-501',
    courseName: 'Core Java & Advanced Programming',
    semesterId: 5,
    semesterNumber: 5,
    schemeVersion: '2024-CBCS',
    revisionNumber: 1,
    title: 'BCA 5th Semester Core Java Official Syllabus',
    status: 'DRAFT',
    syllabusOverview: 'Comprehensive study of Java, OOP, JVM memory model, and collections.',
    units: [
      AdminCurriculumUnitModel(
        id: 10,
        curriculumId: 1,
        unitNumber: 1,
        title: 'Unit I: Core Java OOPs & JVM Internals',
        plannedLectures: 10,
        sequenceOrder: 1,
        topics: [
          AdminCurriculumTopicModel(
            id: 101,
            unitId: 10,
            topicCode: 'U1-T01',
            title: 'JVM Architecture & Memory Model',
            subtopics: 'Class loader, Heap & Stack',
            sequenceOrder: 1,
          ),
          AdminCurriculumTopicModel(
            id: 102,
            unitId: 10,
            topicCode: 'U1-T02',
            title: 'OOP Foundations',
            subtopics: 'Inheritance, Polymorphism',
            sequenceOrder: 2,
          ),
        ],
      ),
    ],
  );

  bool publishCalled = false;
  bool revisionCalled = false;
  bool deleteCalled = false;
  bool bindCalled = false;
  int? boundOfferingId;
  int? boundCurriculumId;

  @override
  Future<List<AdminCurriculumSummaryModel>> getCurricula({int? courseId, int? departmentId, String? status}) async {
    return curricula.where((c) {
      if (courseId != null && c.courseId != courseId) return false;
      if (status != null && c.status != status) return false;
      return true;
    }).toList();
  }

  @override
  Future<AdminCurriculumDetailModel> getCurriculumDetails(int id) async {
    return detailModel;
  }

  @override
  Future<AdminCurriculumDetailModel> createCurriculum(CreateCurriculumRequest request) async {
    final created = AdminCurriculumDetailModel(
      id: 99,
      courseId: request.courseId,
      courseCode: 'BCA-501',
      courseName: 'Core Java',
      semesterId: request.semesterId,
      schemeVersion: request.schemeVersion,
      revisionNumber: 1,
      title: request.title,
      status: 'DRAFT',
      syllabusOverview: request.syllabusOverview,
      units: const [],
    );
    curricula.add(AdminCurriculumSummaryModel(
      id: 99,
      courseId: request.courseId,
      courseCode: 'BCA-501',
      courseName: 'Core Java',
      schemeVersion: request.schemeVersion,
      revisionNumber: 1,
      title: request.title,
      status: 'DRAFT',
      unitCount: 0,
      topicCount: 0,
    ));
    return created;
  }

  @override
  Future<AdminCurriculumDetailModel> updateCurriculum({required int id, required UpdateCurriculumRequest request}) async {
    detailModel = detailModel.copyWith(
      title: request.title,
      schemeVersion: request.schemeVersion,
      syllabusOverview: request.syllabusOverview,
    );
    return detailModel;
  }

  @override
  Future<void> deleteCurriculum(int id) async {
    deleteCalled = true;
    curricula.removeWhere((c) => c.id == id);
  }

  @override
  Future<AdminCurriculumDetailModel> publishCurriculum(int id) async {
    publishCalled = true;
    detailModel = detailModel.copyWith(status: 'PUBLISHED', publishedAt: DateTime.now());
    return detailModel;
  }

  @override
  Future<AdminCurriculumDetailModel> createCurriculumRevision(int id) async {
    revisionCalled = true;
    final revision = detailModel.copyWith(
      id: 100,
      revisionNumber: detailModel.revisionNumber + 1,
      status: 'DRAFT',
    );
    detailModel = revision;
    return revision;
  }

  @override
  Future<AdminCurriculumUnitModel> addCurriculumUnit({required int curriculumId, required CreateCurriculumUnitRequest request}) async {
    final newUnit = AdminCurriculumUnitModel(
      id: 20,
      curriculumId: curriculumId,
      unitNumber: request.unitNumber,
      title: request.title,
      plannedLectures: request.plannedLectures,
      sequenceOrder: request.sequenceOrder ?? 0,
      topics: const [],
    );
    detailModel = detailModel.copyWith(units: [...detailModel.units, newUnit]);
    return newUnit;
  }

  @override
  Future<AdminCurriculumUnitModel> updateCurriculumUnit({required int curriculumId, required int unitId, required UpdateCurriculumUnitRequest request}) async {
    final existing = detailModel.units.firstWhere((u) => u.id == unitId, orElse: () => AdminCurriculumUnitModel(
      id: unitId,
      curriculumId: curriculumId,
      unitNumber: 1,
      title: request.title,
      plannedLectures: request.plannedLectures,
      sequenceOrder: request.sequenceOrder ?? 0,
    ));
    final updated = existing.copyWith(
      title: request.title,
      description: request.description,
      plannedLectures: request.plannedLectures,
      sequenceOrder: request.sequenceOrder,
    );
    return updated;
  }

  @override
  Future<void> deleteCurriculumUnit({required int curriculumId, required int unitId}) async {
    detailModel = detailModel.copyWith(
      units: detailModel.units.where((u) => u.id != unitId).toList(),
    );
  }

  @override
  Future<AdminCurriculumTopicModel> addCurriculumTopic({required int curriculumId, required int unitId, required CreateCurriculumTopicRequest request}) async {
    final newTopic = AdminCurriculumTopicModel(
      id: 105,
      unitId: unitId,
      topicCode: request.topicCode,
      title: request.title,
      subtopics: request.subtopics,
      sequenceOrder: request.sequenceOrder ?? 0,
    );
    return newTopic;
  }

  @override
  Future<AdminCurriculumTopicModel> updateCurriculumTopic({required int curriculumId, required int unitId, required int topicId, required UpdateCurriculumTopicRequest request}) async {
    return AdminCurriculumTopicModel(
      id: topicId,
      unitId: unitId,
      topicCode: request.topicCode,
      title: request.title ?? 'Updated Topic',
      subtopics: request.subtopics,
      sequenceOrder: request.sequenceOrder ?? 0,
    );
  }

  @override
  Future<void> deleteCurriculumTopic({required int curriculumId, required int unitId, required int topicId}) async {}

  @override
  Future<AdminCourseOfferingModel> bindCurriculumToOffering({required int offeringId, required int curriculumId}) async {
    bindCalled = true;
    boundOfferingId = offeringId;
    boundCurriculumId = curriculumId;
    return const AdminCourseOfferingModel(
      id: 1,
      courseId: 10,
      courseCode: 'BCA-501',
      courseName: 'Core Java & Advanced Programming',
      courseType: 'CORE',
      credits: 4,
      academicTermId: 5,
      curriculumId: 1,
      curriculumTitle: 'BCA 5th Semester Core Java Official Syllabus',
    );
  }
}

class MockAcademicStructureRepo implements AdminAcademicStructureRepository {
  List<AdminProgramModel> programs = [
    const AdminProgramModel(
      id: 1,
      code: 'BCA',
      name: 'Bachelor of Computer Applications',
      degreeType: 'UNDERGRADUATE',
      totalSemesters: 6,
    ),
  ];

  List<AdminAcademicYearModel> years = [
    const AdminAcademicYearModel(
      id: 1,
      name: '2026-2027',
      startDate: '2026-07-01',
      endDate: '2027-06-30',
      isCurrent: true,
    ),
  ];

  List<AdminAcademicTermModel> terms = [
    const AdminAcademicTermModel(
      id: 5,
      academicYearId: 1,
      academicYearName: '2026-2027',
      semesterNumber: 5,
      termType: 'ODD',
      programId: 1,
      programCode: 'BCA',
      programName: 'Bachelor of Computer Applications',
      isActive: true,
    ),
  ];

  List<AdminCourseModel> courses = [
    const AdminCourseModel(
      id: 10,
      code: 'BCA-501',
      name: 'Core Java & Advanced Programming',
      programId: 1,
      programCode: 'BCA',
      credits: 4,
      courseType: 'CORE',
    ),
    const AdminCourseModel(
      id: 20,
      code: 'MCA-101',
      name: 'Advanced Data Structures',
      programId: 1,
      programCode: 'BCA',
      credits: 4,
      courseType: 'CORE',
    ),
  ];

  List<AdminDepartmentModel> departments = [
    const AdminDepartmentModel(
      id: 2,
      code: 'CA',
      name: 'Department of Computer Applications',
    ),
  ];

  List<AdminCourseOfferingModel> offerings = [
    const AdminCourseOfferingModel(
      id: 1,
      courseId: 10,
      courseCode: 'BCA-501',
      courseName: 'Core Java & Advanced Programming',
      courseType: 'CORE',
      credits: 4,
      academicTermId: 5,
      semesterNumber: 5,
      curriculumId: null, // unbound
      curriculumTitle: null,
    ),
  ];

  @override
  Future<List<AdminProgramModel>> getPrograms() async => programs;
  @override
  Future<AdminProgramModel> createProgram(CreateProgramRequest request) async => throw UnimplementedError();
  @override
  Future<AdminProgramModel> updateProgram({required int programId, required UpdateProgramRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteProgram(int programId) async {}

  @override
  Future<List<AdminAcademicYearModel>> getAcademicYears() async => years;
  @override
  Future<AdminAcademicYearModel> createAcademicYear(CreateAcademicYearRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicYearModel> setCurrentAcademicYear(int id) async => throw UnimplementedError();

  @override
  Future<List<AdminAcademicTermModel>> getAcademicTerms() async => terms;
  @override
  Future<AdminAcademicTermModel> createAcademicTerm(CreateAcademicTermRequest request) async => throw UnimplementedError();
  @override
  Future<AdminAcademicTermModel> updateTermStatus({required int termId, required bool isActive}) async => throw UnimplementedError();

  @override
  Future<List<AdminCourseModel>> getCourses() async => courses;
  @override
  Future<AdminCourseModel> createCourse(CreateCourseRequest request) async => throw UnimplementedError();
  @override
  Future<AdminCourseModel> updateCourse({required int courseId, required UpdateCourseRequest request}) async => throw UnimplementedError();
  @override
  Future<void> deleteCourse(int courseId) async {}

  @override
  Future<List<AdminDepartmentModel>> getDepartments() async => departments;

  @override
  Future<List<AdminCourseOfferingModel>> getCourseOfferings({int? termId, int? courseId}) async => offerings;
  @override
  Future<AdminCourseOfferingModel> createCourseOffering(CreateCourseOfferingRequest request) async => throw UnimplementedError();
  @override
  Future<void> deleteCourseOffering(int offeringId) async {}

  @override
  Future<CourseTeacherModel> assignTeacherToOffering({required int offeringId, required AssignTeacherRequest request}) async => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> replaceTeacherInOffering({required int offeringId, required int teacherProfileId, required ReplaceTeacherRequest request}) async => throw UnimplementedError();
  @override
  Future<CourseTeacherModel> updateTeacherPrimaryStatus({required int offeringId, required int teacherProfileId, required bool isPrimary}) async => throw UnimplementedError();
  @override
  Future<void> removeTeacherFromOffering({required int offeringId, required int teacherProfileId}) async {}
  @override
  Future<List<CourseTeacherModel>> getTeacherOfferings(int teacherProfileId) async => [];
  @override
  Future<List<CourseTeacherModel>> getOfferingTeachers(int offeringId) async => [];

  @override
  Future<List<AdminEnrollmentModel>> getOfferingEnrollments(int offeringId) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudentInOffering({required int offeringId, required EnrollStudentRequest request}) async => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentFromOffering({required int offeringId, required int studentProfileId}) async {}
  @override
  Future<List<AdminEnrollmentModel>> getStudentEnrollments(int studentProfileId) async => [];
  @override
  Future<List<AdminEnrollmentModel>> getEnrollments({int? offeringId, int? studentProfileId}) async => [];
  @override
  Future<AdminEnrollmentModel> enrollStudent(EnrollStudentRequest request) async => throw UnimplementedError();
  @override
  Future<void> removeEnrollmentById(int enrollmentId) async {}
}

Widget buildTestWidget({required Widget child}) {
  return MaterialApp(
    home: Scaffold(body: child),
  );
}

void main() {
  group('Admin Academic Structure - Curricula Tab & UI Integration', () {
    testWidgets('Curricula tab renders list of official curricula with status badges', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final structRepo = MockAcademicStructureRepo();
      final currRepo = MockCurriculumRepo();

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminAcademicStructureScreen(
            repository: structRepo,
            curriculumRepository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Curricula tab
      final curriculaTab = find.byKey(const Key('admin_academic_tab_curricula'));
      expect(curriculaTab, findsOneWidget);
      await tester.tap(curriculaTab);
      await tester.pumpAndSettle();

      // Verify curriculum cards are displayed
      expect(find.byKey(const Key('admin_curriculum_card_1')), findsOneWidget);
      expect(find.byKey(const Key('admin_curriculum_card_2')), findsOneWidget);

      // Verify badges: DRAFT for id 1, PUBLISHED for id 2
      expect(find.text('DRAFT'), findsOneWidget);
      expect(find.text('PUBLISHED'), findsOneWidget);
      expect(find.text('BCA-501'), findsOneWidget);
      expect(find.text('MCA-101'), findsOneWidget);
    });

    testWidgets('Draft curriculum can be deleted after confirmation', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final structRepo = MockAcademicStructureRepo();
      final currRepo = MockCurriculumRepo();

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminAcademicStructureScreen(
            repository: structRepo,
            curriculumRepository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('admin_academic_tab_curricula')));
      await tester.pumpAndSettle();

      // Click delete draft button for curriculum 1
      final deleteBtn = find.byKey(const Key('admin_delete_curriculum_button_1'));
      expect(deleteBtn, findsOneWidget);
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      // Verify dialog appears
      expect(find.text('Delete Draft Curriculum for BCA-501?'), findsOneWidget);

      // Confirm deletion
      await tester.tap(find.byKey(const Key('admin_delete_curriculum_confirm_button_1')));
      await tester.pumpAndSettle();

      expect(currRepo.deleteCalled, isTrue);
    });

    testWidgets('Offerings tab shows UNBOUND badge and bind curriculum dialog works', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      // Make curriculum 1 PUBLISHED so it matches offering 1
      final structRepo = MockAcademicStructureRepo();
      final currRepo = MockCurriculumRepo();
      currRepo.curricula = [
        const AdminCurriculumSummaryModel(
          id: 1,
          courseId: 10,
          courseCode: 'BCA-501',
          courseName: 'Core Java & Advanced Programming',
          semesterNumber: 5,
          schemeVersion: '2024-CBCS',
          revisionNumber: 1,
          title: 'BCA 5th Semester Core Java Official Syllabus',
          status: 'PUBLISHED',
        ),
      ];

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminAcademicStructureScreen(
            repository: structRepo,
            curriculumRepository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Offerings tab
      await tester.tap(find.byKey(const Key('admin_academic_tab_offerings')));
      await tester.pumpAndSettle();

      // Verify UNBOUND badge
      expect(find.byKey(const Key('admin_offering_curriculum_badge_1')), findsOneWidget);
      expect(find.text('UNBOUND'), findsOneWidget);

      // Tap Bind Curriculum button
      final bindBtn = find.byKey(const Key('admin_offering_bind_curriculum_button_1'));
      expect(bindBtn, findsOneWidget);
      await tester.tap(bindBtn);
      await tester.pumpAndSettle();

      // Dialog should appear
      expect(find.byKey(const Key('admin_bind_curriculum_dialog')), findsOneWidget);

      // Confirm binding
      final confirmBtn = find.byKey(const Key('admin_bind_curriculum_confirm_button'));
      expect(confirmBtn, findsOneWidget);
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      expect(currRepo.bindCalled, isTrue);
      expect(currRepo.boundOfferingId, equals(1));
      expect(currRepo.boundCurriculumId, equals(1));
    });
  });

  group('AdminCurriculumDetailScreen Tests', () {
    testWidgets('Displays curriculum metadata, unit structure, topics, and validation status', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final currRepo = MockCurriculumRepo();

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminCurriculumDetailScreen(
            curriculumId: 1,
            repository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify header and title
      expect(find.text('BCA 5th Semester Core Java Official Syllabus'), findsOneWidget);
      expect(find.text('DRAFT'), findsWidgets);
      expect(find.textContaining('2024-CBCS'), findsWidgets);

      // Verify unit card is rendered
      expect(find.byKey(const Key('admin_unit_card_10')), findsOneWidget);
      expect(find.text('Unit I: Core Java OOPs & JVM Internals'), findsOneWidget);

      // Verify topics are rendered
      expect(find.text('U1-T01'), findsOneWidget);
      expect(find.text('JVM Architecture & Memory Model'), findsOneWidget);
      expect(find.text('OOP Foundations'), findsOneWidget);

      // Verify readiness banner
      expect(find.byKey(const Key('admin_curriculum_validation_banner')), findsOneWidget);
      expect(find.text('Curriculum Ready for Publishing'), findsOneWidget);

      // Verify Publish button is enabled and taps successfully
      final publishBtn = find.byKey(const Key('admin_curriculum_publish_button'));
      expect(publishBtn, findsOneWidget);
      await tester.tap(publishBtn);
      await tester.pumpAndSettle();

      // Confirmation dialog should appear
      expect(find.byKey(const Key('admin_curriculum_publish_confirm_dialog')), findsOneWidget);

      // Confirm publish
      await tester.tap(find.byKey(const Key('admin_curriculum_publish_confirm_button')));
      await tester.pumpAndSettle();

      expect(currRepo.publishCalled, isTrue);
    });

    testWidgets('Shows validation review modal when curriculum has issues', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final currRepo = MockCurriculumRepo();
      // Make curriculum invalid (e.g., unit without topics)
      currRepo.detailModel = currRepo.detailModel.copyWith(
        units: [
          const AdminCurriculumUnitModel(
            id: 10,
            curriculumId: 1,
            unitNumber: 1,
            title: 'Unit 1',
            plannedLectures: 0,
            sequenceOrder: 1,
            topics: [],
          ),
        ],
      );

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminCurriculumDetailScreen(
            curriculumId: 1,
            repository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Banner should show issues
      expect(find.textContaining('Incomplete Syllabus'), findsOneWidget);

      // Tap Review button
      final reviewBtn = find.byKey(const Key('admin_curriculum_review_errors_button'));
      expect(reviewBtn, findsOneWidget);
      await tester.tap(reviewBtn);
      await tester.pumpAndSettle();

      // Dialog should list issues
      expect(find.textContaining('planned lectures must be greater than 0'), findsOneWidget);
      expect(find.textContaining('must contain at least one topic'), findsOneWidget);
    });

    testWidgets('Can create new draft revision from published curriculum', (tester) async {
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final currRepo = MockCurriculumRepo();
      currRepo.detailModel = currRepo.detailModel.copyWith(
        status: 'PUBLISHED',
        publishedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        buildTestWidget(
          child: AdminCurriculumDetailScreen(
            curriculumId: 1,
            repository: currRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // In published state, New Revision button is visible
      final revBtn = find.byKey(const Key('admin_curriculum_create_revision_button'));
      expect(revBtn, findsOneWidget);
      await tester.tap(revBtn);
      await tester.pumpAndSettle();

      // Confirm revision dialog
      expect(find.byKey(const Key('admin_curriculum_revision_confirm_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('admin_curriculum_revision_confirm_button')));
      await tester.pumpAndSettle();

      expect(currRepo.revisionCalled, isTrue);
    });
  });
}
