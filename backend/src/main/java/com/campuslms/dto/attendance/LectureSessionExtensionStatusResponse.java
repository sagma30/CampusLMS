package com.campuslms.dto.attendance;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

public class LectureSessionExtensionStatusResponse {

    private Long lectureSessionId;
    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private String teacherName;
    private Long teacherProfileId;
    private LocalDate sessionDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String status;
    private boolean attendanceMarked;
    private Instant standardDeadline;
    private Instant effectiveDeadline;
    private boolean isOverdue;
    private boolean hasActiveExtension;
    private List<AttendanceExtensionResponse> extensions = new ArrayList<>();

    public LectureSessionExtensionStatusResponse() {}

    public Long getLectureSessionId() {
        return lectureSessionId;
    }

    public void setLectureSessionId(Long lectureSessionId) {
        this.lectureSessionId = lectureSessionId;
    }

    public Long getCourseOfferingId() {
        return courseOfferingId;
    }

    public void setCourseOfferingId(Long courseOfferingId) {
        this.courseOfferingId = courseOfferingId;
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

    public String getTeacherName() {
        return teacherName;
    }

    public void setTeacherName(String teacherName) {
        this.teacherName = teacherName;
    }

    public Long getTeacherProfileId() {
        return teacherProfileId;
    }

    public void setTeacherProfileId(Long teacherProfileId) {
        this.teacherProfileId = teacherProfileId;
    }

    public LocalDate getSessionDate() {
        return sessionDate;
    }

    public void setSessionDate(LocalDate sessionDate) {
        this.sessionDate = sessionDate;
    }

    public LocalTime getStartTime() {
        return startTime;
    }

    public void setStartTime(LocalTime startTime) {
        this.startTime = startTime;
    }

    public LocalTime getEndTime() {
        return endTime;
    }

    public void setEndTime(LocalTime endTime) {
        this.endTime = endTime;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public boolean isAttendanceMarked() {
        return attendanceMarked;
    }

    public void setAttendanceMarked(boolean attendanceMarked) {
        this.attendanceMarked = attendanceMarked;
    }

    public Instant getStandardDeadline() {
        return standardDeadline;
    }

    public void setStandardDeadline(Instant standardDeadline) {
        this.standardDeadline = standardDeadline;
    }

    public Instant getEffectiveDeadline() {
        return effectiveDeadline;
    }

    public void setEffectiveDeadline(Instant effectiveDeadline) {
        this.effectiveDeadline = effectiveDeadline;
    }

    public boolean isOverdue() {
        return isOverdue;
    }

    public void setOverdue(boolean overdue) {
        isOverdue = overdue;
    }

    public boolean isHasActiveExtension() {
        return hasActiveExtension;
    }

    public void setHasActiveExtension(boolean hasActiveExtension) {
        this.hasActiveExtension = hasActiveExtension;
    }

    public List<AttendanceExtensionResponse> getExtensions() {
        return extensions;
    }

    public void setExtensions(List<AttendanceExtensionResponse> extensions) {
        this.extensions = extensions;
    }
}

