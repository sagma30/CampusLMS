package com.campuslms.dto.student;

import java.util.List;

public class StudentCourseDetailResponse {

    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private String termName;
    private String primaryTeacher;
    private String department;
    private Integer credits;
    private Integer conductedLectures;
    private Integer totalLecturesPlanned;
    private String syllabusOverview;
    private List<CourseUnitResponse> units;

    public StudentCourseDetailResponse() {}

    public StudentCourseDetailResponse(
            Long courseOfferingId,
            String courseCode,
            String courseTitle,
            String termName,
            String primaryTeacher,
            String department,
            Integer credits,
            Integer conductedLectures,
            Integer totalLecturesPlanned,
            String syllabusOverview,
            List<CourseUnitResponse> units
    ) {
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.termName = termName;
        this.primaryTeacher = primaryTeacher;
        this.department = department;
        this.credits = credits;
        this.conductedLectures = conductedLectures;
        this.totalLecturesPlanned = totalLecturesPlanned;
        this.syllabusOverview = syllabusOverview;
        this.units = units;
    }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseTitle() { return courseTitle; }
    public void setCourseTitle(String courseTitle) { this.courseTitle = courseTitle; }

    public String getTermName() { return termName; }
    public void setTermName(String termName) { this.termName = termName; }

    public String getPrimaryTeacher() { return primaryTeacher; }
    public void setPrimaryTeacher(String primaryTeacher) { this.primaryTeacher = primaryTeacher; }

    public String getDepartment() { return department; }
    public void setDepartment(String department) { this.department = department; }

    public Integer getCredits() { return credits; }
    public void setCredits(Integer credits) { this.credits = credits; }

    public Integer getConductedLectures() { return conductedLectures; }
    public void setConductedLectures(Integer conductedLectures) { this.conductedLectures = conductedLectures; }

    public Integer getTotalLecturesPlanned() { return totalLecturesPlanned; }
    public void setTotalLecturesPlanned(Integer totalLecturesPlanned) { this.totalLecturesPlanned = totalLecturesPlanned; }

    public String getSyllabusOverview() { return syllabusOverview; }
    public void setSyllabusOverview(String syllabusOverview) { this.syllabusOverview = syllabusOverview; }

    public List<CourseUnitResponse> getUnits() { return units; }
    public void setUnits(List<CourseUnitResponse> units) { this.units = units; }
}
