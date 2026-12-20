package com.campuslms.dto.attendance;

import java.time.Instant;
import java.time.LocalDate;

public class AttendanceUpdatedEvent {

    private Long courseOfferingId;
    private Long lectureSessionId;
    private LocalDate sessionDate;
    private Instant timestamp;
    private String eventType;

    public AttendanceUpdatedEvent() {}

    public AttendanceUpdatedEvent(
            Long courseOfferingId,
            Long lectureSessionId,
            LocalDate sessionDate,
            Instant timestamp,
            String eventType
    ) {
        this.courseOfferingId = courseOfferingId;
        this.lectureSessionId = lectureSessionId;
        this.sessionDate = sessionDate;
        this.timestamp = timestamp;
        this.eventType = eventType;
    }

    public Long getCourseOfferingId() {
        return courseOfferingId;
    }

    public void setCourseOfferingId(Long courseOfferingId) {
        this.courseOfferingId = courseOfferingId;
    }

    public Long getLectureSessionId() {
        return lectureSessionId;
    }

    public void setLectureSessionId(Long lectureSessionId) {
        this.lectureSessionId = lectureSessionId;
    }

    public LocalDate getSessionDate() {
        return sessionDate;
    }

    public void setSessionDate(LocalDate sessionDate) {
        this.sessionDate = sessionDate;
    }

    public Instant getTimestamp() {
        return timestamp;
    }

    public void setTimestamp(Instant timestamp) {
        this.timestamp = timestamp;
    }

    public String getEventType() {
        return eventType;
    }

    public void setEventType(String eventType) {
        this.eventType = eventType;
    }
}

