package com.campuslms.dto.curriculum;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

public class CurriculumDetailResponse {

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
    private String syllabusOverview;
    private String status;
    private Instant publishedAt;
    private Long publishedByUserId;
    private String publishedByName;
    private Instant createdAt;
    private Instant updatedAt;
    private List<CurriculumUnitResponse> units = new ArrayList<>();

    public CurriculumDetailResponse() {}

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

    public String getSyllabusOverview() { return syllabusOverview; }
    public void setSyllabusOverview(String syllabusOverview) { this.syllabusOverview = syllabusOverview; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Instant getPublishedAt() { return publishedAt; }
    public void setPublishedAt(Instant publishedAt) { this.publishedAt = publishedAt; }

    public Long getPublishedByUserId() { return publishedByUserId; }
    public void setPublishedByUserId(Long publishedByUserId) { this.publishedByUserId = publishedByUserId; }

    public String getPublishedByName() { return publishedByName; }
    public void setPublishedByName(String publishedByName) { this.publishedByName = publishedByName; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }

    public List<CurriculumUnitResponse> getUnits() { return units; }
    public void setUnits(List<CurriculumUnitResponse> units) { this.units = units; }
}
