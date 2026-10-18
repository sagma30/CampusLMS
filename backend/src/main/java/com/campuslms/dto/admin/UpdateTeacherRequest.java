package com.campuslms.dto.admin;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class UpdateTeacherRequest {

    @NotBlank(message = "First name is required")
    @Size(max = 100, message = "First name cannot exceed 100 characters")
    private String firstName;

    @NotBlank(message = "Last name is required")
    @Size(max = 100, message = "Last name cannot exceed 100 characters")
    private String lastName;

    @NotBlank(message = "Department code is required")
    @Size(max = 50, message = "Department code cannot exceed 50 characters")
    private String departmentCode;

    @Size(max = 255, message = "Qualification cannot exceed 255 characters")
    private String qualification;

    public UpdateTeacherRequest() {}

    public UpdateTeacherRequest(String firstName, String lastName, String departmentCode, String qualification) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.departmentCode = departmentCode;
        this.qualification = qualification;
    }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getQualification() { return qualification; }
    public void setQualification(String qualification) { this.qualification = qualification; }
}
