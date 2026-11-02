package com.campuslms.dto.attendance;

public class TeacherCourseOptionResponse {

    private Long courseOfferingId;
    private String courseCode;
    private String courseTitle;
    private String termName;
    private int enrolledCount;

    public TeacherCourseOptionResponse() {}

    public TeacherCourseOptionResponse(Long courseOfferingId, String courseCode, String courseTitle, String termName, int enrolledCount) {
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseTitle = courseTitle;
        this.termName = termName;
        this.enrolledCount = enrolledCount;
    }

    public Long getCourseOfferingId() {
        return courseOfferingId;
    }

    public void setCourseOfferingId(Long courseOfferingId) {
        this.courseOfferingId = courseOfferingId;
    }

    public String getCourseCode() {
        return courseCode;
    }

    public void setCourseCode(String courseCode) {
        this.courseCode = courseCode;
    }

    public String getCourseTitle() {
        return courseTitle;
    }

    public void setCourseTitle(String courseTitle) {
        this.courseTitle = courseTitle;
    }

    public String getTermName() {
        return termName;
    }

    public void setTermName(String termName) {
        this.termName = termName;
    }

    public int getEnrolledCount() {
        return enrolledCount;
    }

    public void setEnrolledCount(int enrolledCount) {
        this.enrolledCount = enrolledCount;
    }
}
