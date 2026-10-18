package com.campuslms.dto.admin;

public class AdminOverviewResponse {

    private long totalStudents;
    private long totalTeachers;
    private long activeStudents;

    public AdminOverviewResponse() {}

    public AdminOverviewResponse(long totalStudents, long totalTeachers, long activeStudents) {
        this.totalStudents = totalStudents;
        this.totalTeachers = totalTeachers;
        this.activeStudents = activeStudents;
    }

    public long getTotalStudents() {
        return totalStudents;
    }

    public void setTotalStudents(long totalStudents) {
        this.totalStudents = totalStudents;
    }

    public long getTotalTeachers() {
        return totalTeachers;
    }

    public void setTotalTeachers(long totalTeachers) {
        this.totalTeachers = totalTeachers;
    }

    public long getActiveStudents() {
        return activeStudents;
    }

    public void setActiveStudents(long activeStudents) {
        this.activeStudents = activeStudents;
    }
}
