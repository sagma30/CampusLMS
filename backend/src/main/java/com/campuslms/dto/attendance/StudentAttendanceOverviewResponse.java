package com.campuslms.dto.attendance;

import java.util.List;

public class StudentAttendanceOverviewResponse {

    private String studentId;
    private String academicTerm;
    private String academicYear;
    private int overallAttended;
    private int overallTotal;
    private double overallPercentage;
    private String overallStanding;
    private List<SubjectAttendanceSummaryResponse> subjects;

    public StudentAttendanceOverviewResponse() {}

    public StudentAttendanceOverviewResponse(String studentId, String academicTerm, String academicYear,
                                           int overallAttended, int overallTotal, double overallPercentage,
                                           String overallStanding, List<SubjectAttendanceSummaryResponse> subjects) {
        this.studentId = studentId;
        this.academicTerm = academicTerm;
        this.academicYear = academicYear;
        this.overallAttended = overallAttended;
        this.overallTotal = overallTotal;
        this.overallPercentage = overallPercentage;
        this.overallStanding = overallStanding;
        this.subjects = subjects;
    }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getAcademicTerm() { return academicTerm; }
    public void setAcademicTerm(String academicTerm) { this.academicTerm = academicTerm; }

    public String getAcademicYear() { return academicYear; }
    public void setAcademicYear(String academicYear) { this.academicYear = academicYear; }

    public int getOverallAttended() { return overallAttended; }
    public void setOverallAttended(int overallAttended) { this.overallAttended = overallAttended; }

    public int getOverallTotal() { return overallTotal; }
    public void setOverallTotal(int overallTotal) { this.overallTotal = overallTotal; }

    public double getOverallPercentage() { return overallPercentage; }
    public void setOverallPercentage(double overallPercentage) { this.overallPercentage = overallPercentage; }

    public String getOverallStanding() { return overallStanding; }
    public void setOverallStanding(String overallStanding) { this.overallStanding = overallStanding; }

    public List<SubjectAttendanceSummaryResponse> getSubjects() { return subjects; }
    public void setSubjects(List<SubjectAttendanceSummaryResponse> subjects) { this.subjects = subjects; }
}
