package com.campuslms.dto.student;

import com.campuslms.entity.AcademicTerm;
import com.campuslms.entity.StudentProfile;

public class StudentProfileResponse {

    private String studentId;
    private String firstName;
    private String lastName;
    private String collegeEmail;
    private String email;
    private String programCode;
    private String programName;
    private String academicYear;
    private Integer semester;
    private Integer semesterNumber;
    private String division;
    private Boolean isActive;

    public StudentProfileResponse() {}

    public StudentProfileResponse(
            String studentId,
            String firstName,
            String lastName,
            String collegeEmail,
            String email,
            String programCode,
            String programName,
            String academicYear,
            Integer semester,
            Integer semesterNumber,
            String division,
            Boolean isActive
    ) {
        this.studentId = studentId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.collegeEmail = collegeEmail;
        this.email = email;
        this.programCode = programCode;
        this.programName = programName;
        this.academicYear = academicYear;
        this.semester = semester;
        this.semesterNumber = semesterNumber;
        this.division = division;
        this.isActive = isActive;
    }

    public static StudentProfileResponse fromEntity(StudentProfile profile) {
        if (profile == null) return null;

        String studentId = profile.getStudentId();
        String firstName = profile.getFirstName();
        String lastName = profile.getLastName();
        String email = profile.getUser() != null ? profile.getUser().getEmail() : null;
        String progCode = profile.getProgram() != null ? profile.getProgram().getCode() : null;
        String progName = profile.getProgram() != null ? profile.getProgram().getName() : null;

        String acYear = null;
        Integer semNum = null;
        AcademicTerm term = profile.getCurrentTerm();
        if (term != null) {
            if (term.getAcademicYear() != null) {
                acYear = term.getAcademicYear().getName();
            }
            if (term.getSemester() != null) {
                semNum = term.getSemester().getSemesterNumber();
            }
        }

        String div = profile.getDivision();
        Boolean active = profile.getUser() != null ? profile.getUser().getIsActive() : true;

        return new StudentProfileResponse(
                studentId,
                firstName,
                lastName,
                email,
                email,
                progCode,
                progName,
                acYear,
                semNum,
                semNum,
                div,
                active
        );
    }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getFirstName() { return firstName; }
    public void setFirstName(String firstName) { this.firstName = firstName; }

    public String getLastName() { return lastName; }
    public void setLastName(String lastName) { this.lastName = lastName; }

    public String getCollegeEmail() { return collegeEmail; }
    public void setCollegeEmail(String collegeEmail) { this.collegeEmail = collegeEmail; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public String getAcademicYear() { return academicYear; }
    public void setAcademicYear(String academicYear) { this.academicYear = academicYear; }

    public Integer getSemester() { return semester; }
    public void setSemester(Integer semester) { this.semester = semester; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public String getDivision() { return division; }
    public void setDivision(String division) { this.division = division; }

    public Boolean getIsActive() { return isActive; }
    public void setIsActive(Boolean isActive) { this.isActive = isActive; }
}
