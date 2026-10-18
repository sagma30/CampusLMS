package com.campuslms.dto.attendance;

import java.time.LocalDate;

public class AttendanceRecordResponse {

    private Long lectureSessionId;
    private LocalDate sessionDate;
    private int totalProcessed;
    private int presentCount;
    private int absentCount;
    private String message;

    public AttendanceRecordResponse() {}

    public AttendanceRecordResponse(Long lectureSessionId, LocalDate sessionDate, int totalProcessed, int presentCount, int absentCount, String message) {
        this.lectureSessionId = lectureSessionId;
        this.sessionDate = sessionDate;
        this.totalProcessed = totalProcessed;
        this.presentCount = presentCount;
        this.absentCount = absentCount;
        this.message = message;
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

    public int getTotalProcessed() {
        return totalProcessed;
    }

    public void setTotalProcessed(int totalProcessed) {
        this.totalProcessed = totalProcessed;
    }

    public int getPresentCount() {
        return presentCount;
    }

    public void setPresentCount(int presentCount) {
        this.presentCount = presentCount;
    }

    public int getAbsentCount() {
        return absentCount;
    }

    public void setAbsentCount(int absentCount) {
        this.absentCount = absentCount;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }
}
