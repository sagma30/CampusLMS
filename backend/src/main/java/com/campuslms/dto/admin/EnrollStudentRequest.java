package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class EnrollStudentRequest {

    @NotNull(message = "studentProfileId is required")
    private Long studentProfileId;

    private Long courseOfferingId;

    public EnrollStudentRequest() {}

    public EnrollStudentRequest(Long studentProfileId) {
        this.studentProfileId = studentProfileId;
    }

    public EnrollStudentRequest(Long studentProfileId, Long courseOfferingId) {
        this.studentProfileId = studentProfileId;
        this.courseOfferingId = courseOfferingId;
    }

    public Long getStudentProfileId() { return studentProfileId; }
    public void setStudentProfileId(Long studentProfileId) { this.studentProfileId = studentProfileId; }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }
}
