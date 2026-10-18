/// Models representing official course curricula, units, topics, and admin management requests.
library;

/// Summary model for catalog listing of course curricula.
class AdminCurriculumSummaryModel {
  final int id;
  final int courseId;
  final String courseCode;
  final String courseName;
  final int? semesterId;
  final int? semesterNumber;
  final int? departmentId;
  final String? departmentCode;
  final String schemeVersion;
  final int revisionNumber;
  final String title;
  final String status;
  final DateTime? publishedAt;
  final String? publishedByName;
  final int unitCount;
  final int topicCount;
  final int? totalPlannedLectures;

  const AdminCurriculumSummaryModel({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.semesterId,
    this.semesterNumber,
    this.departmentId,
    this.departmentCode,
    required this.schemeVersion,
    required this.revisionNumber,
    required this.title,
    required this.status,
    this.publishedAt,
    this.publishedByName,
    this.unitCount = 0,
    this.topicCount = 0,
    this.totalPlannedLectures,
  });

  bool get isDraft => status.toUpperCase() == 'DRAFT';
  bool get isPublished => status.toUpperCase() == 'PUBLISHED';
  bool get isArchived => status.toUpperCase() == 'ARCHIVED';

  factory AdminCurriculumSummaryModel.fromJson(Map<String, dynamic> json) {
    return AdminCurriculumSummaryModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      courseId: json['courseId'] is int ? json['courseId'] as int : int.parse(json['courseId'].toString()),
      courseCode: json['courseCode'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      semesterId: json['semesterId'] is int
          ? json['semesterId'] as int
          : (json['semesterId'] != null ? int.tryParse(json['semesterId'].toString()) : null),
      semesterNumber: json['semesterNumber'] is int
          ? json['semesterNumber'] as int
          : (json['semesterNumber'] != null ? int.tryParse(json['semesterNumber'].toString()) : null),
      departmentId: json['departmentId'] is int
          ? json['departmentId'] as int
          : (json['departmentId'] != null ? int.tryParse(json['departmentId'].toString()) : null),
      departmentCode: json['departmentCode'] as String?,
      schemeVersion: json['schemeVersion'] as String? ?? '',
      revisionNumber: json['revisionNumber'] is int
          ? json['revisionNumber'] as int
          : (int.tryParse(json['revisionNumber']?.toString() ?? '1') ?? 1),
      title: json['title'] as String? ?? '',
      status: json['status'] as String? ?? 'DRAFT',
      publishedAt: json['publishedAt'] != null ? DateTime.tryParse(json['publishedAt'].toString()) : null,
      publishedByName: json['publishedByName'] as String?,
      unitCount: json['unitCount'] is int
          ? json['unitCount'] as int
          : (int.tryParse(json['unitCount']?.toString() ?? '0') ?? 0),
      topicCount: json['topicCount'] is int
          ? json['topicCount'] as int
          : (int.tryParse(json['topicCount']?.toString() ?? '0') ?? 0),
      totalPlannedLectures: json['totalPlannedLectures'] is int
          ? json['totalPlannedLectures'] as int
          : (json['totalPlannedLectures'] != null ? int.tryParse(json['totalPlannedLectures'].toString()) : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (semesterId != null) 'semesterId': semesterId,
      if (semesterNumber != null) 'semesterNumber': semesterNumber,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'schemeVersion': schemeVersion,
      'revisionNumber': revisionNumber,
      'title': title,
      'status': status,
      if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
      if (publishedByName != null) 'publishedByName': publishedByName,
      'unitCount': unitCount,
      'topicCount': topicCount,
      if (totalPlannedLectures != null) 'totalPlannedLectures': totalPlannedLectures,
    };
  }
}

/// Represents an individual topic within a curriculum unit.
class AdminCurriculumTopicModel {
  final int id;
  final int unitId;
  final String? topicCode;
  final String title;
  final String? subtopics;
  final int sequenceOrder;

  const AdminCurriculumTopicModel({
    required this.id,
    required this.unitId,
    this.topicCode,
    required this.title,
    this.subtopics,
    this.sequenceOrder = 0,
  });

  factory AdminCurriculumTopicModel.fromJson(Map<String, dynamic> json) {
    return AdminCurriculumTopicModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      unitId: json['unitId'] is int
          ? json['unitId'] as int
          : (int.tryParse(json['unitId']?.toString() ?? '0') ?? 0),
      topicCode: json['topicCode'] as String?,
      title: json['title'] as String? ?? '',
      subtopics: json['subtopics'] as String?,
      sequenceOrder: json['sequenceOrder'] is int
          ? json['sequenceOrder'] as int
          : (int.tryParse(json['sequenceOrder']?.toString() ?? '0') ?? 0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unitId': unitId,
      if (topicCode != null) 'topicCode': topicCode,
      'title': title,
      if (subtopics != null) 'subtopics': subtopics,
      'sequenceOrder': sequenceOrder,
    };
  }

  AdminCurriculumTopicModel copyWith({
    int? id,
    int? unitId,
    String? topicCode,
    String? title,
    String? subtopics,
    int? sequenceOrder,
  }) {
    return AdminCurriculumTopicModel(
      id: id ?? this.id,
      unitId: unitId ?? this.unitId,
      topicCode: topicCode ?? this.topicCode,
      title: title ?? this.title,
      subtopics: subtopics ?? this.subtopics,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
    );
  }
}

/// Represents a unit/module within a curriculum.
class AdminCurriculumUnitModel {
  final int id;
  final int curriculumId;
  final int unitNumber;
  final String title;
  final String? description;
  final int? plannedLectures;
  final int sequenceOrder;
  final List<AdminCurriculumTopicModel> topics;

  const AdminCurriculumUnitModel({
    required this.id,
    required this.curriculumId,
    required this.unitNumber,
    required this.title,
    this.description,
    this.plannedLectures,
    this.sequenceOrder = 0,
    this.topics = const [],
  });

  factory AdminCurriculumUnitModel.fromJson(Map<String, dynamic> json) {
    return AdminCurriculumUnitModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      curriculumId: json['curriculumId'] is int
          ? json['curriculumId'] as int
          : (int.tryParse(json['curriculumId']?.toString() ?? '0') ?? 0),
      unitNumber: json['unitNumber'] is int
          ? json['unitNumber'] as int
          : (int.tryParse(json['unitNumber']?.toString() ?? '1') ?? 1),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      plannedLectures: json['plannedLectures'] is int
          ? json['plannedLectures'] as int
          : (json['plannedLectures'] != null ? int.tryParse(json['plannedLectures'].toString()) : null),
      sequenceOrder: json['sequenceOrder'] is int
          ? json['sequenceOrder'] as int
          : (int.tryParse(json['sequenceOrder']?.toString() ?? '0') ?? 0),
      topics: json['topics'] is List
          ? (json['topics'] as List)
              .whereType<Map<String, dynamic>>()
              .map((t) => AdminCurriculumTopicModel.fromJson(t))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'curriculumId': curriculumId,
      'unitNumber': unitNumber,
      'title': title,
      if (description != null) 'description': description,
      if (plannedLectures != null) 'plannedLectures': plannedLectures,
      'sequenceOrder': sequenceOrder,
      'topics': topics.map((t) => t.toJson()).toList(),
    };
  }

  AdminCurriculumUnitModel copyWith({
    int? id,
    int? curriculumId,
    int? unitNumber,
    String? title,
    String? description,
    int? plannedLectures,
    int? sequenceOrder,
    List<AdminCurriculumTopicModel>? topics,
  }) {
    return AdminCurriculumUnitModel(
      id: id ?? this.id,
      curriculumId: curriculumId ?? this.curriculumId,
      unitNumber: unitNumber ?? this.unitNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      plannedLectures: plannedLectures ?? this.plannedLectures,
      sequenceOrder: sequenceOrder ?? this.sequenceOrder,
      topics: topics ?? this.topics,
    );
  }
}

/// Detailed model for inspecting and managing a complete course curriculum.
class AdminCurriculumDetailModel {
  final int id;
  final int courseId;
  final String courseCode;
  final String courseName;
  final int? semesterId;
  final int? semesterNumber;
  final int? departmentId;
  final String? departmentCode;
  final String schemeVersion;
  final int revisionNumber;
  final String title;
  final String? syllabusOverview;
  final String status;
  final DateTime? publishedAt;
  final int? publishedByUserId;
  final String? publishedByName;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<AdminCurriculumUnitModel> units;

  const AdminCurriculumDetailModel({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    this.semesterId,
    this.semesterNumber,
    this.departmentId,
    this.departmentCode,
    required this.schemeVersion,
    required this.revisionNumber,
    required this.title,
    this.syllabusOverview,
    required this.status,
    this.publishedAt,
    this.publishedByUserId,
    this.publishedByName,
    this.createdAt,
    this.updatedAt,
    this.units = const [],
  });

  bool get isDraft => status.toUpperCase() == 'DRAFT';
  bool get isPublished => status.toUpperCase() == 'PUBLISHED';
  bool get isArchived => status.toUpperCase() == 'ARCHIVED';

  int get totalPlannedLectures {
    return units.fold<int>(0, (sum, u) => sum + (u.plannedLectures ?? 0));
  }

  int get topicCount {
    return units.fold<int>(0, (sum, u) => sum + u.topics.length);
  }

  /// Evaluates curriculum completeness per backend validation rules.
  /// Returns a list of validation error messages. Empty list means the curriculum is valid for publishing.
  List<String> get validationErrors {
    final errors = <String>[];
    if (title.trim().isEmpty) {
      errors.add('Curriculum title cannot be blank.');
    }
    if (syllabusOverview == null || syllabusOverview!.trim().isEmpty) {
      errors.add('Syllabus overview cannot be blank.');
    }
    if (units.isEmpty) {
      errors.add('Curriculum must contain at least one unit before publication.');
    }
    for (final unit in units) {
      if (unit.title.trim().isEmpty) {
        errors.add('Unit ${unit.unitNumber} title cannot be blank.');
      }
      if (unit.plannedLectures != null && unit.plannedLectures! <= 0) {
        errors.add('Unit ${unit.unitNumber} planned lectures must be greater than 0 if defined.');
      }
      if (unit.topics.isEmpty) {
        errors.add("Unit ${unit.unitNumber} ('${unit.title}') must contain at least one topic.");
      }
      for (final topic in unit.topics) {
        if (topic.topicCode == null || topic.topicCode!.trim().isEmpty) {
          errors.add('A topic in Unit ${unit.unitNumber} is missing topic code.');
        }
        if (topic.title.trim().isEmpty) {
          errors.add("Topic '${topic.topicCode ?? 'Unknown'}' title cannot be blank.");
        }
        if (topic.subtopics == null || topic.subtopics!.trim().isEmpty) {
          errors.add("Topic '${topic.topicCode ?? 'Unknown'}' subtopics content cannot be blank.");
        }
      }
    }
    return errors;
  }

  bool get isValidForPublish => validationErrors.isEmpty;

  factory AdminCurriculumDetailModel.fromJson(Map<String, dynamic> json) {
    return AdminCurriculumDetailModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      courseId: json['courseId'] is int ? json['courseId'] as int : int.parse(json['courseId'].toString()),
      courseCode: json['courseCode'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      semesterId: json['semesterId'] is int
          ? json['semesterId'] as int
          : (json['semesterId'] != null ? int.tryParse(json['semesterId'].toString()) : null),
      semesterNumber: json['semesterNumber'] is int
          ? json['semesterNumber'] as int
          : (json['semesterNumber'] != null ? int.tryParse(json['semesterNumber'].toString()) : null),
      departmentId: json['departmentId'] is int
          ? json['departmentId'] as int
          : (json['departmentId'] != null ? int.tryParse(json['departmentId'].toString()) : null),
      departmentCode: json['departmentCode'] as String?,
      schemeVersion: json['schemeVersion'] as String? ?? '',
      revisionNumber: json['revisionNumber'] is int
          ? json['revisionNumber'] as int
          : (int.tryParse(json['revisionNumber']?.toString() ?? '1') ?? 1),
      title: json['title'] as String? ?? '',
      syllabusOverview: json['syllabusOverview'] as String?,
      status: json['status'] as String? ?? 'DRAFT',
      publishedAt: json['publishedAt'] != null ? DateTime.tryParse(json['publishedAt'].toString()) : null,
      publishedByUserId: json['publishedByUserId'] as int?,
      publishedByName: json['publishedByName'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
      units: json['units'] is List
          ? (json['units'] as List)
              .whereType<Map<String, dynamic>>()
              .map((u) => AdminCurriculumUnitModel.fromJson(u))
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      if (semesterId != null) 'semesterId': semesterId,
      if (semesterNumber != null) 'semesterNumber': semesterNumber,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentCode != null) 'departmentCode': departmentCode,
      'schemeVersion': schemeVersion,
      'revisionNumber': revisionNumber,
      'title': title,
      if (syllabusOverview != null) 'syllabusOverview': syllabusOverview,
      'status': status,
      if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
      if (publishedByUserId != null) 'publishedByUserId': publishedByUserId,
      if (publishedByName != null) 'publishedByName': publishedByName,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      'units': units.map((u) => u.toJson()).toList(),
    };
  }

  AdminCurriculumDetailModel copyWith({
    int? id,
    int? courseId,
    String? courseCode,
    String? courseName,
    int? semesterId,
    int? semesterNumber,
    int? departmentId,
    String? departmentCode,
    String? schemeVersion,
    int? revisionNumber,
    String? title,
    String? syllabusOverview,
    String? status,
    DateTime? publishedAt,
    int? publishedByUserId,
    String? publishedByName,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<AdminCurriculumUnitModel>? units,
  }) {
    return AdminCurriculumDetailModel(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      courseCode: courseCode ?? this.courseCode,
      courseName: courseName ?? this.courseName,
      semesterId: semesterId ?? this.semesterId,
      semesterNumber: semesterNumber ?? this.semesterNumber,
      departmentId: departmentId ?? this.departmentId,
      departmentCode: departmentCode ?? this.departmentCode,
      schemeVersion: schemeVersion ?? this.schemeVersion,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      title: title ?? this.title,
      syllabusOverview: syllabusOverview ?? this.syllabusOverview,
      status: status ?? this.status,
      publishedAt: publishedAt ?? this.publishedAt,
      publishedByUserId: publishedByUserId ?? this.publishedByUserId,
      publishedByName: publishedByName ?? this.publishedByName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      units: units ?? this.units,
    );
  }
}

/// Request payload to create a new draft curriculum.
class CreateCurriculumRequest {
  final int courseId;
  final int semesterId;
  final String schemeVersion;
  final String title;
  final String syllabusOverview;

  const CreateCurriculumRequest({
    required this.courseId,
    required this.semesterId,
    required this.schemeVersion,
    required this.title,
    required this.syllabusOverview,
  });

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'semesterId': semesterId,
      'schemeVersion': schemeVersion.trim(),
      'title': title.trim(),
      'syllabusOverview': syllabusOverview.trim(),
    };
  }
}

/// Request payload to update curriculum metadata (title, overview, schemeVersion).
class UpdateCurriculumRequest {
  final String title;
  final String syllabusOverview;
  final String? schemeVersion;

  const UpdateCurriculumRequest({
    required this.title,
    required this.syllabusOverview,
    this.schemeVersion,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      'syllabusOverview': syllabusOverview.trim(),
      if (schemeVersion != null && schemeVersion!.trim().isNotEmpty)
        'schemeVersion': schemeVersion!.trim(),
    };
  }
}

/// Request payload to add a unit to a draft curriculum.
class CreateCurriculumUnitRequest {
  final int unitNumber;
  final String title;
  final String? description;
  final int? plannedLectures;
  final int? sequenceOrder;

  const CreateCurriculumUnitRequest({
    required this.unitNumber,
    required this.title,
    this.description,
    this.plannedLectures,
    this.sequenceOrder,
  });

  Map<String, dynamic> toJson() {
    return {
      'unitNumber': unitNumber,
      'title': title.trim(),
      if (description != null) 'description': description!.trim(),
      if (plannedLectures != null) 'plannedLectures': plannedLectures,
      if (sequenceOrder != null) 'sequenceOrder': sequenceOrder,
    };
  }
}

/// Request payload to update a curriculum unit.
class UpdateCurriculumUnitRequest {
  final String title;
  final String? description;
  final int? plannedLectures;
  final int? sequenceOrder;

  const UpdateCurriculumUnitRequest({
    required this.title,
    this.description,
    this.plannedLectures,
    this.sequenceOrder,
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title.trim(),
      if (description != null) 'description': description!.trim(),
      if (plannedLectures != null) 'plannedLectures': plannedLectures,
      if (sequenceOrder != null) 'sequenceOrder': sequenceOrder,
    };
  }
}

/// Request payload to add a topic to a curriculum unit.
class CreateCurriculumTopicRequest {
  final String? topicCode;
  final String title;
  final String? subtopics;
  final int? sequenceOrder;

  const CreateCurriculumTopicRequest({
    this.topicCode,
    required this.title,
    this.subtopics,
    this.sequenceOrder,
  });

  Map<String, dynamic> toJson() {
    return {
      if (topicCode != null && topicCode!.trim().isNotEmpty) 'topicCode': topicCode!.trim(),
      'title': title.trim(),
      if (subtopics != null) 'subtopics': subtopics!.trim(),
      if (sequenceOrder != null) 'sequenceOrder': sequenceOrder,
    };
  }
}

/// Request payload to update a curriculum topic.
class UpdateCurriculumTopicRequest {
  final String? topicCode;
  final String? title;
  final String? subtopics;
  final int? sequenceOrder;

  const UpdateCurriculumTopicRequest({
    this.topicCode,
    this.title,
    this.subtopics,
    this.sequenceOrder,
  });

  Map<String, dynamic> toJson() {
    return {
      if (topicCode != null && topicCode!.trim().isNotEmpty) 'topicCode': topicCode!.trim(),
      if (title != null) 'title': title!.trim(),
      if (subtopics != null) 'subtopics': subtopics!.trim(),
      if (sequenceOrder != null) 'sequenceOrder': sequenceOrder,
    };
  }
}

/// Request payload to bind a published curriculum to a course offering.
class BindCurriculumOfferingRequest {
  final int curriculumId;

  const BindCurriculumOfferingRequest({
    required this.curriculumId,
  });

  Map<String, dynamic> toJson() {
    return {
      'curriculumId': curriculumId,
    };
  }
}
