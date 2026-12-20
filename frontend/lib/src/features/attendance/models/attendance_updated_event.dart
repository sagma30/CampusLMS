import 'package:flutter/foundation.dart';

/// Lightweight real-time notification received from the backend STOMP broker.
///
/// Strictly contains only metadata identifying which lecture session changed:
/// - [courseOfferingId]
/// - [lectureSessionId]
/// - [sessionDate]
/// - [timestamp]
/// - [eventType]
///
/// Contains NO student names, grades, or private calculations.
/// Clients must treat this as a signal to re-fetch authoritative data via REST.
@immutable
class AttendanceUpdatedEvent {
  final int courseOfferingId;
  final int lectureSessionId;
  final DateTime? sessionDate;
  final DateTime? timestamp;
  final String eventType;

  const AttendanceUpdatedEvent({
    required this.courseOfferingId,
    required this.lectureSessionId,
    this.sessionDate,
    this.timestamp,
    this.eventType = 'ATTENDANCE_RECORDED',
  });

  factory AttendanceUpdatedEvent.fromJson(Map<String, dynamic> json) {
    int parseId(dynamic val) {
      if (val is int) return val;
      if (val is String) {
        return int.tryParse(val) ?? 0;
      }
      return 0;
    }

    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      if (val is String) {
        return DateTime.tryParse(val);
      }
      return null;
    }

    return AttendanceUpdatedEvent(
      courseOfferingId: parseId(json['courseOfferingId']),
      lectureSessionId: parseId(json['lectureSessionId']),
      sessionDate: parseDate(json['sessionDate']),
      timestamp: parseDate(json['timestamp']),
      eventType: json['eventType']?.toString() ?? 'ATTENDANCE_RECORDED',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'courseOfferingId': courseOfferingId,
      'lectureSessionId': lectureSessionId,
      'sessionDate': sessionDate?.toIso8601String(),
      'timestamp': timestamp?.toIso8601String(),
      'eventType': eventType,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceUpdatedEvent &&
          runtimeType == other.runtimeType &&
          courseOfferingId == other.courseOfferingId &&
          lectureSessionId == other.lectureSessionId &&
          sessionDate == other.sessionDate &&
          timestamp == other.timestamp &&
          eventType == other.eventType;

  @override
  int get hashCode => Object.hash(
        courseOfferingId,
        lectureSessionId,
        sessionDate,
        timestamp,
        eventType,
      );

  @override
  String toString() {
    return 'AttendanceUpdatedEvent(courseOfferingId: $courseOfferingId, lectureSessionId: $lectureSessionId, date: $sessionDate, eventType: $eventType)';
  }
}

