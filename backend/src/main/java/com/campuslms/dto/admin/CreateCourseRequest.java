package com.campuslms.dto.admin;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public class CreateCourseRequest {

    @NotBlank(message = "Course code is required")
    @Size(max = 50, message = "Course code must not exceed 50 characters")
    private String code;

    @NotBlank(message = "Course name is required")
    @Size(max = 150, message = "Course name must not exceed 150 characters")
    private String name;

    @NotNull(message = "Department ID is required")
    private Long departmentId;

    @NotNull(message = "Program ID is required")
    private Long programId;

    @NotBlank(message = "Course type is required")
    @Pattern(regexp = "THEORY|PRACTICAL", message = "Course type must be THEORY or PRACTICAL")
    private String courseType;

    @NotNull(message = "Credits value is required")
    @Min(value = 0, message = "Credits must be greater than or equal to 0")
    @Max(value = 30, message = "Credits must not exceed 30")
    private Integer credits;

    public CreateCourseRequest() {}

    public CreateCourseRequest(String code, String name, Long departmentId, Long programId, String courseType, Integer credits) {
        this.code = code;
        this.name = name;
        this.departmentId = departmentId;
        this.programId = programId;
        this.courseType = courseType;
        this.credits = credits;
    }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public String getCourseType() { return courseType; }
    public void setCourseType(String courseType) { this.courseType = courseType; }

    public Integer getCredits() { return credits; }
    public void setCredits(Integer credits) { this.credits = credits; }
}
