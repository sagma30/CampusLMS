package com.campuslms.dto.admin;

import java.time.Instant;

public class ProgramResponse {

    private Long id;
    private String code;
    private String name;
    private String degreeType;
    private Long departmentId;
    private String departmentCode;
    private String departmentName;
    private Integer totalSemesters;
    private Instant createdAt;

    public ProgramResponse() {}

    public ProgramResponse(Long id, String code, String name, String degreeType,
                           Long departmentId, String departmentCode, String departmentName,
                           Integer totalSemesters, Instant createdAt) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.degreeType = degreeType;
        this.departmentId = departmentId;
        this.departmentCode = departmentCode;
        this.departmentName = departmentName;
        this.totalSemesters = totalSemesters;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDegreeType() { return degreeType; }
    public void setDegreeType(String degreeType) { this.degreeType = degreeType; }

    public Long getDepartmentId() { return departmentId; }
    public void setDepartmentId(Long departmentId) { this.departmentId = departmentId; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }

    public Integer getTotalSemesters() { return totalSemesters; }
    public void setTotalSemesters(Integer totalSemesters) { this.totalSemesters = totalSemesters; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
