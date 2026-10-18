package com.campuslms.dto.teacher;

import com.campuslms.entity.TeacherProfile;

public class TeacherProfileResponse {

    private Long id;
    private Long userId;
    private String employeeId;
    private String firstName;
    private String lastName;
    private String fullName;
    private String email;
    private String departmentCode;
    private String departmentName;
    private String qualification;
    private Boolean isActive;

    public TeacherProfileResponse() {}

    public TeacherProfileResponse(
            Long id,
            Long userId,
            String employeeId,
            String firstName,
            String lastName,
            String fullName,
            String email,
            String departmentCode,
            String departmentName,
            String qualification,
            Boolean isActive
    ) {
        this.id = id;
        this.userId = userId;
        this.employeeId = employeeId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.fullName = fullName;
        this.email = email;
        this.departmentCode = departmentCode;
        this.departmentName = departmentName;
        this.qualification = qualification;
        this.isActive = isActive;
    }

    public static TeacherProfileResponse fromEntity(TeacherProfile profile) {
        if (profile == null) return null;

        String first = profile.getFirstName();
        String last = profile.getLastName();
        String full;
        if (first == null) {
            full = last != null ? last : "";
        } else if (last == null) {
            full = first;
        } else {
            full = (first + " " + last).trim();
        }

        Long userId = profile.getUser() != null ? profile.getUser().getId() : null;
        String email = profile.getUser() != null ? profile.getUser().getEmail() : null;
        Boolean isActive = profile.getUser() != null ? profile.getUser().getIsActive() : null;
        String deptCode = profile.getDepartment() != null ? profile.getDepartment().getCode() : null;
        String deptName = profile.getDepartment() != null ? profile.getDepartment().getName() : null;

        return new TeacherProfileResponse(
                profile.getId(),
                userId,
                profile.getEmployeeId(),
                first,
                last,
                full,
                email,
                deptCode,
                deptName,
                profile.getQualification(),
                isActive
        );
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

    public String getFullName() { return fullName; }
    public void setFullName(String fullName) { this.fullName = fullName; }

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
}
