package com.campuslms.dto.attendance;

import java.time.LocalDate;
import java.time.LocalTime;

public class SessionRecordResponse {

    private Long id;
    private Long courseOfferingId;
    private int sessionNumber;
    private String topicTitle;
    private LocalDate sessionDate;
    private LocalTime startTime;
    private LocalTime endTime;
    private String status;
    private String sessionType;
    private String room;
    private String teacherName;

    public SessionRecordResponse() {}

    public SessionRecordResponse(Long id, Long courseOfferingId, int sessionNumber, String topicTitle,
                                 LocalDate sessionDate, LocalTime startTime, LocalTime endTime,
                                 String status, String sessionType, String room, String teacherName) {
        this.id = id;
        this.courseOfferingId = courseOfferingId;
        this.sessionNumber = sessionNumber;
        this.topicTitle = topicTitle;
        this.sessionDate = sessionDate;
        this.startTime = startTime;
        this.endTime = endTime;
        this.status = status;
        this.sessionType = sessionType;
        this.room = room;
        this.teacherName = teacherName;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }

    public int getSessionNumber() { return sessionNumber; }
    public void setSessionNumber(int sessionNumber) { this.sessionNumber = sessionNumber; }

    public String getTopicTitle() { return topicTitle; }
    public void setTopicTitle(String topicTitle) { this.topicTitle = topicTitle; }

    public LocalDate getSessionDate() { return sessionDate; }
    public void setSessionDate(LocalDate sessionDate) { this.sessionDate = sessionDate; }

    public LocalTime getStartTime() { return startTime; }
    public void setStartTime(LocalTime startTime) { this.startTime = startTime; }

    public LocalTime getEndTime() { return endTime; }
    public void setEndTime(LocalTime endTime) { this.endTime = endTime; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public String getSessionType() { return sessionType; }
    public void setSessionType(String sessionType) { this.sessionType = sessionType; }

    public String getRoom() { return room; }
    public void setRoom(String room) { this.room = room; }

    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }
}
