import 'dart:async';

import 'package:frontend/src/features/timetable/models/timetable_models.dart';

/// Abstract contract for student timetable schedule access.
///
/// Designed to align with future Spring Boot backend endpoints:
/// - `GET /api/students/{studentId}/timetable/today`
/// - `GET /api/students/{studentId}/timetable/week`
/// - `GET /api/students/{studentId}/timetable?day={day}`
abstract class TimetableRepository {
  /// Retrieves the schedule for a specific day of the week for [studentId].
  ///
  /// Optional [referenceDate] enables deterministic calendar date resolution.
  Future<DailyTimetable> getScheduleForDay({
    required String studentId,
    required TimetableDay day,
    DateTime? referenceDate,
  });

  /// Retrieves today's schedule for [studentId].
  ///
  /// Optional [referenceDate] provides a deterministic anchor date for testing.
  Future<DailyTimetable> getTodaySchedule({
    required String studentId,
    DateTime? referenceDate,
  });

  /// Retrieves the full weekly schedule (all 7 days) for [studentId].
  ///
  /// Optional [referenceDate] can be provided for date anchoring.
  Future<WeeklyTimetable> getWeeklySchedule({
    required String studentId,
    DateTime? referenceDate,
  });
}

/// [DEMONSTRATION ONLY]: In-memory mock repository providing student timetable schedules.
///
/// DISCLAIMER: The timetable fixtures below are purely fictional demonstration data
/// created for client presentation, data modeling, and test verification for BCA Semester V.
/// They DO NOT represent the official academic timetable of MET Institute of Management.
/// Monday–Saturday is a temporary mock assumption only; the domain models and repository
/// support all seven days natively, including an empty Sunday.
class MockTimetableRepository implements TimetableRepository {
  final Duration simulatedDelay;
  final bool shouldSimulateError;
  final Map<String, List<TimetableLecture>>? customStudentLectures;

  const MockTimetableRepository({
    this.simulatedDelay = Duration.zero,
    this.shouldSimulateError = false,
    this.customStudentLectures,
  });

  /// The established enrolled student ID for demonstration workflows.
  static const String defaultDemonstrationStudentId = 'student-saniya';

  @override
  Future<DailyTimetable> getScheduleForDay({
    required String studentId,
    required TimetableDay day,
    DateTime? referenceDate,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw const TimetableException(
        'Simulated error while retrieving timetable for the requested day.',
      );
    }

    final lecturesForStudent = _getLecturesForStudent(studentId);
    final dayLectures =
        lecturesForStudent.where((lecture) => lecture.day == day).toList();

    return DailyTimetable(
      day: day,
      date: referenceDate,
      lectures: dayLectures,
      isDemonstrationData: true,
    );
  }

  @override
  Future<DailyTimetable> getTodaySchedule({
    required String studentId,
    DateTime? referenceDate,
  }) async {
    final effectiveDate = referenceDate ?? DateTime.now();
    final day = TimetableDay.fromDateTime(effectiveDate);
    return getScheduleForDay(
      studentId: studentId,
      day: day,
      referenceDate: effectiveDate,
    );
  }

  @override
  Future<WeeklyTimetable> getWeeklySchedule({
    required String studentId,
    DateTime? referenceDate,
  }) async {
    if (simulatedDelay > Duration.zero) {
      await Future<void>.delayed(simulatedDelay);
    }
    if (shouldSimulateError) {
      throw const TimetableException(
        'Simulated error while retrieving full weekly timetable.',
      );
    }

    final dailyMap = <TimetableDay, DailyTimetable>{};
    for (final day in TimetableDay.values) {
      final lecturesForStudent = _getLecturesForStudent(studentId);
      final dayLectures =
          lecturesForStudent.where((l) => l.day == day).toList();

      dailyMap[day] = DailyTimetable(
        day: day,
        date: referenceDate,
        lectures: dayLectures,
        isDemonstrationData: true,
      );
    }

    return WeeklyTimetable(
      studentId: studentId,
      academicTerm: 'BCA Semester V',
      dailySchedules: dailyMap,
      isDemonstrationData: true,
    );
  }

  /// Resolves lectures scoped to [studentId].
  ///
  /// Supports demonstration ID aliases and fallbacks aligned with [MockCoursesRepository]
  /// and [MockAttendanceRepository], while preserving strict isolation for explicit
  /// empty or unknown student test IDs.
  List<TimetableLecture> _getLecturesForStudent(String studentId) {
    if (customStudentLectures != null) {
      final normalizedId = studentId.toLowerCase().trim();
      return customStudentLectures![studentId] ??
          customStudentLectures![normalizedId] ??
          const <TimetableLecture>[];
    }

    final normalizedId = studentId.toLowerCase().trim();
    if (normalizedId == defaultDemonstrationStudentId ||
        normalizedId == 'saniya' ||
        normalizedId == '24' ||
        normalizedId == '#24' ||
        normalizedId == 'met-2024-8841') {
      return _defaultSaniyaSchedule;
    } else if (normalizedId.isEmpty ||
        normalizedId == 'student-empty' ||
        normalizedId.startsWith('unknown-')) {
      // Explicit isolation for unenrolled, fresh, or unknown test student IDs
      return const <TimetableLecture>[];
    }

    // Fallback: If an ordinary interactive demo ID is entered (e.g. college login ID), default to Saniya's schedule
    return _defaultSaniyaSchedule;
  }

  /// Default demonstration lectures for student 'student-saniya' (BCA Semester V).
  ///
  /// Mapped directly to the 5 confirmed enrolled courses:
  /// - MJ-302 UI/UX Design (offering-mj302)
  /// - CS-304P Java LAB (P) (offering-cs304p)
  /// - CS-301 Software Engineering (offering-cs301)
  /// - IT-305 Cloud Computing (offering-it305)
  /// - MG-306 Entrepreneurship & Management (offering-mg306)
  static const List<TimetableLecture> _defaultSaniyaSchedule = [
    // --- Monday ---
    TimetableLecture(
      id: 'tt-mon-1',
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
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-mon-2',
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
    ),
    TimetableLecture(
      id: 'tt-mon-3',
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
      isDemonstrationData: true,
    ),

    // --- Tuesday ---
    TimetableLecture(
      id: 'tt-tue-1',
      courseOfferingId: 'offering-it305',
      courseCode: 'IT-305',
      courseTitle: 'Cloud Computing',
      teacherName: 'Dr. A. Verma',
      room: 'Room 405',
      day: TimetableDay.tuesday,
      type: LectureType.theory,
      startHour: 9,
      startMinute: 30,
      endHour: 11,
      endMinute: 0,
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-tue-2',
      courseOfferingId: 'offering-mg306',
      courseCode: 'MG-306',
      courseTitle: 'Entrepreneurship & Management',
      teacherName: 'Dr. K. Mehta',
      room: 'Room 401',
      day: TimetableDay.tuesday,
      type: LectureType.theory,
      startHour: 11,
      startMinute: 30,
      endHour: 13,
      endMinute: 0,
      isDemonstrationData: true,
    ),

    // --- Wednesday ---
    TimetableLecture(
      id: 'tt-wed-1',
      courseOfferingId: 'offering-cs301',
      courseCode: 'CS-301',
      courseTitle: 'Software Engineering',
      teacherName: 'Prof. R. Sharma',
      room: 'Room 402',
      day: TimetableDay.wednesday,
      type: LectureType.theory,
      startHour: 9,
      startMinute: 0,
      endHour: 10,
      endMinute: 30,
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-wed-2',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      teacherName: 'Mrs. Shubhangi Phade',
      room: 'Room 402',
      day: TimetableDay.wednesday,
      type: LectureType.theory,
      startHour: 11,
      startMinute: 0,
      endHour: 12,
      endMinute: 30,
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-wed-3',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Java LAB (P)',
      teacherName: 'ND & Ms. Sujata Kangune',
      room: 'Lab 2',
      day: TimetableDay.wednesday,
      type: LectureType.lab,
      startHour: 13,
      startMinute: 30,
      endHour: 15,
      endMinute: 30,
      isDemonstrationData: true,
    ),

    // --- Thursday ---
    TimetableLecture(
      id: 'tt-thu-1',
      courseOfferingId: 'offering-it305',
      courseCode: 'IT-305',
      courseTitle: 'Cloud Computing',
      teacherName: 'Dr. A. Verma',
      room: 'Room 405',
      day: TimetableDay.thursday,
      type: LectureType.theory,
      startHour: 10,
      startMinute: 0,
      endHour: 11,
      endMinute: 30,
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-thu-2',
      courseOfferingId: 'offering-mg306',
      courseCode: 'MG-306',
      courseTitle: 'Entrepreneurship & Management',
      teacherName: 'Dr. K. Mehta',
      room: 'Room 401',
      day: TimetableDay.thursday,
      type: LectureType.theory,
      startHour: 12,
      startMinute: 0,
      endHour: 13,
      endMinute: 30,
      isDemonstrationData: true,
    ),

    // --- Friday ---
    TimetableLecture(
      id: 'tt-fri-1',
      courseOfferingId: 'offering-mj302',
      courseCode: 'MJ-302',
      courseTitle: 'UI/UX Design',
      teacherName: 'Mrs. Shubhangi Phade',
      room: 'Room 402',
      day: TimetableDay.friday,
      type: LectureType.theory,
      startHour: 9,
      startMinute: 0,
      endHour: 10,
      endMinute: 30,
      isDemonstrationData: true,
    ),
    TimetableLecture(
      id: 'tt-fri-2',
      courseOfferingId: 'offering-cs304p',
      courseCode: 'CS-304P',
      courseTitle: 'Java LAB (P)',
      teacherName: 'ND & Ms. Sujata Kangune',
      room: 'Lab 2',
      day: TimetableDay.friday,
      type: LectureType.lab,
      startHour: 11,
      startMinute: 0,
      endHour: 13,
      endMinute: 0,
      isDemonstrationData: true,
    ),

    // --- Saturday ---
    TimetableLecture(
      id: 'tt-sat-1',
      courseOfferingId: 'offering-cs301',
      courseCode: 'CS-301',
      courseTitle: 'Software Engineering Seminar',
      teacherName: 'Prof. R. Sharma',
      room: 'Room 402',
      day: TimetableDay.saturday,
      type: LectureType.theory,
      startHour: 10,
      startMinute: 0,
      endHour: 12,
      endMinute: 0,
      isDemonstrationData: true,
    ),
    // --- Sunday: zero lectures (empty day) ---
  ];
}
