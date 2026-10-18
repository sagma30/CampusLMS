import 'package:frontend/src/features/profile/models/student_profile_model.dart';
export 'package:frontend/src/features/profile/repositories/http_student_profile_repository.dart';

/// Abstract contract for student profile retrieval.
abstract class StudentProfileRepository {
  /// Fetches the profile of the currently authenticated student.
  Future<StudentProfile> getStudentProfile();
}

/// Demonstration in-memory mock implementation of [StudentProfileRepository].
class MockStudentProfileRepository implements StudentProfileRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;
  final StudentProfile? customProfile;

  const MockStudentProfileRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
    this.customProfile,
  });

  static const StudentProfile defaultMockProfile = StudentProfile(
    studentId: 'STU-2026-001',
    firstName: 'Saniya',
    lastName: 'Khan',
    collegeEmail: 'saniya.khan@campus.edu',
    programCode: 'BCA',
    programName: 'Bachelor of Computer Applications',
    academicYear: '2026-2027',
    semester: 5,
    division: 'A',
    isActive: true,
  );

  @override
  Future<StudentProfile> getStudentProfile() async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }

    if (shouldSimulateError) {
      throw Exception('Failed to load student profile');
    }

    return customProfile ?? defaultMockProfile;
  }
}
