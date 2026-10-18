package com.campuslms.dto.admin;

import java.time.Instant;

public class EnrollmentResponse {

    private Long id;
    private Long courseOfferingId;
    private Long courseId;
    private String courseCode;
    private String courseName;
    private Integer credits;

    private Long academicTermId;
    private String academicTermName;
    private String academicYearName;

    private Long programId;
    private String programCode;
    private String programName;

    private Long studentProfileId;
    private String studentId;
    private String studentFirstName;
    private String studentLastName;
    private String studentFullName;
    private String studentEmail;
    private String division;

    private String status;
    private Instant enrolledAt;

    public EnrollmentResponse() {}

    public EnrollmentResponse(
            Long id,
            Long courseOfferingId,
            Long courseId,
            String courseCode,
            String courseName,
            Integer credits,
            Long academicTermId,
            String academicTermName,
            String academicYearName,
            Long programId,
            String programCode,
            String programName,
            Long studentProfileId,
            String studentId,
            String studentFirstName,
            String studentLastName,
            String studentFullName,
            String studentEmail,
            String division,
            String status,
            Instant enrolledAt
    ) {
        this.id = id;
        this.courseOfferingId = courseOfferingId;
        this.courseId = courseId;
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.credits = credits;
        this.academicTermId = academicTermId;
        this.academicTermName = academicTermName;
        this.academicYearName = academicYearName;
        this.programId = programId;
        this.programCode = programCode;
        this.programName = programName;
        this.studentProfileId = studentProfileId;
        this.studentId = studentId;
        this.studentFirstName = studentFirstName;
        this.studentLastName = studentLastName;
        this.studentFullName = studentFullName;
        this.studentEmail = studentEmail;
        this.division = division;
        this.status = status;
        this.enrolledAt = enrolledAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }

    public Long getCourseId() { return courseId; }
    public void setCourseId(Long courseId) { this.courseId = courseId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public Integer getCredits() { return credits; }
    public void setCredits(Integer credits) { this.credits = credits; }

    public Long getAcademicTermId() { return academicTermId; }
    public void setAcademicTermId(Long academicTermId) { this.academicTermId = academicTermId; }

    public String getAcademicTermName() { return academicTermName; }
    public void setAcademicTermName(String academicTermName) { this.academicTermName = academicTermName; }

    public String getAcademicYearName() { return academicYearName; }
    public void setAcademicYearName(String academicYearName) { this.academicYearName = academicYearName; }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public Long getStudentProfileId() { return studentProfileId; }
    public void setStudentProfileId(Long studentProfileId) { this.studentProfileId = studentProfileId; }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getStudentFirstName() { return studentFirstName; }
    public void setStudentFirstName(String studentFirstName) { this.studentFirstName = studentFirstName; }

    public String getStudentLastName() { return studentLastName; }
    public void setStudentLastName(String studentLastName) { this.studentLastName = studentLastName; }

    public String getStudentFullName() { return studentFullName; }
    public void setStudentFullName(String studentFullName) { this.studentFullName = studentFullName; }

    public String getStudentEmail() { return studentEmail; }
    public void setStudentEmail(String studentEmail) { this.studentEmail = studentEmail; }

    public String getDivision() { return division; }
    public void setDivision(String division) { this.division = division; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Instant getEnrolledAt() { return enrolledAt; }
    public void setEnrolledAt(Instant enrolledAt) { this.enrolledAt = enrolledAt; }
}
