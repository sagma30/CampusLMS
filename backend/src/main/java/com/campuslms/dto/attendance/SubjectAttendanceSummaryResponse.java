package com.campuslms.dto.attendance;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.util.List;

public class SubjectAttendanceSummaryResponse {

    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private String teacherName;
    private int attendedSessions;
    private int totalSessions;
    private double percentage;
    private String standing;
    @JsonProperty("isBelowCutoff")
    private boolean isBelowCutoff;
    private List<SessionRecordResponse> recentSessionRecords;

    public SubjectAttendanceSummaryResponse() {}

    public SubjectAttendanceSummaryResponse(Long courseOfferingId, String courseCode, String courseTitle,
                                           String teacherName, int attendedSessions, int totalSessions,
                                           double percentage, String standing, boolean isBelowCutoff,
                                           List<SessionRecordResponse> recentSessionRecords) {
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.teacherName = teacherName;
        this.attendedSessions = attendedSessions;
        this.totalSessions = totalSessions;
        this.percentage = percentage;
        this.standing = standing;
        this.isBelowCutoff = isBelowCutoff;
        this.recentSessionRecords = recentSessionRecords;
    }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseTitle() { return courseTitle; }
    public void setCourseTitle(String courseTitle) { this.courseTitle = courseTitle; }

    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }

    public int getAttendedSessions() { return attendedSessions; }
    public void setAttendedSessions(int attendedSessions) { this.attendedSessions = attendedSessions; }

    public int getTotalSessions() { return totalSessions; }
    public void setTotalSessions(int totalSessions) { this.totalSessions = totalSessions; }

    public double getPercentage() { return percentage; }
    public void setPercentage(double percentage) { this.percentage = percentage; }

    public String getStanding() { return standing; }
    public void setStanding(String standing) { this.standing = standing; }

    @JsonProperty("isBelowCutoff")
    public boolean isBelowCutoff() { return isBelowCutoff; }
    public void setBelowCutoff(boolean belowCutoff) { isBelowCutoff = belowCutoff; }

    public List<SessionRecordResponse> getRecentSessionRecords() { return recentSessionRecords; }
    public void setRecentSessionRecords(List<SessionRecordResponse> recentSessionRecords) { this.recentSessionRecords = recentSessionRecords; }
}
