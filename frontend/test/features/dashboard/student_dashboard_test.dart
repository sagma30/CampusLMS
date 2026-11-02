import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/assignments_repository.dart';
import 'package:frontend/src/features/attendance/attendance_overview_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';
import 'package:frontend/src/features/dashboard/models/student_dashboard_data.dart';
import 'package:frontend/src/features/dashboard/student_dashboard_screen.dart';
import 'package:frontend/src/features/materials/material_detail_screen.dart';
import 'package:frontend/src/features/materials/models/study_material_models.dart';
import 'package:frontend/src/features/materials/repositories/study_materials_repository.dart';
import 'package:frontend/src/features/materials/study_materials_list_screen.dart';
import 'package:frontend/src/features/navigation/student_navigation_shell.dart';
import 'package:frontend/src/features/profile/models/student_profile_model.dart';
import 'package:frontend/src/features/profile/repositories/student_profile_repository.dart';
import 'package:frontend/src/features/timetable/repositories/timetable_repository.dart';
import 'package:frontend/src/features/timetable/student_timetable_screen.dart';
import 'package:frontend/src/shared/widgets/section_header.dart';

void main() {
  group('StudentDashboardScreen Widget Tests', () {
    testWidgets('Renders greeting header, student name, and roll number badge', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(),
        ),
      );

      expect(find.text('Welcome back, Saniya'), findsOneWidget);
      expect(find.textContaining('MET Institute of Management'), findsOneWidget);
      expect(find.textContaining('BCA Semester V'), findsOneWidget);
      expect(find.byKey(const Key('student_roll_badge')), findsOneWidget);
      expect(find.text('Roll #24'), findsOneWidget);
    });

    testWidgets('Configures non-stretching ClampingScrollPhysics on dashboard scrollable view', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(),
        ),
      );

      final singleChildScrollViewFinder = find.byType(SingleChildScrollView);
      expect(singleChildScrollViewFinder, findsOneWidget);

      final SingleChildScrollView scrollView = tester.widget<SingleChildScrollView>(singleChildScrollViewFinder);
      expect(scrollView.physics, isA<ClampingScrollPhysics>());

      // Both the app root and the local non-stretching ScrollConfiguration exist in ancestor tree
      final scrollConfigFinder = find.ancestor(
        of: singleChildScrollViewFinder,
        matching: find.byType(ScrollConfiguration),
      );
      expect(scrollConfigFinder, findsNWidgets(2));
    });

    testWidgets('Renders all four quick action buttons', (WidgetTester tester) async {
      String? tappedAction;

      await tester.pumpWidget(
        MaterialApp(
          home: StudentDashboardScreen(
            onQuickActionTap: (action) => tappedAction = action,
          ),
        ),
      );

      expect(find.byKey(const Key('quick_action_courses')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_attendance')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_tasks')), findsOneWidget);
      expect(find.byKey(const Key('quick_action_materials')), findsOneWidget);

      await tester.tap(find.byKey(const Key('quick_action_attendance')));
      expect(tappedAction, 'attendance');
    });

    testWidgets('Renders Today Schedule section with ongoing, next, and completed lectures', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(),
        ),
      );

      expect(find.text("Today's Schedule"), findsOneWidget);
      expect(find.text('Tue, 15 Sep'), findsOneWidget);
      expect(find.text('3 of 5 completed'), findsOneWidget);

      // Ongoing lecture
      expect(find.text('● NOW'), findsOneWidget);
      expect(find.text('Ends in 25m'), findsOneWidget);
      expect(find.text('UI/UX Design – MJ-302'), findsOneWidget);
      expect(find.text('11:00 AM - 12:00 PM'), findsOneWidget);

      // Next lecture
      expect(find.text('Java LAB (P)'), findsOneWidget);
      expect(find.text('2h Lab'), findsOneWidget);

      // Completed lecture
      expect(find.text('Completed'), findsOneWidget);
    });

    testWidgets('Tapping Today Schedule card invokes onScheduleTap callback', (WidgetTester tester) async {
      bool scheduleTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: StudentDashboardScreen(
            onScheduleTap: () => scheduleTapped = true,
          ),
        ),
      );

      final cardFinder = find.byKey(const Key('today_schedule_card'));
      expect(cardFinder, findsOneWidget);
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();

      expect(scheduleTapped, isTrue);
    });

    testWidgets('Renders Attendance card with 85% ring, safe sessions, and Subject Watchlist', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(),
        ),
      );

      expect(find.widgetWithText(SectionHeader, 'Attendance'), findsOneWidget);
      expect(find.text('85%'), findsOneWidget);
      expect(find.text('Good Standing'), findsOneWidget);
      expect(find.text('142 / 167 Sessions • Min 75%'), findsOneWidget);
      expect(find.text('16 safe sessions'), findsOneWidget);

      // Subject watchlist alert box & items
      expect(find.text('Subject Watchlist'), findsOneWidget);
      expect(find.text('Cloud Computing • 78%'), findsOneWidget);
      expect(find.text('Entrepreneurship • 65%'), findsOneWidget);
    });

    testWidgets('Renders Assignments section and triggers submit action', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool submitTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: StudentDashboardScreen(
            onAssignmentSubmitTap: () => submitTapped = true,
          ),
        ),
      );

      expect(find.text('Assignments •'), findsOneWidget);
      expect(find.text('1 Pending'), findsOneWidget);
      expect(find.text('UI/UX DESIGN • MJ-302'), findsOneWidget);
      expect(find.text('Due Tomorrow'), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsOneWidget);
      expect(find.text('11:59 PM'), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('assignment_submit_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('assignment_submit_button')));
      expect(submitTapped, isTrue);
    });

    testWidgets('Renders Notice banner and Recent Activity items', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(),
        ),
      );

      // Notice banner
      expect(find.text('NOTICE • MET IOM'), findsOneWidget);
      expect(find.text('Mid-Term Examination Schedule Released'), findsOneWidget);
      expect(find.byKey(const Key('notice_view_button')), findsOneWidget);

      // Recent Activity
      expect(find.text('Recent Activity'), findsOneWidget);
      expect(find.text('Unit 4 - Micro-interactions.pdf'), findsOneWidget);
      expect(find.text('Java Lab Practical 2'), findsOneWidget);
      expect(find.text('Grade A+'), findsOneWidget);
    });
  });

  group('StudentNavigationShell Widget Tests', () {
    testWidgets('Renders top bar branding, action icons, avatar and bottom navigation', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(),
        ),
      );

      // Header branding
      expect(find.text('M'), findsOneWidget);
      expect(find.text('Campus '), findsOneWidget);
      expect(find.text('LMS'), findsOneWidget);

      // Header action buttons
      expect(find.byKey(const Key('top_search_button')), findsOneWidget);
      expect(find.byKey(const Key('top_notifications_button')), findsOneWidget);
      expect(find.byKey(const Key('top_avatar_button')), findsOneWidget);

      // Bottom nav items
      final navFinder = find.byType(BottomNavigationBar);
      expect(find.descendant(of: navFinder, matching: find.text('Home')), findsOneWidget);
      expect(find.descendant(of: navFinder, matching: find.text('Courses')), findsOneWidget);
      expect(find.descendant(of: navFinder, matching: find.text('Events')), findsOneWidget);
      expect(find.descendant(of: navFinder, matching: find.text('Profile')), findsOneWidget);
    });

    testWidgets('Tapping bottom nav tab switches to placeholder view and avatar switches to profile', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(),
        ),
      );

      // Initial tab is Home -> Dashboard rendered
      expect(find.text('Welcome back, Saniya'), findsOneWidget);

      final navFinder = find.byType(BottomNavigationBar);

      // Tap Courses tab -> Now renders active MyCoursesScreen
      await tester.tap(find.descendant(of: navFinder, matching: find.text('Courses')));
      await tester.pumpAndSettle();
      expect(find.text('My Courses'), findsOneWidget);

      // Tap Events tab -> Renders placeholder
      await tester.tap(find.descendant(of: navFinder, matching: find.text('Events')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('events_tab_placeholder')), findsOneWidget);

      // Tap Top Avatar button -> jumps to profile
      await tester.tap(find.byKey(const Key('top_avatar_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('profile_tab_placeholder')), findsOneWidget);
      expect(find.text('Student Profile & ID'), findsOneWidget);

      // Switch back to Home
      await tester.tap(find.descendant(of: navFinder, matching: find.text('Home')));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back, Saniya'), findsOneWidget);
    });

    testWidgets('Dashboard Courses quick action switches navigation shell tab to Courses', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(),
        ),
      );
      await tester.pumpAndSettle();

      // Tap quick action on dashboard
      await tester.tap(find.byKey(const Key('quick_action_courses')));
      await tester.pumpAndSettle();

      // Verify shell switched to MyCoursesScreen
      expect(find.text('My Courses'), findsOneWidget);
    });

    testWidgets('Materials quick action prompts course selection when student has multiple courses', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Materials quick action
      await tester.tap(find.byKey(const Key('quick_action_materials')));
      await tester.pumpAndSettle();

      // Verify course selection bottom sheet appears
      expect(find.text('Select Course for Materials'), findsOneWidget);
      expect(find.byKey(const Key('course_selection_item_offering-mj302')), findsOneWidget);
      expect(find.byKey(const Key('course_selection_item_offering-cs304p')), findsOneWidget);

      // Select UI/UX Design course
      await tester.tap(find.byKey(const Key('course_selection_item_offering-mj302')));
      await tester.pumpAndSettle();

      // Verify StudyMaterialsListScreen is displayed with UI/UX Design
      expect(find.byType(StudyMaterialsListScreen), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
    });

    testWidgets('Materials quick action opens StudyMaterialsListScreen directly for single course student', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-single',
            coursesRepository: _SingleCourseRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_materials')));
      await tester.pumpAndSettle();

      expect(find.byType(StudyMaterialsListScreen), findsOneWidget);
      expect(find.text('Java LAB (P)'), findsOneWidget);
    });

    testWidgets('Materials quick action shows fallback message when student has no enrolled courses', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-empty'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_materials')));
      await tester.pumpAndSettle();

      expect(find.text('No enrolled courses found for this student.'), findsOneWidget);
    });

    testWidgets('Tapping recent material activity navigates to MaterialDetailScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      // Tap first activity item (Unit 4 - Micro-interactions.pdf)
      await tester.tap(find.byKey(const Key('recent_activity_item_0')));
      await tester.pumpAndSettle();

      expect(find.byType(MaterialDetailScreen), findsOneWidget);
      expect(find.text('Unit 4 - Micro-interactions.pdf'), findsOneWidget);
    });

    testWidgets('Tasks quick action with multiple courses shows selection sheet and navigates on course tap', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_tasks')));
      await tester.pumpAndSettle();

      expect(find.text('Select Course for Assignments'), findsOneWidget);
      expect(find.byKey(const Key('assignment_course_selection_item_offering-mj302')), findsOneWidget);

      await tester.tap(find.byKey(const Key('assignment_course_selection_item_offering-mj302')));
      await tester.pumpAndSettle();

      expect(find.byType(CourseAssignmentsListScreen), findsOneWidget);
      expect(find.text('UI/UX Design'), findsOneWidget);
      expect(find.text('MJ-302'), findsOneWidget);
    });

    testWidgets('Tasks quick action with single course navigates directly to CourseAssignmentsListScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            coursesRepository: _SingleCourseRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_tasks')));
      await tester.pumpAndSettle();

      expect(find.text('Select Course for Assignments'), findsNothing);
      expect(find.byType(CourseAssignmentsListScreen), findsOneWidget);
      expect(find.text('Java LAB (P)'), findsOneWidget);
    });

    testWidgets('Tasks quick action with zero courses shows friendly fallback SnackBar', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            coursesRepository: _EmptyCourseRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_tasks')));
      await tester.pumpAndSettle();

      expect(find.text('No enrolled courses found for this student.'), findsOneWidget);
      expect(find.byType(CourseAssignmentsListScreen), findsNothing);
    });

    testWidgets('Tasks quick action handles course repository error gracefully', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            coursesRepository: _ErrorCourseRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('quick_action_tasks')));
      await tester.pumpAndSettle();

      expect(find.text('Unable to load courses for assignments.'), findsOneWidget);
      expect(find.byType(CourseAssignmentsListScreen), findsNothing);
    });

    testWidgets('Tapping Submit on Upcoming Assignment card navigates to AssignmentDetailScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('assignment_submit_button'));
      expect(submitBtn, findsOneWidget);

      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentDetailScreen), findsOneWidget);
      expect(find.text('Interactive Mobile Wireframes'), findsWidgets);
      expect(find.text('UI/UX Design · Unit 3'), findsOneWidget);
      expect(find.textContaining('Submit Assignment'), findsOneWidget);
    });

    testWidgets('Tapping Submit on Upcoming Assignment shows fallback SnackBar when assignment cannot be resolved', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: _MissingAssignmentRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('assignment_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Assignment details are not currently available.'), findsOneWidget);
      expect(find.byType(AssignmentDetailScreen), findsNothing);
    });

    testWidgets('Tapping Submit on Upcoming Assignment shows fallback SnackBar when repository throws', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: _ErrorAssignmentRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final submitBtn = find.byKey(const Key('assignment_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Assignment details are not currently available.'), findsOneWidget);
      expect(find.byType(AssignmentDetailScreen), findsNothing);
    });

    testWidgets('Tapping recent assignment activity (Java Lab Practical 2) navigates to AssignmentDetailScreen in Graded state', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      final recentItem1 = find.byKey(const Key('recent_activity_item_1'));
      await tester.ensureVisible(recentItem1);
      await tester.tap(recentItem1);
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentDetailScreen), findsOneWidget);
      expect(find.text('Java Lab Practical 2'), findsWidgets);
      expect(find.textContaining('Graded · 20/20 pts'), findsOneWidget);
      expect(find.textContaining('Outstanding implementation. Clean multithreading architecture. Grade: A+'), findsOneWidget);
    });

    testWidgets('Tapping recent assignment activity shows friendly fallback when assignment cannot be resolved', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: _MissingAssignmentRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final recentItem1 = find.byKey(const Key('recent_activity_item_1'));
      await tester.ensureVisible(recentItem1);
      await tester.tap(recentItem1);
      await tester.pumpAndSettle();

      expect(find.text('Assignment details are not currently available.'), findsOneWidget);
      expect(find.byType(AssignmentDetailScreen), findsNothing);
    });

    testWidgets('Tapping activity item with neither material nor assignment id does not navigate or crash', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentDashboardScreen(
              recentActivities: const [
                RecentActivityItem(
                  title: 'Campus Orientation Guide',
                  subtitle: 'General Info • 1d ago',
                  iconType: ActivityIconType.pdf,
                  materialId: null,
                  assignmentId: null,
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final item = find.byKey(const Key('recent_activity_item_0'));
      await tester.ensureVisible(item);
      await tester.tap(item);
      await tester.pumpAndSettle();

      expect(find.text('Campus Orientation Guide'), findsOneWidget);
      expect(find.byType(AssignmentDetailScreen), findsNothing);
      expect(find.byType(MaterialDetailScreen), findsNothing);
    });

    testWidgets('Tapping recent material activity navigates to MaterialDetailScreen', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(currentStudentId: 'student-saniya'),
        ),
      );
      await tester.pumpAndSettle();

      // Tap first activity item (Unit 4 - Micro-interactions.pdf)
      await tester.tap(find.byKey(const Key('recent_activity_item_0')));
      await tester.pumpAndSettle();

      expect(find.byType(MaterialDetailScreen), findsOneWidget);
      expect(find.text('Unit 4 - Micro-interactions.pdf'), findsOneWidget);
    });

    testWidgets('Recent material activity shows friendly fallback when material cannot be resolved', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            materialsRepository: _MissingMaterialRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('recent_activity_item_0')));
      await tester.pumpAndSettle();

      expect(find.text('Study material details are not currently available.'), findsOneWidget);
      expect(find.byType(MaterialDetailScreen), findsNothing);
    });

    testWidgets('Attendance quick action opens AttendanceOverviewScreen and back navigation returns to dashboard', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            attendanceRepository: MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap attendance quick action
      final attendanceQuickAction = find.byKey(const Key('quick_action_attendance'));
      expect(attendanceQuickAction, findsOneWidget);
      await tester.tap(attendanceQuickAction);
      await tester.pumpAndSettle();

      // Verify AttendanceOverviewScreen is rendered
      expect(find.byType(AttendanceOverviewScreen), findsOneWidget);
      expect(find.text('Attendance Overview'), findsOneWidget);
      expect(find.text('AGGREGATE ATTENDANCE'), findsOneWidget);

      // Verify back navigation returns to Dashboard
      final backButton = find.byKey(const Key('attendance_overview_back_button'));
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceOverviewScreen), findsNothing);
      expect(find.byType(StudentDashboardScreen), findsOneWidget);
    });

    testWidgets('Attendance section Details link opens AttendanceOverviewScreen and back navigation returns to dashboard', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            attendanceRepository: MockAttendanceRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find and tap Details -> link in the Attendance section header
      final detailsLink = find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is SectionHeader && widget.title == 'Attendance',
        ),
        matching: find.text('Details →'),
      );
      expect(detailsLink, findsOneWidget);
      await tester.ensureVisible(detailsLink);
      await tester.tap(detailsLink);
      await tester.pumpAndSettle();

      // Verify AttendanceOverviewScreen is rendered
      expect(find.byType(AttendanceOverviewScreen), findsOneWidget);
      expect(find.text('Attendance Overview'), findsOneWidget);
      expect(find.text('AGGREGATE ATTENDANCE'), findsOneWidget);

      // Verify back navigation returns to Dashboard
      final backButton = find.byKey(const Key('attendance_overview_back_button'));
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceOverviewScreen), findsNothing);
      expect(find.byType(StudentDashboardScreen), findsOneWidget);
    });

    testWidgets('StudentNavigationShell loads live attendance and renders server figures on dashboard', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final liveOverview = StudentAttendanceOverview(
        studentId: 'STU-2026-001',
        academicTerm: 'Semester 5',
        academicYear: '2026-2027',
        subjects: [
          SubjectAttendance(
            courseOfferingId: 'offering-bca501',
            courseCode: 'BCA-501',
            courseTitle: 'Java Programming',
            teacherName: 'Rajesh Sharma',
            attendedSessions: 1,
            totalSessions: 1,
            recentSessionRecords: const [],
            isDemonstrationData: false,
          ),
        ],
        isDemonstrationData: false,
      );

      final repo = _StaticAttendanceRepository(liveOverview);

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'STU-2026-001',
            attendanceRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.callCount, equals(1));
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1 / 1 Sessions • Min 75%'), findsOneWidget);
      expect(find.text('0 safe sessions'), findsOneWidget);
      expect(find.text('Java Programming • 100%'), findsOneWidget);
      expect(find.text('Good Standing'), findsOneWidget);
    });

    testWidgets('StudentNavigationShell refreshes attendance after returning from AttendanceOverviewScreen', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final initialOverview = StudentAttendanceOverview(
        studentId: 'STU-2026-001',
        subjects: [
          SubjectAttendance(
            courseOfferingId: 'offering-bca501',
            courseCode: 'BCA-501',
            courseTitle: 'Java Programming',
            teacherName: 'Rajesh Sharma',
            attendedSessions: 0,
            totalSessions: 1,
            recentSessionRecords: const [],
            isDemonstrationData: false,
          ),
        ],
        isDemonstrationData: false,
      );

      final updatedOverview = StudentAttendanceOverview(
        studentId: 'STU-2026-001',
        subjects: [
          SubjectAttendance(
            courseOfferingId: 'offering-bca501',
            courseCode: 'BCA-501',
            courseTitle: 'Java Programming',
            teacherName: 'Rajesh Sharma',
            attendedSessions: 1,
            totalSessions: 1,
            recentSessionRecords: const [],
            isDemonstrationData: false,
          ),
        ],
        isDemonstrationData: false,
      );

      final dynamicRepo = _DynamicAttendanceRepository(initialOverview);

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'STU-2026-001',
            attendanceRepository: dynamicRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initially 0% (0 / 1 sessions)
      expect(find.text('0%'), findsOneWidget);
      expect(find.text('0 / 1 Sessions • Min 75%'), findsOneWidget);

      // Now teacher marks attendance in background / dynamic repo updates
      dynamicRepo.currentOverview = updatedOverview;

      // Navigate to AttendanceOverviewScreen
      final detailsLink = find.descendant(
        of: find.byWidgetPredicate(
          (widget) => widget is SectionHeader && widget.title == 'Attendance',
        ),
        matching: find.text('Details →'),
      );
      await tester.ensureVisible(detailsLink);
      await tester.tap(detailsLink);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceOverviewScreen), findsOneWidget);

      // Back navigation to dashboard triggers refresh
      final backButton = find.byKey(const Key('attendance_overview_back_button'));
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceOverviewScreen), findsNothing);
      expect(find.byType(StudentDashboardScreen), findsOneWidget);

      // Verify dashboard refreshed to 100% (1 / 1 sessions)
      expect(find.text('100%'), findsOneWidget);
      expect(find.text('1 / 1 Sessions • Min 75%'), findsOneWidget);
    });

    testWidgets('StudentDashboardScreen shows loading indicator when isAttendanceLoading is true', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StudentDashboardScreen(
              isAttendanceLoading: true,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('attendance_loading_indicator')), findsOneWidget);
      expect(find.text('142 / 167 Sessions • Min 75%'), findsNothing);
    });

    testWidgets('StudentDashboardScreen shows error view and invokes retry callback', (WidgetTester tester) async {
      bool retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StudentDashboardScreen(
              attendanceErrorMessage: 'Network failure',
              onAttendanceRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('attendance_error_view')), findsOneWidget);
      expect(find.text('Attendance Unavailable'), findsOneWidget);
      expect(find.text('Network failure'), findsOneWidget);

      final retryBtn = find.byKey(const Key('attendance_retry_button'));
      expect(retryBtn, findsOneWidget);
      await tester.tap(retryBtn);
      expect(retried, isTrue);
    });

    testWidgets('StudentNavigationShell displays error card on repository failure and recovers on retry', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final recoveryOverview = StudentAttendanceOverview(
        studentId: 'STU-2026-001',
        subjects: [
          SubjectAttendance(
            courseOfferingId: 'offering-bca501',
            courseCode: 'BCA-501',
            courseTitle: 'Java Programming',
            teacherName: 'Rajesh Sharma',
            attendedSessions: 1,
            totalSessions: 1,
            recentSessionRecords: const [],
            isDemonstrationData: false,
          ),
        ],
        isDemonstrationData: false,
      );

      final failingRepo = _FailingAttendanceRepository(recoveryOverview);

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'STU-2026-001',
            attendanceRepository: failingRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Error state displayed
      expect(find.byKey(const Key('attendance_error_view')), findsOneWidget);
      expect(find.text('Network connectivity failure'), findsOneWidget);

      // Tap retry after network recovery
      failingRepo.shouldFail = false;
      final retryBtn = find.byKey(const Key('attendance_retry_button'));
      await tester.tap(retryBtn);
      await tester.pumpAndSettle();

      // Recovered into live state
      expect(find.byKey(const Key('attendance_error_view')), findsNothing);
      expect(find.text('100%'), findsOneWidget);
    });

    testWidgets('Today Schedule card opens StudentTimetableScreen and back navigation returns to dashboard', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            timetableRepository: MockTimetableRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Today's Schedule card
      final scheduleCard = find.byKey(const Key('today_schedule_card'));
      expect(scheduleCard, findsOneWidget);
      await tester.tap(scheduleCard);
      await tester.pumpAndSettle();

      // Verify StudentTimetableScreen is rendered
      expect(find.byType(StudentTimetableScreen), findsOneWidget);
      expect(find.text('Timetable'), findsOneWidget);
      expect(find.byKey(const Key('timetable_demo_notice')), findsOneWidget);

      // Verify back navigation returns to Dashboard
      final backButton = find.byKey(const Key('timetable_back_button'));
      expect(backButton, findsOneWidget);
      await tester.tap(backButton);
      await tester.pumpAndSettle();

      expect(find.byType(StudentTimetableScreen), findsNothing);
      expect(find.byType(StudentDashboardScreen), findsOneWidget);
    });

    testWidgets('Student named Rohan Verma sees "Welcome back, Rohan", program/semester, and avatar initial "R"', (WidgetTester tester) async {
      const rohanProfile = StudentProfile(
        studentId: 'STU-2026-003',
        firstName: 'Rohan',
        lastName: 'Verma',
        collegeEmail: 'rohan.verma@campus.edu',
        programCode: 'BCA',
        programName: 'Bachelor of Computer Applications',
        academicYear: '2026-2027',
        semester: 5,
        division: 'A',
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            profileRepository: MockStudentProfileRepository(
              customProfile: rohanProfile,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome back, Rohan'), findsOneWidget);
      expect(find.textContaining('BCA • Semester 5'), findsOneWidget);
      expect(find.text('Roll STU-2026-003'), findsOneWidget);

      // Top avatar button contains initial "R"
      final avatarFinder = find.byKey(const Key('top_avatar_button'));
      expect(avatarFinder, findsOneWidget);
      expect(find.descendant(of: avatarFinder, matching: find.text('R')), findsOneWidget);
    });

    testWidgets('Profile loading state displays loading indicator on dashboard', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: StudentDashboardScreen(
            isProfileLoading: true,
          ),
        ),
      );

      expect(find.byKey(const Key('profile_loading_view')), findsOneWidget);
      expect(find.byKey(const Key('profile_loading_indicator')), findsOneWidget);
      expect(find.text('Loading student profile...'), findsOneWidget);
      expect(find.text('Welcome back, Saniya'), findsNothing);
    });

    testWidgets('Profile error state displays clear message and retry callback without displaying mock identity', (WidgetTester tester) async {
      bool retryTapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: StudentDashboardScreen(
            profileErrorMessage: 'Failed to retrieve profile data from server.',
            onProfileRetry: () {
              retryTapped = true;
            },
          ),
        ),
      );

      expect(find.byKey(const Key('profile_error_view')), findsOneWidget);
      expect(find.text('Profile Unavailable'), findsOneWidget);
      expect(find.text('Failed to retrieve profile data from server.'), findsOneWidget);
      expect(find.byKey(const Key('profile_retry_button')), findsOneWidget);
      expect(find.text('Welcome back, Saniya'), findsNothing);

      await tester.tap(find.byKey(const Key('profile_retry_button')));
      expect(retryTapped, isTrue);
    });

    testWidgets('StudentNavigationShell handles profile failure and recovers via retry', (WidgetTester tester) async {
      final failingRepo = _FailingProfileRepository(
        const StudentProfile(
          studentId: 'STU-2026-003',
          firstName: 'Rohan',
          lastName: 'Verma',
          collegeEmail: 'rohan.verma@campus.edu',
          programCode: 'BCA',
          programName: 'Bachelor of Computer Applications',
          academicYear: '2026-2027',
          semester: 5,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            profileRepository: failingRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Error shown
      expect(find.byKey(const Key('profile_error_view')), findsOneWidget);
      expect(find.text('Welcome back, Saniya'), findsNothing);

      // Now fix repo and retry
      failingRepo.shouldFail = false;
      await tester.tap(find.byKey(const Key('profile_retry_button')));
      await tester.pumpAndSettle();

      // Recovered into live state
      expect(find.byKey(const Key('profile_error_view')), findsNothing);
      expect(find.text('Welcome back, Rohan'), findsOneWidget);
    });

    test('AssignmentSummaryData.fromAssignmentItem correctly maps courseHeader, dueBadge, and deadlineText', () {
      final now = DateTime(2026, 10, 20, 10, 0);

      // Due today
      final todayItem = AssignmentItem(
        id: '42',
        courseOfferingId: 'offering-cs101',
        courseCode: 'CS-101',
        courseTitle: 'Data Structures',
        title: 'Binary Tree Lab',
        description: 'Implement AVL balancing',
        deadline: DateTime(2026, 10, 20, 23, 59),
        teacherName: 'Prof. Sharma',
      );
      final todaySummary = AssignmentSummaryData.fromAssignmentItem(todayItem, now: now);
      expect(todaySummary.courseHeader, 'DATA STRUCTURES • CS-101');
      expect(todaySummary.dueBadge, 'Due Today');
      expect(todaySummary.deadlineText, '11:59 PM');
      expect(todaySummary.assignmentId, '42');

      // Due tomorrow
      final tomorrowItem = AssignmentItem(
        id: '43',
        courseOfferingId: 'offering-cs101',
        courseCode: 'CS-101',
        courseTitle: 'Data Structures',
        title: 'Graph Traversal',
        description: 'BFS & DFS',
        deadline: DateTime(2026, 10, 21, 14, 30),
        teacherName: 'Prof. Sharma',
      );
      final tomorrowSummary = AssignmentSummaryData.fromAssignmentItem(tomorrowItem, now: now);
      expect(tomorrowSummary.dueBadge, 'Due Tomorrow');
      expect(tomorrowSummary.deadlineText, '2:30 PM');

      // Due in 5 days
      final distantItem = AssignmentItem(
        id: '44',
        courseOfferingId: 'offering-cs101',
        courseCode: 'CS-101',
        courseTitle: 'Data Structures',
        title: 'B-Tree Analysis',
        description: 'Disk storage simulation',
        deadline: DateTime(2026, 10, 25, 9, 0),
        teacherName: 'Prof. Sharma',
      );
      final distantSummary = AssignmentSummaryData.fromAssignmentItem(distantItem, now: now);
      expect(distantSummary.dueBadge, 'Due in 4d');
      expect(distantSummary.deadlineText, '25 Oct · 9:00 AM');

      // Overdue
      final overdueItem = AssignmentItem(
        id: '45',
        courseOfferingId: 'offering-cs101',
        courseCode: 'CS-101',
        courseTitle: 'Data Structures',
        title: 'Recursion Quiz',
        description: 'Fibonacci & Hanoi',
        deadline: DateTime(2026, 10, 19, 12, 0),
        teacherName: 'Prof. Sharma',
      );
      final overdueSummary = AssignmentSummaryData.fromAssignmentItem(overdueItem, now: now);
      expect(overdueSummary.dueBadge, 'Overdue');
    });

    testWidgets('StudentNavigationShell renders empty state card when no assignments are pending', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        const MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: _MissingAssignmentRepository(overviewItems: []),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_empty_card')), findsOneWidget);
      expect(find.text('All caught up!'), findsOneWidget);
      expect(find.text('No pending assignments due.'), findsOneWidget);
      expect(find.text('0 Pending'), findsOneWidget);
      expect(find.byKey(const Key('assignment_submit_button')), findsNothing);
    });

    testWidgets('StudentNavigationShell handles assignments overview error and recovers via retry', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final failableRepo = _LiveTestAssignmentsRepo(shouldFailOverview: true);

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: failableRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_error_view')), findsOneWidget);
      expect(find.text('Assignments Unavailable'), findsOneWidget);
      expect(find.byKey(const Key('assignment_retry_button')), findsOneWidget);

      failableRepo.shouldFailOverview = false;
      await tester.tap(find.byKey(const Key('assignment_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignment_error_view')), findsNothing);
      expect(find.byKey(const Key('assignment_summary_card')), findsOneWidget);
      expect(find.text('Live Compiler Lab'), findsOneWidget);
    });

    testWidgets('Tapping the assignment card inkwell navigates to AssignmentDetailScreen with live numeric ID', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final repo = _LiveTestAssignmentsRepo(
        assignmentToReturn: AssignmentItem(
          id: '42',
          courseOfferingId: 'offering-cs101',
          courseCode: 'CS-101',
          courseTitle: 'Compiler Architecture',
          title: 'Live Compiler Lab',
          description: 'Lexical analysis & parsing',
          deadline: DateTime.now().add(const Duration(days: 3)),
          teacherName: 'Dr. Ramesh',
          isDemonstrationData: false,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'student-saniya',
            assignmentsRepository: repo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final cardInkWell = find.byKey(const Key('assignment_card_inkwell'));
      expect(cardInkWell, findsOneWidget);

      await tester.ensureVisible(cardInkWell);
      await tester.tap(cardInkWell);
      await tester.pumpAndSettle();

      expect(find.byType(AssignmentDetailScreen), findsOneWidget);
      expect(find.text('Live Compiler Lab'), findsWidgets);
      expect(repo.lastRequestedDetailId, '42');
    });
  });
}

class _FailingProfileRepository implements StudentProfileRepository {
  bool shouldFail = true;
  final StudentProfile recoveryProfile;

  _FailingProfileRepository(this.recoveryProfile);

  @override
  Future<StudentProfile> getStudentProfile() async {
    if (shouldFail) {
      throw Exception('Server unreachable');
    }
    return recoveryProfile;
  }
}

class _SingleCourseRepository implements CoursesRepository {
  const _SingleCourseRepository();

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    return const [
      CourseEnrollment(
        courseOfferingId: 'offering-cs304p',
        courseCode: 'CS-304P',
        courseTitle: 'Java LAB (P)',
        termName: 'BCA Semester V',
        primaryTeacher: 'Ms. Sujata Kangune',
        credits: 2,
        conductedLectures: 10,
        totalLecturesPlanned: 20,
      ),
    ];
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    return null;
  }
}

class _EmptyCourseRepository implements CoursesRepository {
  const _EmptyCourseRepository();

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    return const [];
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    return null;
  }
}

class _ErrorCourseRepository implements CoursesRepository {
  const _ErrorCourseRepository();

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    throw Exception('Simulated course fetch error');
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    return null;
  }
}

class _MissingMaterialRepository implements StudyMaterialsRepository {
  const _MissingMaterialRepository();

  @override
  Future<List<StudyMaterialItem>> getMaterialsForCourse({required String courseOfferingId}) async {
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

class _MissingAssignmentRepository implements AssignmentsRepository {
  final List<AssignmentItem>? overviewItems;
  const _MissingAssignmentRepository({this.overviewItems});

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async =>
      overviewItems ??
      [
        AssignmentItem(
          id: 'asgn-uiux-1',
          courseOfferingId: 'offering-mj302',
          courseCode: 'MJ-302',
          courseTitle: 'UI/UX Design',
          unitNumber: 3,
          title: 'Interactive Mobile Wireframes',
          description: 'Figma prototype submission & specs',
          deadline: DateTime.now().add(const Duration(days: 2)),
          maxScore: 20.0,
          teacherName: 'Mrs. Shubhangi Phade',
          submission: null,
          isDemonstrationData: false,
        ),
      ];

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({required String courseOfferingId}) async => const [];

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({required String courseOfferingId, required int unitNumber}) async => const [];

  @override
  Future<AssignmentItem?> getAssignmentDetails({required String assignmentId}) async => null;

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<List<StudentSubmissionHistoryItem>> getSubmissionHistory({required String assignmentId}) async =>
      const [];

  @override
  Future<DownloadedBinaryFile> downloadHistoricalSubmissionFile({required String assignmentId, required int historyId}) async =>
      throw UnimplementedError();
}

class _ErrorAssignmentRepository implements AssignmentsRepository {
  const _ErrorAssignmentRepository();

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async {
    return [
      AssignmentItem(
        id: 'asgn-uiux-1',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        unitNumber: 3,
        title: 'Interactive Mobile Wireframes',
        description: 'Figma prototype submission & specs',
        deadline: DateTime.now().add(const Duration(days: 2)),
        maxScore: 20.0,
        teacherName: 'Mrs. Shubhangi Phade',
        submission: null,
        isDemonstrationData: false,
      ),
    ];
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({required String courseOfferingId}) async => const [];

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({required String courseOfferingId, required int unitNumber}) async => const [];

  @override
  Future<AssignmentItem?> getAssignmentDetails({required String assignmentId}) async {
    throw Exception('Simulated assignment repository error');
  }

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<List<StudentSubmissionHistoryItem>> getSubmissionHistory({required String assignmentId}) async =>
      const [];

  @override
  Future<DownloadedBinaryFile> downloadHistoricalSubmissionFile({required String assignmentId, required int historyId}) async =>
      throw UnimplementedError();
}

class _StaticAttendanceRepository implements AttendanceRepository {
  final StudentAttendanceOverview overview;
  int callCount = 0;

  _StaticAttendanceRepository(this.overview);

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({required String studentId}) async {
    callCount++;
    return overview;
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({required String studentId, required String courseOfferingId}) async => null;

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({required String studentId, required String courseOfferingId, AttendanceFilter filter = AttendanceFilter.all}) async => const [];
}

class _DynamicAttendanceRepository implements AttendanceRepository {
  StudentAttendanceOverview currentOverview;
  int callCount = 0;

  _DynamicAttendanceRepository(this.currentOverview);

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({required String studentId}) async {
    callCount++;
    return currentOverview;
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({required String studentId, required String courseOfferingId}) async => null;

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({required String studentId, required String courseOfferingId, AttendanceFilter filter = AttendanceFilter.all}) async => const [];
}

class _FailingAttendanceRepository implements AttendanceRepository {
  int callCount = 0;
  bool shouldFail = true;
  final StudentAttendanceOverview recoveryOverview;

  _FailingAttendanceRepository(this.recoveryOverview);

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({required String studentId}) async {
    callCount++;
    if (shouldFail) {
      throw const AttendanceException('Network connectivity failure');
    }
    return recoveryOverview;
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({required String studentId, required String courseOfferingId}) async => null;

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({required String studentId, required String courseOfferingId, AttendanceFilter filter = AttendanceFilter.all}) async => const [];
}

class _LiveTestAssignmentsRepo implements AssignmentsRepository {
  bool shouldFailOverview;
  AssignmentItem? assignmentToReturn;
  String? lastRequestedDetailId;

  _LiveTestAssignmentsRepo({
    this.shouldFailOverview = false,
    this.assignmentToReturn,
  });

  @override
  Future<List<AssignmentItem>> getAssignmentsOverview() async {
    if (shouldFailOverview) {
      throw Exception('Network error during assignments overview');
    }
    return [
      assignmentToReturn ??
          AssignmentItem(
            id: '42',
            courseOfferingId: 'offering-cs101',
            courseCode: 'CS-101',
            courseTitle: 'Compiler Architecture',
            title: 'Live Compiler Lab',
            description: 'Lexical analysis & parsing',
            deadline: DateTime.now().add(const Duration(days: 3)),
            teacherName: 'Dr. Ramesh',
            isDemonstrationData: false,
          ),
    ];
  }

  @override
  Future<AssignmentItem?> getAssignmentDetails({required String assignmentId}) async {
    lastRequestedDetailId = assignmentId;
    return assignmentToReturn ??
        AssignmentItem(
          id: assignmentId,
          courseOfferingId: 'offering-cs101',
          courseCode: 'CS-101',
          courseTitle: 'Compiler Architecture',
          title: 'Live Compiler Lab',
          description: 'Lexical analysis & parsing',
          deadline: DateTime.now().add(const Duration(days: 3)),
          teacherName: 'Dr. Ramesh',
          isDemonstrationData: false,
        );
  }

  @override
  Future<List<AssignmentItem>> getAssignmentsForCourse({required String courseOfferingId}) async => const [];

  @override
  Future<List<AssignmentItem>> getAssignmentsForUnit({required String courseOfferingId, required int unitNumber}) async => const [];

  @override
  Future<AssignmentSubmissionItem> submitAssignment({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async => throw UnimplementedError();

  @override
  Future<AssignmentSubmissionItem> replaceSubmission({
    required String assignmentId,
    required String studentId,
    required String fileName,
    required int fileSizeBytes,
    required String mimeType,
    List<int>? fileBytes,
    String? studentNote,
  }) async => throw UnimplementedError();

  @override
  Future<DownloadedBinaryFile> downloadReferenceFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<DownloadedBinaryFile> downloadSubmissionFile({required String assignmentId}) async =>
      throw UnimplementedError();

  @override
  Future<List<StudentSubmissionHistoryItem>> getSubmissionHistory({required String assignmentId}) async =>
      const [];

  @override
  Future<DownloadedBinaryFile> downloadHistoricalSubmissionFile({required String assignmentId, required int historyId}) async =>
      throw UnimplementedError();
}
