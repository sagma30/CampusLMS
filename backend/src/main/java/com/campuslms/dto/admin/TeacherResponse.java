package com.campuslms.dto.admin;

import java.time.Instant;

public class TeacherResponse {

    private Long id;
    private Long userId;
    private String employeeId;
    private String firstName;
    private String lastName;
    private String email;
    private String departmentCode;
    private String departmentName;
    private String qualification;
    private Boolean isActive;
    private Instant createdAt;

    public TeacherResponse() {}

    public TeacherResponse(Long id, Long userId, String employeeId, String firstName, String lastName,
                           String email, String departmentCode, String departmentName,
                           String qualification, Boolean isActive, Instant createdAt) {
        this.id = id;
        this.userId = userId;
        this.employeeId = employeeId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.departmentCode = departmentCode;
        this.departmentName = departmentName;
        this.qualification = qualification;
        this.isActive = isActive;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }

    public String getEmployeeId() { return employeeId; }
    public void setEmployeeId(String employeeId) { this.employeeId = employeeId; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getFullName() {
        if (firstName == null) return lastName != null ? lastName : "";
        if (lastName == null) return firstName;
        return (firstName + " " + lastName).trim();
    }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }

    public String getQualification() { return qualification; }
    public void setQualification(String qualification) { this.qualification = qualification; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
