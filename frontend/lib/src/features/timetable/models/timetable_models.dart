import 'package:flutter/foundation.dart';

/// Enumeration of all seven days of the week.
///
/// NOTE: Calendar-agnostic and supports all seven days.
/// Monday–Saturday is a temporary mock demonstration data structure only,
/// never an institutional rule.
enum TimetableDay {
  monday,
  tuesday,
  wednesday,
  thursday,
  friday,
  saturday,
  sunday;

  String get label => switch (this) {
        TimetableDay.monday => 'Monday',
        TimetableDay.tuesday => 'Tuesday',
        TimetableDay.wednesday => 'Wednesday',
        TimetableDay.thursday => 'Thursday',
        TimetableDay.friday => 'Friday',
        TimetableDay.saturday => 'Saturday',
        TimetableDay.sunday => 'Sunday',
      };

  String get shortLabel => switch (this) {
        TimetableDay.monday => 'Mon',
        TimetableDay.tuesday => 'Tue',
        TimetableDay.wednesday => 'Wed',
        TimetableDay.thursday => 'Thu',
        TimetableDay.friday => 'Fri',
        TimetableDay.saturday => 'Sat',
        TimetableDay.sunday => 'Sun',
      };

  static TimetableDay fromDateTime(DateTime date) {
    return switch (date.weekday) {
      DateTime.monday => TimetableDay.monday,
      DateTime.tuesday => TimetableDay.tuesday,
      DateTime.wednesday => TimetableDay.wednesday,
      DateTime.thursday => TimetableDay.thursday,
      DateTime.friday => TimetableDay.friday,
      DateTime.saturday => TimetableDay.saturday,
      DateTime.sunday => TimetableDay.sunday,
      _ => TimetableDay.monday,
    };
  }
}

/// Category of the lecture session.
enum LectureType {
  theory,
  lab;

  String get label => switch (this) {
        LectureType.theory => 'Theory',
        LectureType.lab => 'Lab (Practical)',
      };
}

/// Generic domain exception for timetable operations.
class TimetableException implements Exception {
  final String message;

  const TimetableException(this.message);

  @override
  String toString() => 'TimetableException: $message';
}

/// Immutable domain model representing a single timetable lecture session.
///
/// DISCLAIMER: Instances are explicitly flagged as demonstration data
/// via [isDemonstrationData] and do NOT represent the official MET Institute
/// timetable schedule.
@immutable
class TimetableLecture implements Comparable<TimetableLecture> {
  final String id;
  final String courseOfferingId;
  final String courseCode;
  final String courseTitle;
  final String teacherName;
  final String room;
  final TimetableDay day;
  final LectureType type;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;

  /// Explicit demonstration flag confirming this is fictional mock data.
  final bool isDemonstrationData;

  const TimetableLecture({
    required this.id,
    required this.courseOfferingId,
    required this.courseCode,
    required this.courseTitle,
    required this.teacherName,
    required this.room,
    required this.day,
    required this.type,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    this.isDemonstrationData = true,
  });

  /// Total minutes elapsed from midnight to lecture start.
  int get startMinutesFromMidnight => startHour * 60 + startMinute;

  /// Total minutes elapsed from midnight to lecture end.
  int get endMinutesFromMidnight => endHour * 60 + endMinute;

  /// Total scheduled duration in minutes.
  int get durationMinutes => endMinutesFromMidnight - startMinutesFromMidnight;

  /// Human-readable 12-hour formatted time range (e.g., "9:00 AM - 10:30 AM").
  String get formattedTimeRange {
    final startPeriod = startHour >= 12 ? 'PM' : 'AM';
    final endPeriod = endHour >= 12 ? 'PM' : 'AM';

    final sH = startHour > 12
        ? startHour - 12
        : (startHour == 0 ? 12 : startHour);
    final eH = endHour > 12 ? endHour - 12 : (endHour == 0 ? 12 : endHour);

    final sM = startMinute.toString().padLeft(2, '0');
    final eM = endMinute.toString().padLeft(2, '0');

    return '$sH:$sM $startPeriod - $eH:$eM $endPeriod';
  }

  @override
  int compareTo(TimetableLecture other) {
    final startComparison =
        startMinutesFromMidnight.compareTo(other.startMinutesFromMidnight);
    if (startComparison != 0) return startComparison;
    return endMinutesFromMidnight.compareTo(other.endMinutesFromMidnight);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimetableLecture &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          courseOfferingId == other.courseOfferingId &&
          courseCode == other.courseCode &&
          courseTitle == other.courseTitle &&
          teacherName == other.teacherName &&
          room == other.room &&
          day == other.day &&
          type == other.type &&
          startHour == other.startHour &&
          startMinute == other.startMinute &&
          endHour == other.endHour &&
          endMinute == other.endMinute &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        id,
        courseOfferingId,
        courseCode,
        courseTitle,
        teacherName,
        room,
        day,
        type,
        startHour,
        startMinute,
        endHour,
        endMinute,
        isDemonstrationData,
      );
}

/// Genuinely immutable daily timetable model.
///
/// Stores lectures in an unmodifiable list defensively sorted in chronological order.
@immutable
class DailyTimetable {
  final TimetableDay day;
  final DateTime? date;
  final List<TimetableLecture> lectures;
  final bool isDemonstrationData;

  DailyTimetable({
    required this.day,
    this.date,
    required List<TimetableLecture> lectures,
    this.isDemonstrationData = true,
  }) : lectures = List<TimetableLecture>.unmodifiable(
          List<TimetableLecture>.of(lectures)..sort(),
        );

  factory DailyTimetable.empty(TimetableDay day, {DateTime? date}) {
    return DailyTimetable(
      day: day,
      date: date,
      lectures: const <TimetableLecture>[],
      isDemonstrationData: true,
    );
  }

  int get totalLectures => lectures.length;
  bool get isEmpty => lectures.isEmpty;
  bool get isNotEmpty => lectures.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyTimetable &&
          runtimeType == other.runtimeType &&
          day == other.day &&
          date == other.date &&
          listEquals(lectures, other.lectures) &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        day,
        date,
        Object.hashAll(lectures),
        isDemonstrationData,
      );
}

/// Genuinely immutable weekly timetable model.
///
/// Encapsulates daily schedules across all days using an unmodifiable map.
@immutable
class WeeklyTimetable {
  final String studentId;
  final String academicTerm;
  final Map<TimetableDay, DailyTimetable> dailySchedules;
  final bool isDemonstrationData;

  WeeklyTimetable({
    required this.studentId,
    required this.academicTerm,
    required Map<TimetableDay, DailyTimetable> dailySchedules,
    this.isDemonstrationData = true,
  }) : dailySchedules = Map<TimetableDay, DailyTimetable>.unmodifiable(
          Map<TimetableDay, DailyTimetable>.of(dailySchedules),
        );

  factory WeeklyTimetable.empty(
    String studentId, {
    String academicTerm = 'BCA Semester V',
  }) {
    final emptyMap = <TimetableDay, DailyTimetable>{
      for (final day in TimetableDay.values) day: DailyTimetable.empty(day),
    };
    return WeeklyTimetable(
      studentId: studentId,
      academicTerm: academicTerm,
      dailySchedules: emptyMap,
      isDemonstrationData: true,
    );
  }

  DailyTimetable getSchedule(TimetableDay day) =>
      dailySchedules[day] ?? DailyTimetable.empty(day);

  int get totalWeeklyLectures =>
      dailySchedules.values.fold(0, (sum, daily) => sum + daily.totalLectures);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WeeklyTimetable &&
          runtimeType == other.runtimeType &&
          studentId == other.studentId &&
          academicTerm == other.academicTerm &&
          mapEquals(dailySchedules, other.dailySchedules) &&
          isDemonstrationData == other.isDemonstrationData;

  @override
  int get hashCode => Object.hash(
        studentId,
        academicTerm,
        Object.hashAll(dailySchedules.entries),
        isDemonstrationData,
      );
}
