import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/network/api_client.dart';
import 'package:frontend/src/core/network/api_exceptions.dart';
import 'package:frontend/src/core/security/token_storage.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/repositories/admin_academic_structure_repository.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('HttpAdminAcademicStructureRepository Unit Tests', () {
    test('getPrograms throws UnauthorizedException when token is missing', () async {
      final tokenStorage = InMemoryTokenStorage();
      final apiClient = ApiClient(
        baseUrl: 'http://localhost:8080',
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      final repository = HttpAdminAcademicStructureRepository(
        apiClient: apiClient,
        tokenStorage: tokenStorage,
      );

      expect(
        () => repository.getPrograms(),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('getPrograms calls GET /api/admin/academic-structure/programs and returns list', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/programs'));
        expect(request.headers['Authorization'], equals('Bearer valid-admin-jwt'));
        expect(request.headers['Accept'], equals('application/json'));

        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'code': 'BCA',
              'name': 'Bachelor of Computer Applications',
              'degreeType': 'UNDERGRADUATE',
              'departmentCode': 'IT',
              'departmentName': 'Department of Information Technology',
              'totalSemesters': 6,
            },
            {
              'id': 2,
              'code': 'MCA',
              'name': 'Master of Computer Applications',
              'degreeType': 'POSTGRADUATE',
              'totalSemesters': 4,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final programs = await repository.getPrograms();

      expect(programs.length, equals(2));
      expect(programs[0].code, equals('BCA'));
      expect(programs[0].name, equals('Bachelor of Computer Applications'));
      expect(programs[1].code, equals('MCA'));
      expect(programs[1].degreeType, equals('POSTGRADUATE'));
    });

    test('getAcademicYears calls GET /api/admin/academic-structure/academic-years and returns list', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/academic-years'));

        return http.Response(
          jsonEncode([
            {
              'id': 100,
              'name': '2026-2027',
              'startDate': '2026-07-01',
              'endDate': '2027-06-30',
              'isCurrent': true,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final years = await repository.getAcademicYears();

      expect(years.length, equals(1));
      expect(years[0].name, equals('2026-2027'));
      expect(years[0].isCurrent, isTrue);
    });

    test('createAcademicYear calls POST /api/admin/academic-structure/academic-years', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/academic-years'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['name'], equals('2027-2028'));
        expect(body['isCurrent'], isFalse);

        return http.Response(
          jsonEncode({
            'id': 101,
            'name': '2027-2028',
            'startDate': '2027-07-01',
            'endDate': '2028-06-30',
            'isCurrent': false,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      const req = CreateAcademicYearRequest(
        name: '2027-2028',
        startDate: '2027-07-01',
        endDate: '2028-06-30',
        isCurrent: false,
      );
      final created = await repository.createAcademicYear(req);

      expect(created.id, equals(101));
      expect(created.name, equals('2027-2028'));
    });

    test('setCurrentAcademicYear calls PUT /api/admin/academic-structure/academic-years/{id}/current', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, equals('/api/admin/academic-structure/academic-years/101/current'));

        return http.Response(
          jsonEncode({
            'id': 101,
            'name': '2027-2028',
            'startDate': '2027-07-01',
            'endDate': '2028-06-30',
            'isCurrent': true,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final updated = await repository.setCurrentAcademicYear(101);

      expect(updated.id, equals(101));
      expect(updated.isCurrent, isTrue);
    });

    test('createAcademicTerm calls POST /api/admin/academic-structure/terms', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/terms'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['programId'], equals(1));
        expect(body['semesterNumber'], equals(3));

        return http.Response(
          jsonEncode({
            'id': 50,
            'programId': 1,
            'programCode': 'BCA',
            'academicYearName': '2026-2027',
            'semesterNumber': 3,
            'termType': 'ODD',
            'startDate': '2026-07-01',
            'endDate': '2026-12-15',
            'isActive': true,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      const req = CreateAcademicTermRequest(
        programId: 1,
        academicYearId: 100,
        semesterNumber: 3,
        startDate: '2026-07-01',
        endDate: '2026-12-15',
        isActive: true,
      );
      final term = await repository.createAcademicTerm(req);

      expect(term.id, equals(50));
      expect(term.programCode, equals('BCA'));
      expect(term.semesterNumber, equals(3));
    });

    test('updateTermStatus calls PUT /api/admin/academic-structure/terms/{id}/status', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, equals('/api/admin/academic-structure/terms/50/status'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['isActive'], isFalse);

        return http.Response(
          jsonEncode({
            'id': 50,
            'programCode': 'BCA',
            'semesterNumber': 3,
            'isActive': false,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final term = await repository.updateTermStatus(termId: 50, isActive: false);

      expect(term.id, equals(50));
      expect(term.isActive, isFalse);
    });

    test('getAcademicTerms calls GET /api/admin/academic-structure/terms and returns list', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/terms'));
        expect(request.headers['Authorization'], equals('Bearer valid-admin-jwt'));

        return http.Response(
          jsonEncode([
            {
              'id': 10,
              'programCode': 'BCA',
              'programName': 'Bachelor of Computer Applications',
              'academicYearName': '2026-2027',
              'isCurrentYear': true,
              'semesterNumber': 5,
              'termType': 'ODD',
              'startDate': '2026-07-01',
              'endDate': '2026-12-15',
              'isActive': true,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final terms = await repository.getAcademicTerms();

      expect(terms.length, equals(1));
      expect(terms[0].id, equals(10));
      expect(terms[0].programCode, equals('BCA'));
      expect(terms[0].semesterNumber, equals(5));
      expect(terms[0].termType, equals('ODD'));
      expect(terms[0].isCurrentYear, isTrue);
    });

    test('getCourses calls GET /api/admin/academic-structure/courses and returns list', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/courses'));
        expect(request.headers['Authorization'], equals('Bearer valid-admin-jwt'));

        return http.Response(
          jsonEncode([
            {
              'id': 20,
              'code': 'BCA-101',
              'name': 'Programming in C',
              'departmentCode': 'IT',
              'departmentName': 'Department of Information Technology',
              'programCode': 'BCA',
              'programName': 'Bachelor of Computer Applications',
              'courseType': 'THEORY',
              'credits': 4,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final courses = await repository.getCourses();

      expect(courses.length, equals(1));
      expect(courses[0].code, equals('BCA-101'));
      expect(courses[0].name, equals('Programming in C'));
      expect(courses[0].credits, equals(4));
    });

    test('createProgram calls POST /api/admin/academic-structure/programs', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/programs'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['code'], equals('BBA'));

        return http.Response(
          jsonEncode({
            'id': 15,
            'code': 'BBA',
            'name': 'Bachelor of Business Administration',
            'degreeType': 'UNDERGRADUATE',
            'totalSemesters': 6,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final program = await repository.createProgram(const CreateProgramRequest(
        code: 'BBA',
        name: 'Bachelor of Business Administration',
        departmentId: 1,
        degreeType: 'UNDERGRADUATE',
        totalSemesters: 6,
      ));

      expect(program.id, equals(15));
      expect(program.code, equals('BBA'));
    });

    test('createCourse calls POST /api/admin/academic-structure/courses', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/courses'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['code'], equals('BCA-502'));

        return http.Response(
          jsonEncode({
            'id': 55,
            'code': 'BCA-502',
            'name': 'Web Development',
            'courseType': 'PRACTICAL',
            'credits': 3,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final course = await repository.createCourse(const CreateCourseRequest(
        code: 'BCA-502',
        name: 'Web Development',
        departmentId: 1,
        programId: 10,
        courseType: 'PRACTICAL',
        credits: 3,
      ));

      expect(course.id, equals(55));
      expect(course.code, equals('BCA-502'));
    });

    test('createCourseOffering calls POST /api/admin/academic-structure/offerings', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['courseId'], equals(50));
        expect(body['academicTermId'], equals(40));

        return http.Response(
          jsonEncode({
            'id': 70,
            'courseId': 50,
            'courseCode': 'BCA-501',
            'courseName': 'Java Programming',
            'courseType': 'THEORY',
            'credits': 4,
            'academicTermId': 40,
            'isTermActive': true,
          }),
          201,
          headers: {'content-type': 'application/json'},
        );
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final offering = await repository.createCourseOffering(const CreateCourseOfferingRequest(
        courseId: 50,
        academicTermId: 40,
      ));

      expect(offering.id, equals(70));
      expect(offering.courseCode, equals('BCA-501'));
      expect(offering.isTermActive, isTrue);
    });

    test('getOfferingTeachers calls GET /api/admin/academic-structure/offerings/{id}/teachers', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/teachers'));
        expect(request.headers['Authorization'], equals('Bearer valid-admin-jwt'));

        final responseJson = [
          {
            'id': 10,
            'courseOfferingId': 70,
            'courseCode': 'BCA-501',
            'courseName': 'Java Enterprise',
            'teacherProfileId': 5,
            'teacherEmployeeId': 'FAC-001',
            'teacherFullName': 'Dr. Alan Turing',
            'isPrimary': true,
          }
        ];
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final list = await repository.getOfferingTeachers(70);
      expect(list.length, equals(1));
      expect(list.first.teacherProfileId, equals(5));
      expect(list.first.isPrimary, isTrue);
    });

    test('assignTeacherToOffering calls POST /api/admin/academic-structure/offerings/{id}/teachers', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/teachers'));
        final body = jsonDecode(request.body);
        expect(body['teacherProfileId'], equals(8));
        expect(body['isPrimary'], isTrue);

        final responseJson = {
          'id': 11,
          'courseOfferingId': 70,
          'courseCode': 'BCA-501',
          'courseName': 'Java Enterprise',
          'teacherProfileId': 8,
          'teacherEmployeeId': 'FAC-008',
          'teacherFullName': 'Dr. Ada Lovelace',
          'isPrimary': true,
        };
        return http.Response(jsonEncode(responseJson), 201, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repository.assignTeacherToOffering(
        offeringId: 70,
        request: const AssignTeacherRequest(teacherProfileId: 8, isPrimary: true),
      );

      expect(result.id, equals(11));
      expect(result.teacherProfileId, equals(8));
      expect(result.isPrimary, isTrue);
    });

    test('replaceTeacherInOffering calls PUT /api/admin/academic-structure/offerings/{id}/teachers/{tId}/replace', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PUT'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/teachers/5/replace'));
        final body = jsonDecode(request.body);
        expect(body['newTeacherProfileId'], equals(9));
        expect(body['isPrimary'], isTrue);

        final responseJson = {
          'id': 12,
          'courseOfferingId': 70,
          'courseCode': 'BCA-501',
          'teacherProfileId': 9,
          'teacherFullName': 'Grace Hopper',
          'isPrimary': true,
        };
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repository.replaceTeacherInOffering(
        offeringId: 70,
        teacherProfileId: 5,
        request: const ReplaceTeacherRequest(newTeacherProfileId: 9, isPrimary: true),
      );

      expect(result.id, equals(12));
      expect(result.teacherProfileId, equals(9));
    });

    test('updateTeacherPrimaryStatus calls PATCH /api/admin/academic-structure/offerings/{id}/teachers/{tId}', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('PATCH'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/teachers/5'));
        final body = jsonDecode(request.body);
        expect(body['isPrimary'], isTrue);

        final responseJson = {
          'id': 10,
          'courseOfferingId': 70,
          'teacherProfileId': 5,
          'isPrimary': true,
        };
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repository.updateTeacherPrimaryStatus(
        offeringId: 70,
        teacherProfileId: 5,
        isPrimary: true,
      );

      expect(result.isPrimary, isTrue);
    });

    test('removeTeacherFromOffering calls DELETE /api/admin/academic-structure/offerings/{id}/teachers/{tId}', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/teachers/5'));
        return http.Response('', 204);
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      await repository.removeTeacherFromOffering(offeringId: 70, teacherProfileId: 5);
    });

    test('getTeacherOfferings calls GET /api/admin/academic-structure/teachers/{tId}/offerings', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/teachers/5/offerings'));

        final responseJson = [
          {
            'id': 10,
            'courseOfferingId': 70,
            'courseCode': 'BCA-501',
            'courseName': 'Java Enterprise',
            'teacherProfileId': 5,
            'isPrimary': true,
          }
        ];
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final list = await repository.getTeacherOfferings(5);
      expect(list.length, equals(1));
      expect(list.first.courseOfferingId, equals(70));
    });
  });

  group('HttpAdminAcademicStructureRepository Student Enrollment Tests', () {
    test('getOfferingEnrollments calls GET /api/admin/academic-structure/offerings/{offeringId}/enrollments', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/enrollments'));

        final responseJson = [
          {
            'id': 1001,
            'courseOfferingId': 70,
            'courseCode': 'BCA-501',
            'courseName': 'Java Programming',
            'studentProfileId': 50,
            'studentId': 'STU-001',
            'studentFullName': 'Alice Smith',
            'studentEmail': 'alice@campus.edu',
            'status': 'ACTIVE',
          }
        ];
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final list = await repository.getOfferingEnrollments(70);
      expect(list.length, equals(1));
      expect(list.first.studentId, equals('STU-001'));
      expect(list.first.status, equals('ACTIVE'));
    });

    test('enrollStudentInOffering calls POST /api/admin/academic-structure/offerings/{offeringId}/enrollments', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/enrollments'));
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['studentProfileId'], equals(50));

        final responseJson = {
          'id': 1002,
          'courseOfferingId': 70,
          'studentProfileId': 50,
          'studentFullName': 'Bob Brown',
          'status': 'ACTIVE',
        };
        return http.Response(jsonEncode(responseJson), 201, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final created = await repository.enrollStudentInOffering(
        offeringId: 70,
        request: const EnrollStudentRequest(studentProfileId: 50),
      );
      expect(created.id, equals(1002));
      expect(created.studentFullName, equals('Bob Brown'));
    });

    test('removeEnrollmentFromOffering calls DELETE /api/admin/academic-structure/offerings/{offeringId}/enrollments/{studentProfileId}', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        expect(request.url.path, equals('/api/admin/academic-structure/offerings/70/enrollments/50'));
        return http.Response('', 204);
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      await repository.removeEnrollmentFromOffering(offeringId: 70, studentProfileId: 50);
    });

    test('getStudentEnrollments calls GET /api/admin/academic-structure/students/{sId}/enrollments', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/students/50/enrollments'));

        final responseJson = [
          {
            'id': 1001,
            'courseOfferingId': 70,
            'courseCode': 'BCA-501',
            'courseName': 'Java Programming',
            'studentProfileId': 50,
            'status': 'ACTIVE',
          }
        ];
        return http.Response(jsonEncode(responseJson), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final list = await repository.getStudentEnrollments(50);
      expect(list.length, equals(1));
      expect(list.first.courseCode, equals('BCA-501'));
    });

    test('getEnrollments calls GET /api/admin/academic-structure/enrollments with query params', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('GET'));
        expect(request.url.path, equals('/api/admin/academic-structure/enrollments'));
        expect(request.url.queryParameters['offeringId'], equals('70'));
        expect(request.url.queryParameters['studentProfileId'], equals('50'));

        return http.Response(jsonEncode([]), 200, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final list = await repository.getEnrollments(offeringId: 70, studentProfileId: 50);
      expect(list, isEmpty);
    });

    test('enrollStudent general POST calls /api/admin/academic-structure/enrollments', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('POST'));
        expect(request.url.path, equals('/api/admin/academic-structure/enrollments'));

        final responseJson = {
          'id': 1003,
          'courseOfferingId': 70,
          'studentProfileId': 50,
          'status': 'ACTIVE',
        };
        return http.Response(jsonEncode(responseJson), 201, headers: {'content-type': 'application/json'});
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      final result = await repository.enrollStudent(
        const EnrollStudentRequest(studentProfileId: 50, courseOfferingId: 70),
      );
      expect(result.id, equals(1003));
    });

    test('removeEnrollmentById calls DELETE /api/admin/academic-structure/enrollments/{id}', () async {
      final tokenStorage = InMemoryTokenStorage();
      await tokenStorage.saveToken('valid-admin-jwt');

      final mockClient = MockClient((request) async {
        expect(request.method, equals('DELETE'));
        expect(request.url.path, equals('/api/admin/academic-structure/enrollments/1003'));
        return http.Response('', 204);
      });

      final repository = HttpAdminAcademicStructureRepository(
        apiClient: ApiClient(baseUrl: 'http://localhost:8080', client: mockClient),
        tokenStorage: tokenStorage,
      );

      await repository.removeEnrollmentById(1003);
    });
  });
}
