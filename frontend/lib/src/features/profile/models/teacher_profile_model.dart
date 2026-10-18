/// Authoritative teacher profile model returned by `GET /api/teacher/profile`.
class TeacherProfile {
  final int id;
  final int userId;
  final String employeeId;
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String departmentCode;
  final String departmentName;
  final String qualification;
  final bool isActive;

  const TeacherProfile({
    required this.id,
    required this.userId,
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.departmentCode,
    required this.departmentName,
    required this.qualification,
    this.isActive = true,
  });

  /// Avatar initial (e.g. 'R' for Rajesh)
  String get avatarInitial {
    final trimmedName = fullName.trim();
    if (trimmedName.isNotEmpty) {
      return trimmedName[0].toUpperCase();
    }
    if (firstName.trim().isNotEmpty) {
      return firstName.trim()[0].toUpperCase();
    }
    return 'T';
  }

  factory TeacherProfile.fromJson(Map<String, dynamic> json) {
    final first = json['firstName'] as String? ?? '';
    final last = json['lastName'] as String? ?? '';
    final computedFullName =
        (json['fullName'] as String?)?.trim() ?? '$first $last'.trim();

    return TeacherProfile(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      employeeId: json['employeeId'] as String? ?? '',
      firstName: first,
      lastName: last,
      fullName: computedFullName.isNotEmpty ? computedFullName : 'Faculty Member',
      email: json['email'] as String? ?? '',
      departmentCode: json['departmentCode'] as String? ?? '',
      departmentName: json['departmentName'] as String? ?? '',
      qualification: json['qualification'] as String? ?? '',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'employeeId': employeeId,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'email': email,
      'departmentCode': departmentCode,
      'departmentName': departmentName,
      'qualification': qualification,
      'isActive': isActive,
    };
  }
}
