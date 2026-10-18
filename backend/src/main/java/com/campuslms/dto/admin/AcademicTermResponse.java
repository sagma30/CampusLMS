package com.campuslms.dto.admin;

import java.time.Instant;
import java.time.LocalDate;

public class AcademicTermResponse {

    private Long id;
    private Long programId;
    private String programCode;
    private String programName;
    private Long academicYearId;
    private String academicYearName;
    private Boolean isCurrentYear;
    private Long semesterId;
    private Integer semesterNumber;
    private String termType;
    private LocalDate startDate;
    private LocalDate endDate;
    private Boolean isActive;
    private Instant createdAt;

    public AcademicTermResponse() {}

    public AcademicTermResponse(Long id, Long programId, String programCode, String programName,
                                Long academicYearId, String academicYearName, Boolean isCurrentYear,
                                Long semesterId, Integer semesterNumber, String termType,
                                LocalDate startDate, LocalDate endDate, Boolean isActive,
                                Instant createdAt) {
        this.id = id;
        this.programId = programId;
        this.programCode = programCode;
        this.programName = programName;
        this.academicYearId = academicYearId;
        this.academicYearName = academicYearName;
        this.isCurrentYear = isCurrentYear;
        this.semesterId = semesterId;
        this.semesterNumber = semesterNumber;
        this.termType = termType;
        this.startDate = startDate;
        this.endDate = endDate;
        this.isActive = isActive;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public Long getAcademicYearId() { return academicYearId; }
    public void setAcademicYearId(Long academicYearId) { this.academicYearId = academicYearId; }

    public String getAcademicYearName() { return academicYearName; }
    public void setAcademicYearName(String academicYearName) { this.academicYearName = academicYearName; }

    public Boolean getIsCurrentYear() { return isCurrentYear; }
    public void setIsCurrentYear(Boolean isCurrentYear) { this.isCurrentYear = isCurrentYear; }

    public Long getSemesterId() { return semesterId; }
    public void setSemesterId(Long semesterId) { this.semesterId = semesterId; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public String getTermType() { return termType; }
    public void setTermType(String termType) { this.termType = termType; }

    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }

    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
