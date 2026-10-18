package com.campuslms.dto.admin;

import java.time.Instant;
import java.time.LocalDate;

public class CourseOfferingResponse {

    private Long id;
    private Long courseId;
    private String courseCode;
    private String courseName;
    private String courseType;
    private Integer credits;

    private Long programId;
    private String programCode;
    private String programName;

    private Long academicTermId;
    private String academicYearName;
    private Integer semesterNumber;
    private String termType;
    private Boolean isTermActive;
    private LocalDate termStartDate;
    private LocalDate termEndDate;

    private Instant createdAt;
    private java.util.List<CourseTeacherResponse> assignedTeachers = new java.util.ArrayList<>();

    public CourseOfferingResponse() {}

    public CourseOfferingResponse(
            Long id,
            Long courseId,
            String courseCode,
            String courseName,
            String courseType,
            Integer credits,
            Long programId,
            String programCode,
            String programName,
            Long academicTermId,
            String academicYearName,
            Integer semesterNumber,
            String termType,
            Boolean isTermActive,
            LocalDate termStartDate,
            LocalDate termEndDate,
            Instant createdAt
    ) {
        this.id = id;
        this.courseId = courseId;
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.courseType = courseType;
        this.credits = credits;
        this.programId = programId;
        this.programCode = programCode;
        this.programName = programName;
        this.academicTermId = academicTermId;
        this.academicYearName = academicYearName;
        this.semesterNumber = semesterNumber;
        this.termType = termType;
        this.isTermActive = isTermActive;
        this.termStartDate = termStartDate;
        this.termEndDate = termEndDate;
        this.createdAt = createdAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCourseId() { return courseId; }
    public void setCourseId(Long courseId) { this.courseId = courseId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public String getCourseType() { return courseType; }
    public void setCourseType(String courseType) { this.courseType = courseType; }

    public Integer getCredits() { return credits; }
    public void setCredits(Integer credits) { this.credits = credits; }

    public Long getProgramId() { return programId; }
    public void setProgramId(Long programId) { this.programId = programId; }

    public String getProgramCode() { return programCode; }
    public void setProgramCode(String programCode) { this.programCode = programCode; }

    public String getProgramName() { return programName; }
    public void setProgramName(String programName) { this.programName = programName; }

    public Long getAcademicTermId() { return academicTermId; }
    public void setAcademicTermId(Long academicTermId) { this.academicTermId = academicTermId; }

    public String getAcademicYearName() { return academicYearName; }
    public void setAcademicYearName(String academicYearName) { this.academicYearName = academicYearName; }

    public Integer getSemesterNumber() { return semesterNumber; }
    public void setSemesterNumber(Integer semesterNumber) { this.semesterNumber = semesterNumber; }

    public String getTermType() { return termType; }
    public void setTermType(String termType) { this.termType = termType; }

    public Boolean getIsTermActive() { return isTermActive; }
    public void setIsTermActive(Boolean isTermActive) { this.isTermActive = isTermActive; }

    public LocalDate getTermStartDate() { return termStartDate; }
    public void setTermStartDate(LocalDate termStartDate) { this.termStartDate = termStartDate; }

    public LocalDate getTermEndDate() { return termEndDate; }
    public void setTermEndDate(LocalDate termEndDate) { this.termEndDate = termEndDate; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public java.util.List<CourseTeacherResponse> getAssignedTeachers() { return assignedTeachers; }
    public void setAssignedTeachers(java.util.List<CourseTeacherResponse> assignedTeachers) {
        this.assignedTeachers = assignedTeachers != null ? assignedTeachers : new java.util.ArrayList<>();
    }

    private Integer enrolledCount = 0;

    public Integer getEnrolledCount() { return enrolledCount; }
    public void setEnrolledCount(Integer enrolledCount) { this.enrolledCount = enrolledCount != null ? enrolledCount : 0; }

    private Long curriculumId;
    private String curriculumTitle;

    public Long getCurriculumId() { return curriculumId; }
    public void setCurriculumId(Long curriculumId) { this.curriculumId = curriculumId; }

    public String getCurriculumTitle() { return curriculumTitle; }
    public void setCurriculumTitle(String curriculumTitle) { this.curriculumTitle = curriculumTitle; }
}
