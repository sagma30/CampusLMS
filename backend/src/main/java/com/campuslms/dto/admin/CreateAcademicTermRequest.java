package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

public class CreateAcademicTermRequest {

    @NotNull(message = "Program ID is required")
    private Long programId;

    @NotNull(message = "Academic year ID is required")
    private Long academicYearId;

    @NotNull(message = "Semester number is required")
    private Integer semesterNumber;

    @NotNull(message = "Start date is required")
    private LocalDate startDate;

    @NotNull(message = "End date is required")
    private LocalDate endDate;

    private Boolean isActive = true;

    public CreateAcademicTermRequest() {}

    public CreateAcademicTermRequest(Long programId, Long academicYearId, Integer semesterNumber,
                                     LocalDate startDate, LocalDate endDate, Boolean isActive) {
        this.programId = programId;
        this.academicYearId = academicYearId;
        this.semesterNumber = semesterNumber;
        this.startDate = startDate;
        this.endDate = endDate;
        this.isActive = isActive != null ? isActive : true;
    }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public Long getAcademicYearId() { return academicYearId; }
    public void setAcademicYearId(Long academicYearId) { this.academicYearId = academicYearId; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
}
