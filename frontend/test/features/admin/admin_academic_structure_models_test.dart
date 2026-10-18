import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';

void main() {
  group('AdminAcademicYearModel tests', () {
    test('fromJson deserializes full backend JSON correctly', () {
      final json = {
        'id': 201,
        'name': '2026-2027',
        'startDate': '2026-07-01',
        'endDate': '2027-06-30',
        'isCurrent': true,
        'createdAt': '2026-01-15T10:00:00Z',
      };

      final model = AdminAcademicYearModel.fromJson(json);

      expect(model.id, equals(201));
      expect(model.name, equals('2026-2027'));
      expect(model.startDate, equals('2026-07-01'));
      expect(model.endDate, equals('2027-06-30'));
      expect(model.isCurrent, isTrue);
      expect(model.createdAt, isNotNull);
    });

    test('fromJson handles string id and default isCurrent', () {
      final json = {
        'id': '202',
        'name': '2027-2028',
        'startDate': '2027-07-01',
        'endDate': '2028-06-30',
      };

      final model = AdminAcademicYearModel.fromJson(json);

      expect(model.id, equals(202));
      expect(model.name, equals('2027-2028'));
      expect(model.isCurrent, isFalse);
      expect(model.createdAt, isNull);
    });

    test('toJson serializes correctly', () {
      final model = AdminAcademicYearModel(
        id: 201,
        name: '2026-2027',
        startDate: '2026-07-01',
        endDate: '2027-06-30',
        isCurrent: true,
        createdAt: DateTime.parse('2026-01-15T10:00:00Z'),
      );

      final json = model.toJson();

      expect(json['id'], equals(201));
      expect(json['name'], equals('2026-2027'));
      expect(json['startDate'], equals('2026-07-01'));
      expect(json['endDate'], equals('2027-06-30'));
      expect(json['isCurrent'], isTrue);
      expect(json['createdAt'], equals('2026-01-15T10:00:00.000Z'));
    });
  });

  group('CreateAcademicYearRequest tests', () {
    test('toJson trims name and serializes payload', () {
      const req = CreateAcademicYearRequest(
        name: '  2027-2028  ',
        startDate: '2027-07-01',
        endDate: '2028-06-30',
        isCurrent: true,
      );

      final json = req.toJson();

      expect(json['name'], equals('2027-2028'));
      expect(json['startDate'], equals('2027-07-01'));
      expect(json['endDate'], equals('2028-06-30'));
      expect(json['isCurrent'], isTrue);
    });
  });

  group('CreateAcademicTermRequest tests', () {
    test('toJson serializes payload correctly', () {
      const req = CreateAcademicTermRequest(
        programId: 10,
        academicYearId: 20,
        semesterNumber: 5,
        startDate: '2026-07-01',
        endDate: '2026-12-31',
        isActive: true,
      );

      final json = req.toJson();

      expect(json['programId'], equals(10));
      expect(json['academicYearId'], equals(20));
      expect(json['semesterNumber'], equals(5));
      expect(json['startDate'], equals('2026-07-01'));
      expect(json['endDate'], equals('2026-12-31'));
      expect(json['isActive'], isTrue);
    });
  });

  group('AdminProgramModel tests', () {
    test('fromJson deserializes full backend JSON correctly', () {
      final json = {
        'id': 101,
        'code': 'BCA',
        'name': 'Bachelor of Computer Applications',
        'degreeType': 'UNDERGRADUATE',
        'departmentId': 201,
        'departmentCode': 'IT',
        'departmentName': 'Department of Information Technology',
        'totalSemesters': 6,
        'createdAt': '2026-10-15T10:00:00Z',
      };

      final model = AdminProgramModel.fromJson(json);

      expect(model.id, equals(101));
      expect(model.code, equals('BCA'));
      expect(model.name, equals('Bachelor of Computer Applications'));
      expect(model.degreeType, equals('UNDERGRADUATE'));
      expect(model.departmentId, equals(201));
      expect(model.departmentCode, equals('IT'));
      expect(model.departmentName, equals('Department of Information Technology'));
      expect(model.totalSemesters, equals(6));
      expect(model.createdAt, isNotNull);
    });

    test('fromJson handles minimal / nullable fields and string numbers', () {
      final json = {
        'id': '102',
        'code': 'MCA',
        'name': 'Master of Computer Applications',
        'totalSemesters': '4',
      };

      final model = AdminProgramModel.fromJson(json);

      expect(model.id, equals(102));
      expect(model.code, equals('MCA'));
      expect(model.name, equals('Master of Computer Applications'));
      expect(model.degreeType, equals('UNDERGRADUATE'));
      expect(model.departmentId, isNull);
      expect(model.departmentCode, isNull);
      expect(model.departmentName, isNull);
      expect(model.totalSemesters, equals(4));
      expect(model.createdAt, isNull);
    });

    test('toJson serializes correctly', () {
      final model = AdminProgramModel(
        id: 101,
        code: 'BCA',
        name: 'Bachelor of Computer Applications',
        degreeType: 'UNDERGRADUATE',
        departmentId: 201,
        departmentCode: 'IT',
        departmentName: 'Department of Information Technology',
        totalSemesters: 6,
        createdAt: DateTime.parse('2026-10-15T10:00:00Z'),
      );

      final json = model.toJson();

      expect(json['id'], equals(101));
      expect(json['code'], equals('BCA'));
      expect(json['name'], equals('Bachelor of Computer Applications'));
      expect(json['degreeType'], equals('UNDERGRADUATE'));
      expect(json['departmentId'], equals(201));
      expect(json['departmentCode'], equals('IT'));
      expect(json['departmentName'], equals('Department of Information Technology'));
      expect(json['totalSemesters'], equals(6));
      expect(json['createdAt'], equals('2026-10-15T10:00:00.000Z'));
    });
  });

  group('AdminAcademicTermModel tests', () {
    test('fromJson deserializes full backend JSON correctly', () {
      final json = {
        'id': 301,
        'programId': 101,
        'programCode': 'BCA',
        'programName': 'Bachelor of Computer Applications',
        'academicYearId': 401,
        'academicYearName': '2026-2027',
        'isCurrentYear': true,
        'semesterId': 501,
        'semesterNumber': 5,
        'termType': 'ODD',
        'startDate': '2026-07-01',
        'endDate': '2026-12-15',
        'isActive': true,
        'createdAt': '2026-10-15T10:00:00Z',
      };

      final model = AdminAcademicTermModel.fromJson(json);

      expect(model.id, equals(301));
      expect(model.programId, equals(101));
      expect(model.programCode, equals('BCA'));
      expect(model.programName, equals('Bachelor of Computer Applications'));
      expect(model.academicYearId, equals(401));
      expect(model.academicYearName, equals('2026-2027'));
      expect(model.isCurrentYear, isTrue);
      expect(model.semesterId, equals(501));
      expect(model.semesterNumber, equals(5));
      expect(model.termType, equals('ODD'));
      expect(model.startDate, equals('2026-07-01'));
      expect(model.endDate, equals('2026-12-15'));
      expect(model.isActive, isTrue);
      expect(model.createdAt, isNotNull);
      expect(model.displayName, equals('BCA Sem 5 (ODD)'));
    });

    test('fromJson handles minimal / nullable fields and string numbers', () {
      final json = {
        'id': '302',
        'semesterNumber': '2',
        'isActive': false,
      };

      final model = AdminAcademicTermModel.fromJson(json);

      expect(model.id, equals(302));
      expect(model.programId, isNull);
      expect(model.semesterNumber, equals(2));
      expect(model.isCurrentYear, isFalse);
      expect(model.isActive, isFalse);
      expect(model.displayName, equals('Program Sem 2'));
    });

    test('toJson serializes correctly', () {
      final model = AdminAcademicTermModel(
        id: 301,
        programId: 101,
        programCode: 'BCA',
        programName: 'Bachelor of Computer Applications',
        academicYearId: 401,
        academicYearName: '2026-2027',
        isCurrentYear: true,
        semesterId: 501,
        semesterNumber: 5,
        termType: 'ODD',
        startDate: '2026-07-01',
        endDate: '2026-12-15',
        isActive: true,
      );

      final json = model.toJson();

      expect(json['id'], equals(301));
      expect(json['programCode'], equals('BCA'));
      expect(json['academicYearName'], equals('2026-2027'));
      expect(json['semesterNumber'], equals(5));
      expect(json['termType'], equals('ODD'));
      expect(json['isCurrentYear'], isTrue);
      expect(json['isActive'], isTrue);
    });
  });

  group('AdminCourseModel tests', () {
    test('fromJson deserializes full backend JSON correctly', () {
      final json = {
        'id': 601,
        'code': 'CS101',
        'name': 'Introduction to Computer Science',
        'departmentId': 201,
        'departmentCode': 'IT',
        'departmentName': 'Department of Information Technology',
        'programId': 101,
        'programCode': 'BCA',
        'programName': 'Bachelor of Computer Applications',
        'courseType': 'THEORY',
        'credits': 4,
        'createdAt': '2026-10-15T10:00:00Z',
      };

      final model = AdminCourseModel.fromJson(json);

      expect(model.id, equals(601));
      expect(model.code, equals('CS101'));
      expect(model.name, equals('Introduction to Computer Science'));
      expect(model.departmentId, equals(201));
      expect(model.departmentCode, equals('IT'));
      expect(model.departmentName, equals('Department of Information Technology'));
      expect(model.programId, equals(101));
      expect(model.programCode, equals('BCA'));
      expect(model.programName, equals('Bachelor of Computer Applications'));
      expect(model.courseType, equals('THEORY'));
      expect(model.credits, equals(4));
      expect(model.createdAt, isNotNull);
    });

    test('fromJson handles string credits and default courseType', () {
      final json = {
        'id': '602',
        'code': 'CS102L',
        'name': 'Data Structures Lab',
        'credits': '2',
      };

      final model = AdminCourseModel.fromJson(json);

      expect(model.id, equals(602));
      expect(model.code, equals('CS102L'));
      expect(model.name, equals('Data Structures Lab'));
      expect(model.courseType, equals('THEORY'));
      expect(model.credits, equals(2));
      expect(model.programCode, isNull);
    });

    test('toJson serializes correctly', () {
      final model = const AdminCourseModel(
        id: 601,
        code: 'CS101',
        name: 'Introduction to Computer Science',
        courseType: 'THEORY',
        credits: 4,
      );

      final json = model.toJson();

      expect(json['id'], equals(601));
      expect(json['code'], equals('CS101'));
      expect(json['name'], equals('Introduction to Computer Science'));
      expect(json['courseType'], equals('THEORY'));
      expect(json['credits'], equals(4));
    });
  });

  group('AdminDepartmentModel tests', () {
    test('fromJson and toJson work correctly', () {
      final json = {'id': 1, 'code': 'CA', 'name': 'Computer Applications'};
      final model = AdminDepartmentModel.fromJson(json);

      expect(model.id, equals(1));
      expect(model.code, equals('CA'));
      expect(model.name, equals('Computer Applications'));

      expect(model.toJson(), equals(json));
    });
  });

  group('CreateProgramRequest & UpdateProgramRequest tests', () {
    test('CreateProgramRequest trims and converts code to uppercase', () {
      const req = CreateProgramRequest(
        code: ' bca ',
        name: ' Bachelor of Computer Applications ',
        departmentId: 1,
        degreeType: ' undergraduate ',
        totalSemesters: 6,
      );

      final json = req.toJson();
      expect(json['code'], equals('BCA'));
      expect(json['name'], equals('Bachelor of Computer Applications'));
      expect(json['departmentId'], equals(1));
      expect(json['degreeType'], equals('UNDERGRADUATE'));
      expect(json['totalSemesters'], equals(6));
    });

    test('UpdateProgramRequest trims fields', () {
      const req = UpdateProgramRequest(
        name: ' MCA Honors ',
        departmentId: 2,
        degreeType: ' postgraduate ',
        totalSemesters: 4,
      );

      final json = req.toJson();
      expect(json['name'], equals('MCA Honors'));
      expect(json['departmentId'], equals(2));
      expect(json['degreeType'], equals('POSTGRADUATE'));
      expect(json['totalSemesters'], equals(4));
    });
  });

  group('CreateCourseRequest & UpdateCourseRequest tests', () {
    test('CreateCourseRequest serializes correctly', () {
      const req = CreateCourseRequest(
        code: ' bca-501 ',
        name: ' Java Programming ',
        departmentId: 1,
        programId: 10,
        courseType: ' theory ',
        credits: 4,
      );

      final json = req.toJson();
      expect(json['code'], equals('BCA-501'));
      expect(json['name'], equals('Java Programming'));
      expect(json['departmentId'], equals(1));
      expect(json['programId'], equals(10));
      expect(json['courseType'], equals('THEORY'));
      expect(json['credits'], equals(4));
    });

    test('UpdateCourseRequest serializes correctly', () {
      const req = UpdateCourseRequest(
        name: ' Advanced Java ',
        departmentId: 1,
        programId: 10,
        courseType: ' theory ',
        credits: 5,
      );

      final json = req.toJson();
      expect(json['name'], equals('Advanced Java'));
      expect(json['credits'], equals(5));
    });
  });

  group('AdminCourseOfferingModel & CreateCourseOfferingRequest tests', () {
    test('fromJson deserializes course offering correctly', () {
      final json = {
        'id': 70,
        'courseId': 50,
        'courseCode': 'BCA-501',
        'courseName': 'Java Programming',
        'courseType': 'THEORY',
        'credits': 4,
        'programId': 10,
        'programCode': 'BCA',
        'academicTermId': 40,
        'academicYearName': '2026-2027',
        'semesterNumber': 5,
        'termType': 'ODD',
        'isTermActive': true,
        'termStartDate': '2026-07-15',
        'termEndDate': '2026-12-15',
      };

      final model = AdminCourseOfferingModel.fromJson(json);

      expect(model.id, equals(70));
      expect(model.courseCode, equals('BCA-501'));
      expect(model.programCode, equals('BCA'));
      expect(model.semesterNumber, equals(5));
      expect(model.isTermActive, isTrue);
      expect(model.assignedTeachers, isEmpty);
    });

    test('fromJson deserializes assignedTeachers correctly', () {
      final json = {
        'id': 70,
        'courseId': 50,
        'courseCode': 'BCA-501',
        'courseName': 'Java Enterprise Application Development',
        'courseType': 'THEORY',
        'credits': 4,
        'academicTermId': 40,
        'assignedTeachers': [
          {
            'id': 10,
            'courseOfferingId': 70,
            'courseCode': 'BCA-501',
            'courseName': 'Java Enterprise Application Development',
            'teacherProfileId': 5,
            'teacherEmployeeId': 'FAC-001',
            'teacherFirstName': 'Alan',
            'teacherLastName': 'Turing',
            'teacherFullName': 'Dr. Alan Turing',
            'teacherEmail': 'alan.turing@campuslms.edu',
            'departmentCode': 'CS',
            'departmentName': 'Computer Science',
            'isPrimary': true,
            'assignedAt': '2026-07-10T10:00:00Z',
          },
        ],
      };

      final model = AdminCourseOfferingModel.fromJson(json);

      expect(model.assignedTeachers.length, equals(1));
      final teacher = model.assignedTeachers.first;
      expect(teacher.id, equals(10));
      expect(teacher.teacherProfileId, equals(5));
      expect(teacher.teacherEmployeeId, equals('FAC-001'));
      expect(teacher.teacherFullName, equals('Dr. Alan Turing'));
      expect(teacher.isPrimary, isTrue);
      expect(teacher.assignedAt, isNotNull);

      final serialized = model.toJson();
      expect(serialized['assignedTeachers'], isA<List>());
      expect((serialized['assignedTeachers'] as List).length, equals(1));
    });

    test('CreateCourseOfferingRequest serializes correctly', () {
      const req = CreateCourseOfferingRequest(
        courseId: 50,
        academicTermId: 40,
      );

      final json = req.toJson();
      expect(json['courseId'], equals(50));
      expect(json['academicTermId'], equals(40));
    });
  });

  group('Teacher Assignment Model tests', () {
    test('CourseTeacherModel fromJson and toJson round-trip', () {
      final json = {
        'id': 15,
        'courseOfferingId': 75,
        'courseCode': 'CS-101',
        'courseName': 'Algorithms',
        'teacherProfileId': 8,
        'teacherEmployeeId': 'EMP008',
        'teacherFirstName': 'Ada',
        'teacherLastName': 'Lovelace',
        'teacherFullName': 'Ada Lovelace',
        'teacherEmail': 'ada@campus.edu',
        'departmentCode': 'CS',
        'departmentName': 'Computer Science',
        'isPrimary': false,
        'assignedAt': '2026-08-01T09:00:00.000Z',
      };

      final model = CourseTeacherModel.fromJson(json);

      expect(model.id, equals(15));
      expect(model.courseOfferingId, equals(75));
      expect(model.teacherProfileId, equals(8));
      expect(model.teacherEmployeeId, equals('EMP008'));
      expect(model.teacherFullName, equals('Ada Lovelace'));
      expect(model.isPrimary, isFalse);

      final reserialized = model.toJson();
      expect(reserialized['id'], equals(15));
      expect(reserialized['courseOfferingId'], equals(75));
      expect(reserialized['teacherProfileId'], equals(8));
      expect(reserialized['isPrimary'], isFalse);
    });

    test('AssignTeacherRequest serializes correctly', () {
      const req = AssignTeacherRequest(
        teacherProfileId: 12,
        isPrimary: true,
      );

      final json = req.toJson();
      expect(json['teacherProfileId'], equals(12));
      expect(json['isPrimary'], isTrue);
    });

    test('ReplaceTeacherRequest serializes correctly', () {
      const req = ReplaceTeacherRequest(
        newTeacherProfileId: 18,
        isPrimary: true,
      );

      final json = req.toJson();
      expect(json['newTeacherProfileId'], equals(18));
      expect(json['isPrimary'], isTrue);
    });
  });

  group('Student Enrollment Model tests', () {
    test('AdminEnrollmentModel fromJson and toJson round-trip', () {
      final json = {
        'id': 1001,
        'courseOfferingId': 70,
        'courseCode': 'BCA-501',
        'courseName': 'Java Programming',
        'credits': 4,
        'studentProfileId': 50,
        'studentId': 'STU-2026-001',
        'studentFirstName': 'John',
        'studentLastName': 'Doe',
        'studentFullName': 'John Doe',
        'studentEmail': 'john.doe@campuslms.edu',
        'programCode': 'BCA',
        'semesterName': 'Semester 5',
        'status': 'ACTIVE',
        'enrolledAt': '2026-08-01T09:00:00.000Z',
      };

      final model = AdminEnrollmentModel.fromJson(json);

      expect(model.id, equals(1001));
      expect(model.courseOfferingId, equals(70));
      expect(model.courseCode, equals('BCA-501'));
      expect(model.courseName, equals('Java Programming'));
      expect(model.credits, equals(4));
      expect(model.studentProfileId, equals(50));
      expect(model.studentId, equals('STU-2026-001'));
      expect(model.studentFullName, equals('John Doe'));
      expect(model.studentEmail, equals('john.doe@campuslms.edu'));
      expect(model.programCode, equals('BCA'));
      expect(model.status, equals('ACTIVE'));
      expect(model.enrolledAt, isNotNull);

      final serialized = model.toJson();
      expect(serialized['id'], equals(1001));
      expect(serialized['courseOfferingId'], equals(70));
      expect(serialized['studentProfileId'], equals(50));
      expect(serialized['status'], equals('ACTIVE'));
      expect(serialized['enrolledAt'], equals('2026-08-01T09:00:00.000Z'));
    });

    test('AdminCourseOfferingModel deserializes enrolledCount', () {
      final json = {
        'id': 70,
        'courseId': 50,
        'courseCode': 'BCA-501',
        'courseName': 'Java Programming',
        'courseType': 'THEORY',
        'credits': 4,
        'academicTermId': 40,
        'enrolledCount': 12,
      };

      final model = AdminCourseOfferingModel.fromJson(json);
      expect(model.enrolledCount, equals(12));

      final serialized = model.toJson();
      expect(serialized['enrolledCount'], equals(12));
    });

    test('EnrollStudentRequest serializes correctly with offeringId', () {
      const req = EnrollStudentRequest(
        studentProfileId: 50,
        courseOfferingId: 70,
      );

      final json = req.toJson();
      expect(json['studentProfileId'], equals(50));
      expect(json['courseOfferingId'], equals(70));
    });

    test('EnrollStudentRequest serializes correctly without offeringId', () {
      const req = EnrollStudentRequest(studentProfileId: 50);

      final json = req.toJson();
      expect(json['studentProfileId'], equals(50));
      expect(json.containsKey('courseOfferingId'), isFalse);
    });
  });
}
