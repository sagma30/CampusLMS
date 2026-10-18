import 'package:frontend/src/core/network/api_exceptions.dart';

/// Supported user roles in Campus LMS.
enum UserRole {
  student,
  teacher,
  admin,
  unknown;

  static UserRole fromString(String? role) {
    switch (role?.trim().toUpperCase()) {
      case 'STUDENT':
      case 'ROLE_STUDENT':
        return UserRole.student;
      case 'TEACHER':
      case 'ROLE_TEACHER':
        return UserRole.teacher;
      case 'ADMIN':
      case 'ROLE_ADMIN':
        return UserRole.admin;
      default:
        return UserRole.unknown;
    }
  }

  String get roleCode {
    switch (this) {
      case UserRole.student:
        return 'STUDENT';
      case UserRole.teacher:
        return 'TEACHER';
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.unknown:
        return 'UNKNOWN';
    }
  }
}

/// Represents the successful authentication response from POST /api/auth/login.
class LoginResponseModel {
  final String token;
  final String tokenType;
  final int expiresIn;
  final int userId;
  final UserRole role;
  final String rawRole;
  final String email;
  final String identifier;

  const LoginResponseModel({
    required this.token,
    this.tokenType = 'Bearer',
    required this.expiresIn,
    required this.userId,
    required this.role,
    required this.rawRole,
    required this.email,
    required this.identifier,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final dynamic tokenVal = json['token'];
    if (tokenVal == null || tokenVal is! String || tokenVal.isEmpty) {
      throw const MalformedResponseException('Login response is missing a valid token');
    }

    final dynamic roleVal = json['role'];
    if (roleVal == null || roleVal is! String || roleVal.isEmpty) {
      throw const MalformedResponseException('Login response is missing a valid role');
    }

    final dynamic userIdVal = json['userId'];
    int parsedUserId = 0;
    if (userIdVal is num) {
      parsedUserId = userIdVal.toInt();
    } else if (userIdVal is String) {
      parsedUserId = int.tryParse(userIdVal) ?? 0;
    }

    final dynamic expiresInVal = json['expiresIn'];
    int parsedExpiresIn = 86400;
    if (expiresInVal is num) {
      parsedExpiresIn = expiresInVal.toInt();
    } else if (expiresInVal is String) {
      parsedExpiresIn = int.tryParse(expiresInVal) ?? 86400;
    }

    return LoginResponseModel(
      token: tokenVal,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      expiresIn: parsedExpiresIn,
      userId: parsedUserId,
      role: UserRole.fromString(roleVal),
      rawRole: roleVal,
      email: json['email'] as String? ?? '',
      identifier: json['identifier'] as String? ?? '',
    );
  }
}

/// Represents the authenticated user identity returned from GET /api/auth/me.
class CurrentUserModel {
  final int userId;
  final String email;
  final UserRole role;
  final String rawRole;
  final bool isActive;

  const CurrentUserModel({
    required this.userId,
    required this.email,
    required this.role,
    required this.rawRole,
    required this.isActive,
  });

  factory CurrentUserModel.fromJson(Map<String, dynamic> json) {
    final dynamic userIdVal = json['userId'];
    int parsedUserId = 0;
    if (userIdVal is num) {
      parsedUserId = userIdVal.toInt();
    } else if (userIdVal is String) {
      parsedUserId = int.tryParse(userIdVal) ?? 0;
    }

    final String rawRole = json['role'] as String? ?? 'UNKNOWN';

    return CurrentUserModel(
      userId: parsedUserId,
      email: json['email'] as String? ?? '',
      role: UserRole.fromString(rawRole),
      rawRole: rawRole,
      isActive: json['isActive'] as bool? ?? false,
    );
  }
}
