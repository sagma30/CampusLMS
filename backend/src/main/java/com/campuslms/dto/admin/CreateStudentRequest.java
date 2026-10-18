package com.campuslms.dto.admin;

import jakarta.validation.constraints.*;

public class CreateStudentRequest {

    @NotBlank(message = "Student ID is required")
    @Size(max = 50, message = "Student ID cannot exceed 50 characters")
    private String studentId;

    @NotBlank(message = "First name is required")
    @Size(max = 100, message = "First name cannot exceed 100 characters")
    private String firstName;

    @NotBlank(message = "Last name is required")
    @Size(max = 100, message = "Last name cannot exceed 100 characters")
    private String lastName;

    @NotBlank(message = "Email is required")
    @Email(message = "Email must be a valid email address")
    @Size(max = 255, message = "Email cannot exceed 255 characters")
    private String email;

    @NotBlank(message = "Initial password is required")
    @Size(min = 6, max = 100, message = "Initial password must be at least 6 characters")
    private String password;

    @NotBlank(message = "Program code is required")
    @Size(max = 50, message = "Program code cannot exceed 50 characters")
    private String programCode;

    @NotBlank(message = "Academic year is required")
    @Size(max = 50, message = "Academic year cannot exceed 50 characters")
    private String academicYear;

    @NotNull(message = "Semester number is required")
    @Min(value = 1, message = "Semester number must be at least 1")
    @Max(value = 12, message = "Semester number cannot exceed 12")
    private Integer semesterNumber;

    @Size(max = 10, message = "Division cannot exceed 10 characters")
    private String division;

    private Long academicTermId;

    public CreateStudentRequest() {}

    public CreateStudentRequest(String studentId, String firstName, String lastName, String email, String password, String programCode, String academicYear, Integer semesterNumber, String division) {
        this(studentId, firstName, lastName, email, password, programCode, academicYear, semesterNumber, division, null);
    }

    public CreateStudentRequest(String studentId, String firstName, String lastName, String email, String password, String programCode, String academicYear, Integer semesterNumber, String division, Long academicTermId) {
        this.studentId = studentId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.password = password;
        this.programCode = programCode;
        this.academicYear = academicYear;
        this.semesterNumber = semesterNumber;
        this.division = division;
        this.academicTermId = academicTermId;
    }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getAcademicYear() { return academicYear; }
    public void setAcademicYear(String academicYear) { this.academicYear = academicYear; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public String getDivision() { return division; }
    public void setDivision(String division) { this.division = division; }

    public Long getAcademicTermId() { return academicTermId; }
    public void setAcademicTermId(Long academicTermId) { this.academicTermId = academicTermId; }
}
