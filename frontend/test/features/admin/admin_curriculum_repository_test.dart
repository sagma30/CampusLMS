import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_curriculum_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpAdminCurriculumRepository Unit Tests', () {
    test('throws UnauthorizedException when token is missing', () async {
      final tokenStorage = InMemoryTokenStorage();
      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080',
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      final repo = HttpAdminCurriculumRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(() => repo.getCurricula(), throwsA(isA<UnauthorizedException>()));
    });

    test('getCurricula sends GET /api/curriculum with filters and auth header', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/curriculum'));
        expect(request.url.queryParameters['courseId'], equals('10'));
        expect(request.url.queryParameters['status'], equals('PUBLISHED'));
        expect(request.headers['Authorization'], equals('Bearer admin-jwt-token'));

        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'courseId': 10,
              'courseCode': 'BCA-501',
              'courseName': 'Core Java',
              'schemeVersion': '2024-CBCS',
              'revisionNumber': 1,
              'title': 'Core Java Official Syllabus',
              'status': 'PUBLISHED',
              'unitCount': 5,
              'topicCount': 20,
            }
          ]),
          200,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repo.getCurricula(courseId: 10, status: 'PUBLISHED');
      expect(result.length, equals(1));
      expect(result.first.courseCode, equals('BCA-501'));
      expect(result.first.isPublished, isTrue);
    });

    test('getCurriculumDetails sends GET /api/curriculum/{id}', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/curriculum/1'));

        return http.Response(
          jsonEncode({
            'id': 1,
            'courseId': 10,
            'courseCode': 'BCA-501',
            'courseName': 'Core Java',
            'semesterId': 5,
            'schemeVersion': '2024-CBCS',
            'revisionNumber': 1,
            'title': 'Core Java Official Syllabus',
            'status': 'DRAFT',
            'syllabusOverview': 'Detailed overview of core Java concepts.',
            'units': [
              {
                'id': 10,
                'unitNumber': 1,
                'title': 'Unit 1: Introduction',
                'plannedLectures': 8,
                'displayOrder': 1,
                'topics': [],
              }
            ],
          }),
          200,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final detail = await repo.getCurriculumDetails(1);
      expect(detail.id, equals(1));
      expect(detail.units.length, equals(1));
      expect(detail.units.first.title, equals('Unit 1: Introduction'));
    });

    test('createCurriculum sends POST /api/curriculum with payload', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/curriculum'));
        final body = jsonDecode(request.body);
        expect(body['courseId'], equals(10));
        expect(body['schemeVersion'], equals('2024-CBCS'));
        expect(body['title'], equals('New Draft Curriculum'));

        return http.Response(
          jsonEncode({
            'id': 2,
            'courseId': 10,
            'courseCode': 'BCA-501',
            'courseName': 'Core Java',
            'semesterId': 5,
            'schemeVersion': '2024-CBCS',
            'revisionNumber': 1,
            'title': 'New Draft Curriculum',
            'status': 'DRAFT',
            'units': [],
          }),
          201,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final created = await repo.createCurriculum(
        const CreateCurriculumRequest(
          courseId: 10,
          semesterId: 5,
          schemeVersion: '2024-CBCS',
          title: 'New Draft Curriculum',
          syllabusOverview: 'Test overview',
        ),
      );

      expect(created.id, equals(2));
      expect(created.status, equals('DRAFT'));
    });

    test('publishCurriculum sends POST /api/curriculum/{id}/publish', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/curriculum/1/publish'));

        return http.Response(
          jsonEncode({
            'id': 1,
            'courseId': 10,
            'courseCode': 'BCA-501',
            'courseName': 'Core Java',
            'semesterId': 5,
            'schemeVersion': '2024-CBCS',
            'revisionNumber': 1,
            'title': 'Published Java Syllabus',
            'status': 'PUBLISHED',
            'units': [],
          }),
          200,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final published = await repo.publishCurriculum(1);
      expect(published.status, equals('PUBLISHED'));
    });

    test('createCurriculumRevision sends POST /api/curriculum/{id}/revision', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/curriculum/1/revisions'));

        return http.Response(
          jsonEncode({
            'id': 3,
            'courseId': 10,
            'courseCode': 'BCA-501',
            'courseName': 'Core Java',
            'semesterId': 5,
            'schemeVersion': '2024-CBCS',
            'revisionNumber': 2,
            'title': 'Core Java Rev 2',
            'status': 'DRAFT',
            'units': [],
          }),
          201,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final revision = await repo.createCurriculumRevision(1);
      expect(revision.id, equals(3));
      expect(revision.revisionNumber, equals(2));
      expect(revision.status, equals('DRAFT'));
    });

    test('addCurriculumUnit sends POST /api/curriculum/{curriculumId}/units', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/curriculum/1/units'));
        final body = jsonDecode(request.body);
        expect(body['title'], equals('Unit 2'));
        expect(body['plannedLectures'], equals(12));

        return http.Response(
          jsonEncode({
            'id': 20,
            'unitNumber': 2,
            'title': 'Unit 2',
            'plannedLectures': 12,
            'displayOrder': 2,
            'topics': [],
          }),
          201,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final unit = await repo.addCurriculumUnit(
        curriculumId: 1,
        request: const CreateCurriculumUnitRequest(
          unitNumber: 2,
          title: 'Unit 2',
          plannedLectures: 12,
          sequenceOrder: 2,
        ),
      );

      expect(unit.id, equals(20));
      expect(unit.title, equals('Unit 2'));
      expect(unit.plannedLectures, equals(12));
    });

    test('addCurriculumTopic sends POST /api/curriculum/{curriculumId}/units/{unitId}/topics', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/curriculum/1/units/20/topics'));
        final body = jsonDecode(request.body);
        expect(body['topicCode'], equals('T201'));
        expect(body['subtopics'], equals('Sub A, Sub B'));

        return http.Response(
          jsonEncode({
            'id': 201,
            'unitId': 20,
            'topicCode': 'T201',
            'title': 'Topic 201',
            'subtopics': 'Sub A, Sub B',
            'sequenceOrder': 1,
          }),
          201,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final topic = await repo.addCurriculumTopic(
        curriculumId: 1,
        unitId: 20,
        request: const CreateCurriculumTopicRequest(
          topicCode: 'T201',
          title: 'Topic 201',
          subtopics: 'Sub A, Sub B',
          sequenceOrder: 1,
        ),
      );

      expect(topic.id, equals(201));
      expect(topic.topicCode, equals('T201'));
    });

    test('bindCurriculumToOffering sends PUT /api/curriculum/offerings/{offeringId}/bind', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('admin-jwt-token');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, equals('/api/curriculum/offerings/5/bind'));
        final body = jsonDecode(request.body);
        expect(body['curriculumId'], equals(1));

        return http.Response(
          jsonEncode({
            'id': 5,
            'courseId': 10,
            'courseCode': 'BCA-501',
            'courseName': 'Core Java',
            'termId': 5,
            'termName': 'Term 5',
            'curriculumId': 1,
            'curriculumTitle': 'Core Java Official Syllabus',
          }),
          200,
        );
      });

      final repo = HttpAdminCurriculumRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final offering = await repo.bindCurriculumToOffering(
        offeringId: 5,
        curriculumId: 1,
      );

      expect(offering.id, equals(5));
      expect(offering.curriculumId, equals(1));
      expect(offering.curriculumTitle, equals('Core Java Official Syllabus'));
    });
  });
}
