import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/attendance/models/attendance_models.dart';
import 'package:frontend/src/features/attendance/repositories/attendance_repository.dart';

void main() {
  group('AttendanceDomainModels — Formulas and Immutability', () {
    test('Defensive immutability prevents modifying subjects and recent session collections', () {
      final mutableSessions = <LectureSessionRecord>[
        LectureSessionRecord(
          id: 's-1',
          courseOfferingId: 'offering-it305',
          sessionNumber: 1,
          topicTitle: 'Intro',
          sessionDate: DateTime(2026, 9, 1),
          startTime: '10:00 AM',
          endTime: '11:00 AM',
          status: SessionAttendanceStatus.present,
          sessionType: 'Theory',
          room: 'Room 405',
          teacherName: 'Dr. A. Verma',
        ),
      ];

      final subject = SubjectAttendance(
        courseOfferingId: 'offering-it305',
        courseCode: 'IT-305',
        courseTitle: 'Cloud Computing',
        teacherName: 'Dr. A. Verma',
        attendedSessions: 39,
        totalSessions: 50,
        recentSessionRecords: mutableSessions,
      );

      final overview = StudentAttendanceOverview(
        studentId: 'student-saniya',
        subjects: [subject],
      );

      // Attempting to mutate overview.subjects must throw UnsupportedError
      expect(
        () => overview.subjects.add(subject),
        throwsA(isA<UnsupportedError>()),
      );

      // Attempting to mutate subject.recentSessionRecords must throw UnsupportedError
      expect(
        () => subject.recentSessionRecords.clear(),
        throwsA(isA<UnsupportedError>()),
      );

      // Mutating original constructor list must NOT alter model instance
      mutableSessions.clear();
      expect(subject.recentSessionRecords.length, equals(1));
    });

    test('Formula 1: Current percentage calculation handles normal and zero-session cases', () {
      final normal = SubjectAttendance(
        courseOfferingId: 'offering-1',
        courseCode: 'C1',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 39,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(normal.percentage, equals(78.0));

      final zeroTotal = SubjectAttendance(
        courseOfferingId: 'offering-2',
        courseCode: 'C2',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 0,
        totalSessions: 0,
        recentSessionRecords: const [],
      );
      expect(zeroTotal.percentage, equals(0.0));
    });

    test('Formula 2: Sessions above minimum requirement handles surplus, exact, deficit, and zero sessions', () {
      // 39 attended of 50: minimum required = ceil(50 * 0.75) = 38. Surplus = 39 - 38 = +1
      final surplus = SubjectAttendance(
        courseOfferingId: 'offering-1',
        courseCode: 'C1',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 39,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(surplus.sessionsAboveMinimumRequirement, equals(1));

      // 38 attended of 50: minimum required = 38. Surplus = 38 - 38 = 0
      final exact = SubjectAttendance(
        courseOfferingId: 'offering-2',
        courseCode: 'C2',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 38,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(exact.sessionsAboveMinimumRequirement, equals(0));

      // 17 attended of 25: minimum required = ceil(25 * 0.75) = 19. Deficit = 17 - 19 = -2
      final deficit = SubjectAttendance(
        courseOfferingId: 'offering-3',
        courseCode: 'C3',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 17,
        totalSessions: 25,
        recentSessionRecords: const [],
      );
      expect(deficit.sessionsAboveMinimumRequirement, equals(-2));

      // 0 of 0 sessions: returns 0
      final zero = SubjectAttendance(
        courseOfferingId: 'offering-4',
        courseCode: 'C4',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 0,
        totalSessions: 0,
        recentSessionRecords: const [],
      );
      expect(zero.sessionsAboveMinimumRequirement, equals(0));
    });

    test('Formula 3: Maximum permissible future absences calculates exact cutoff buffer', () {
      // 39 attended of 50 (78.0%):
      // Floor((39 - 37.5) / 0.75) = Floor(1.5 / 0.75) = 2.
      // Verification: 39 / 52 = 75.0% (safe); 39 / 53 = 73.58% (below).
      final subject = SubjectAttendance(
        courseOfferingId: 'offering-it305',
        courseCode: 'IT-305',
        courseTitle: 'Cloud Computing',
        teacherName: 'Teacher',
        attendedSessions: 39,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(subject.maximumPermissibleAbsences, equals(2));

      // 38 attended of 50 (76.0%):
      // Floor((38 - 37.5) / 0.75) = Floor(0.5 / 0.75) = 0.
      // Missing even 1 more drops attendance to 38/51 = 74.5% < 75%.
      final tight = SubjectAttendance(
        courseOfferingId: 'offering-tight',
        courseCode: 'C-TIGHT',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 38,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(tight.maximumPermissibleAbsences, equals(0));

      // 17 attended of 25 (68.0%): Already below cutoff, so 0 additional absences allowed
      final below = SubjectAttendance(
        courseOfferingId: 'offering-below',
        courseCode: 'C-BELOW',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 17,
        totalSessions: 25,
        recentSessionRecords: const [],
      );
      expect(below.maximumPermissibleAbsences, equals(0));

      // Zero sessions case
      final zero = SubjectAttendance(
        courseOfferingId: 'offering-zero',
        courseCode: 'C-ZERO',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 0,
        totalSessions: 0,
        recentSessionRecords: const [],
      );
      expect(zero.maximumPermissibleAbsences, equals(0));
    });

    test('Formula 4: Additional consecutive attended sessions required to reach 75%', () {
      // 17 attended of 25 (68.0%):
      // Deficit = 3(25) - 4(17) = 75 - 68 = 7 consecutive sessions.
      // Verification: (17 + 7) / (25 + 7) = 24 / 32 = 75.0% (clears cutoff).
      // Attending only 6: 23 / 31 = 74.19% < 75%.
      final below = SubjectAttendance(
        courseOfferingId: 'offering-mg306',
        courseCode: 'MG-306',
        courseTitle: 'Entrepreneurship',
        teacherName: 'Teacher',
        attendedSessions: 17,
        totalSessions: 25,
        recentSessionRecords: const [],
      );
      expect(below.sessionsRequiredToReachCutoff, equals(7));

      // Already above cutoff (39/50 = 78.0%): requires 0 additional sessions
      final safe = SubjectAttendance(
        courseOfferingId: 'offering-safe',
        courseCode: 'C-SAFE',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 39,
        totalSessions: 50,
        recentSessionRecords: const [],
      );
      expect(safe.sessionsRequiredToReachCutoff, equals(0));

      // Zero sessions case
      final zero = SubjectAttendance(
        courseOfferingId: 'offering-zero',
        courseCode: 'C-ZERO',
        courseTitle: 'Title',
        teacherName: 'Teacher',
        attendedSessions: 0,
        totalSessions: 0,
        recentSessionRecords: const [],
      );
      expect(zero.sessionsRequiredToReachCutoff, equals(0));
    });

    test('Standing classification derives correct labels and cutoff boundaries', () {
      expect(AttendanceStanding.fromPercentage(92.0), equals(AttendanceStanding.good));
      expect(AttendanceStanding.fromPercentage(80.0), equals(AttendanceStanding.good));
      expect(AttendanceStanding.fromPercentage(79.9), equals(AttendanceStanding.nearCutoff));
      expect(AttendanceStanding.fromPercentage(75.0), equals(AttendanceStanding.nearCutoff));
      expect(AttendanceStanding.fromPercentage(74.9), equals(AttendanceStanding.attention));
      expect(AttendanceStanding.fromPercentage(68.0), equals(AttendanceStanding.attention));

      expect(AttendanceStanding.good.label, equals('Good'));
      expect(AttendanceStanding.nearCutoff.label, equals('Near cutoff'));
      expect(AttendanceStanding.attention.label, equals('Attention'));
    });
  });

  group('MockAttendanceRepository — Scoping, Fixtures, and History Filtering', () {
    late MockAttendanceRepository repository;

    setUp(() {
      repository = const MockAttendanceRepository();
    });

    test('Returns authoritative dynamic aggregate and 5 BCA Semester V subjects for student-saniya', () async {
      final overview = await repository.getAttendanceOverview(
        studentId: 'student-saniya',
      );

      expect(overview.isDemonstrationData, isTrue);
      expect(overview.activeModulesCount, equals(5));
      expect(overview.subjects.length, equals(5));

      // Authoritative sum: 46 + 42 + 39 + 43 + 17 = 187
      expect(overview.overallAttended, equals(187));
      // Authoritative total: 50 + 50 + 50 + 50 + 25 = 225
      expect(overview.overallTotal, equals(225));
      expect(overview.overallAbsent, equals(38));

      // 187 / 225 = 83.111%
      expect(overview.overallPercentage, closeTo(83.11, 0.05));
      expect(overview.overallStanding, equals(AttendanceStanding.good));

      // Verify all individual subjects are flagged as demonstration data
      for (final subject in overview.subjects) {
        expect(subject.isDemonstrationData, isTrue);
      }
    });

    test('Guarantees strict student isolation: unknown student receives empty overview', () async {
      final unknown = await repository.getAttendanceOverview(
        studentId: 'unknown-student-999',
      );

      expect(unknown.subjects, isEmpty);
      expect(unknown.overallAttended, equals(0));
      expect(unknown.overallTotal, equals(0));
      expect(unknown.overallPercentage, equals(0.0));
      expect(unknown.activeModulesCount, equals(0));
    });

    test('Guarantees empty student isolation: empty string and student-empty return zero subjects', () async {
      for (final id in ['', '  ', 'student-empty']) {
        final result = await repository.getAttendanceOverview(studentId: id);
        expect(result.subjects, isEmpty);
        expect(result.overallAttended, equals(0));
        expect(result.overallTotal, equals(0));
        expect(result.overallPercentage, equals(0.0));
      }
    });

    test('Supports Saniya demonstration ID aliases with normalization and trim', () async {
      final aliases = [
        'student-saniya',
        'saniya',
        'Saniya',
        '24',
        '#24',
        'met-2024-8841',
        'MET-2024-8841',
        '  MET-2024-8841  ',
      ];

      for (final alias in aliases) {
        final result = await repository.getAttendanceOverview(studentId: alias);
        expect(result.subjects.length, equals(5), reason: 'Failed for alias: $alias');
        expect(result.overallAttended, equals(187), reason: 'Failed for alias: $alias');
        expect(result.overallTotal, equals(225), reason: 'Failed for alias: $alias');
        expect(result.overallPercentage, closeTo(83.11, 0.05));
      }
    });

    test('Arbitrary interactive demo logins gracefully fall back to Saniya demonstration subjects', () async {
      final demoIds = ['STU-2024-889', 'demo-student', 'demo-user-1'];

      for (final id in demoIds) {
        final result = await repository.getAttendanceOverview(studentId: id);
        expect(result.subjects.length, equals(5));
        expect(result.overallAttended, equals(187));
        expect(result.overallTotal, equals(225));
      }
    });

    test('Subject detail retrieval returns Cloud Computing with sample session logs', () async {
      final cloudSubject = await repository.getSubjectAttendance(
        studentId: 'student-saniya',
        courseOfferingId: 'offering-it305',
      );

      expect(cloudSubject, isNotNull);
      expect(cloudSubject!.courseCode, equals('MJE-301-ECC'));
      expect(cloudSubject.courseTitle, equals('Cloud Computing'));
      expect(cloudSubject.attendedSessions, equals(39));
      expect(cloudSubject.totalSessions, equals(50));
      expect(cloudSubject.percentage, equals(78.0));
      expect(cloudSubject.standing, equals(AttendanceStanding.nearCutoff));

      // Distinguishes the 6 recent sample history logs from 50 cumulative total held
      expect(cloudSubject.recentSessionRecords.length, equals(6));
      expect(cloudSubject.hasCompleteSessionLog, isFalse);

      // Verifies reverse-chronological ordering (newest first)
      expect(cloudSubject.recentSessionRecords.first.sessionNumber, equals(50));
      expect(cloudSubject.recentSessionRecords.last.sessionNumber, equals(45));
    });

    test('Subject history filtering correctly isolates present and absent sessions', () async {
      final allSessions = await repository.getSubjectHistory(
        studentId: 'student-saniya',
        courseOfferingId: 'offering-it305',
        filter: AttendanceFilter.all,
      );
      expect(allSessions.length, equals(6));

      final presentSessions = await repository.getSubjectHistory(
        studentId: 'student-saniya',
        courseOfferingId: 'offering-it305',
        filter: AttendanceFilter.present,
      );
      expect(presentSessions.length, equals(4));
      for (final s in presentSessions) {
        expect(s.isPresent, isTrue);
        expect(s.status, equals(SessionAttendanceStatus.present));
      }

      final absentSessions = await repository.getSubjectHistory(
        studentId: 'student-saniya',
        courseOfferingId: 'offering-it305',
        filter: AttendanceFilter.absent,
      );
      expect(absentSessions.length, equals(2));
      for (final s in absentSessions) {
        expect(s.isAbsent, isTrue);
        expect(s.status, equals(SessionAttendanceStatus.absent));
      }
    });

    test('Error simulation throws AttendanceException when shouldSimulateError is true', () async {
      const errorRepo = MockAttendanceRepository(shouldSimulateError: true);

      expect(
        () => errorRepo.getAttendanceOverview(studentId: 'student-saniya'),
        throwsA(isA<AttendanceException>()),
      );

      expect(
        () => errorRepo.getSubjectAttendance(
          studentId: 'student-saniya',
          courseOfferingId: 'offering-it305',
        ),
        throwsA(isA<AttendanceException>()),
      );

      expect(
        () => errorRepo.getSubjectHistory(
          studentId: 'student-saniya',
          courseOfferingId: 'offering-it305',
        ),
        throwsA(isA<AttendanceException>()),
      );
    });
  });
}
