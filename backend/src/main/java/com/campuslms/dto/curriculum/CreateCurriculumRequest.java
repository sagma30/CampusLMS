package com.campuslms.dto.curriculum;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public class CreateCurriculumRequest {

    @NotNull(message = "Course ID is required")
    private Long courseId;

    @NotNull(message = "Semester ID is required")
    private Long semesterId;

    @NotBlank(message = "Scheme version is required")
    @Size(max = 50, message = "Scheme version cannot exceed 50 characters")
    private String schemeVersion;

    @NotBlank(message = "Title is required")
    @Size(max = 200, message = "Title cannot exceed 200 characters")
    private String title;

    @NotBlank(message = "Syllabus overview is required")
    private String syllabusOverview;

    public CreateCurriculumRequest() {}

    public Long getCourseId() { return courseId; }
    public void setCourseId(Long courseId) { this.courseId = courseId; }

    public Long getSemesterId() { return semesterId; }
    public void setSemesterId(Long semesterId) { this.semesterId = semesterId; }

    public String getSchemeVersion() { return schemeVersion; }
    public void setSchemeVersion(String schemeVersion) { this.schemeVersion = schemeVersion; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSyllabusOverview() { return syllabusOverview; }
    public void setSyllabusOverview(String syllabusOverview) { this.syllabusOverview = syllabusOverview; }
}
