import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/admin/models/admin_academic_structure_models.dart';
import 'package:frontend/src/features/admin/models/admin_curriculum_models.dart';

void main() {
  group('AdminCurriculumSummaryModel', () {
    test('fromJson deserializes complete published curriculum', () {
      final json = {
        'id': 1,
        'courseId': 10,
        'courseCode': 'BCA-501',
        'courseName': 'Core Java & Advanced Programming',
        'departmentId': 2,
        'departmentCode': 'CA',
        'semesterId': 5,
        'semesterNumber': 5,
        'schemeVersion': '2024-CBCS',
        'revisionNumber': 1,
        'title': 'BCA 5th Semester Core Java Official Syllabus',
        'status': 'PUBLISHED',
        'totalPlannedLectures': 45,
        'unitCount': 5,
        'topicCount': 22,
        'publishedAt': '2026-10-15T10:00:00Z',
        'publishedByName': 'Dr. Alan Turing',
      };

      final model = AdminCurriculumSummaryModel.fromJson(json);

      expect(model.id, equals(1));
      expect(model.courseId, equals(10));
      expect(model.courseCode, equals('BCA-501'));
      expect(model.courseName, equals('Core Java & Advanced Programming'));
      expect(model.departmentId, equals(2));
      expect(model.departmentCode, equals('CA'));
      expect(model.semesterId, equals(5));
      expect(model.semesterNumber, equals(5));
      expect(model.schemeVersion, equals('2024-CBCS'));
      expect(model.revisionNumber, equals(1));
      expect(model.title, equals('BCA 5th Semester Core Java Official Syllabus'));
      expect(model.status, equals('PUBLISHED'));
      expect(model.isPublished, isTrue);
      expect(model.isDraft, isFalse);
      expect(model.isArchived, isFalse);
      expect(model.totalPlannedLectures, equals(45));
      expect(model.unitCount, equals(5));
      expect(model.topicCount, equals(22));
      expect(model.publishedAt, isNotNull);
      expect(model.publishedByName, equals('Dr. Alan Turing'));
    });

    test('toJson serializes correctly', () {
      final model = AdminCurriculumSummaryModel(
        id: 2,
        courseId: 10,
        courseCode: 'BCA-501',
        courseName: 'Core Java',
        schemeVersion: '2024-CBCS',
        revisionNumber: 2,
        title: 'BCA 5th Semester Core Java Rev 2',
        status: 'DRAFT',
      );

      final json = model.toJson();
      expect(json['id'], equals(2));
      expect(json['status'], equals('DRAFT'));
      expect(model.isDraft, isTrue);
      expect(model.isPublished, isFalse);
    });
  });

  group('AdminCurriculumTopicModel', () {
    test('fromJson and toJson', () {
      final json = {
        'id': 101,
        'unitId': 10,
        'topicCode': 'U1-T01',
        'title': 'JVM Architecture & Memory Model',
        'subtopics': 'Class loader, Heap & Stack, Garbage Collector',
        'sequenceOrder': 1,
      };

      final topic = AdminCurriculumTopicModel.fromJson(json);

      expect(topic.id, equals(101));
      expect(topic.unitId, equals(10));
      expect(topic.topicCode, equals('U1-T01'));
      expect(topic.title, equals('JVM Architecture & Memory Model'));
      expect(topic.subtopics, contains('Heap & Stack'));
      expect(topic.sequenceOrder, equals(1));

      final serialized = topic.toJson();
      expect(serialized['topicCode'], equals('U1-T01'));
      expect(serialized['subtopics'], contains('Heap & Stack'));
    });
  });

  group('AdminCurriculumUnitModel', () {
    test('fromJson parses nested topics', () {
      final json = {
        'id': 10,
        'curriculumId': 1,
        'unitNumber': 1,
        'title': 'Unit I: Core Java OOPs & JVM Internals',
        'plannedLectures': 10,
        'sequenceOrder': 1,
        'topics': [
          {
            'id': 101,
            'unitId': 10,
            'topicCode': 'U1-T01',
            'title': 'JVM Architecture',
            'subtopics': 'Memory Management',
            'sequenceOrder': 1,
          },
          {
            'id': 102,
            'unitId': 10,
            'topicCode': 'U1-T02',
            'title': 'Encapsulation & Inheritance',
            'subtopics': 'OOP Pillars',
            'sequenceOrder': 2,
          },
        ],
      };

      final unit = AdminCurriculumUnitModel.fromJson(json);

      expect(unit.id, equals(10));
      expect(unit.curriculumId, equals(1));
      expect(unit.unitNumber, equals(1));
      expect(unit.title, equals('Unit I: Core Java OOPs & JVM Internals'));
      expect(unit.plannedLectures, equals(10));
      expect(unit.topics.length, equals(2));
      expect(unit.topics.first.title, equals('JVM Architecture'));
    });
  });

  group('AdminCurriculumDetailModel & Validation', () {
    test('isValidForPublish returns false when empty units or invalid fields', () {
      final detail = AdminCurriculumDetailModel(
        id: 1,
        courseId: 10,
        courseCode: 'BCA-501',
        courseName: 'Core Java',
        semesterId: 5,
        schemeVersion: '2024-CBCS',
        revisionNumber: 1,
        title: '', // empty title
        status: 'DRAFT',
        syllabusOverview: '', // empty overview
        units: [], // no units
      );

      final errors = detail.validationErrors;
      expect(errors, isNotEmpty);
      expect(errors, contains('Curriculum title cannot be blank.'));
      expect(errors, contains('Syllabus overview cannot be blank.'));
      expect(errors, contains('Curriculum must contain at least one unit before publication.'));
      expect(detail.isValidForPublish, isFalse);
    });

    test('isValidForPublish detects missing topics and invalid planned lectures', () {
      final detail = AdminCurriculumDetailModel(
        id: 1,
        courseId: 10,
        courseCode: 'BCA-501',
        courseName: 'Core Java',
        semesterId: 5,
        schemeVersion: '2024-CBCS',
        revisionNumber: 1,
        title: 'BCA-501 Syllabus',
        status: 'DRAFT',
        syllabusOverview: 'Comprehensive overview',
        units: [
          const AdminCurriculumUnitModel(
            id: 1,
            curriculumId: 1,
            unitNumber: 1,
            title: 'Unit 1',
            plannedLectures: 0, // <= 0
            sequenceOrder: 1,
            topics: [], // no topics
          ),
        ],
      );

      final errors = detail.validationErrors;
      expect(errors, contains('Unit 1 planned lectures must be greater than 0 if defined.'));
      expect(errors, contains("Unit 1 ('Unit 1') must contain at least one topic."));
      expect(detail.isValidForPublish, isFalse);
    });

    test('isValidForPublish returns true when curriculum is fully populated', () {
      final detail = AdminCurriculumDetailModel(
        id: 1,
        courseId: 10,
        courseCode: 'BCA-501',
        courseName: 'Core Java',
        semesterId: 5,
        schemeVersion: '2024-CBCS',
        revisionNumber: 1,
        title: 'BCA-501 Official Syllabus',
        status: 'DRAFT',
        syllabusOverview: 'Complete Core Java curriculum overview covering concepts.',
        units: [
          const AdminCurriculumUnitModel(
            id: 1,
            curriculumId: 1,
            unitNumber: 1,
            title: 'Unit I: OOP Fundamentals',
            plannedLectures: 10,
            sequenceOrder: 1,
            topics: [
              AdminCurriculumTopicModel(
                id: 101,
                unitId: 1,
                topicCode: 'T01',
                title: 'OOP Concepts',
                subtopics: 'Classes, Objects',
                sequenceOrder: 1,
              ),
            ],
          ),
        ],
      );

      expect(detail.validationErrors, isEmpty);
      expect(detail.isValidForPublish, isTrue);
    });
  });

  group('DTO Requests', () {
    test('CreateCurriculumRequest toJson', () {
      const req = CreateCurriculumRequest(
        courseId: 10,
        semesterId: 5,
        schemeVersion: '2024-CBCS',
        title: 'BCA Java Syllabus',
        syllabusOverview: 'Overview text',
      );

      final json = req.toJson();
      expect(json['courseId'], equals(10));
      expect(json['semesterId'], equals(5));
      expect(json['schemeVersion'], equals('2024-CBCS'));
      expect(json['title'], equals('BCA Java Syllabus'));
      expect(json['syllabusOverview'], equals('Overview text'));
    });

    test('CreateCurriculumUnitRequest & CreateCurriculumTopicRequest toJson', () {
      const unitReq = CreateCurriculumUnitRequest(
        unitNumber: 1,
        title: 'Unit 1',
        plannedLectures: 8,
        sequenceOrder: 1,
      );
      expect(unitReq.toJson()['plannedLectures'], equals(8));

      const topicReq = CreateCurriculumTopicRequest(
        topicCode: 'T101',
        title: 'Topic 1',
        subtopics: 'Sub 1, Sub 2',
        sequenceOrder: 1,
      );
      expect(topicReq.toJson()['topicCode'], equals('T101'));
      expect(topicReq.toJson()['subtopics'], equals('Sub 1, Sub 2'));
    });

    test('BindCurriculumOfferingRequest toJson', () {
      const bindReq = BindCurriculumOfferingRequest(curriculumId: 42);
      expect(bindReq.toJson()['curriculumId'], equals(42));
    });
  });

  group('AdminCourseOfferingModel curriculum binding fields', () {
    test('fromJson and toJson preserve curriculumId and curriculumTitle', () {
      final json = {
        'id': 1,
        'courseId': 10,
        'courseCode': 'BCA-501',
        'courseName': 'Core Java',
        'termId': 5,
        'termName': '2026-2027 Term 5',
        'academicYear': '2026-2027',
        'semesterNumber': 5,
        'curriculumId': 100,
        'curriculumTitle': 'BCA 5th Sem Core Java Official Syllabus',
        'teachers': [],
        'enrollmentCount': 45,
      };

      final offering = AdminCourseOfferingModel.fromJson(json);

      expect(offering.curriculumId, equals(100));
      expect(offering.curriculumTitle, equals('BCA 5th Sem Core Java Official Syllabus'));

      final serialized = offering.toJson();
      expect(serialized['curriculumId'], equals(100));
      expect(serialized['curriculumTitle'], equals('BCA 5th Sem Core Java Official Syllabus'));
    });
  });
}
