package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class AssignTeacherRequest {

    @NotNull(message = "Teacher profile ID is required")
    private Long teacherProfileId;

    private Boolean isPrimary = false;

    public AssignTeacherRequest() {}

    public AssignTeacherRequest(Long teacherProfileId, Boolean isPrimary) {
        this.teacherProfileId = teacherProfileId;
        this.isPrimary = isPrimary != null ? isPrimary : false;
    }

    public Long getTeacherProfileId() { return teacherProfileId; }
    public void setTeacherProfileId(Long teacherProfileId) { this.teacherProfileId = teacherProfileId; }

    public Boolean getIsPrimary() { return isPrimary; }
    public void setIsPrimary(Boolean isPrimary) { this.isPrimary = isPrimary != null ? isPrimary : false; }
}
