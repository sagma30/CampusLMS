package com.campuslms.dto.attendance;

public class RosterStudentItem {

    private Long studentProfileId;
    private String studentId;
    private String firstName;
    private String lastName;
    private String currentStatus;

    public RosterStudentItem() {}

    public RosterStudentItem(Long studentProfileId, String studentId, String firstName, String lastName, String currentStatus) {
        this.studentProfileId = studentProfileId;
        this.studentId = studentId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.currentStatus = currentStatus;
    }

    public Long getStudentProfileId() {
        return studentProfileId;
    }

    public void setStudentProfileId(Long studentProfileId) {
        this.studentProfileId = studentProfileId;
    }

    public String getStudentId() {
        return studentId;
    }

    public void setStudentId(String studentId) {
        this.studentId = studentId;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getCurrentStatus() {
        return currentStatus;
    }

    public void setCurrentStatus(String currentStatus) {
        this.currentStatus = currentStatus;
    }
}
