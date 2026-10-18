package com.campuslms.dto.curriculum;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class UpdateCurriculumRequest {

    @NotBlank(message = "Title is required")
    @Size(max = 200, message = "Title cannot exceed 200 characters")
    private String title;

    @NotBlank(message = "Syllabus overview is required")
    private String syllabusOverview;

    @Size(max = 50, message = "Scheme version cannot exceed 50 characters")
    private String schemeVersion;

    public UpdateCurriculumRequest() {}

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSyllabusOverview() { return syllabusOverview; }
    public void setSyllabusOverview(String syllabusOverview) { this.syllabusOverview = syllabusOverview; }

    public String getSchemeVersion() { return schemeVersion; }
    public void setSchemeVersion(String schemeVersion) { this.schemeVersion = schemeVersion; }
}
