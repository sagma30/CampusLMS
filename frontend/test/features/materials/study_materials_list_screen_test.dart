import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';
import 'package:frontend/src/features/materials/repositories/study_materials_repository.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';

class FailingMaterialsRepository implements StudyMaterialsRepository {
  const FailingMaterialsRepository();

  @override
  Future<List<StudyMaterialItem>> getMaterialsForCourse({
    required String courseOfferingId,
  }) async {
    throw Exception('Failed to load materials from server');
  }

  @override
  Future<List<StudyMaterialItem>> getMaterialsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    throw Exception('Failed to load materials from server');
  }

  @override
  Future<StudyMaterialItem?> getMaterialDetails({required String materialId}) async {
    throw Exception('Failed to load material details');
  }
}

class EmptyMaterialsRepository implements StudyMaterialsRepository {
  const EmptyMaterialsRepository();

  @override
  Future<List<StudyMaterialItem>> getMaterialsForCourse({
    required String courseOfferingId,
  }) async {
    return const [];
  }

  @override
  Future<List<StudyMaterialItem>> getMaterialsForUnit({
    required String courseOfferingId,
    required int unitNumber,
  }) async {
    return const [];
  }

  @override
  Future<StudyMaterialItem?> getMaterialDetails({required String materialId}) async {
    return null;
  }
}

void main() {
  group('StudyMaterialsListScreen Widget Tests', () {
    testWidgets('Renders app bar, course title, and initial list of materials', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Study Materials'), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('Unit 1 - Design Thinking Frameworks.pdf'), findsOneWidget);
      expect(find.text('Figma Foundations & Shortcut Guide.pdf'), findsOneWidget);
      expect(find.text('Heuristic Evaluation Checklist (Nielsen Norman Group)'), findsOneWidget);
    });

    testWidgets('Renders unit filter chips and filters materials upon selection', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('unit_filter_all')), findsOneWidget);
      expect(find.byKey(const Key('unit_filter_1')), findsOneWidget);
      expect(find.byKey(const Key('unit_filter_2')), findsOneWidget);

      // Tap Unit 2 filter chip
      await tester.tap(find.byKey(const Key('unit_filter_2')));
      await tester.pumpAndSettle();

      // Only Unit 2 materials should now appear
      expect(find.text('Unit 2 - Design Tokens & 8pt Grid.pptx'), findsOneWidget);
      expect(find.text('Unit 1 - Design Thinking Frameworks.pdf'), findsNothing);
    });

    testWidgets('Initializes with preselected unit filter', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            initialUnitFilter: 3,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unit 3 - Prototyping Best Practices.docx'), findsOneWidget);
      expect(find.text('Heuristic Evaluation Checklist (Nielsen Norman Group)'), findsOneWidget);
      expect(find.text('Unit 1 - Design Thinking Frameworks.pdf'), findsNothing);
    });

    testWidgets('Displays empty state when repository returns empty list', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-empty',
            courseCode: 'CS-999',
            courseTitle: 'Empty Course',
            repository: EmptyMaterialsRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('No materials available for this course'), findsOneWidget);
    });

    testWidgets('Displays error state and allows retry on repository failure', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            repository: FailingMaterialsRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Unable to Load Materials'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('Tapping a material navigates to MaterialDetailScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudyMaterialsListScreen(
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final firstMaterialCard = find.byKey(const Key('material_card_mat-uiux-u1-1'));
      expect(firstMaterialCard, findsOneWidget);

      await tester.tap(firstMaterialCard);
      await tester.pumpAndSettle();

      expect(find.byType(MaterialDetailScreen), findsOneWidget);
      expect(find.text('Material Details'), findsOneWidget);
      expect(find.text('Unit 1 - Design Thinking Frameworks.pdf'), findsOneWidget);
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
                      builder: (_) => const StudyMaterialsListScreen(
                        courseOfferingId: 'offering-mj302',
                      ),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Materials'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Materials'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('study_materials_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('study_materials_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Open Materials'), findsOneWidget);
    });
  });
}
