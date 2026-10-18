import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/unit_view_screen.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';

void main() {
  group('UnitViewScreen Widget Tests', () {
    const testUnit = CourseUnit(
      unitNumber: 1,
      title: 'Foundations of UI/UX & Design Thinking',
      description: 'Introduction to user-centric design principles and heuristics.',
      plannedLectures: 8,
    );

    testWidgets('Renders unit hero, lecture count, faculty and syllabus description', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: UnitViewScreen(
            unit: testUnit,
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            facultyName: 'Mrs. Shubhangi Phade',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unit 1'), findsOneWidget); // Pill badge
      expect(find.text('Foundations of UI/UX & Design Thinking'), findsOneWidget);
      expect(find.text('8 Lectures Planned'), findsOneWidget);
      expect(find.text('Faculty: Mrs. Shubhangi Phade'), findsOneWidget);
      expect(find.text('Demo Fixture'), findsOneWidget);
      expect(find.text('Introduction to user-centric design principles and heuristics.'), findsOneWidget);
    });

    testWidgets('Loads and renders attached study materials for the unit', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: UnitViewScreen(
            unit: testUnit,
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unit 1 - Design Thinking Frameworks.pdf'), findsOneWidget);
      expect(find.text('Figma Foundations & Shortcut Guide.pdf'), findsOneWidget);
    });

    testWidgets('Tapping a material item navigates to MaterialDetailScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: UnitViewScreen(
            unit: testUnit,
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final materialItemFinder = find.byKey(const Key('unit_material_card_mat-uiux-u1-1'));
      expect(materialItemFinder, findsOneWidget);
      await tester.tap(materialItemFinder);
      await tester.pumpAndSettle();

      expect(find.byType(MaterialDetailScreen), findsOneWidget);
      expect(find.text('Material Details'), findsOneWidget);
    });

    testWidgets('Tapping "Browse All Materials" navigates to StudyMaterialsListScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: UnitViewScreen(
            unit: testUnit,
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final browseAllFinder = find.byKey(const Key('unit_browse_all_materials_button'));
      expect(browseAllFinder, findsOneWidget);
      await tester.tap(browseAllFinder);
      await tester.pumpAndSettle();

      expect(find.byType(StudyMaterialsListScreen), findsOneWidget);
    });

    testWidgets('Back button pops the screen', (WidgetTester tester) async {
      bool popped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const UnitViewScreen(
                        unit: testUnit,
                        courseOfferingId: 'offering-mj302',
                      ),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Unit'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Unit'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('unit_view_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('unit_view_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Open Unit'), findsOneWidget);
    });

    testWidgets('Renders topics and subtopics list when unit has topics', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      const unitWithTopics = CourseUnit(
        unitNumber: 1,
        title: 'Java Fundamentals',
        description: 'Basic Java language features and concepts.',
        plannedLectures: 9,
        topics: [
          CourseTopic(
            topicCode: '1.1',
            title: 'Java Architecture & JVM',
            subtopics: 'Class loader, bytecode verification, JIT compilation',
            sequenceOrder: 1,
          ),
          CourseTopic(
            topicCode: '1.2',
            title: 'Object-Oriented Syntax',
            subtopics: 'Classes, methods, access specifiers',
            sequenceOrder: 2,
          ),
        ],
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: UnitViewScreen(
            unit: unitWithTopics,
            courseOfferingId: 'offering-bca501',
            courseCode: 'BCA-501',
            courseTitle: 'Java Programming',
            isDemonstrationData: false,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Topics & Subtopics'), findsOneWidget);
      expect(find.text('2 Topics'), findsOneWidget);
      expect(find.text('1.1'), findsOneWidget);
      expect(find.text('Java Architecture & JVM'), findsOneWidget);
      expect(find.text('Class loader, bytecode verification, JIT compilation'), findsOneWidget);
      expect(find.text('1.2'), findsOneWidget);
      expect(find.text('Object-Oriented Syntax'), findsOneWidget);
      expect(find.text('Demo Fixture'), findsNothing);
    });
  });
}
