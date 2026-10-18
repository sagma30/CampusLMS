/// Data structures for student course enrollments and course unit breakdowns.
/// Prepared for alignment with future Spring Boot DTOs:
/// - GET /api/students/{id}/enrollments
/// - GET /api/courses/{offeringId}
class CourseEnrollment {
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String termName;
  final String primaryTeacher;
  final String? department;
  final int credits;
  final int conductedLectures;
  final int? totalLecturesPlanned;
  final bool isDemonstrationData;

  const CourseEnrollment({
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.termName,
    required this.primaryTeacher,
    this.department,
    required this.credits,
    required this.conductedLectures,
    this.totalLecturesPlanned,
    this.isDemonstrationData = true,
  });

  factory CourseEnrollment.fromJson(Map<String, dynamic> json) {
    return CourseEnrollment(
      courseOfferingId: (json['courseOfferingId'] ?? json['id'] ?? '').toString(),
      courseCode: (json['courseCode'] ?? '').toString(),
      courseTitle: (json['courseTitle'] ?? '').toString(),
      termName: (json['termName'] ?? '').toString(),
      primaryTeacher: (json['primaryTeacher'] ?? '').toString(),
      department: json['department'] as String?,
      credits: (json['credits'] as num?)?.toInt() ?? 0,
      conductedLectures: (json['conductedLectures'] as num?)?.toInt() ?? 0,
      totalLecturesPlanned: (json['totalLecturesPlanned'] as num?)?.toInt(),
      isDemonstrationData: false,
    );
  }
}

class CourseTopic {
  final String topicCode;
  final String title;
  final String subtopics;
  final int sequenceOrder;

  const CourseTopic({
    required this.topicCode,
    required this.title,
    required this.subtopics,
    this.sequenceOrder = 1,
  });

  factory CourseTopic.fromJson(Map<String, dynamic> json) {
    return CourseTopic(
      topicCode: (json['topicCode'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      subtopics: (json['subtopics'] ?? '').toString(),
      sequenceOrder: (json['sequenceOrder'] as num?)?.toInt() ?? 1,
    );
  }
}

class CourseUnit {
  final int unitNumber;
  final String title;
  final String description;
  final int? plannedLectures;
  final List<CourseTopic> topics;

  const CourseUnit({
    required this.unitNumber,
    required this.title,
    required this.description,
    this.plannedLectures,
    this.topics = const [],
  });

  factory CourseUnit.fromJson(Map<String, dynamic> json) {
    final rawTopics = json['topics'] as List<dynamic>? ?? const [];
    final parsedTopics = rawTopics
        .whereType<Map<String, dynamic>>()
        .map((t) => CourseTopic.fromJson(t))
        .toList();

    return CourseUnit(
      unitNumber: (json['unitNumber'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      plannedLectures: (json['plannedLectures'] as num?)?.toInt(),
      topics: parsedTopics,
    );
  }
}

class CourseDetail {
  final CourseEnrollment enrollment;
  final String syllabusOverview;
  final List<CourseUnit> units;
  final bool isDemonstrationData;

  const CourseDetail({
    required this.enrollment,
    required this.syllabusOverview,
    required this.units,
    this.isDemonstrationData = true,
  });

  factory CourseDetail.fromJson(Map<String, dynamic> json) {
    final rawUnits = json['units'] as List<dynamic>? ?? const [];
    final parsedUnits = rawUnits
        .whereType<Map<String, dynamic>>()
        .map((u) => CourseUnit.fromJson(u))
        .toList();

    return CourseDetail(
      enrollment: CourseEnrollment.fromJson(json),
      syllabusOverview: (json['syllabusOverview'] ?? '').toString(),
      units: parsedUnits,
      isDemonstrationData: false,
    );
  }
}
