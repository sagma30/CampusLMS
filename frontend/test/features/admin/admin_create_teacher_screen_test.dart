import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/features/admin/models/admin_teacher_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_teacher_repository.dart';
import 'package:frontend/src/features/admin/screens/admin_create_teacher_screen.dart';

class MockAdminTeacherRepo implements AdminTeacherRepository {
  AdminTeacherResponse? responseToReturn;
  Exception? exceptionToThrow;
  CreateTeacherRequest? lastRequest;
  int createTeacherCallCount = 0;
  Completer<AdminTeacherResponse>? delayCompleter;
  List<DepartmentItem> departmentsToReturn = const [
    DepartmentItem(id: 1, code: 'CS', name: 'Computer Science'),
    DepartmentItem(id: 2, code: 'IT', name: 'Information Technology'),
  ];
  Exception? departmentsExceptionToThrow;

  @override
  Future<AdminTeacherResponse> createTeacher(CreateTeacherRequest request) async {
    createTeacherCallCount++;
    lastRequest = request;

    if (delayCompleter != null) {
      return delayCompleter!.future;
    }

    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }

    return responseToReturn ??
        AdminTeacherResponse(
          id: 501,
          userId: 301,
          employeeId: request.employeeId,
          firstName: request.firstName,
          lastName: request.lastName,
          email: request.email,
          departmentCode: request.departmentCode,
          departmentName: request.departmentCode == 'CS' ? 'Computer Science' : 'Information Technology',
          qualification: request.qualification,
          isActive: true,
          createdAt: DateTime.parse('2026-10-12T12:00:00Z'),
        );
  }

  @override
  Future<List<AdminTeacherResponse>> getTeachers() async => [];

  @override
  Future<AdminTeacherResponse> getTeacher(int id) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacher(int id, UpdateTeacherRequest request) async => throw UnimplementedError();

  @override
  Future<AdminTeacherResponse> updateTeacherStatus({required int teacherProfileId, required bool isActive}) async => throw UnimplementedError();

  @override
  Future<List<DepartmentItem>> getDepartments() async {
    if (departmentsExceptionToThrow != null) {
      throw departmentsExceptionToThrow!;
    }
    return departmentsToReturn;
  }
}

Widget createTestApp({required AdminTeacherRepository repository}) {
  return MaterialApp(
    home: AdminCreateTeacherScreen(teacherRepository: repository),
  );
}

void main() {
  late MockAdminTeacherRepo mockRepo;

  setUp(() {
    mockRepo = MockAdminTeacherRepo();
  });

  testWidgets('renders all input fields, loads departments dropdown, and shows submit button', (tester) async {
    await tester.pumpWidget(createTestApp(repository: mockRepo));
    await tester.pumpAndSettle();

    expect(find.text('Provision Faculty Account'), findsNWidgets(2));
    expect(find.text('Faculty Account Provisioning'), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_id_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_first_name_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_last_name_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_email_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_password_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_department_dropdown')), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_qualification_input')), findsOneWidget);
    expect(find.byKey(const Key('admin_create_teacher_submit_button')), findsOneWidget);
  });

  testWidgets('validates required fields when submitting empty form', (tester) async {
    await tester.pumpWidget(createTestApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Employee ID is required'), findsOneWidget);
    expect(find.text('First name is required'), findsOneWidget);
    expect(find.text('Last name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Initial password is required'), findsOneWidget);
    expect(mockRepo.createTeacherCallCount, 0);
  });

  testWidgets('handles conflict exception by displaying error banner', (tester) async {
    mockRepo.exceptionToThrow = const ConflictException('Faculty member with Employee ID already exists.');

    await tester.pumpWidget(createTestApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_teacher_id_input')), 'TCH-2026-001');
    await tester.enterText(find.byKey(const Key('admin_teacher_first_name_input')), 'Priya');
    await tester.enterText(find.byKey(const Key('admin_teacher_last_name_input')), 'Sharma');
    await tester.enterText(find.byKey(const Key('admin_teacher_email_input')), 'priya.sharma@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_teacher_password_input')), 'Secret123');

    await tester.ensureVisible(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Faculty member with Employee ID already exists.'), findsOneWidget);
    expect(mockRepo.createTeacherCallCount, 1);
  });

  testWidgets('provisions faculty successfully and displays summary view', (tester) async {
    await tester.pumpWidget(createTestApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_teacher_id_input')), 'TCH-2026-002');
    await tester.enterText(find.byKey(const Key('admin_teacher_first_name_input')), 'Sunil');
    await tester.enterText(find.byKey(const Key('admin_teacher_last_name_input')), 'Mehta');
    await tester.enterText(find.byKey(const Key('admin_teacher_email_input')), 'sunil.mehta@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_teacher_password_input')), 'TeacherPass123');
    await tester.enterText(find.byKey(const Key('admin_teacher_qualification_input')), 'Ph.D. in Computer Science');

    await tester.ensureVisible(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.pumpAndSettle();

    expect(mockRepo.createTeacherCallCount, 1);
    expect(mockRepo.lastRequest?.employeeId, 'TCH-2026-002');
    expect(mockRepo.lastRequest?.firstName, 'Sunil');
    expect(mockRepo.lastRequest?.departmentCode, 'CS');

    expect(find.text('Faculty Account Provisioned'), findsOneWidget);
    expect(find.byKey(const Key('created_teacher_name_text')), findsOneWidget);
    expect(find.text('Sunil Mehta'), findsOneWidget);
    expect(find.text('TCH-2026-002'), findsOneWidget);
    expect(find.text('sunil.mehta@campus.edu'), findsOneWidget);
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.byKey(const Key('admin_provision_another_teacher_button')), findsOneWidget);
  });

  testWidgets('reset button returns to clean provisioning form', (tester) async {
    await tester.pumpWidget(createTestApp(repository: mockRepo));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('admin_teacher_id_input')), 'TCH-2026-002');
    await tester.enterText(find.byKey(const Key('admin_teacher_first_name_input')), 'Sunil');
    await tester.enterText(find.byKey(const Key('admin_teacher_last_name_input')), 'Mehta');
    await tester.enterText(find.byKey(const Key('admin_teacher_email_input')), 'sunil.mehta@campus.edu');
    await tester.enterText(find.byKey(const Key('admin_teacher_password_input')), 'TeacherPass123');

    await tester.ensureVisible(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.tap(find.byKey(const Key('admin_create_teacher_submit_button')));
    await tester.pumpAndSettle();

    expect(find.text('Faculty Account Provisioned'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('admin_provision_another_teacher_button')));
    await tester.tap(find.byKey(const Key('admin_provision_another_teacher_button')));
    await tester.pumpAndSettle();

    expect(find.text('Faculty Account Provisioning'), findsOneWidget);
    expect(find.byKey(const Key('admin_teacher_id_input')), findsOneWidget);
  });
}
