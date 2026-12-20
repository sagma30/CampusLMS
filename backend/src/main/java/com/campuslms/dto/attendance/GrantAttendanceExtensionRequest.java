package com.campuslms.dto.attendance;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.Instant;

public class GrantAttendanceExtensionRequest {

    @NotNull(message = "Extended deadline is required")
    private Instant extendedDeadline;

    @NotBlank(message = "A meaningful reason is mandatory")
    @Size(min = 10, message = "Reason must contain at least 10 characters")
    private String reason;

    public GrantAttendanceExtensionRequest() {}

    public GrantAttendanceExtensionRequest(Instant extendedDeadline, String reason) {
        this.extendedDeadline = extendedDeadline;
        this.reason = reason;
    }

    public Instant getExtendedDeadline() {
        return extendedDeadline;
    }

    public void setExtendedDeadline(Instant extendedDeadline) {
        this.extendedDeadline = extendedDeadline;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }
}

