package com.campuslms.dto.attendance;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

public class AttendanceItem {

    @NotNull(message = "studentProfileId is required")
    private Long studentProfileId;

    @NotBlank(message = "status is required")
    @Pattern(regexp = "^(PRESENT|ABSENT)$", message = "Status must be either PRESENT or ABSENT")
    private String status;

    public AttendanceItem() {}

    public AttendanceItem(Long studentProfileId, String status) {
        this.studentProfileId = studentProfileId;
        this.status = status;
    }

    public Long getStudentProfileId() {
        return studentProfileId;
    }

    public void setStudentProfileId(Long studentProfileId) {
        this.studentProfileId = studentProfileId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }
}
