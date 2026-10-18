import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/courses/models/course_models.dart';

void main() {
  group('Course Models Tests', () {
    test('CourseTopic deserializes correctly from json', () {
      final json = {
        'topicCode': '1.1',
        'title': 'JVM Architecture',
        'subtopics': 'Bytecode, JIT, ClassLoader',
        'sequenceOrder': 1,
      };

      final topic = CourseTopic.fromJson(json);

      expect(topic.topicCode, equals('1.1'));
      expect(topic.title, equals('JVM Architecture'));
      expect(topic.subtopics, equals('Bytecode, JIT, ClassLoader'));
      expect(topic.sequenceOrder, equals(1));
    });

    test('CourseUnit deserializes correctly with topics list', () {
      final json = {
        'unitNumber': 1,
        'title': 'Introduction to Java',
        'description': 'Foundations and OOP',
        'plannedLectures': 9,
        'topics': [
          {
            'topicCode': '1.1',
            'title': 'Topic 1',
            'subtopics': 'Subtopics 1',
            'sequenceOrder': 1,
          },
          {
            'topicCode': '1.2',
            'title': 'Topic 2',
            'subtopics': 'Subtopics 2',
            'sequenceOrder': 2,
          },
        ],
      };

      final unit = CourseUnit.fromJson(json);

      expect(unit.unitNumber, equals(1));
      expect(unit.title, equals('Introduction to Java'));
      expect(unit.description, equals('Foundations and OOP'));
      expect(unit.plannedLectures, equals(9));
      expect(unit.topics.length, equals(2));
      expect(unit.topics[0].topicCode, equals('1.1'));
      expect(unit.topics[1].topicCode, equals('1.2'));
    });

    test('CourseUnit defaults topics to empty list when omitted', () {
      final json = {
        'unitNumber': 2,
        'title': 'Unit Without Topics',
        'description': '',
      };

      final unit = CourseUnit.fromJson(json);

      expect(unit.unitNumber, equals(2));
      expect(unit.topics, isEmpty);
      expect(unit.plannedLectures, isNull);
    });

    test('CourseDetail parses enrollment and units hierarchy', () {
      final json = {
        'courseOfferingId': '101',
        'courseCode': 'BCA-501',
        'courseTitle': 'Java Programming',
        'termName': 'BCA Semester V',
        'primaryTeacher': 'Dr. Sharma',
        'department': 'Computer Applications',
        'credits': 4,
        'conductedLectures': 10,
        'totalLecturesPlanned': 35,
        'syllabusOverview': 'Official Syllabus Overview',
        'units': [
          {
            'unitNumber': 1,
            'title': 'Unit 1',
            'description': 'Desc 1',
            'plannedLectures': 9,
            'topics': [
              {
                'topicCode': '1.1',
                'title': 'T1',
                'subtopics': 'Sub1',
                'sequenceOrder': 1,
              }
            ],
          }
        ],
      };

      final detail = CourseDetail.fromJson(json);

      expect(detail.enrollment.courseCode, equals('BCA-501'));
      expect(detail.enrollment.isDemonstrationData, isFalse);
      expect(detail.isDemonstrationData, isFalse);
      expect(detail.syllabusOverview, equals('Official Syllabus Overview'));
      expect(detail.units.length, equals(1));
      expect(detail.units[0].topics.length, equals(1));
      expect(detail.units[0].topics[0].topicCode, equals('1.1'));
    });
  });
}
