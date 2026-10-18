package com.campuslms.dto.admin;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.NotNull;

public class UpdateStudentStatusRequest {

    @NotNull(message = "isActive must not be null")
    @JsonProperty("isActive")
    private Boolean isActive;

    public UpdateStudentStatusRequest() {}

    public UpdateStudentStatusRequest(Boolean isActive) {
        this.isActive = isActive;
    }

    public Boolean getIsActive() {
        return isActive;
    }

    public void setIsActive(Boolean isActive) {
        this.isActive = isActive;
    }
}
