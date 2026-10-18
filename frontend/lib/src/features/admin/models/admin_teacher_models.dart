import 'package:flutter/foundation.dart';

/// Request payload for provisioning a new faculty (teacher) account.
@immutable
class CreateTeacherRequest {
  final String employeeId;
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final String departmentCode;
  final String? qualification;

  const CreateTeacherRequest({
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.departmentCode,
    this.qualification,
  });

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId.trim(),
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim().toLowerCase(),
      'password': password,
      'departmentCode': departmentCode.trim(),
      if (qualification != null && qualification!.trim().isNotEmpty)
        'qualification': qualification!.trim(),
    };
  }
}

/// Request payload for updating editable faculty details.
/// Note: employeeId and email are immutable in this phase.
@immutable
class UpdateTeacherRequest {
  final String firstName;
  final String lastName;
  final String departmentCode;
  final String? qualification;

  const UpdateTeacherRequest({
    required this.firstName,
    required this.lastName,
    required this.departmentCode,
    this.qualification,
  });

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'departmentCode': departmentCode.trim(),
      if (qualification != null && qualification!.trim().isNotEmpty)
        'qualification': qualification!.trim(),
    };
  }
}

/// Response payload representing a faculty member in admin directory and management views.
@immutable
class AdminTeacherResponse {
  final int id;
  final int userId;
  final String employeeId;
  final String firstName;
  final String lastName;
  final String email;
  final String departmentCode;
  final String departmentName;
  final String? qualification;
  final bool isActive;
  final DateTime? createdAt;

  const AdminTeacherResponse({
    required this.id,
    required this.userId,
    required this.employeeId,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.departmentCode,
    required this.departmentName,
    this.qualification,
    required this.isActive,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  factory AdminTeacherResponse.fromJson(Map<String, dynamic> json) {
    DateTime? parsedCreatedAt;
    if (json['createdAt'] != null) {
      try {
        parsedCreatedAt = DateTime.parse(json['createdAt'] as String);
      } catch (_) {
        // Fallback if parsing timestamp fails
      }
    }

    return AdminTeacherResponse(
      id: json['id'] as int? ?? 0,
      userId: json['userId'] as int? ?? 0,
      employeeId: json['employeeId'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      departmentCode: json['departmentCode'] as String? ?? '',
      departmentName: json['departmentName'] as String? ?? '',
      qualification: json['qualification'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: parsedCreatedAt,
    );
  }
}

/// Department model for admin dropdown selection.
@immutable
class DepartmentItem {
  final int id;
  final String code;
  final String name;

  const DepartmentItem({
    required this.id,
    required this.code,
    required this.name,
  });

  factory DepartmentItem.fromJson(Map<String, dynamic> json) {
    return DepartmentItem(
      id: json['id'] as int? ?? 0,
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}
