import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/admin/models/attendance_deadline_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_attendance_deadline_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_attendance_deadline_screen.dart';

class MockAdminAttendanceDeadlineRepository implements AdminAttendanceDeadlineRepository {
  List<LectureSessionExtensionStatusModel> sessionsToReturn;
  GrantAttendanceExtensionRequest? lastGrantRequest;
  int? lastGrantSessionId;

  MockAdminAttendanceDeadlineRepository({required this.sessionsToReturn});

  @override
  Future<List<LectureSessionExtensionStatusModel>> getSessionsWithExtensionStatus() async {
    return sessionsToReturn;
  }

  @override
  Future<LectureSessionExtensionStatusModel> getSessionExtensionStatus(int sessionId) async {
    return sessionsToReturn.firstWhere((s) => s.lectureSessionId == sessionId);
  }

  @override
  Future<AttendanceExtensionModel> grantExtension({
    required int sessionId,
    required GrantAttendanceExtensionRequest request,
  }) async {
    lastGrantSessionId = sessionId;
    lastGrantRequest = request;
    return AttendanceExtensionModel(
      id: 99,
      lectureSessionId: sessionId,
      extendedDeadline: request.extendedDeadline,
      reason: request.reason,
      grantedByUserId: 1,
      grantedByUserName: 'Administrator',
      createdAt: DateTime.now(),
      isCurrentlyActive: true,
    );
  }
}

void main() {
  final overdueSession = LectureSessionExtensionStatusModel(
    lectureSessionId: 101,
    courseOfferingId: 10,
    courseCode: 'CS101',
    courseTitle: 'Introduction to Java',
    teacherProfileId: 5,
    teacherName: 'Prof. Alan Turing',
    sessionDate: DateTime.now().subtract(const Duration(days: 12)),
    startTime: '10:00 AM',
    endTime: '11:00 AM',
    sessionStatus: 'CONDUCTED',
    standardDeadline: DateTime.now().subtract(const Duration(days: 5)),
    effectiveDeadline: DateTime.now().subtract(const Duration(days: 5)),
    extensionActive: false,
    standardWindowClosed: true,
    canSubmit: false,
    currentReason: null,
    extensionHistory: [],
  );

  final extendedSession = LectureSessionExtensionStatusModel(
    lectureSessionId: 102,
    courseOfferingId: 11,
    courseCode: 'CS201',
    courseTitle: 'Data Structures',
    teacherProfileId: 6,
    teacherName: 'Prof. Grace Hopper',
    sessionDate: DateTime.now().subtract(const Duration(days: 10)),
    startTime: '02:00 PM',
    endTime: '03:00 PM',
    sessionStatus: 'CONDUCTED',
    standardDeadline: DateTime.now().subtract(const Duration(days: 3)),
    effectiveDeadline: DateTime.now().add(const Duration(days: 4)),
    extensionActive: true,
    standardWindowClosed: true,
    canSubmit: true,
    currentReason: 'Medical emergency with hospital certificate',
    extensionHistory: [
      AttendanceExtensionModel(
        id: 1,
        lectureSessionId: 102,
        extendedDeadline: DateTime.now().add(const Duration(days: 4)),
        reason: 'Medical emergency with hospital certificate',
        grantedByUserId: 1,
        grantedByUserName: 'Principal Sharma',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        isCurrentlyActive: true,
      ),
    ],
  );

  Widget createWidgetUnderTest(AdminAttendanceDeadlineRepository repository) {
    return MaterialApp(
      home: AdminAttendanceDeadlineScreen(repository: repository),
    );
  }

  testWidgets('renders lecture sessions with overdue and extended badges', (tester) async {
    final repo = MockAdminAttendanceDeadlineRepository(
      sessionsToReturn: [overdueSession, extendedSession],
    );

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    expect(find.text('CS101'), findsOneWidget);
    expect(find.text('Introduction to Java'), findsOneWidget);
    expect(find.text('OVERDUE'), findsOneWidget);

    expect(find.text('CS201'), findsOneWidget);
    expect(find.text('Data Structures'), findsOneWidget);
    expect(find.text('EXTENDED'), findsOneWidget);
    expect(find.text('Active Reason: "Medical emergency with hospital certificate"'), findsOneWidget);
  });

  testWidgets('CRITICAL SAFETY ASSERTION: Admin view contains NO student attendance controls', (tester) async {
    final repo = MockAdminAttendanceDeadlineRepository(
      sessionsToReturn: [overdueSession, extendedSession],
    );

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Verify there are no Present/Absent marking chips, checkboxes, or student lists
    expect(find.text('PRESENT'), findsNothing);
    expect(find.text('ABSENT'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byType(Switch), findsNothing);
  });

  testWidgets('Grant Extension dialog enforces minimum 10 char reason validation', (tester) async {
    final repo = MockAdminAttendanceDeadlineRepository(
      sessionsToReturn: [overdueSession],
    );

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    // Tap "Grant Extension" for overdue session
    final grantBtn = find.byKey(const Key('grant_extension_button_101'));
    expect(grantBtn, findsOneWidget);
    await tester.tap(grantBtn);
    await tester.pumpAndSettle();

    expect(find.text('Grant Attendance Extension'), findsOneWidget);

    final submitBtn = find.byKey(const Key('submit_grant_extension_button'));
    expect(submitBtn, findsOneWidget);

    // Initial reason is empty -> button must be disabled
    final ElevatedButton initialButtonWidget = tester.widget(submitBtn);
    expect(initialButtonWidget.onPressed, isNull);

    // Enter short reason (5 chars) -> button still disabled
    await tester.enterText(find.byKey(const Key('extension_reason_input')), 'Short');
    await tester.pumpAndSettle();

    final ElevatedButton shortButtonWidget = tester.widget(submitBtn);
    expect(shortButtonWidget.onPressed, isNull);

    // Enter valid reason (>= 10 chars) -> button enabled
    await tester.enterText(
      find.byKey(const Key('extension_reason_input')),
      'Approved due to faculty hospitalisation with medical report',
    );
    await tester.pumpAndSettle();

    final ElevatedButton validButtonWidget = tester.widget(submitBtn);
    expect(validButtonWidget.onPressed, isNotNull);

    // Tap Submit
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Verify repository was called
    expect(repo.lastGrantSessionId, equals(101));
    expect(repo.lastGrantRequest?.reason, equals('Approved due to faculty hospitalisation with medical report'));
  });

  testWidgets('View history displays audit trail for session extensions', (tester) async {
    final repo = MockAdminAttendanceDeadlineRepository(
      sessionsToReturn: [extendedSession],
    );

    await tester.pumpWidget(createWidgetUnderTest(repo));
    await tester.pumpAndSettle();

    final historyBtn = find.byKey(const Key('view_history_button_102'));
    expect(historyBtn, findsOneWidget);
    await tester.tap(historyBtn);
    await tester.pumpAndSettle();

    expect(find.text('Extension Audit History'), findsOneWidget);
    expect(find.text('Granted by: Principal Sharma'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('Reason: "Medical emergency with hospital certificate"'), findsOneWidget);
  });
}

