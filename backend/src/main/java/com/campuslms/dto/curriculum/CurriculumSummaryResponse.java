package com.campuslms.dto.curriculum;

import java.time.Instant;

public class CurriculumSummaryResponse {

    private Long id;
    private Long courseId;
    private String courseCode;
    private String courseName;
    private Long semesterId;
    private Integer semesterNumber;
    private Long departmentId;
    private String departmentCode;
    private String schemeVersion;
    private Integer revisionNumber;
    private String title;
    private String status;
    private Instant publishedAt;
    private String publishedByName;
    private int unitCount;
    private int topicCount;
    private Integer totalPlannedLectures;

    public CurriculumSummaryResponse() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCourseId() { return courseId; }
    public void setCourseId(Long courseId) { this.courseId = courseId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public Long getSemesterId() { return semesterId; }
    public void setSemesterId(Long semesterId) { this.semesterId = semesterId; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getSchemeVersion() { return schemeVersion; }
    public void setSchemeVersion(String schemeVersion) { this.schemeVersion = schemeVersion; }

    public Integer getRevisionNumber() { return revisionNumber; }
    public void setRevisionNumber(Integer revisionNumber) { this.revisionNumber = revisionNumber; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Instant getPublishedAt() { return publishedAt; }
    public void setPublishedAt(Instant publishedAt) { this.publishedAt = publishedAt; }

    public String getPublishedByName() { return publishedByName; }
    public void setPublishedByName(String publishedByName) { this.publishedByName = publishedByName; }

    public int getUnitCount() { return unitCount; }
    public void setUnitCount(int unitCount) { this.unitCount = unitCount; }

    public int getTopicCount() { return topicCount; }
    public void setTopicCount(int topicCount) { this.topicCount = topicCount; }

    public Integer getTotalPlannedLectures() { return totalPlannedLectures; }
    public void setTotalPlannedLectures(Integer totalPlannedLectures) { this.totalPlannedLectures = totalPlannedLectures; }
}
