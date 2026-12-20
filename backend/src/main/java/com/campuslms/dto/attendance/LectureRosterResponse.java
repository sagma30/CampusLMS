package com.campuslms.dto.attendance;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public class LectureRosterResponse {

    private Long lectureSessionId;
    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private LocalDate sessionDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String sessionStatus;
    private List<RosterStudentItem> students;
    private boolean extensionActive;
    private java.time.Instant effectiveDeadline;
    private boolean canSubmit = true;
    private String extensionReason;

    public LectureRosterResponse() {}

    public LectureRosterResponse(Long lectureSessionId, Long courseOfferingId, String courseCode, String courseTitle,
                                 LocalDate sessionDate, LocalTime startTime, LocalTime endTime, String sessionStatus,
                                 List<RosterStudentItem> students) {
        this.lectureSessionId = lectureSessionId;
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.sessionDate = sessionDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.sessionStatus = sessionStatus;
        this.students = students;
    }

    public LectureRosterResponse(Long lectureSessionId, Long courseOfferingId, String courseCode, String courseTitle,
                                 LocalDate sessionDate, LocalTime startTime, LocalTime endTime, String sessionStatus,
                                 List<RosterStudentItem> students,
                                 boolean extensionActive, java.time.Instant effectiveDeadline, boolean canSubmit, String extensionReason) {
        this(lectureSessionId, courseOfferingId, courseCode, courseTitle, sessionDate, startTime, endTime, sessionStatus, students);
        this.extensionActive = extensionActive;
        this.effectiveDeadline = effectiveDeadline;
        this.canSubmit = canSubmit;
        this.extensionReason = extensionReason;
    }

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

    public String getSessionStatus() {
        return sessionStatus;
    }

    public void setSessionStatus(String sessionStatus) {
        this.sessionStatus = sessionStatus;
    }

    public List<RosterStudentItem> getStudents() {
        return students;
    }

    public void setStudents(List<RosterStudentItem> students) {
        this.students = students;
    }

    public boolean isExtensionActive() {
        return extensionActive;
    }

    public void setExtensionActive(boolean extensionActive) {
        this.extensionActive = extensionActive;
    }

    public java.time.Instant getEffectiveDeadline() {
        return effectiveDeadline;
    }

    public void setEffectiveDeadline(java.time.Instant effectiveDeadline) {
        this.effectiveDeadline = effectiveDeadline;
    }

    public boolean isCanSubmit() {
        return canSubmit;
    }

    public void setCanSubmit(boolean canSubmit) {
        this.canSubmit = canSubmit;
    }

    public String getExtensionReason() {
        return extensionReason;
    }

    public void setExtensionReason(String extensionReason) {
        this.extensionReason = extensionReason;
    }
}
