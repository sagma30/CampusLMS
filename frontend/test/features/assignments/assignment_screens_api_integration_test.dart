import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/assignments/assignment_detail_screen.dart';
import 'package:frontend/src/features/assignments/course_assignments_list_screen.dart';
import 'package:frontend/src/features/assignments/models/assignment_models.dart';
import 'package:frontend/src/features/assignments/repositories/http_assignments_repository.dart';
import 'package:frontend/src/features/assignments/submission_confirmation_screen.dart';
import 'package:frontend/src/features/courses/course_overview_screen.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';
import 'package:frontend/src/features/courses/my_courses_screen.dart';
import 'package:frontend/src/features/courses/repositories/courses_repository.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('Assignment Screens — Live API Integration Tests', () {
    const String testToken = 'bearer.jwt.live.assignment.session';
    late InMemoryTokenStorage tokenStorage;

    setUp(() async {
      tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken(testToken);
    });

    testWidgets(
        'CourseAssignmentsListScreen renders live API data and suppresses demo badge',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/courses/10/assignments'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final futureDeadline =
            DateTime.now().add(const Duration(days: 5)).toUtc().toIso8601String();

        final liveAssignments = [
          {
            'assignmentId': 501,
            'courseOfferingId': 10,
            'courseCode': 'MJ-302',
            'courseTitle': 'UI/UX Design',
            'unitNumber': 3,
            'unitTitle': 'Unit 3: Wireframes',
            'title': 'Live Mobile Wireframe Task',
            'description': 'Authoritative task description from Spring Boot server.',
            'deadline': futureDeadline,
            'maxScore': 20.0,
            'teacherName': 'Mrs. Shubhangi Phade',
            'hasReferenceFile': true,
            'referenceFileName': 'Live_Rubric.pdf',
            'status': 'PENDING',
            'isLate': false,
            'canSubmitOrReplace': true,
          },
          {
            'assignmentId': 502,
            'courseOfferingId': 10,
            'courseCode': 'MJ-302',
            'courseTitle': 'UI/UX Design',
            'unitNumber': 2,
            'unitTitle': 'Unit 2: Contrast',
            'title': 'Live Submitted Task',
            'description': 'Submitted project from server.',
            'deadline': '2026-10-30T18:00:00Z',
            'maxScore': 20.0,
            'teacherName': 'Mrs. Shubhangi Phade',
            'hasReferenceFile': false,
            'status': 'SUBMITTED',
            'isLate': false,
            'submittedAt': '2026-10-20T10:00:00Z',
            'submissionFileName': 'student_solution.docx',
            'submissionFileSizeBytes': 1572864,
            'submissionVersion': 1,
            'canSubmitOrReplace': true,
          },
        ];

        return http.Response(
          jsonEncode(liveAssignments),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final apiClient = ApiClient(client: mockClient, baseUrl: 'http://localhost:8080/api');
      final repository = HttpAssignmentsRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: '10',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            repository: repository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify live assignments rendered
      expect(find.text('Live Mobile Wireframe Task'), findsOneWidget);
      expect(find.text('Live Submitted Task'), findsOneWidget);
      expect(find.text('student_solution.docx (1.5 MB)'), findsOneWidget);

      // Verify "Demo Fixtures" badge is suppressed because data is authoritative
      expect(find.text('Demo Fixtures'), findsNothing);

      // Verify filtering
      // Filter: Pending
      await tester.tap(find.byKey(const Key('assignment_filter_pending')));
      await tester.pumpAndSettle();
      expect(find.text('Live Mobile Wireframe Task'), findsOneWidget);
      expect(find.text('Live Submitted Task'), findsNothing);

      // Filter: Submitted
      await tester.tap(find.byKey(const Key('assignment_filter_submitted')));
      await tester.pumpAndSettle();
      expect(find.text('Live Mobile Wireframe Task'), findsNothing);
      expect(find.text('Live Submitted Task'), findsOneWidget);
    });

    testWidgets(
        'CourseAssignmentsListScreen handles API error and successfully recovers on retry',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      bool shouldFail = true;

      final mockClient = MockClient((request) async {
        if (shouldFail) {
          return http.Response(
            jsonEncode({'message': 'Internal Server Error. Try later.'}),
            500,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response(
          jsonEncode([
            {
              'assignmentId': 701,
              'courseOfferingId': 10,
              'courseCode': 'MJ-302',
              'courseTitle': 'UI/UX Design',
              'title': 'Recovered Live Assignment',
              'description': 'Recovered description.',
              'deadline': '2026-10-25T18:00:00Z',
              'teacherName': 'Faculty',
              'status': 'PENDING',
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: CourseAssignmentsListScreen(
            courseOfferingId: '10',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            repository: repository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Error view displayed
      expect(find.byKey(const Key('assignments_error_view')), findsOneWidget);
      expect(find.text('Unable to Load Assignments'), findsOneWidget);
      expect(find.text('Internal Server Error. Try later.'), findsOneWidget);

      // Fix failure and tap retry
      shouldFail = false;
      await tester.tap(find.byKey(const Key('assignments_retry_button')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('assignments_error_view')), findsNothing);
      expect(find.text('Recovered Live Assignment'), findsOneWidget);
    });

    testWidgets(
        'AssignmentDetailScreen fetches authoritative detail on load using HttpAssignmentsRepository',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final initialSummary = AssignmentItem(
        id: '501',
        courseOfferingId: '10',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Initial Summary Title',
        description: 'Short summary description',
        deadline: DateTime.parse('2026-10-25T18:00:00Z'),
        teacherName: 'Mrs. Shubhangi Phade',
        referenceAttachmentName: 'Live_Rubric.pdf',
        referenceAttachmentSize: null, // Summary lacks file size
        isDemonstrationData: false,
      );

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, endsWith('/student/assignments/501'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final detailJson = {
          'assignmentId': 501,
          'courseOfferingId': 10,
          'courseCode': 'MJ-302',
          'courseTitle': 'UI/UX Design',
          'termName': 'Semester V',
          'programName': 'BCA',
          'semesterName': 'Semester V',
          'unitNumber': 3,
          'unitTitle': 'Unit 3: Wireframes',
          'title': 'Detailed Live Wireframe Assignment',
          'description': 'Full detailed instructions from Spring Boot backend.',
          'deadline': '2026-10-25T18:00:00Z',
          'maxScore': 20.0,
          'teacherName': 'Mrs. Shubhangi Phade',
          'hasReferenceFile': true,
          'referenceFileName': 'Live_Rubric.pdf',
          'referenceFileSizeBytes': 2097152, // 2.0 MB
          'referenceMimeType': 'application/pdf',
          'status': 'PENDING',
          'isLate': false,
          'canSubmitOrReplace': true,
        };

        return http.Response(
          jsonEncode(detailJson),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final repository = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: AssignmentDetailScreen(
            assignment: initialSummary,
            repository: repository,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verified detail was fetched and rendered
      expect(find.text('Detailed Live Wireframe Assignment'), findsOneWidget);
      expect(find.textContaining('Live_Rubric.pdf'), findsOneWidget);
      expect(find.textContaining('2.0 MB'), findsOneWidget);
    });

    testWidgets(
        'MyCoursesScreen passes live HttpAssignmentsRepository to CourseOverviewScreen and CourseAssignmentsListScreen',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final mockClient = MockClient((request) async {
        if (request.url.path.endsWith('/student/courses/10/assignments')) {
          return http.Response(
            jsonEncode([
              {
                'assignmentId': 888,
                'courseOfferingId': 10,
                'courseCode': 'MJ-302',
                'courseTitle': 'UI/UX Design',
                'title': 'Wireframe Sprint Task',
                'description': 'Sprint task description.',
                'deadline': '2026-10-25T18:00:00Z',
                'teacherName': 'Mrs. Shubhangi Phade',
                'status': 'PENDING',
              },
            ]),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('{}', 404);
      });

      final httpAssignmentsRepo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      const fakeEnrollment = CourseEnrollment(
        courseOfferingId: '10',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        termName: 'Semester V',
        primaryTeacher: 'Mrs. Shubhangi Phade',
        credits: 4,
        conductedLectures: 10,
      );

      final fakeCoursesRepo = _StaticCoursesRepository(
        enrollments: [fakeEnrollment],
        detail: const CourseDetail(
          enrollment: fakeEnrollment,
          syllabusOverview: 'Comprehensive UI/UX design syllabus',
          units: [],
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: MyCoursesScreen(
            studentId: 'student-test',
            repository: fakeCoursesRepo,
            assignmentsRepository: httpAssignmentsRepo,
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Tap the course card to open CourseOverviewScreen
      expect(find.text('UI/UX Design'), findsOneWidget);
      await tester.tap(find.text('UI/UX Design'));
      await tester.pumpAndSettle();

      // CourseOverviewScreen is opened
      expect(find.byType(CourseOverviewScreen), findsOneWidget);

      // Tap the Assignments chip in CourseOverviewScreen
      final assignmentsChip = find.byKey(const Key('course_resources_assignments_chip'));
      expect(assignmentsChip, findsOneWidget);
      await tester.tap(assignmentsChip);
      await tester.pumpAndSettle();

      // CourseAssignmentsListScreen is opened with live data loaded from HttpAssignmentsRepository
      expect(find.byType(CourseAssignmentsListScreen), findsOneWidget);
      expect(find.text('Wireframe Sprint Task'), findsOneWidget);
      expect(find.text('Demo Fixtures'), findsNothing);
    });

    testWidgets(
        'SubmissionConfirmationScreen submits initial assignment via HttpAssignmentsRepository and passes student note',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final pendingItem = AssignmentItem(
        id: '501',
        courseOfferingId: '10',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Figma Wireframe Sprint',
        description: 'Submit your interactive prototype.',
        deadline: DateTime.now().add(const Duration(days: 3)),
        teacherName: 'Mrs. Shubhangi Phade',
        isDemonstrationData: false,
      );

      final validFile = DemoPickableFile.sampleFiles.firstWhere((f) => f.name.endsWith('.pdf'));

      final mockClient = MockClient.streaming((request, bodyStream) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, endsWith('/student/assignments/501/submissions'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final multipart = request as http.MultipartRequest;
        expect(multipart.fields['studentNote'], equals('Completed sprint on time'));

        final responseJson = {
          'submissionId': 991,
          'assignmentId': 501,
          'fileName': validFile.name,
          'fileSizeBytes': validFile.sizeBytes,
          'mimeType': validFile.mimeType,
          'submittedAt': '2026-10-20T12:00:00Z',
          'version': 1,
          'studentNote': 'Completed sprint on time',
          'status': 'SUBMITTED',
        };

        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(responseJson))),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      AssignmentSubmissionItem? poppedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  final res = await Navigator.of(context).push<dynamic>(
                    MaterialPageRoute(
                      builder: (_) => SubmissionConfirmationScreen(
                        assignment: pendingItem,
                        selectedFile: validFile,
                        repository: repo,
                        studentId: 'student-test',
                      ),
                    ),
                  );
                  poppedResult = res as AssignmentSubmissionItem?;
                },
                child: const Text('Launch Screen'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Launch Screen'));
      await tester.pumpAndSettle();

      // Enter optional note
      final noteInput = find.byKey(const Key('confirmation_student_note_input'));
      expect(noteInput, findsOneWidget);
      await tester.enterText(noteInput, 'Completed sprint on time');
      await tester.pumpAndSettle();

      // Tap submit
      final submitButton = find.byKey(const Key('confirmation_submit_button'));
      expect(submitButton, findsOneWidget);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(poppedResult, isNotNull);
      expect(poppedResult!.id, equals('991'));
      expect(poppedResult!.version, equals(1));
      expect(poppedResult!.studentNote, equals('Completed sprint on time'));
      expect(poppedResult!.isDemonstrationData, isFalse);
    });

    testWidgets(
        'SubmissionConfirmationScreen replaces existing submission via HttpAssignmentsRepository (PUT)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final submittedItem = AssignmentItem(
        id: '501',
        courseOfferingId: '10',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        title: 'Figma Wireframe Sprint',
        description: 'Submit your interactive prototype.',
        deadline: DateTime.now().add(const Duration(days: 3)),
        teacherName: 'Mrs. Shubhangi Phade',
        submission: AssignmentSubmissionItem(
          id: '991',
          assignmentId: '501',
          studentProfileId: 'student-test',
          fileName: 'old_file.pdf',
          fileSizeBytes: 1024,
          mimeType: 'application/pdf',
          submittedAt: DateTime.now().subtract(const Duration(days: 1)),
          version: 1,
          isDemonstrationData: false,
        ),
        isDemonstrationData: false,
      );

      final validFile = DemoPickableFile.sampleFiles.firstWhere((f) => f.name.endsWith('.docx'));

      final mockClient = MockClient.streaming((request, bodyStream) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, endsWith('/student/assignments/501/submissions'));
        expect(request.headers['Authorization'], equals('Bearer $testToken'));

        final responseJson = {
          'submissionId': 991,
          'assignmentId': 501,
          'fileName': validFile.name,
          'fileSizeBytes': validFile.sizeBytes,
          'mimeType': validFile.mimeType,
          'submittedAt': '2026-10-20T12:30:00Z',
          'version': 2,
          'status': 'SUBMITTED',
        };

        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(responseJson))),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repo = HttpAssignmentsRepository(
        apiClient: ApiClient(client: mockClient),
        tokenStorage: tokenStorage,
      );

      AssignmentSubmissionItem? poppedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return ElevatedButton(
                onPressed: () async {
                  final res = await Navigator.of(context).push<dynamic>(
                    MaterialPageRoute(
                      builder: (_) => SubmissionConfirmationScreen(
                        assignment: submittedItem,
                        selectedFile: validFile,
                        repository: repo,
                        studentId: 'student-test',
                      ),
                    ),
                  );
                  poppedResult = res as AssignmentSubmissionItem?;
                },
                child: const Text('Launch Screen'),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Launch Screen'));
      await tester.pumpAndSettle();

      final submitButton = find.byKey(const Key('confirmation_submit_button'));
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(poppedResult, isNotNull);
      expect(poppedResult!.version, equals(2));
      expect(poppedResult!.isReplaced, equals(true));
      expect(poppedResult!.fileName, equals(validFile.name));
    });
  });
}

class _StaticCoursesRepository implements CoursesRepository {
  final List<CourseEnrollment> enrollments;
  final CourseDetail? detail;

  _StaticCoursesRepository({required this.enrollments, this.detail});

  @override
  Future<List<CourseEnrollment>> getEnrolledCourses({required String studentId}) async {
    return enrollments;
  }

  @override
  Future<CourseDetail?> getCourseDetails({required String courseOfferingId}) async {
    return detail;
  }
}
