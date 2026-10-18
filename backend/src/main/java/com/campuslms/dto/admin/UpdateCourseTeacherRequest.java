package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class UpdateCourseTeacherRequest {

    @NotNull(message = "isPrimary is required")
    private Boolean isPrimary;

    public UpdateCourseTeacherRequest() {}

    public UpdateCourseTeacherRequest(Boolean isPrimary) {
        this.isPrimary = isPrimary;
    }

    public Boolean getIsPrimary() { return isPrimary; }
    public void setIsPrimary(Boolean isPrimary) { this.isPrimary = isPrimary; }
}
