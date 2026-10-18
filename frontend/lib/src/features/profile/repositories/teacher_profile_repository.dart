import 'package:frontend/src/features/profile/models/teacher_profile_model.dart';
export 'package:frontend/src/features/profile/repositories/http_teacher_profile_repository.dart';

/// Abstract contract for teacher profile retrieval.
abstract class TeacherProfileRepository {
  /// Fetches the profile of the currently authenticated teacher.
  Future<TeacherProfile> getTeacherProfile();
}

/// Demonstration in-memory mock implementation of [TeacherProfileRepository].
class MockTeacherProfileRepository implements TeacherProfileRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;
  final TeacherProfile? customProfile;

  const MockTeacherProfileRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
    this.customProfile,
  });

  static TeacherProfile createDefaultMockProfile({
    String employeeId = 'TCH-2026-001',
    String firstName = 'Rajesh',
    String lastName = 'Sharma',
    String email = 'rajesh.sharma@campus.edu',
  }) {
    return TeacherProfile(
      id: 1,
      userId: 2,
      employeeId: employeeId,
      firstName: firstName,
      lastName: lastName,
      fullName: '$firstName $lastName'.trim(),
      email: email,
      departmentCode: 'COMP_APP',
      departmentName: 'Computer Applications',
      qualification: 'M.Tech, Ph.D in Computer Science',
      isActive: true,
    );
  }

  static const TeacherProfile defaultMockProfile = TeacherProfile(
    id: 1,
    userId: 2,
    employeeId: 'TCH-2026-001',
    firstName: 'Rajesh',
    lastName: 'Sharma',
    fullName: 'Rajesh Sharma',
    email: 'rajesh.sharma@campus.edu',
    departmentCode: 'COMP_APP',
    departmentName: 'Computer Applications',
    qualification: 'M.Tech, Ph.D in Computer Science',
    isActive: true,
  );

  @override
  Future<TeacherProfile> getTeacherProfile() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldSimulateError) {
      throw Exception('Failed to load teacher profile');
    }

    return customProfile ?? defaultMockProfile;
  }
}
