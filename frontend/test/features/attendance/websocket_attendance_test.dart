import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/config/api_config.dart';
import 'package:frontend/src/core/network/websocket_service.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/attendance/attendance_overview_screen.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/models/attendance_updated_event.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';
import 'package:frontend/src/features/navigation/student_navigation_shell.dart';

class TrackingAttendanceRepository implements AttendanceRepository {
  int overviewCallCount = 0;
  int subjectCallCount = 0;
  int historyCallCount = 0;

  StudentAttendanceOverview currentOverview;

  TrackingAttendanceRepository({StudentAttendanceOverview? initialOverview})
      : currentOverview = initialOverview ??
            StudentAttendanceOverview(
              studentId: 'STU-2026-002',
              subjects: [
                SubjectAttendance(
                  courseOfferingId: '101',
                  courseTitle: 'Operating Systems',
                  courseCode: 'CS301',
                  teacherName: 'Dr. Jane Smith',
                  attendedSessions: 8,
                  totalSessions: 10,
                  recentSessionRecords: const [],
                ),
              ],
            );

  @override
  Future<StudentAttendanceOverview> getAttendanceOverview({
    required String studentId,
  }) async {
    overviewCallCount++;
    return currentOverview;
  }

  @override
  Future<SubjectAttendance?> getSubjectAttendance({
    required String studentId,
    required String courseOfferingId,
  }) async {
    subjectCallCount++;
    try {
      return currentOverview.subjects.firstWhere(
        (s) => s.courseOfferingId == courseOfferingId,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<LectureSessionRecord>> getSubjectHistory({
    required String studentId,
    required String courseOfferingId,
    AttendanceFilter? filter,
  }) async {
    historyCallCount++;
    return const [];
  }
}

void main() {
  group('ApiConfig.wsUrl Configuration', () {
    test('generates valid WebSocket URL with /ws path', () {
      final wsUrl = ApiConfig.wsUrl;
      expect(wsUrl, isNotEmpty);
      expect(
        wsUrl.startsWith('ws://') || wsUrl.startsWith('wss://'),
        isTrue,
        reason: 'wsUrl must start with ws:// or wss://',
      );
      expect(wsUrl.endsWith('/ws'), isTrue);
    });
  });

  group('AttendanceUpdatedEvent Model', () {
    test('parses full JSON payload accurately', () {
      final json = {
        'courseOfferingId': 101,
        'lectureSessionId': 505,
        'sessionDate': '2026-11-02',
        'timestamp': '2026-11-02T10:30:00Z',
        'eventType': 'ATTENDANCE_RECORDED',
      };

      final event = AttendanceUpdatedEvent.fromJson(json);

      expect(event.courseOfferingId, equals(101));
      expect(event.lectureSessionId, equals(505));
      expect(event.sessionDate, equals(DateTime.parse('2026-11-02')));
      expect(event.timestamp, equals(DateTime.parse('2026-11-02T10:30:00Z')));
      expect(event.eventType, equals('ATTENDANCE_RECORDED'));
    });

    test('handles missing or null optional fields safely', () {
      final json = {
        'courseOfferingId': 42,
        'lectureSessionId': null,
      };

      final event = AttendanceUpdatedEvent.fromJson(json);

      expect(event.courseOfferingId, equals(42));
      expect(event.lectureSessionId, equals(0));
      expect(event.sessionDate, isNull);
      expect(event.timestamp, isNull);
      expect(event.eventType, equals('ATTENDANCE_RECORDED'));
    });

    test('serializes to JSON accurately', () {
      final event = AttendanceUpdatedEvent(
        courseOfferingId: 77,
        lectureSessionId: 88,
        sessionDate: DateTime.parse('2026-11-02'),
        timestamp: DateTime.parse('2026-11-02T12:00:00Z'),
        eventType: 'ATTENDANCE_CORRECTED',
      );

      final map = event.toJson();
      expect(map['courseOfferingId'], equals(77));
      expect(map['lectureSessionId'], equals(88));
      expect(map['eventType'], equals('ATTENDANCE_CORRECTED'));
    });
  });

  group('WebSocketService Subscriptions and Duplicate Prevention', () {
    late WebSocketService wsService;
    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('sample-jwt-token');
      wsService = WebSocketService(tokenStorage: tokenStorage);
    });

    tearDown(() {
      wsService.dispose();
    });

    test('subscribes to course attendance topic and prevents duplicates', () {
      expect(wsService.activeSubscriptions, isEmpty);

      wsService.subscribeToCourseAttendance(101);
      expect(
        wsService.activeSubscriptions,
        contains('/topic/courses/101/attendance'),
      );
      expect(wsService.activeSubscriptions.length, equals(1));

      // Duplicate subscription call should not add duplicate entries
      wsService.subscribeToCourseAttendance(101);
      expect(wsService.activeSubscriptions.length, equals(1));

      // Subscribe to another course
      wsService.subscribeToCourseAttendance(202);
      expect(wsService.activeSubscriptions.length, equals(2));
      expect(
        wsService.activeSubscriptions,
        containsAll([
          '/topic/courses/101/attendance',
          '/topic/courses/202/attendance',
        ]),
      );
    });

    test('subscribes to student attendance topic', () {
      wsService.subscribeToStudentAttendance(42);
      expect(
        wsService.activeSubscriptions,
        contains('/topic/students/42/attendance'),
      );
      expect(wsService.activeSubscriptions.length, equals(1));

      // Duplicate call
      wsService.subscribeToStudentAttendance(42);
      expect(wsService.activeSubscriptions.length, equals(1));
    });

    test('unsubscribes from course attendance topic', () {
      wsService.subscribeToCourseAttendance(101);
      expect(wsService.activeSubscriptions, contains('/topic/courses/101/attendance'));

      wsService.unsubscribeFromCourseAttendance(101);
      expect(wsService.activeSubscriptions, isNot(contains('/topic/courses/101/attendance')));
      expect(wsService.activeSubscriptions, isEmpty);
    });

    test('ignores invalid IDs for subscriptions', () {
      wsService.subscribeToCourseAttendance(0);
      wsService.subscribeToCourseAttendance(-5);
      wsService.subscribeToStudentAttendance(0);
      wsService.subscribeToStudentAttendance(-1);

      expect(wsService.activeSubscriptions, isEmpty);
    });

    test('disconnect clears all active subscriptions and tracks state', () {
      wsService.subscribeToCourseAttendance(101);
      wsService.subscribeToCourseAttendance(202);
      expect(wsService.activeSubscriptions.length, equals(2));

      wsService.disconnect();
      expect(wsService.activeSubscriptions, isEmpty);
      expect(wsService.isConnected, isFalse);
    });
  });

  group('WebSocketService Event Ingestion and Parsing', () {
    late WebSocketService wsService;

    setUp(() {
      wsService = WebSocketService();
    });

    tearDown(() {
      wsService.dispose();
    });

    test('parses incoming JSON string into AttendanceUpdatedEvent stream', () async {
      final events = <AttendanceUpdatedEvent>[];
      final sub = wsService.onAttendanceUpdated.listen(events.add);

      const payload = '{"courseOfferingId": 101, "lectureSessionId": 303, "timestamp": "2026-11-02T11:00:00Z"}';
      wsService.handleRawMessageForTesting(payload);

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(events.length, equals(1));
      expect(events.first.courseOfferingId, equals(101));
      expect(events.first.lectureSessionId, equals(303));

      await sub.cancel();
    });

    test('defensively handles malformed or empty payloads without crashing', () async {
      final events = <AttendanceUpdatedEvent>[];
      final sub = wsService.onAttendanceUpdated.listen(events.add);

      // Null, empty, whitespace
      wsService.handleRawMessageForTesting(null);
      wsService.handleRawMessageForTesting('');
      wsService.handleRawMessageForTesting('   ');

      // Invalid JSON
      wsService.handleRawMessageForTesting('NOT_JSON{bad');

      // Non-map JSON
      wsService.handleRawMessageForTesting('[1, 2, 3]');

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(events, isEmpty);

      await sub.cancel();
    });
  });

  group('WebSocketService Lifecycle and Reconnection', () {
    late WebSocketService wsService;

    setUp(() {
      wsService = WebSocketService();
    });

    tearDown(() {
      wsService.dispose();
    });

    test('triggers reconnect event on recovery after disconnect', () async {
      bool reconnectFired = false;
      final sub = wsService.onReconnected.listen((_) {
        reconnectFired = true;
      });

      // Track a subscription
      wsService.subscribeToCourseAttendance(101);

      // Simulate connection, disconnect, then reconnection
      wsService.handleConnectForTesting();
      expect(wsService.isConnected, isTrue);

      wsService.handleDisconnectForTesting();
      expect(wsService.isConnected, isFalse);

      wsService.handleConnectForTesting();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(reconnectFired, isTrue);
      await sub.cancel();
    });

    test('handleAppLifecycleState resumed triggers reconnect signal', () async {
      bool reconnected = false;
      final sub = wsService.onReconnected.listen((_) {
        reconnected = true;
      });

      wsService.handleConnectForTesting();
      wsService.handleAppLifecycleState(AppLifecycleState.resumed);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reconnected, isTrue);

      await sub.cancel();
    });
  });

  group('AttendanceOverviewScreen Reactive WebSocket Invalidation', () {
    testWidgets('triggers REST refresh upon receiving attendance update event', (tester) async {
      final repository = TrackingAttendanceRepository();
      final wsService = WebSocketService();

      await tester.pumpWidget(
        MaterialApp(
          home: AttendanceOverviewScreen(
            studentId: 'STU-2026-002',
            repository: repository,
            webSocketService: wsService,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Initial REST fetch completed
      expect(repository.overviewCallCount, equals(1));
      expect(find.text('Operating Systems'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);

      // Update backend repository state
      repository.currentOverview = StudentAttendanceOverview(
        studentId: 'STU-2026-002',
        subjects: [
          SubjectAttendance(
            courseOfferingId: '101',
            courseTitle: 'Operating Systems',
            courseCode: 'CS301',
            teacherName: 'Dr. Jane Smith',
            attendedSessions: 9,
            totalSessions: 11,
            recentSessionRecords: const [],
          ),
        ],
      );

      // Simulate WebSocket STOMP invalidation event arriving from backend
      wsService.handleRawMessageForTesting(
        '{"courseOfferingId": 101, "lectureSessionId": 999, "timestamp": "2026-11-02T12:30:00Z"}',
      );

      // Pump to process the stream event and trigger REST call
      await tester.pumpAndSettle();

      // Authoritative REST refresh was triggered!
      expect(repository.overviewCallCount, equals(2));
      expect(find.text('82%'), findsOneWidget); // 9 / 11 = 81.8% -> 82%

      wsService.dispose();
    });
  });

  group('StudentNavigationShell Real-Time Attendance Wiring', () {
    testWidgets('loads overview and registers course subscriptions', (tester) async {
      final repository = TrackingAttendanceRepository();
      final wsService = WebSocketService();

      await tester.pumpWidget(
        MaterialApp(
          home: StudentNavigationShell(
            currentStudentId: 'STU-2026-002',
            attendanceRepository: repository,
            webSocketService: wsService,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verified overview was fetched once on initialization
      expect(repository.overviewCallCount, equals(1));

      // Verified topic was automatically subscribed based on enrolled subjects
      expect(
        wsService.activeSubscriptions,
        contains('/topic/courses/101/attendance'),
      );

      // Simulate incoming event
      wsService.handleRawMessageForTesting(
        '{"courseOfferingId": 101, "lectureSessionId": 1001}',
      );

      await tester.pumpAndSettle();

      // Verified event triggered fresh REST query
      expect(repository.overviewCallCount, equals(2));

      wsService.dispose();
    });
  });
}
