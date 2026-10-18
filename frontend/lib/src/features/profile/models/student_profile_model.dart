import 'package:frontend/src/features/dashboard/models/student_dashboard_data.dart';

/// Authoritative student profile model returned by `GET /api/student/profile`.
class StudentProfile {
  final String studentId;
  final String firstName;
  final String lastName;
  final String collegeEmail;
  final String programCode;
  final String programName;
  final String academicYear;
  final int semester;
  final String? division;
  final bool isActive;

  const StudentProfile({
    required this.studentId,
    required this.firstName,
    required this.lastName,
    required this.collegeEmail,
    required this.programCode,
    required this.programName,
    required this.academicYear,
    required this.semester,
    this.division,
    this.isActive = true,
  });

  /// Full name of the student
  String get fullName => '$firstName $lastName'.trim();

  /// Avatar initial (e.g. 'R' for Rohan)
  String get avatarInitial =>
      firstName.isNotEmpty ? firstName[0].toUpperCase() : 'S';

  /// Readable program and semester label, e.g. "BCA • Semester 5"
  String get programAndSemester {
    final code = programCode.isNotEmpty ? programCode : 'BCA';
    return '$code • Semester $semester';
  }

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      studentId: json['studentId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      collegeEmail: (json['collegeEmail'] ?? json['email']) as String? ?? '',
      programCode: json['programCode'] as String? ?? '',
      programName: json['programName'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      semester: (json['semester'] ?? json['semesterNumber']) as int? ?? 1,
      division: json['division'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'firstName': firstName,
      'lastName': lastName,
      'collegeEmail': collegeEmail,
      'programCode': programCode,
      'programName': programName,
      'academicYear': academicYear,
      'semester': semester,
      if (division != null) 'division': division,
      'isActive': isActive,
    };
  }

  /// Converts authoritative [StudentProfile] to [StudentProfileData] used by [StudentDashboardScreen].
  StudentProfileData toDashboardProfileData({
    String institution = 'MET Institute of Management',
  }) {
    return StudentProfileData(
      name: firstName.isNotEmpty ? firstName : fullName,
      rollNumber: studentId,
      institution: institution,
      programAndSemester: programAndSemester,
    );
  }
}
