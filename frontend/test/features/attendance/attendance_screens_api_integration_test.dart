import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/attendance_history_screen.dart';
import 'package:frontend/src/features/attendance/attendance_overview_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/attendance/subject_attendance_detail_screen.dart';
import 'package:frontend/src/features/attendance/widgets/lecture_session_history_tile.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('Attendance Screens — Live API Integration Tests', () {
    const String testToken = 'bearer.jwt.live.session';
    const String testStudentId = 'STU-2026-001';

    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    testWidgets('AttendanceOverviewScreen renders live API data and suppresses demo notice',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/student/attendance/overview'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        return http.Response(
          jsonEncode({
            'studentId': testStudentId,
            'academicTerm': 'Semester 1',
            'academicYear': '2026-2027',
            'overallAttended': 20,
            'overallTotal': 25,
            'overallPercentage': 80.0,
            'overallStanding': 'GOOD',
            'subjects': [
              {
                'courseOfferingId': 200,
                'courseCode': 'MCA101',
                'courseTitle': 'Data Structures & Algorithms',
                'teacherName': 'Prof. Ramesh Deshmukh',
                'attendedSessions': 20,
                'totalSessions': 25,
                'percentage': 80.0,
                'standing': 'GOOD',
                'isBelowCutoff': false,
                'recentSessionRecords': [
                  {
                    'id': 1001,
                    'courseOfferingId': 200,
                    'sessionNumber': 1,
                    'topicTitle': 'Graph Algorithms',
                    'sessionDate': '2026-10-12',
                    'startTime': '09:30:00',
                    'endTime': '10:30:00',
                    'status': 'PRESENT',
                    'sessionType': 'Theory',
                    'room': 'Room 402',
                    'teacherName': 'Prof. Ramesh Deshmukh',
                  },
                ],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: testStudentId,
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Demo notice should NOT be displayed for real API data
      expect(find.byKey(const Key('attendance_demo_notice')), findsNothing);

      // Verifies API-backed aggregate metrics
      expect(find.text('AGGREGATE ATTENDANCE'), findsOneWidget);
      expect(find.text('80.0%'), findsOneWidget);
      expect(find.text('20 of 25 lectures'), findsOneWidget);
      expect(find.text('Good Attendance'), findsOneWidget);

      // Subject section
      expect(find.text('Subject Attendance'), findsOneWidget);
      expect(find.text('1 Active Modules'), findsOneWidget);
      expect(find.text('Data Structures & Algorithms'), findsOneWidget);
      expect(find.text('MCA101'), findsOneWidget);
      expect(find.text('20 / 25 attended'), findsOneWidget);
    });

    testWidgets('SubjectAttendanceDetailScreen renders live API data and navigates to history',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/history')) {
          return http.Response(
            jsonEncode([
              {
                'id': 1001,
                'courseOfferingId': 200,
                'sessionNumber': 1,
                'topicTitle': 'Live Lecture 1',
                'sessionDate': '2026-10-12',
                'startTime': '09:30:00',
                'endTime': '10:30:00',
                'status': 'PRESENT',
                'sessionType': 'Theory',
                'room': 'Room 402',
                'teacherName': 'Prof. Ramesh Deshmukh',
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response(
          jsonEncode({
            'studentId': testStudentId,
            'academicTerm': 'Semester 1',
            'academicYear': '2026-2027',
            'overallAttended': 20,
            'overallTotal': 25,
            'subjects': [
              {
                'courseOfferingId': 200,
                'courseCode': 'MCA101',
                'courseTitle': 'Data Structures & Algorithms',
                'teacherName': 'Prof. Ramesh Deshmukh',
                'attendedSessions': 20,
                'totalSessions': 25,
                'percentage': 80.0,
                'standing': 'GOOD',
                'isBelowCutoff': false,
                'recentSessionRecords': [],
              },
            ],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final liveSubject = SubjectAttendance(
        courseOfferingId: '200',
        courseCode: 'MCA101',
        courseTitle: 'Data Structures & Algorithms',
        teacherName: 'Prof. Ramesh Deshmukh',
        attendedSessions: 20,
        totalSessions: 25,
        recentSessionRecords: const [],
        isDemonstrationData: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: SubjectAttendanceDetailScreen(
            subject: liveSubject,
            studentId: testStudentId,
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Demo notice suppressed
      expect(find.byKey(const Key('subject_detail_demo_notice')), findsNothing);

      // Cumulative card
      expect(find.text('Cumulative Subject Record'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('Good Attendance'), findsOneWidget);

      // Navigate to history
      final historyBtn = find.byKey(const Key('view_attendance_history_button'));
      expect(historyBtn, findsOneWidget);
      await tester.tap(historyBtn);
      await tester.pumpAndSettle();

      expect(find.byType(AttendanceHistoryScreen), findsOneWidget);
      expect(find.byKey(const Key('attendance_history_demo_notice')), findsNothing);
      expect(find.text('Live Lecture 1'), findsOneWidget);
    });

    testWidgets('AttendanceHistoryScreen queries API and applies status filters correctly',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        final historyRecords = [
          {
            'id': 1001,
            'courseOfferingId': 200,
            'sessionNumber': 1,
            'topicTitle': 'Session 1: Graphs',
            'sessionDate': '2026-10-10',
            'startTime': '09:30:00',
            'endTime': '10:30:00',
            'status': 'PRESENT',
            'sessionType': 'Theory',
            'room': 'Room 402',
            'teacherName': 'Prof. RD',
          },
          {
            'id': 1002,
            'courseOfferingId': 200,
            'sessionNumber': 2,
            'topicTitle': 'Session 2: Dynamic Programming',
            'sessionDate': '2026-10-11',
            'startTime': '10:00:00',
            'endTime': '11:00:00',
            'status': 'ABSENT',
            'sessionType': 'Theory',
            'room': 'Room 402',
            'teacherName': 'Prof. RD',
          },
        ];

        return http.Response(
          jsonEncode(historyRecords),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      final liveSubject = SubjectAttendance(
        courseOfferingId: '200',
        courseCode: 'MCA101',
        courseTitle: 'Data Structures & Algorithms',
        teacherName: 'Prof. RD',
        attendedSessions: 1,
        totalSessions: 2,
        recentSessionRecords: const [],
        isDemonstrationData: false,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceHistoryScreen(
            subject: liveSubject,
            studentId: testStudentId,
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsNWidgets(2));
      expect(find.text('Session 1: Graphs'), findsOneWidget);
      expect(find.text('Session 2: Dynamic Programming'), findsOneWidget);

      // Tap Present filter chip
      await tester.tap(find.byKey(const Key('filter_present')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsOneWidget);
      expect(find.text('Session 1: Graphs'), findsOneWidget);
      expect(find.text('Session 2: Dynamic Programming'), findsNothing);

      // Tap Absent filter chip
      await tester.tap(find.byKey(const Key('filter_absent')));
      await tester.pumpAndSettle();

      expect(find.byType(LectureSessionHistoryTile), findsOneWidget);
      expect(find.text('Session 2: Dynamic Programming'), findsOneWidget);
      expect(find.text('Session 1: Graphs'), findsNothing);
    });

    testWidgets('AttendanceOverviewScreen renders session expired error on 401',
        (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({'error': 'Unauthorized', 'message': 'Session expired'}),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: testStudentId,
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_initial_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Attendance'), findsOneWidget);
      expect(find.byKey(const Key('attendance_retry_button')), findsOneWidget);
    });

    testWidgets('AttendanceOverviewScreen renders network error state on connection failure',
        (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        throw const SocketException('Connection refused');
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: testStudentId,
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_initial_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Attendance'), findsOneWidget);
      expect(find.byKey(const Key('attendance_retry_button')), findsOneWidget);
    });

    testWidgets('AttendanceOverviewScreen renders empty view when student has zero subjects',
        (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'studentId': 'student-fresh',
            'academicTerm': 'Semester 1',
            'academicYear': '2026-2027',
            'overallAttended': 0,
            'overallTotal': 0,
            'overallPercentage': 0.0,
            'overallStanding': 'ATTENTION',
            'subjects': <Map<String, dynamic>>[],
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAttendanceRepository(apiClient: apiClient, tokenStorage: tokenStorage);

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'student-fresh',
            repository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('attendance_empty_view')), findsOneWidget);
      expect(find.text('No Enrolled Subjects Found'), findsOneWidget);
      expect(
        find.text('No subject attendance records registered for this student.'),
        findsOneWidget,
      );
    });
  });
}
