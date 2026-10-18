package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class CreateCourseOfferingRequest {

    @NotNull(message = "Course ID is required")
    private Long courseId;

    @NotNull(message = "Academic Term ID is required")
    private Long academicTermId;

    public CreateCourseOfferingRequest() {}

    public CreateCourseOfferingRequest(Long courseId, Long academicTermId) {
        this.courseId = courseId;
        this.academicTermId = academicTermId;
    }

    public Long getCourseId() { return courseId; }
    public void setCourseId(Long courseId) { this.courseId = courseId; }

    public Long getAcademicTermId() { return academicTermId; }
    public void setAcademicTermId(Long academicTermId) { this.academicTermId = academicTermId; }
}
