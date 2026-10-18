/// Models representing the institutional academic structure (Programs, Academic Years, Academic Terms, Courses, Course Offerings)
/// matching the authoritative Spring Boot backend catalog responses.
library;

/// Represents an academic department.
class AdminDepartmentModel {
  final int id;
  final String code;
  final String name;

  const AdminDepartmentModel({
    required this.id,
    required this.code,
    required this.name,
  });

  factory AdminDepartmentModel.fromJson(Map<String, dynamic> json) {
    return AdminDepartmentModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
    };
  }
}

/// Represents an academic year (e.g., 2026-2027) with its start/end dates and current designation.
class AdminAcademicYearModel {
  final int id;
  final String name;
  final String startDate;
  final String endDate;
  final bool isCurrent;
  final DateTime? createdAt;

  const AdminAcademicYearModel({
    required this.id,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
    this.createdAt,
  });

  factory AdminAcademicYearModel.fromJson(Map<String, dynamic> json) {
    return AdminAcademicYearModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      name: json['name'] as String? ?? '',
      startDate: json['startDate'] as String? ?? '',
      endDate: json['endDate'] as String? ?? '',
      isCurrent: json['isCurrent'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate,
      'endDate': endDate,
      'isCurrent': isCurrent,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}

/// Request payload to create a new academic year.
class CreateAcademicYearRequest {
  final String name;
  final String startDate;
  final String endDate;
  final bool isCurrent;

  const CreateAcademicYearRequest({
    required this.name,
    required this.startDate,
    required this.endDate,
    this.isCurrent = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'startDate': startDate,
      'endDate': endDate,
      'isCurrent': isCurrent,
    };
  }
}

/// Represents an academic degree or study program.
class AdminProgramModel {
  final int id;
  final String code;
  final String name;
  final String degreeType;
  final int? departmentId;
  final String? departmentCode;
  final String? departmentName;
  final int totalSemesters;
  final DateTime? createdAt;

  const AdminProgramModel({
    required this.id,
    required this.code,
    required this.name,
    required this.degreeType,
    this.departmentId,
    this.departmentCode,
    this.departmentName,
    required this.totalSemesters,
    this.createdAt,
  });

  factory AdminProgramModel.fromJson(Map<String, dynamic> json) {
    return AdminProgramModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      degreeType: json['degreeType'] as String? ?? 'UNDERGRADUATE',
      departmentId: json['departmentId'] as int?,
      departmentCode: json['departmentCode'] as String?,
      departmentName: json['departmentName'] as String?,
      totalSemesters: json['totalSemesters'] is int
          ? json['totalSemesters'] as int
          : int.tryParse(json['totalSemesters']?.toString() ?? '6') ?? 6,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'degreeType': degreeType,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
      'totalSemesters': totalSemesters,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}

/// Request payload to create a new program.
class CreateProgramRequest {
  final String code;
  final String name;
  final int departmentId;
  final String degreeType;
  final int totalSemesters;

  const CreateProgramRequest({
    required this.code,
    required this.name,
    required this.departmentId,
    required this.degreeType,
    required this.totalSemesters,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
      'departmentId': departmentId,
      'degreeType': degreeType.trim().toUpperCase(),
      'totalSemesters': totalSemesters,
    };
  }
}

/// Request payload to update an existing program.
class UpdateProgramRequest {
  final String name;
  final int departmentId;
  final String degreeType;
  final int totalSemesters;

  const UpdateProgramRequest({
    required this.name,
    required this.departmentId,
    required this.degreeType,
    required this.totalSemesters,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'departmentId': departmentId,
      'degreeType': degreeType.trim().toUpperCase(),
      'totalSemesters': totalSemesters,
    };
  }
}

/// Represents an academic term binding a program, academic year, and semester cohort.
class AdminAcademicTermModel {
  final int id;
  final int? programId;
  final String? programCode;
  final String? programName;
  final int? academicYearId;
  final String? academicYearName;
  final bool isCurrentYear;
  final int? semesterId;
  final int? semesterNumber;
  final String? termType;
  final String? startDate;
  final String? endDate;
  final bool isActive;
  final DateTime? createdAt;

  const AdminAcademicTermModel({
    required this.id,
    this.programId,
    this.programCode,
    this.programName,
    this.academicYearId,
    this.academicYearName,
    this.isCurrentYear = false,
    this.semesterId,
    this.semesterNumber,
    this.termType,
    this.startDate,
    this.endDate,
    this.isActive = true,
    this.createdAt,
  });

  factory AdminAcademicTermModel.fromJson(Map<String, dynamic> json) {
    return AdminAcademicTermModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      programId: json['programId'] as int?,
      programCode: json['programCode'] as String?,
      programName: json['programName'] as String?,
      academicYearId: json['academicYearId'] as int?,
      academicYearName: json['academicYearName'] as String?,
      isCurrentYear: json['isCurrentYear'] as bool? ?? false,
      semesterId: json['semesterId'] as int?,
      semesterNumber: json['semesterNumber'] is int
          ? json['semesterNumber'] as int
          : (json['semesterNumber'] != null
              ? int.tryParse(json['semesterNumber'].toString())
              : null),
      termType: json['termType'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (programId != null) 'programId': programId,
      if (programCode != null) 'programCode': programCode,
      if (programName != null) 'programName': programName,
      if (academicYearId != null) 'academicYearId': academicYearId,
      if (academicYearName != null) 'academicYearName': academicYearName,
      'isCurrentYear': isCurrentYear,
      if (semesterId != null) 'semesterId': semesterId,
      if (semesterNumber != null) 'semesterNumber': semesterNumber,
      if (termType != null) 'termType': termType,
      if (startDate != null) 'startDate': startDate,
      if (endDate != null) 'endDate': endDate,
      'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  String get displayName {
    final prog = programCode ?? 'Program';
    final sem = semesterNumber != null ? 'Sem $semesterNumber' : '';
    final type = termType != null ? '($termType)' : '';
    return '$prog $sem $type'.trim();
  }
}

/// Request payload to create a new academic term.
class CreateAcademicTermRequest {
  final int programId;
  final int academicYearId;
  final int semesterNumber;
  final String startDate;
  final String endDate;
  final bool isActive;

  const CreateAcademicTermRequest({
    required this.programId,
    required this.academicYearId,
    required this.semesterNumber,
    required this.startDate,
    required this.endDate,
    this.isActive = true,
  });

  Map<String, dynamic> toJson() {
    return {
      'programId': programId,
      'academicYearId': academicYearId,
      'semesterNumber': semesterNumber,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': isActive,
    };
  }
}

/// Represents an academic course/subject under a program and department.
class AdminCourseModel {
  final int id;
  final String code;
  final String name;
  final int? departmentId;
  final String? departmentCode;
  final String? departmentName;
  final int? programId;
  final String? programCode;
  final String? programName;
  final String courseType;
  final int credits;
  final DateTime? createdAt;

  const AdminCourseModel({
    required this.id,
    required this.code,
    required this.name,
    this.departmentId,
    this.departmentCode,
    this.departmentName,
    this.programId,
    this.programCode,
    this.programName,
    required this.courseType,
    required this.credits,
    this.createdAt,
  });

  factory AdminCourseModel.fromJson(Map<String, dynamic> json) {
    return AdminCourseModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      departmentId: json['departmentId'] as int?,
      departmentCode: json['departmentCode'] as String?,
      departmentName: json['departmentName'] as String?,
      programId: json['programId'] as int?,
      programCode: json['programCode'] as String?,
      programName: json['programName'] as String?,
      courseType: json['courseType'] as String? ?? 'THEORY',
      credits: json['credits'] is int
          ? json['credits'] as int
          : int.tryParse(json['credits']?.toString() ?? '0') ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      if (departmentId != null) 'departmentId': departmentId,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
      if (programId != null) 'programId': programId,
      if (programCode != null) 'programCode': programCode,
      if (programName != null) 'programName': programName,
      'courseType': courseType,
      'credits': credits,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}

/// Request payload to create a new course.
class CreateCourseRequest {
  final String code;
  final String name;
  final int departmentId;
  final int programId;
  final String courseType;
  final int credits;

  const CreateCourseRequest({
    required this.code,
    required this.name,
    required this.departmentId,
    required this.programId,
    required this.courseType,
    required this.credits,
  });

  Map<String, dynamic> toJson() {
    return {
      'code': code.trim().toUpperCase(),
      'name': name.trim(),
      'departmentId': departmentId,
      'programId': programId,
      'courseType': courseType.trim().toUpperCase(),
      'credits': credits,
    };
  }
}

/// Request payload to update an existing course.
class UpdateCourseRequest {
  final String name;
  final int departmentId;
  final int programId;
  final String courseType;
  final int credits;

  const UpdateCourseRequest({
    required this.name,
    required this.departmentId,
    required this.programId,
    required this.courseType,
    required this.credits,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'departmentId': departmentId,
      'programId': programId,
      'courseType': courseType.trim().toUpperCase(),
      'credits': credits,
    };
  }
}

/// Represents an offering linking a course to an academic term cohort.
class AdminCourseOfferingModel {
  final int id;
  final int courseId;
  final String courseCode;
  final String courseName;
  final String courseType;
  final int credits;

  final int? programId;
  final String? programCode;
  final String? programName;

  final int academicTermId;
  final String? academicYearName;
  final int? semesterNumber;
  final String? termType;
  final bool isTermActive;
  final String? termStartDate;
  final String? termEndDate;
  final int? curriculumId;
  final String? curriculumTitle;
  final List<CourseTeacherModel> assignedTeachers;
  final int enrolledCount;
  final DateTime? createdAt;

  const AdminCourseOfferingModel({
    required this.id,
    required this.courseId,
    required this.courseCode,
    required this.courseName,
    required this.courseType,
    required this.credits,
    this.programId,
    this.programCode,
    this.programName,
    required this.academicTermId,
    this.academicYearName,
    this.semesterNumber,
    this.termType,
    this.isTermActive = true,
    this.termStartDate,
    this.termEndDate,
    this.curriculumId,
    this.curriculumTitle,
    this.assignedTeachers = const [],
    this.enrolledCount = 0,
    this.createdAt,
  });

  factory AdminCourseOfferingModel.fromJson(Map<String, dynamic> json) {
    return AdminCourseOfferingModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      courseId: json['courseId'] is int ? json['courseId'] as int : int.parse(json['courseId'].toString()),
      courseCode: json['courseCode'] as String? ?? '',
      courseName: json['courseName'] as String? ?? '',
      courseType: json['courseType'] as String? ?? 'THEORY',
      credits: json['credits'] is int
          ? json['credits'] as int
          : int.tryParse(json['credits']?.toString() ?? '0') ?? 0,
      programId: json['programId'] as int?,
      programCode: json['programCode'] as String?,
      programName: json['programName'] as String?,
      academicTermId: json['academicTermId'] is int
          ? json['academicTermId'] as int
          : (json['academicTermId'] != null
              ? int.parse(json['academicTermId'].toString())
              : (json['termId'] is int
                  ? json['termId'] as int
                  : int.parse((json['termId'] ?? 0).toString()))),
      academicYearName: json['academicYearName'] as String?,
      semesterNumber: json['semesterNumber'] is int
          ? json['semesterNumber'] as int
          : (json['semesterNumber'] != null
              ? int.tryParse(json['semesterNumber'].toString())
              : null),
      termType: json['termType'] as String?,
      isTermActive: json['isTermActive'] as bool? ?? true,
      termStartDate: json['termStartDate'] as String?,
      termEndDate: json['termEndDate'] as String?,
      curriculumId: json['curriculumId'] is int
          ? json['curriculumId'] as int
          : (json['curriculumId'] != null ? int.tryParse(json['curriculumId'].toString()) : null),
      curriculumTitle: json['curriculumTitle'] as String?,
      assignedTeachers: json['assignedTeachers'] is List
          ? (json['assignedTeachers'] as List)
              .whereType<Map<String, dynamic>>()
              .map((t) => CourseTeacherModel.fromJson(t))
              .toList()
          : const [],
      enrolledCount: json['enrolledCount'] is int
          ? json['enrolledCount'] as int
          : (int.tryParse(json['enrolledCount']?.toString() ?? '0') ?? 0),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'courseCode': courseCode,
      'courseName': courseName,
      'courseType': courseType,
      'credits': credits,
      if (programId != null) 'programId': programId,
      if (programCode != null) 'programCode': programCode,
      if (programName != null) 'programName': programName,
      'academicTermId': academicTermId,
      if (academicYearName != null) 'academicYearName': academicYearName,
      if (semesterNumber != null) 'semesterNumber': semesterNumber,
      if (termType != null) 'termType': termType,
      'isTermActive': isTermActive,
      if (termStartDate != null) 'termStartDate': termStartDate,
      if (termEndDate != null) 'termEndDate': termEndDate,
      if (curriculumId != null) 'curriculumId': curriculumId,
      if (curriculumTitle != null) 'curriculumTitle': curriculumTitle,
      'assignedTeachers': assignedTeachers.map((t) => t.toJson()).toList(),
      'enrolledCount': enrolledCount,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}

/// Represents a faculty teacher assigned to a course offering (subject).
class CourseTeacherModel {
  final int id;
  final int courseOfferingId;
  final String? courseCode;
  final String? courseName;
  final int teacherProfileId;
  final String? teacherEmployeeId;
  final String? teacherFirstName;
  final String? teacherLastName;
  final String? teacherFullName;
  final String? teacherEmail;
  final String? departmentCode;
  final String? departmentName;
  final bool isPrimary;
  final DateTime? assignedAt;

  const CourseTeacherModel({
    required this.id,
    required this.courseOfferingId,
    this.courseCode,
    this.courseName,
    required this.teacherProfileId,
    this.teacherEmployeeId,
    this.teacherFirstName,
    this.teacherLastName,
    this.teacherFullName,
    this.teacherEmail,
    this.departmentCode,
    this.departmentName,
    this.isPrimary = false,
    this.assignedAt,
  });

  factory CourseTeacherModel.fromJson(Map<String, dynamic> json) {
    return CourseTeacherModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      courseOfferingId: json['courseOfferingId'] is int
          ? json['courseOfferingId'] as int
          : int.parse(json['courseOfferingId'].toString()),
      courseCode: json['courseCode'] as String?,
      courseName: json['courseName'] as String?,
      teacherProfileId: json['teacherProfileId'] is int
          ? json['teacherProfileId'] as int
          : int.parse(json['teacherProfileId'].toString()),
      teacherEmployeeId: json['teacherEmployeeId'] as String?,
      teacherFirstName: json['teacherFirstName'] as String?,
      teacherLastName: json['teacherLastName'] as String?,
      teacherFullName: json['teacherFullName'] as String?,
      teacherEmail: json['teacherEmail'] as String?,
      departmentCode: json['departmentCode'] as String?,
      departmentName: json['departmentName'] as String?,
      isPrimary: json['isPrimary'] as bool? ?? false,
      assignedAt: json['assignedAt'] != null
          ? DateTime.tryParse(json['assignedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseOfferingId': courseOfferingId,
      if (courseCode != null) 'courseCode': courseCode,
      if (courseName != null) 'courseName': courseName,
      'teacherProfileId': teacherProfileId,
      if (teacherEmployeeId != null) 'teacherEmployeeId': teacherEmployeeId,
      if (teacherFirstName != null) 'teacherFirstName': teacherFirstName,
      if (teacherLastName != null) 'teacherLastName': teacherLastName,
      if (teacherFullName != null) 'teacherFullName': teacherFullName,
      if (teacherEmail != null) 'teacherEmail': teacherEmail,
      if (departmentCode != null) 'departmentCode': departmentCode,
      if (departmentName != null) 'departmentName': departmentName,
      'isPrimary': isPrimary,
      if (assignedAt != null) 'assignedAt': assignedAt!.toIso8601String(),
    };
  }
}

/// Request payload to create a course offering linking a course to an academic term.
class CreateCourseOfferingRequest {
  final int courseId;
  final int academicTermId;

  const CreateCourseOfferingRequest({
    required this.courseId,
    required this.academicTermId,
  });

  Map<String, dynamic> toJson() {
    return {
      'courseId': courseId,
      'academicTermId': academicTermId,
    };
  }
}

/// Request payload to assign a teacher to a course offering.
class AssignTeacherRequest {
  final int teacherProfileId;
  final bool isPrimary;

  const AssignTeacherRequest({
    required this.teacherProfileId,
    this.isPrimary = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'teacherProfileId': teacherProfileId,
      'isPrimary': isPrimary,
    };
  }
}

/// Request payload to replace an assigned teacher with a new teacher.
class ReplaceTeacherRequest {
  final int newTeacherProfileId;
  final bool? isPrimary;

  const ReplaceTeacherRequest({
    required this.newTeacherProfileId,
    this.isPrimary,
  });

  Map<String, dynamic> toJson() {
    return {
      'newTeacherProfileId': newTeacherProfileId,
      if (isPrimary != null) 'isPrimary': isPrimary,
    };
  }
}

/// Represents a student's enrollment record in a course offering.
class AdminEnrollmentModel {
  final int id;
  final int courseOfferingId;
  final String? courseCode;
  final String? courseName;
  final int? credits;
  final int studentProfileId;
  final String? studentId;
  final String? studentFirstName;
  final String? studentLastName;
  final String? studentFullName;
  final String? studentEmail;
  final String? programCode;
  final String? semesterName;
  final String status;
  final DateTime? enrolledAt;

  const AdminEnrollmentModel({
    required this.id,
    required this.courseOfferingId,
    this.courseCode,
    this.courseName,
    this.credits,
    required this.studentProfileId,
    this.studentId,
    this.studentFirstName,
    this.studentLastName,
    this.studentFullName,
    this.studentEmail,
    this.programCode,
    this.semesterName,
    this.status = 'ACTIVE',
    this.enrolledAt,
  });

  factory AdminEnrollmentModel.fromJson(Map<String, dynamic> json) {
    return AdminEnrollmentModel(
      id: json['id'] is int ? json['id'] as int : int.parse(json['id'].toString()),
      courseOfferingId: json['courseOfferingId'] is int
          ? json['courseOfferingId'] as int
          : int.parse(json['courseOfferingId'].toString()),
      courseCode: json['courseCode'] as String?,
      courseName: json['courseName'] as String?,
      credits: json['credits'] is int
          ? json['credits'] as int
          : (json['credits'] != null ? int.tryParse(json['credits'].toString()) : null),
      studentProfileId: json['studentProfileId'] is int
          ? json['studentProfileId'] as int
          : int.parse(json['studentProfileId'].toString()),
      studentId: json['studentId'] as String?,
      studentFirstName: json['studentFirstName'] as String?,
      studentLastName: json['studentLastName'] as String?,
      studentFullName: json['studentFullName'] as String?,
      studentEmail: json['studentEmail'] as String?,
      programCode: json['programCode'] as String?,
      semesterName: json['semesterName'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      enrolledAt: json['enrolledAt'] != null
          ? DateTime.tryParse(json['enrolledAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseOfferingId': courseOfferingId,
      if (courseCode != null) 'courseCode': courseCode,
      if (courseName != null) 'courseName': courseName,
      if (credits != null) 'credits': credits,
      'studentProfileId': studentProfileId,
      if (studentId != null) 'studentId': studentId,
      if (studentFirstName != null) 'studentFirstName': studentFirstName,
      if (studentLastName != null) 'studentLastName': studentLastName,
      if (studentFullName != null) 'studentFullName': studentFullName,
      if (studentEmail != null) 'studentEmail': studentEmail,
      if (programCode != null) 'programCode': programCode,
      if (semesterName != null) 'semesterName': semesterName,
      'status': status,
      if (enrolledAt != null) 'enrolledAt': enrolledAt!.toIso8601String(),
    };
  }
}

/// Request payload to enroll a student in a course offering.
class EnrollStudentRequest {
  final int studentProfileId;
  final int? courseOfferingId;

  const EnrollStudentRequest({
    required this.studentProfileId,
    this.courseOfferingId,
  });

  Map<String, dynamic> toJson() {
    return {
      'studentProfileId': studentProfileId,
      if (courseOfferingId != null) 'courseOfferingId': courseOfferingId,
    };
  }
}

