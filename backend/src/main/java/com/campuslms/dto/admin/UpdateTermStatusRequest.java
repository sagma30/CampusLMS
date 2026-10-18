package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;

public class UpdateTermStatusRequest {

    @NotNull(message = "isActive status is required")
    private Boolean isActive;

    public UpdateTermStatusRequest() {}

    public UpdateTermStatusRequest(Boolean isActive) {
        this.isActive = isActive;
    }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
}
