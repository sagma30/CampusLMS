package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class ReplaceTeacherRequest {

    @NotNull(message = "New teacher profile ID is required")
    private Long newTeacherProfileId;

    private Boolean isPrimary;

    public ReplaceTeacherRequest() {}

    public ReplaceTeacherRequest(Long newTeacherProfileId, Boolean isPrimary) {
        this.newTeacherProfileId = newTeacherProfileId;
        this.isPrimary = isPrimary;
    }

    public Long getNewTeacherProfileId() { return newTeacherProfileId; }
    public void setNewTeacherProfileId(Long newTeacherProfileId) { this.newTeacherProfileId = newTeacherProfileId; }

    public Boolean getIsPrimary() { return isPrimary; }
    public void setIsPrimary(Boolean isPrimary) { this.isPrimary = isPrimary; }
}
