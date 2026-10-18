import 'package:flutter/foundation.dart';

/// Request payload for provisioning a new student account.
@immutable
class CreateStudentRequest {
  final String studentId;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String programCode;
  final String academicYear;
  final int semesterNumber;
  final String? division;
  final int? academicTermId;

  const CreateStudentRequest({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.programCode,
    required this.academicYear,
    required this.semesterNumber,
    this.division,
    this.academicTermId,
  });

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId.trim(),
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'programCode': programCode.trim(),
      'academicYear': academicYear.trim(),
      'semesterNumber': semesterNumber,
      if (division != null && division!.trim().isNotEmpty)
        'division': division!.trim(),
      if (academicTermId != null)
        'academicTermId': academicTermId,
    };
  }
}

/// Response payload received after successfully creating a student.
/// Contains only non-sensitive academic profile and account details.
@immutable
class CreatedStudentResponse {
  final int id;
  final int userId;
  final String studentId;
  final String firstName;
  final String lastName;
  final String email;
  final String programCode;
  final String programName;
  final String academicYear;
  final int semesterNumber;
  final String? division;
  final bool isActive;
  final DateTime? createdAt;

  const CreatedStudentResponse({
    required this.id,
    required this.userId,
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.programCode,
    required this.programName,
    required this.academicYear,
    required this.semesterNumber,
    this.division,
    required this.isActive,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory CreatedStudentResponse.fromJson(Map<String, dynamic> json) {
    DateTime? parsedCreatedAt;
    if (json['createdAt'] != null) {
      try {
        parsedCreatedAt = DateTime.parse(json['createdAt'] as String);
      } catch (_) {
        // Fallback if parsing timestamp fails
      }
    }

    return CreatedStudentResponse(
      id: json['id'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      studentId: json['studentId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      programCode: json['programCode'] as String? ?? '',
      programName: json['programName'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      semesterNumber: json['semesterNumber'] as int? ?? 1,
      division: json['division'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: parsedCreatedAt,
    );
  }
}

/// System-wide summary metrics displayed on the Admin dashboard.
@immutable
class AdminOverviewMetrics {
  final int totalStudents;
  final int totalTeachers;
  final int activeStudents;

  const AdminOverviewMetrics({
    required this.totalStudents,
    required this.totalTeachers,
    required this.activeStudents,
  });

  factory AdminOverviewMetrics.fromJson(Map<String, dynamic> json) {
    return AdminOverviewMetrics(
      totalStudents: json['totalStudents'] as int? ?? 0,
      totalTeachers: json['totalTeachers'] as int? ?? 0,
      activeStudents: json['activeStudents'] as int? ?? 0,
    );
  }
}

