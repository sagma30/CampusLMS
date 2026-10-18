package com.campuslms.dto.admin;

import java.time.Instant;

public class CourseResponse {

    private Long id;
    private String code;
    private String name;
    private Long departmentId;
    private String departmentCode;
    private String departmentName;
    private Long programId;
    private String programCode;
    private String programName;
    private String courseType;
    private Integer credits;
    private Instant createdAt;

    public CourseResponse() {}

    public CourseResponse(Long id, String code, String name,
                          Long departmentId, String departmentCode, String departmentName,
                          Long programId, String programCode, String programName,
                          String courseType, Integer credits, Instant createdAt) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.departmentId = departmentId;
        this.departmentCode = departmentCode;
        this.departmentName = departmentName;
        this.programId = programId;
        this.programCode = programCode;
        this.programName = programName;
        this.courseType = courseType;
        this.credits = credits;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public String getCourseType() { return courseType; }
    public void setCourseType(String courseType) { this.courseType = courseType; }

    public Integer getCredits() { return credits; }
    public void setCredits(Integer credits) { this.credits = credits; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
