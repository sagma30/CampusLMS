package com.campuslms.dto.admin;

import java.time.Instant;

public class StudentResponse {

    private Long id;
    private Long userId;
    private String studentId;
    private String firstName;
    private String lastName;
    private String email;
    private String programCode;
    private String programName;
    private String academicYear;
    private Integer semesterNumber;
    private String division;
    private Boolean isActive;
    private Instant createdAt;

    public StudentResponse() {}

    public StudentResponse(Long id, Long userId, String studentId, String firstName, String lastName, String email, String programCode, String programName, String academicYear, Integer semesterNumber, String division, Boolean isActive, Instant createdAt) {
        this.id = id;
        this.userId = userId;
        this.studentId = studentId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.programCode = programCode;
        this.programName = programName;
        this.academicYear = academicYear;
        this.semesterNumber = semesterNumber;
        this.division = division;
        this.isActive = isActive;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public String getAcademicYear() { return academicYear; }
    public void setAcademicYear(String academicYear) { this.academicYear = academicYear; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public String getDivision() { return division; }
    public void setDivision(String division) { this.division = division; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
