import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/main.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/auth/login_screen.dart';
import 'package:frontend/src/features/auth/models/auth_models.dart';
import 'package:frontend/src/features/auth/services/auth_api_service.dart';
import 'package:frontend/src/features/admin/screens/admin_dashboard_screen.dart';
import 'package:frontend/src/features/dashboard/teacher_dashboard_screen.dart';
import 'package:frontend/src/features/navigation/admin_navigation_shell.dart';
import 'package:frontend/src/features/navigation/student_navigation_shell.dart';

void main() {
  group('Auth Models & TokenStorage Tests', () {
    test('TokenStorage correctly saves, retrieves, and clears tokens without leaking', () async {
      final TokenStorage storage = InMemoryTokenStorage();
      expect(await storage.hasToken(), isFalse);
      expect(await storage.getToken(), isNull);

      await storage.saveToken('test.jwt.token');
      expect(await storage.hasToken(), isTrue);
      expect(await storage.getToken(), equals('test.jwt.token'));

      await storage.clearToken();
      expect(await storage.hasToken(), isFalse);
      expect(await storage.getToken(), isNull);
    });

    test('UserRole.fromString correctly parses STUDENT, TEACHER, ADMIN, and UNKNOWN', () {
      expect(UserRole.fromString('STUDENT'), equals(UserRole.student));
      expect(UserRole.fromString('ROLE_STUDENT'), equals(UserRole.student));
      expect(UserRole.fromString('TEACHER'), equals(UserRole.teacher));
      expect(UserRole.fromString('ROLE_TEACHER'), equals(UserRole.teacher));
      expect(UserRole.fromString('ADMIN'), equals(UserRole.admin));
      expect(UserRole.fromString('ROLE_ADMIN'), equals(UserRole.admin));
      expect(UserRole.fromString('GUEST'), equals(UserRole.unknown));
      expect(UserRole.fromString(null), equals(UserRole.unknown));
    });

    test('LoginResponseModel parses full valid response correctly', () {
      final json = {
        'token': 'header.payload.signature',
        'tokenType': 'Bearer',
        'expiresIn': 86400,
        'userId': 42,
        'role': 'STUDENT',
        'email': 'student@college.edu',
        'identifier': 'STU-2026-001',
      };

      final model = LoginResponseModel.fromJson(json);
      expect(model.token, equals('header.payload.signature'));
      expect(model.tokenType, equals('Bearer'));
      expect(model.expiresIn, equals(86400));
      expect(model.userId, equals(42));
      expect(model.role, equals(UserRole.student));
      expect(model.rawRole, equals('STUDENT'));
      expect(model.email, equals('student@college.edu'));
      expect(model.identifier, equals('STU-2026-001'));
    });

    test('LoginResponseModel throws MalformedResponseException when token is missing', () {
      final json = {
        'role': 'STUDENT',
        'email': 'student@college.edu',
      };

      expect(() => LoginResponseModel.fromJson(json), throwsA(isA<MalformedResponseException>()));
    });

    test('LoginResponseModel throws MalformedResponseException when role is missing', () {
      final json = {
        'token': 'mock.jwt',
        'email': 'student@college.edu',
      };

      expect(() => LoginResponseModel.fromJson(json), throwsA(isA<MalformedResponseException>()));
    });
  });

  group('AuthApiService Unit Tests', () {
    test('Successful login saves token and returns parsed response', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/auth/login'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['identifier'], equals('STU-2026-001'));
        expect(body['password'], equals('SecurePass123!'));

        return http.Response(
          jsonEncode({
            'token': 'jwt.token.abc',
            'tokenType': 'Bearer',
            'expiresIn': 86400,
            'userId': 101,
            'role': 'STUDENT',
            'email': 'stu@college.edu',
            'identifier': 'STU-2026-001',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final tokenStorage = InMemoryTokenStorage();
      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final authService = AuthApiService(apiClient: apiClient, tokenStorage: tokenStorage);

      final result = await authService.login(
        identifier: 'STU-2026-001',
        password: 'SecurePass123!',
      );

      expect(result.token, equals('jwt.token.abc'));
      expect(result.role, equals(UserRole.student));
      expect(result.identifier, equals('STU-2026-001'));
      expect(await tokenStorage.getToken(), equals('jwt.token.abc'));
    });

    test('Login handles 401 Unauthorized by throwing InvalidCredentialsException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Unauthorized',
            'message': 'Invalid identifier or password',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      expect(
        () => authService.login(identifier: 'wrong', password: 'wrong'),
        throwsA(isA<InvalidCredentialsException>()),
      );
    });

    test('Login handles 403 Forbidden by throwing AccountDeactivatedException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Forbidden',
            'message': 'Account is deactivated. Contact administration.',
          }),
          403,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      expect(
        () => authService.login(identifier: 'deactivated', password: 'password'),
        throwsA(isA<AccountDeactivatedException>()),
      );
    });

    test('Login handles 500 Internal Server Error by throwing ServerException', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Internal Server Error',
            'message': 'Database failure',
          }),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      expect(
        () => authService.login(identifier: 'any', password: 'password'),
        throwsA(isA<ServerException>()),
      );
    });

    test('Login handles network connection failures by throwing NetworkException', () async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Failed to connect to host');
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      expect(
        () => authService.login(identifier: 'any', password: 'password'),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getCurrentUser retrieves user with stored Bearer token', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.path, endsWith('/auth/me'));
        expect(request.headers['Authorization'], equals('Bearer valid.jwt.token'));

        return http.Response(
          jsonEncode({
            'userId': 12,
            'email': 'student@college.edu',
            'role': 'STUDENT',
            'isActive': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid.jwt.token');

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
        tokenStorage: tokenStorage,
      );

      final currentUser = await authService.getCurrentUser();
      expect(currentUser.userId, equals(12));
      expect(currentUser.email, equals('student@college.edu'));
      expect(currentUser.role, equals(UserRole.student));
      expect(currentUser.isActive, isTrue);
    });
  });

  group('LoginScreen & Routing Integration Tests', () {
    testWidgets('Successful student login routes to StudentNavigationShell', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/student/attendance/overview')) {
          return http.Response(
            jsonEncode({
              'studentId': 'STU-2026-001',
              'academicTerm': 'Semester 5',
              'academicYear': '2026-2027',
              'overallAttendedLectures': 1,
              'overallTotalLectures': 1,
              'overallAttendancePercentage': 100.0,
              'overallStanding': 'Good',
              'subjects': [
                {
                  'courseOfferingId': '1',
                  'courseCode': 'BCA-501',
                  'courseTitle': 'Java Programming',
                  'teacherName': 'Rajesh Sharma',
                  'attendedSessions': 1,
                  'totalSessions': 1,
                  'percentage': 100.0,
                  'standing': 'Good',
                  'isBelowCutoff': false,
                  'recentSessionRecords': []
                }
              ]
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'token': 'mock.student.token',
            'tokenType': 'Bearer',
            'expiresIn': 86400,
            'userId': 1,
            'role': 'STUDENT',
            'email': 'student@campus.edu',
            'identifier': 'STU-2026-001',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(CampusLmsApp(authApiService: authService));
      await tester.pumpAndSettle();

      // Enter student credentials
      await tester.enterText(find.byKey(const Key('college_id_input')), 'STU-2026-001');
      await tester.enterText(find.byKey(const Key('password_input')), 'Password123!');
      await tester.pumpAndSettle();

      // Ensure button is visible in scrollview and tap
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      // Verify StudentNavigationShell is displayed with student ID
      expect(find.byType(StudentNavigationShell), findsOneWidget);
      expect(find.textContaining('Campus', findRichText: true), findsWidgets);
    });

    testWidgets('Successful teacher login opens TeacherDashboardScreen without opening student dashboard', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        if (request.url.path.contains('/api/teacher/lectures')) {
          return http.Response(
            jsonEncode([]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          jsonEncode({
            'token': 'mock.teacher.token',
            'tokenType': 'Bearer',
            'expiresIn': 86400,
            'userId': 2,
            'role': 'TEACHER',
            'email': 'teacher@campus.edu',
            'identifier': 'TCH-2026-001',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(CampusLmsApp(authApiService: authService));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'TCH-2026-001');
      await tester.enterText(find.byKey(const Key('password_input')), 'TeacherPass123!');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      // Student shell must NOT be opened
      expect(find.byType(StudentNavigationShell), findsNothing);

      // Teacher dashboard MUST be opened
      expect(find.byType(TeacherDashboardScreen), findsOneWidget);
      expect(find.byKey(const Key('teacher_id_badge')), findsOneWidget);
      expect(find.text('TCH-2026-001'), findsOneWidget);
    });

    testWidgets('Successful admin login opens AdminNavigationShell without opening student dashboard', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'token': 'mock.admin.token',
            'tokenType': 'Bearer',
            'expiresIn': 86400,
            'userId': 3,
            'role': 'ADMIN',
            'email': 'admin@campus.edu',
            'identifier': 'admin@campus.edu',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(CampusLmsApp(authApiService: authService));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'admin@campus.edu');
      await tester.enterText(find.byKey(const Key('password_input')), 'AdminPass123!');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      // Student shell must NOT be opened
      expect(find.byType(StudentNavigationShell), findsNothing);

      // Admin navigation shell MUST be opened with 4-tab navigation and home view
      expect(find.byType(AdminNavigationShell), findsOneWidget);
      expect(find.text('MET INSTITUTE • ADMIN PORTAL'), findsOneWidget);
      expect(find.byKey(const Key('admin_bottom_navigation_bar')), findsOneWidget);
      expect(find.byKey(const Key('admin_home_tab_view')), findsOneWidget);

      // Users tab exposes student provisioning controls
      await tester.tap(find.text('Users'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_users_tab_view')), findsOneWidget);
      expect(find.byKey(const Key('admin_provision_student_button')), findsOneWidget);

      // Profile tab displays the authenticated admin identifier
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admin_profile_tab_view')), findsOneWidget);
      expect(find.text('admin@campus.edu • Administrator Portal'), findsOneWidget);
    });

    testWidgets('Unsupported role login shows unsupported role notice dialog without opening dashboards', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'token': 'mock.staff.token',
            'tokenType': 'Bearer',
            'expiresIn': 86400,
            'userId': 99,
            'role': 'STAFF_MEMBER',
            'email': 'staff@campus.edu',
            'identifier': 'staff@campus.edu',
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(CampusLmsApp(authApiService: authService));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'staff@campus.edu');
      await tester.enterText(find.byKey(const Key('password_input')), 'StaffPass123!');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      // Dashboards must NOT be opened
      expect(find.byType(StudentNavigationShell), findsNothing);
      expect(find.byType(AdminDashboardScreen), findsNothing);

      // Role notice dialog must appear
      expect(find.byKey(const Key('role_not_supported_dialog')), findsOneWidget);
      expect(find.text('Staff Portal Notice'), findsOneWidget);
    });

    testWidgets('Invalid credentials (401) shows credentials error banner', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Unauthorized',
            'message': 'Invalid identifier or password',
          }),
          401,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            initialShowInvalidCredentialsBanner: false,
            onSignIn: (id, pw) => authService.login(identifier: id, password: pw),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('invalid_credentials_banner')), findsNothing);

      await tester.enterText(find.byKey(const Key('college_id_input')), 'bad-id');
      await tester.enterText(find.byKey(const Key('password_input')), 'bad-pwd');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('invalid_credentials_banner')), findsOneWidget);
      expect(find.text('Incorrect ID or password. Please try again.'), findsOneWidget);
    });

    testWidgets('Server error (500) shows general error banner with message', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'error': 'Internal Server Error',
            'message': 'Database connection failed',
          }),
          500,
          headers: {'content-type': 'application/json'},
        );
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            initialShowInvalidCredentialsBanner: false,
            onSignIn: (id, pw) => authService.login(identifier: id, password: pw),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'STU-2026-001');
      await tester.enterText(find.byKey(const Key('password_input')), 'Password123!');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('general_error_banner')), findsOneWidget);
      expect(find.text('Database connection failed'), findsOneWidget);

      // Dismiss banner
      await tester.tap(find.byKey(const Key('dismiss_general_error_banner_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('general_error_banner')), findsNothing);
    });

    testWidgets('Network failure shows network error banner', (WidgetTester tester) async {
      final mockClient = MockClient((request) async {
        throw http.ClientException('Network unreachable');
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            initialShowInvalidCredentialsBanner: false,
            onSignIn: (id, pw) => authService.login(identifier: id, password: pw),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'STU-2026-001');
      await tester.enterText(find.byKey(const Key('password_input')), 'Password123!');
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('general_error_banner')), findsOneWidget);
      expect(find.textContaining('Network error occurred'), findsOneWidget);
    });

    testWidgets('Loading state displays spinner and prevents duplicate submissions', (WidgetTester tester) async {
      final completer = Completer<http.Response>();
      int requestCount = 0;

      final mockClient = MockClient((request) async {
        requestCount++;
        return completer.future;
      });

      final authService = AuthApiService(
        apiClient: ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api'),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(
            initialShowInvalidCredentialsBanner: false,
            onSignIn: (id, pw) => authService.login(identifier: id, password: pw),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('college_id_input')), 'STU-2026-001');
      await tester.enterText(find.byKey(const Key('password_input')), 'Password123!');
      await tester.pumpAndSettle();

      // Ensure button visible and tap Sign in
      await tester.ensureVisible(find.byKey(const Key('sign_in_button')));
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pump(); // Start async operation

      // Expect loading indicator to appear
      expect(find.byKey(const Key('sign_in_loading_indicator')), findsOneWidget);

      // Attempt second tap while loading
      await tester.tap(find.byKey(const Key('sign_in_button')));
      await tester.pump();

      // Only one request should have been dispatched
      expect(requestCount, equals(1));

      // Complete the request
      completer.complete(
        http.Response(
          jsonEncode({
            'token': 'done.jwt',
            'role': 'STUDENT',
            'userId': 1,
            'identifier': 'STU-2026-001',
          }),
          200,
          headers: {'content-type': 'application/json'},
        ),
      );
      await tester.pumpAndSettle();

      // Loading indicator disappears
      expect(find.byKey(const Key('sign_in_loading_indicator')), findsNothing);
    });
  });
}
