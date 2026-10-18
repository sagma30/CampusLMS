import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';

void main() {
  group('MaterialDetailScreen Widget Tests', () {
    const testFileMaterial = StudyMaterialItem(
      id: 'test-mat-01',
      courseOfferingId: 'offering-mj302',
      unitNumber: 1,
      title: 'Unit 1 Lecture Slides - Design Principles',
      fileName: 'Unit1_Design_Principles.pdf',
      description: 'Comprehensive introduction to usability heuristics and user research methods.',
      resourceType: MaterialResourceType.pdf,
      fileSize: '4.0 MB',
      uploadDate: '02 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'mock://storage/materials/unit1.pdf',
    );

    const testLinkMaterial = StudyMaterialItem(
      id: 'test-mat-02',
      courseOfferingId: 'offering-mj302',
      unitNumber: 3,
      title: 'Nielsen Norman Group - 10 Usability Heuristics',
      fileName: 'NNG_10_Heuristics.web',
      description: 'Official article detailing user experience guidelines.',
      resourceType: MaterialResourceType.link,
      fileSize: 'External Resource',
      uploadDate: '18 Sep 2026',
      uploaderName: 'Mrs. Shubhangi Phade',
      resourceUrl: 'https://www.nngroup.com/articles/ten-usability-heuristics/',
    );

    testWidgets('Renders file material metadata, format badge, and description', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MaterialDetailScreen(
            material: testFileMaterial,
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Material Details'), findsOneWidget);
      expect(find.text('Unit 1 Lecture Slides - Design Principles'), findsOneWidget);
      expect(find.text('PDF Document'), findsOneWidget);
      expect(find.text('Unit 1'), findsOneWidget);
      expect(find.text('Demo Fixture'), findsOneWidget);
      expect(find.text('Mrs. Shubhangi Phade'), findsOneWidget);
      expect(find.text('Comprehensive introduction to usability heuristics and user research methods.'), findsOneWidget);
      expect(find.text('Download Study Material'), findsOneWidget);
    });

    testWidgets('Tapping download button shows simulated download dialog with demo disclaimer', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MaterialDetailScreen(
            material: testFileMaterial,
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      final downloadButton = find.byKey(const Key('material_download_action_button'));
      expect(downloadButton, findsOneWidget);
      await tester.tap(downloadButton);
      await tester.pumpAndSettle();

      expect(find.text('Download Material'), findsOneWidget);
      expect(find.textContaining('Demonstration Mode Notice'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.text('Download Material'), findsNothing);
    });

    testWidgets('Renders link resource and handles external link action', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MaterialDetailScreen(
            material: testLinkMaterial,
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Web Resource Link'), findsOneWidget);
      expect(find.text('Open External Web Resource'), findsOneWidget);

      await tester.tap(find.byKey(const Key('material_download_action_button')));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('External Resource'), findsNWidgets(2)); // metadata tile + dialog title
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('External Resource'), findsOneWidget); // still present in metadata tile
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
                      builder: (_) => const MaterialDetailScreen(
                        material: testFileMaterial,
                      ),
                    ),
                  );
                  popped = true;
                },
                child: const Text('Open Detail'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open Detail'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('material_detail_back_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('material_detail_back_button')));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Open Detail'), findsOneWidget);
    });
  });
}
