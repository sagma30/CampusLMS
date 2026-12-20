package com.campuslms.dto.attendance;

import java.time.LocalDate;
import java.time.LocalTime;

public class TeacherLectureItemResponse {

    private Long lectureSessionId;
    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private LocalDate sessionDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String status;
    private String room;
    private int enrolledCount;
    private int markedCount;
    private boolean extensionActive;
    private java.time.Instant effectiveDeadline;
    private boolean canSubmit = true;

    public TeacherLectureItemResponse() {}

    public TeacherLectureItemResponse(Long lectureSessionId, Long courseOfferingId, String courseCode, String courseTitle,
                                      LocalDate sessionDate, LocalTime startTime, LocalTime endTime, String status,
                                      String room, int enrolledCount, int markedCount) {
        this.lectureSessionId = lectureSessionId;
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.sessionDate = sessionDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.status = status;
        this.room = room;
        this.enrolledCount = enrolledCount;
        this.markedCount = markedCount;
    }

    public TeacherLectureItemResponse(Long lectureSessionId, Long courseOfferingId, String courseCode, String courseTitle,
                                      LocalDate sessionDate, LocalTime startTime, LocalTime endTime, String status,
                                      String room, int enrolledCount, int markedCount,
                                      boolean extensionActive, java.time.Instant effectiveDeadline, boolean canSubmit) {
        this(lectureSessionId, courseOfferingId, courseCode, courseTitle, sessionDate, startTime, endTime, status, room, enrolledCount, markedCount);
        this.extensionActive = extensionActive;
        this.effectiveDeadline = effectiveDeadline;
        this.canSubmit = canSubmit;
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

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getRoom() {
        return room;
    }

    public void setRoom(String room) {
        this.room = room;
    }

    public int getEnrolledCount() {
        return enrolledCount;
    }

    public void setEnrolledCount(int enrolledCount) {
        this.enrolledCount = enrolledCount;
    }

    public int getMarkedCount() {
        return markedCount;
    }

    public void setMarkedCount(int markedCount) {
        this.markedCount = markedCount;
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
}
