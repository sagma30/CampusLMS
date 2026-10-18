import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/courses/course_overview_screen.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/my_courses_screen.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';

void main() {
  group('MyCoursesScreen Widget Tests', () {
    testWidgets('Displays loading indicator while repository fetch is in flight', (WidgetTester tester) async {
      final slowRepo = MockCoursesRepository(simulatedDelay: const Duration(seconds: 2));

      await tester.pumpWidget(
        MaterialApp(
          home: MyCoursesScreen(
            studentId: 'student-saniya',
            repository: slowRepo,
          ),
        ),
      );

      // Loading indicator is visible
      expect(find.byKey(const Key('courses_loading_indicator')), findsOneWidget);
      expect(find.text('Loading enrolled courses...'), findsOneWidget);

      // Settle delayed future
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();

      // Courses now loaded
      expect(find.byKey(const Key('courses_loading_indicator')), findsNothing);
      expect(find.text('UI/UX Design'), findsOneWidget);
    });

    testWidgets('Renders enrolled courses for student-saniya', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MyCoursesScreen(studentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Courses'), findsOneWidget);
      expect(find.textContaining('MET Institute of Management'), findsOneWidget);
      expect(find.byKey(const Key('course_count_badge')), findsOneWidget);
      expect(find.text('5 Courses'), findsOneWidget);

      // Verify specific course cards
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('MJ-302'), findsOneWidget);
      expect(find.text('Java LAB (P)'), findsOneWidget);
      expect(find.text('CS-304P'), findsOneWidget);
      expect(find.text('Software Engineering'), findsOneWidget);
    });

    testWidgets('Renders different courses for student-aarav demonstrating student-specific data', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MyCoursesScreen(studentId: 'student-aarav'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('2 Courses'), findsOneWidget);
      expect(find.text('Data Structures & Algorithms'), findsOneWidget);
      expect(find.text('CS-201'), findsOneWidget);
      expect(find.text('Computer Organization & Architecture'), findsOneWidget);

      // Does not contain Saniya's courses
      expect(find.text('UI/UX Design'), findsNothing);
    });

    testWidgets('Renders empty state when student has no enrolled courses', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MyCoursesScreen(studentId: 'student-empty'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('courses_empty_view')), findsOneWidget);
      expect(find.text('No Enrolled Courses Found'), findsOneWidget);
      expect(find.byKey(const Key('courses_empty_refresh_button')), findsOneWidget);
    });

    testWidgets('Renders error state with retry button when repository throws error', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MyCoursesScreen(studentId: 'student-error'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('courses_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Courses'), findsOneWidget);
      expect(find.byKey(const Key('courses_retry_button')), findsOneWidget);
    });

    testWidgets('Renders courses with null totalLecturesPlanned displaying conducted count without fabrication', (WidgetTester tester) async {
      final fakeRepo = _TestFakeCoursesRepository([
        const CourseEnrollment(
          courseOfferingId: 'live-offering-1',
          courseCode: 'CS-401',
          courseTitle: 'Advanced Operating Systems',
          termName: 'Semester VII',
          primaryTeacher: 'Dr. Linus Torvalds',
          department: 'Computer Science',
          credits: 4,
          conductedLectures: 14,
          totalLecturesPlanned: null,
          isDemonstrationData: false,
        ),
      ]);

      await tester.pumpWidget(
        MaterialApp(
          home: MyCoursesScreen(
            studentId: 'student-live',
            repository: fakeRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Advanced Operating Systems'), findsOneWidget);
      expect(find.text('CS-401'), findsOneWidget);
      expect(find.text('14 Conducted'), findsOneWidget);
      expect(find.textContaining('/'), findsNothing);
    });

    testWidgets('Tapping a course card triggers onCourseSelected and navigates to overview', (WidgetTester tester) async {
      CourseEnrollment? selectedCourse;

      await tester.pumpWidget(
        MaterialApp(
          home: MyCoursesScreen(
            studentId: 'student-saniya',
            onCourseSelected: (c) => selectedCourse = c,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('course_card_MJ-302')));
      await tester.pumpAndSettle();

      expect(selectedCourse, isNotNull);
      expect(selectedCourse!.courseCode, 'MJ-302');
      // Navigated to CourseOverviewScreen
      expect(find.byType(CourseOverviewScreen), findsOneWidget);
      expect(find.text('Syllabus & Units'), findsOneWidget);
    });
  });
}

class _TestFakeCoursesRepository implements CoursesRepository {
  final List<CourseEnrollment> courses;

  _TestFakeCoursesRepository(this.courses);

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    return courses;
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    final match = courses.firstWhere((c) => c.courseOfferingId == courseOfferingId);
    return CourseDetail(
      enrollment: match,
      syllabusOverview: 'Test overview',
      units: const [],
      isDemonstrationData: false,
    );
  }
}
