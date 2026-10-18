import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/courses/course_overview_screen.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';

void main() {
  group('CourseOverviewScreen Widget Tests', () {
    late CourseDetail testDetail;

    setUp(() async {
      const repo = MockCoursesRepository();
      testDetail = (await repo.getCourseDetails(courseOfferingId: 'offering-mj302'))!;
    });

    testWidgets('Renders hero card with course code, title, and instructor', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('MJ-302'), findsNWidgets(2)); // App bar subtitle & Hero badge
      expect(find.text('BCA Semester V'), findsOneWidget);
      expect(find.text('Mrs. Shubhangi Phade'), findsOneWidget);
      expect(find.text('Demo Fixture'), findsOneWidget);
    });

    testWidgets('Renders course metrics for credits, units, and conducted lectures', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      expect(find.text('Credits'), findsOneWidget);
      expect(find.text('4.0'), findsOneWidget);
      expect(find.text('Units'), findsOneWidget);
      expect(find.text('4 Units'), findsNWidgets(2)); // Metric card & section trailing
      expect(find.text('Lectures'), findsOneWidget);
      expect(find.text('28 / 36'), findsOneWidget);
    });

    testWidgets('Renders all four units with titles and descriptions', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      expect(find.text('Foundations of UI/UX & Design Thinking'), findsOneWidget);
      expect(find.text('Design Systems & Component Architecture'), findsOneWidget);
      expect(find.text('Interactive Prototyping & Usability Testing'), findsOneWidget);
      expect(find.text('Micro-interactions & Mobile Motion Design'), findsOneWidget);
    });

    testWidgets('Back button triggers navigation pop', (WidgetTester tester) async {
      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CourseOverviewScreen(courseDetail: testDetail),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Course'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Course'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('course_overview_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('course_overview_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Open Course'), findsOneWidget);
    });

    testWidgets('Tapping a unit card navigates to UnitViewScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      final unit1Card = find.byKey(const Key('unit_card_1'));
      expect(unit1Card, findsOneWidget);

      await tester.tap(unit1Card);
      await tester.pumpAndSettle();

      expect(find.text('Unit Details'), findsOneWidget);
      expect(find.text('Foundations of UI/UX & Design Thinking'), findsOneWidget);
    });

    testWidgets('Tapping Study Materials chip navigates to StudyMaterialsListScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      final studyMaterialsChip = find.byKey(const Key('course_resources_study_materials_chip'));
      expect(studyMaterialsChip, findsOneWidget);

      await tester.tap(studyMaterialsChip);
      await tester.pumpAndSettle();

      expect(find.byType(StudyMaterialsListScreen), findsOneWidget);
    });

    testWidgets('Tapping Assignments chip navigates to CourseAssignmentsListScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: CourseOverviewScreen(courseDetail: testDetail),
        ),
      );

      final assignmentsChip = find.byKey(const Key('course_resources_assignments_chip'));
      expect(assignmentsChip, findsOneWidget);

      await tester.tap(assignmentsChip);
      await tester.pumpAndSettle();

      expect(find.byType(CourseAssignmentsListScreen), findsOneWidget);
    });

    testWidgets('Renders empty state card and 0 Units badge when course has zero units', (WidgetTester tester) async {
      const emptyUnitsDetail = CourseDetail(
        enrollment: CourseEnrollment(
          courseOfferingId: 'live-bca501',
          courseCode: 'BCA-501',
          courseTitle: 'Java Programming',
          termName: 'BCA Semester V',
          primaryTeacher: 'Prof. Rajesh Sharma',
          department: 'Information Technology',
          credits: 4,
          conductedLectures: 12,
          totalLecturesPlanned: null,
          isDemonstrationData: false,
        ),
        syllabusOverview: 'Curriculum overview and academic syllabus for Java Programming (BCA-501).',
        units: [],
        isDemonstrationData: false,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: CourseOverviewScreen(courseDetail: emptyUnitsDetail),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Java Programming'), findsOneWidget);
      expect(find.text('BCA-501'), findsNWidgets(2));
      expect(find.text('0 Units'), findsNWidgets(2)); // metric row & section header trailing
      expect(find.byKey(const Key('units_empty_view')), findsOneWidget);
      expect(find.text('No Syllabus Units Published'), findsOneWidget);
      expect(find.textContaining('have not been published for this course offering yet'), findsOneWidget);
    });

    testWidgets('Renders units with topic count badge when topics are present', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const publishedDetail = CourseDetail(
        enrollment: CourseEnrollment(
          courseOfferingId: 'live-bca501',
          courseCode: 'BCA-501',
          courseTitle: 'Java Programming',
          termName: 'BCA Semester V',
          primaryTeacher: 'Prof. Rajesh Sharma',
          department: 'Computer Applications',
          credits: 4,
          conductedLectures: 12,
          totalLecturesPlanned: 35,
          isDemonstrationData: false,
        ),
        syllabusOverview: 'Comprehensive syllabus for Java Programming.',
        units: [
          CourseUnit(
            unitNumber: 1,
            title: 'Core Java & OOP',
            description: 'Fundamentals of object oriented programming.',
            plannedLectures: 9,
            topics: [
              CourseTopic(
                topicCode: '1.1',
                title: 'JVM & Architecture',
                subtopics: 'JVM, Bytecode',
              ),
              CourseTopic(
                topicCode: '1.2',
                title: 'OOP Foundations',
                subtopics: 'Classes, Objects',
              ),
            ],
          ),
        ],
        isDemonstrationData: false,
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: CourseOverviewScreen(courseDetail: publishedDetail),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('BCA-501'), findsNWidgets(2));
      expect(find.text('1 Units'), findsNWidgets(2));
      expect(find.text('12 / 35'), findsOneWidget);
      expect(find.text('Unit 1'), findsOneWidget);
      expect(find.text('2 Topics'), findsOneWidget);
      expect(find.text('Core Java & OOP'), findsOneWidget);
      expect(find.text('9 Lectures'), findsOneWidget);
      expect(find.text('Demo Fixture'), findsNothing);
    });
  });
}
