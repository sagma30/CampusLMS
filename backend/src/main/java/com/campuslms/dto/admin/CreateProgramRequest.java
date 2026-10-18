package com.campuslms.dto.admin;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public class CreateProgramRequest {

    @NotBlank(message = "Program code is required")
    @Size(max = 50, message = "Program code must not exceed 50 characters")
    private String code;

    @NotBlank(message = "Program name is required")
    @Size(max = 150, message = "Program name must not exceed 150 characters")
    private String name;

    @NotNull(message = "Department ID is required")
    private Long departmentId;

    @NotBlank(message = "Degree type is required")
    @Size(max = 50, message = "Degree type must not exceed 50 characters")
    private String degreeType;

    @NotNull(message = "Total semesters is required")
    @Min(value = 1, message = "Total semesters must be at least 1")
    @Max(value = 12, message = "Total semesters must not exceed 12")
    private Integer totalSemesters;

    public CreateProgramRequest() {}

    public CreateProgramRequest(String code, String name, Long departmentId, String degreeType, Integer totalSemesters) {
        this.code = code;
        this.name = name;
        this.departmentId = departmentId;
        this.degreeType = degreeType;
        this.totalSemesters = totalSemesters;
    }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }

    public String getDegreeType() { return degreeType; }
    public void setDegreeType(String degreeType) { this.degreeType = degreeType; }

    public Integer getTotalSemesters() { return totalSemesters; }
    public void setTotalSemesters(Integer totalSemesters) { this.totalSemesters = totalSemesters; }
}
