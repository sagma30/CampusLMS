package com.campuslms.dto.attendance;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Size;

import java.util.List;

public class RecordAttendanceRequest {

    @NotEmpty(message = "Attendance records list cannot be empty")
    @Valid
    private List<AttendanceItem> records;

    @Size(max = 255, message = "Correction reason must not exceed 255 characters")
    private String correctionReason;

    public RecordAttendanceRequest() {}

    public RecordAttendanceRequest(List<AttendanceItem> records, String correctionReason) {
        this.records = records;
        this.correctionReason = correctionReason;
    }

    public List<AttendanceItem> getRecords() {
        return records;
    }

    public void setRecords(List<AttendanceItem> records) {
        this.records = records;
    }

    public String getCorrectionReason() {
        return correctionReason;
    }

    public void setCorrectionReason(String correctionReason) {
        this.correctionReason = correctionReason;
    }
}
