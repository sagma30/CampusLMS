package com.campuslms.dto.attendance;

import java.time.Instant;
import java.time.LocalDate;

public class AttendanceExtensionResponse {

    private Long id;
    private Long lectureSessionId;
    private String courseCode;
    private String courseTitle;
    private LocalDate sessionDate;
    private Long grantedByUserId;
    private String grantedByAdminName;
    private Instant originalDeadline;
    private Instant extendedDeadline;
    private String reason;
    private Instant createdAt;
    private boolean active;

    public AttendanceExtensionResponse() {}

    public AttendanceExtensionResponse(
            Long id,
            Long lectureSessionId,
            String courseCode,
            String courseTitle,
            LocalDate sessionDate,
            Long grantedByUserId,
            String grantedByAdminName,
            Instant originalDeadline,
            Instant extendedDeadline,
            String reason,
            Instant createdAt,
            boolean active
    ) {
        this.id = id;
        this.lectureSessionId = lectureSessionId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.sessionDate = sessionDate;
        this.grantedByUserId = grantedByUserId;
        this.grantedByAdminName = grantedByAdminName;
        this.originalDeadline = originalDeadline;
        this.extendedDeadline = extendedDeadline;
        this.reason = reason;
        this.createdAt = createdAt;
        this.active = active;
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getLectureSessionId() {
        return lectureSessionId;
    }

    public void setLectureSessionId(Long lectureSessionId) {
        this.lectureSessionId = lectureSessionId;
    }

    public String getCourseCode() {
        return courseCode;
    }

    public void setCourseCode(String courseCode) {
        this.courseCode = courseCode;
    }

    public String getCourseTitle() {
        return courseTitle;
    }

    public void setCourseTitle(String courseTitle) {
        this.courseTitle = courseTitle;
    }

    public LocalDate getSessionDate() {
        return sessionDate;
    }

    public void setSessionDate(LocalDate sessionDate) {
        this.sessionDate = sessionDate;
    }

    public Long getGrantedByUserId() {
        return grantedByUserId;
    }

    public void setGrantedByUserId(Long grantedByUserId) {
        this.grantedByUserId = grantedByUserId;
    }

    public String getGrantedByAdminName() {
        return grantedByAdminName;
    }

    public void setGrantedByAdminName(String grantedByAdminName) {
        this.grantedByAdminName = grantedByAdminName;
    }

    public Instant getOriginalDeadline() {
        return originalDeadline;
    }

    public void setOriginalDeadline(Instant originalDeadline) {
        this.originalDeadline = originalDeadline;
    }

    public Instant getExtendedDeadline() {
        return extendedDeadline;
    }

    public void setExtendedDeadline(Instant extendedDeadline) {
        this.extendedDeadline = extendedDeadline;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Instant createdAt) {
        this.createdAt = createdAt;
    }

    public boolean isActive() {
        return active;
    }

    public void setActive(boolean active) {
        this.active = active;
    }
}

