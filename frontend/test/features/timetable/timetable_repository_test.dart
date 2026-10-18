import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/features/timetable/models/timetable_models.dart';
import 'package:frontend/src/features/timetable/repositories/timetable_repository.dart';

void main() {
  group('TimetableDomainModels — Immutability and Helper Logic', () {
    test('DailyTimetable defensively copies and wraps lectures in an unmodifiable list', () {
      final mutableList = <TimetableLecture>[
        const TimetableLecture(
          id: 'test-1',
          courseOfferingId: 'offering-cs301',
          courseCode: 'CS-301',
          courseTitle: 'Software Engineering',
          teacherName: 'Prof. R. Sharma',
          room: 'Room 402',
          day: TimetableDay.monday,
          type: LectureType.theory,
          startHour: 9,
          startMinute: 0,
          endHour: 10,
          endMinute: 30,
        ),
      ];

      final daily = DailyTimetable(
        day: TimetableDay.monday,
        lectures: mutableList,
      );

      // Attempting to mutate daily.lectures directly must throw UnsupportedError
      expect(
        () => daily.lectures.add(
          const TimetableLecture(
            id: 'test-2',
            courseOfferingId: 'offering-mj302',
            courseCode: 'MJ-302',
            courseTitle: 'UI/UX Design',
            teacherName: 'Mrs. Shubhangi Phade',
            room: 'Room 402',
            day: TimetableDay.monday,
            type: LectureType.theory,
            startHour: 11,
            startMinute: 0,
            endHour: 12,
            endMinute: 30,
          ),
        ),
        throwsA(isA<UnsupportedError>()),
      );

      expect(() => daily.lectures.clear(), throwsA(isA<UnsupportedError>()));

      // Mutating the original input list must NOT affect the DailyTimetable instance
      mutableList.clear();
      expect(daily.lectures.length, equals(1));
      expect(daily.totalLectures, equals(1));
      expect(daily.isNotEmpty, isTrue);
    });

    test('DailyTimetable automatically sorts lectures in ascending chronological order', () {
      const afternoonLecture = TimetableLecture(
        id: 'test-afternoon',
        courseOfferingId: 'offering-cs301',
        courseCode: 'CS-301',
        courseTitle: 'Software Engineering',
        teacherName: 'Prof. R. Sharma',
        room: 'Room 402',
        day: TimetableDay.monday,
        type: LectureType.theory,
        startHour: 14,
        startMinute: 0,
        endHour: 15,
        endMinute: 30,
      );

      const morningLecture = TimetableLecture(
        id: 'test-morning',
        courseOfferingId: 'offering-mj302',
        courseCode: 'MJ-302',
        courseTitle: 'UI/UX Design',
        teacherName: 'Mrs. Shubhangi Phade',
        room: 'Room 402',
        day: TimetableDay.monday,
        type: LectureType.theory,
        startHour: 9,
        startMinute: 0,
        endHour: 10,
        endMinute: 30,
      );

      final daily = DailyTimetable(
        day: TimetableDay.monday,
        // Provided in reverse chronological order
        lectures: [afternoonLecture, morningLecture],
      );

      expect(daily.lectures.first.id, equals('test-morning'));
      expect(daily.lectures.last.id, equals('test-afternoon'));
      expect(
        daily.lectures.first.startMinutesFromMidnight,
        lessThan(daily.lectures.last.startMinutesFromMidnight),
      );
    });

    test('WeeklyTimetable wraps dailySchedules in an unmodifiable map', () {
      final mutableMap = <TimetableDay, DailyTimetable>{
        TimetableDay.monday: DailyTimetable.empty(TimetableDay.monday),
      };

      final weekly = WeeklyTimetable(
        studentId: 'student-saniya',
        academicTerm: 'BCA Semester V',
        dailySchedules: mutableMap,
      );

      // Attempting to mutate weekly.dailySchedules directly must throw UnsupportedError
      expect(
        () => weekly.dailySchedules[TimetableDay.tuesday] =
            DailyTimetable.empty(TimetableDay.tuesday),
        throwsA(isA<UnsupportedError>()),
      );

      expect(() => weekly.dailySchedules.clear(), throwsA(isA<UnsupportedError>()));

      // Mutating original input map must NOT affect WeeklyTimetable instance
      mutableMap.clear();
      expect(weekly.dailySchedules.containsKey(TimetableDay.monday), isTrue);
    });

    test('TimetableLecture correctly computes durations and formatted time strings', () {
      const lecture = TimetableLecture(
        id: 'test-calc',
        courseOfferingId: 'offering-cs304p',
        courseCode: 'CS-304P',
        courseTitle: 'Java LAB (P)',
        teacherName: 'ND & Ms. Sujata Kangune',
        room: 'Lab 2',
        day: TimetableDay.monday,
        type: LectureType.lab,
        startHour: 11,
        startMinute: 0,
        endHour: 13,
        endMinute: 0,
        isDemonstrationData: true,
      );

      expect(lecture.startMinutesFromMidnight, equals(660)); // 11 * 60
      expect(lecture.endMinutesFromMidnight, equals(780)); // 13 * 60
      expect(lecture.durationMinutes, equals(120));
      expect(lecture.formattedTimeRange, equals('11:00 AM - 1:00 PM'));
      expect(lecture.isDemonstrationData, isTrue);
    });

    test('TimetableDay enum labels and fromDateTime conversion cover all 7 days', () {
      expect(TimetableDay.monday.label, equals('Monday'));
      expect(TimetableDay.monday.shortLabel, equals('Mon'));
      expect(TimetableDay.sunday.label, equals('Sunday'));
      expect(TimetableDay.sunday.shortLabel, equals('Sun'));

      // 2026-10-12 is Monday
      expect(TimetableDay.fromDateTime(DateTime(2026, 10, 12)), equals(TimetableDay.monday));
      // 2026-10-17 is Saturday
      expect(TimetableDay.fromDateTime(DateTime(2026, 10, 17)), equals(TimetableDay.saturday));
      // 2026-10-18 is Sunday
      expect(TimetableDay.fromDateTime(DateTime(2026, 10, 18)), equals(TimetableDay.sunday));
    });
  });

  group('MockTimetableRepository — Student Isolation and Fixture Integrity', () {
    late MockTimetableRepository repository;

    setUp(() {
      repository = const MockTimetableRepository();
    });

    test('Returns populated schedule for established student student-saniya', () async {
      final mondaySchedule = await repository.getScheduleForDay(
        studentId: 'student-saniya',
        day: TimetableDay.monday,
      );

      expect(mondaySchedule.isEmpty, isFalse);
      expect(mondaySchedule.totalLectures, equals(3));
      expect(mondaySchedule.isDemonstrationData, isTrue);

      final lectureCodes = mondaySchedule.lectures.map((l) => l.courseCode).toList();
      expect(lectureCodes, containsAll(['MJ-302', 'CS-304P', 'CS-301']));

      // All lectures must have demonstration flag set to true
      for (final lecture in mondaySchedule.lectures) {
        expect(lecture.isDemonstrationData, isTrue);
      }
    });

    test('Guarantees strict student isolation: unknown student ID receives empty schedule', () async {
      final unknownStudentSchedule = await repository.getScheduleForDay(
        studentId: 'unknown-student-999',
        day: TimetableDay.monday,
      );

      expect(unknownStudentSchedule.isEmpty, isTrue);
      expect(unknownStudentSchedule.totalLectures, equals(0));
      expect(unknownStudentSchedule.lectures, isEmpty);
      expect(unknownStudentSchedule.isDemonstrationData, isTrue);

      final unknownWeekly = await repository.getWeeklySchedule(
        studentId: 'unknown-student-999',
      );

      expect(unknownWeekly.totalWeeklyLectures, equals(0));
      for (final day in TimetableDay.values) {
        expect(unknownWeekly.getSchedule(day).isEmpty, isTrue);
      }
    });

    test('Guarantees empty student isolation: empty string and student-empty return zero lectures', () async {
      for (final id in ['', '  ', 'student-empty']) {
        final monday = await repository.getScheduleForDay(
          studentId: id,
          day: TimetableDay.monday,
        );
        expect(monday.isEmpty, isTrue);
        expect(monday.totalLectures, equals(0));

        final weekly = await repository.getWeeklySchedule(studentId: id);
        expect(weekly.totalWeeklyLectures, equals(0));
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
        final monday = await repository.getScheduleForDay(
          studentId: alias,
          day: TimetableDay.monday,
        );
        expect(monday.totalLectures, equals(3), reason: 'Failed for alias: $alias');

        final weekly = await repository.getWeeklySchedule(studentId: alias);
        expect(weekly.totalWeeklyLectures, equals(13), reason: 'Failed for alias: $alias');
      }
    });

    test('Arbitrary interactive demo logins gracefully fall back to Saniya demonstration schedule', () async {
      final demoIds = ['STU-2024-889', 'demo-student', 'demo-user-1'];

      for (final id in demoIds) {
        final monday = await repository.getScheduleForDay(
          studentId: id,
          day: TimetableDay.monday,
        );
        expect(monday.totalLectures, equals(3));

        final weekly = await repository.getWeeklySchedule(studentId: id);
        expect(weekly.totalWeeklyLectures, equals(13));
      }
    });

    test('Student data isolation with custom fixtures ensures no data leakage between students', () async {
      const customLectures = {
        'student-alice': [
          TimetableLecture(
            id: 'alice-1',
            courseOfferingId: 'offering-cs301',
            courseCode: 'CS-301',
            courseTitle: 'Software Engineering',
            teacherName: 'Prof. R. Sharma',
            room: 'Room 402',
            day: TimetableDay.monday,
            type: LectureType.theory,
            startHour: 9,
            startMinute: 0,
            endHour: 10,
            endMinute: 30,
          ),
        ],
      };

      final customRepo = MockTimetableRepository(
        customStudentLectures: customLectures,
      );

      final aliceMonday = await customRepo.getScheduleForDay(
        studentId: 'student-alice',
        day: TimetableDay.monday,
      );
      expect(aliceMonday.totalLectures, equals(1));

      final bobMonday = await customRepo.getScheduleForDay(
        studentId: 'student-bob',
        day: TimetableDay.monday,
      );
      expect(bobMonday.isEmpty, isTrue);
      expect(bobMonday.totalLectures, equals(0));
    });

    test('Day filtering correctly isolates lectures by day and handles empty days without error', () async {
      final tuesdaySchedule = await repository.getScheduleForDay(
        studentId: 'student-saniya',
        day: TimetableDay.tuesday,
      );
      expect(tuesdaySchedule.totalLectures, equals(2));
      for (final l in tuesdaySchedule.lectures) {
        expect(l.day, equals(TimetableDay.tuesday));
      }

      final sundaySchedule = await repository.getScheduleForDay(
        studentId: 'student-saniya',
        day: TimetableDay.sunday,
      );
      expect(sundaySchedule.isEmpty, isTrue);
      expect(sundaySchedule.totalLectures, equals(0));
      expect(sundaySchedule.lectures, isEmpty);
    });

    test('getWeeklySchedule returns all seven days and aggregates weekly lectures', () async {
      final weekly = await repository.getWeeklySchedule(
        studentId: 'student-saniya',
      );

      expect(weekly.studentId, equals('student-saniya'));
      expect(weekly.academicTerm, equals('BCA Semester V'));
      expect(weekly.isDemonstrationData, isTrue);
      expect(weekly.dailySchedules.length, equals(7));

      // Check all 7 days are present in map
      for (final day in TimetableDay.values) {
        expect(weekly.dailySchedules.containsKey(day), isTrue);
      }

      // Monday (3) + Tuesday (2) + Wednesday (3) + Thursday (2) + Friday (2) + Saturday (1) + Sunday (0) = 13
      expect(weekly.totalWeeklyLectures, equals(13));
      expect(weekly.getSchedule(TimetableDay.sunday).isEmpty, isTrue);
    });

    test('Deterministic getTodaySchedule resolves day correctly using referenceDate', () async {
      // 2026-10-12 is a Monday
      final mondayRefDate = DateTime(2026, 10, 12, 10, 0);
      final mondayToday = await repository.getTodaySchedule(
        studentId: 'student-saniya',
        referenceDate: mondayRefDate,
      );
      expect(mondayToday.day, equals(TimetableDay.monday));
      expect(mondayToday.date, equals(mondayRefDate));
      expect(mondayToday.totalLectures, equals(3));

      // 2026-10-18 is a Sunday
      final sundayRefDate = DateTime(2026, 10, 18, 14, 0);
      final sundayToday = await repository.getTodaySchedule(
        studentId: 'student-saniya',
        referenceDate: sundayRefDate,
      );
      expect(sundayToday.day, equals(TimetableDay.sunday));
      expect(sundayToday.date, equals(sundayRefDate));
      expect(sundayToday.isEmpty, isTrue);
      expect(sundayToday.totalLectures, equals(0));
    });

    test('Error simulation throws TimetableException when shouldSimulateError is true', () async {
      const errorRepo = MockTimetableRepository(shouldSimulateError: true);

      expect(
        () => errorRepo.getScheduleForDay(
          studentId: 'student-saniya',
          day: TimetableDay.monday,
        ),
        throwsA(isA<TimetableException>()),
      );

      expect(
        () => errorRepo.getWeeklySchedule(studentId: 'student-saniya'),
        throwsA(isA<TimetableException>()),
      );

      expect(
        () => errorRepo.getTodaySchedule(
          studentId: 'student-saniya',
          referenceDate: DateTime(2026, 10, 12),
        ),
        throwsA(isA<TimetableException>()),
      );
    });
  });
}
