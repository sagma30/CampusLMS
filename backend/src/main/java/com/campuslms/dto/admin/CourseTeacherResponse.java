package com.campuslms.dto.admin;

import java.time.Instant;

public class CourseTeacherResponse {

    private Long id;
    private Long courseOfferingId;
    private String courseCode;
    private String courseName;
    private Long teacherProfileId;
    private String teacherEmployeeId;
    private String teacherFirstName;
    private String teacherLastName;
    private String teacherFullName;
    private String teacherEmail;
    private String departmentCode;
    private String departmentName;
    private Boolean isPrimary;
    private Instant assignedAt;

    public CourseTeacherResponse() {}

    public CourseTeacherResponse(
            Long id,
            Long courseOfferingId,
            String courseCode,
            String courseName,
            Long teacherProfileId,
            String teacherEmployeeId,
            String teacherFirstName,
            String teacherLastName,
            String teacherEmail,
            String departmentCode,
            String departmentName,
            Boolean isPrimary,
            Instant assignedAt
    ) {
        this.id = id;
        this.courseOfferingId = courseOfferingId;
        this.courseCode = courseCode;
        this.courseName = courseName;
        this.teacherProfileId = teacherProfileId;
        this.teacherEmployeeId = teacherEmployeeId;
        this.teacherFirstName = teacherFirstName;
        this.teacherLastName = teacherLastName;
        this.teacherFullName = (teacherFirstName != null ? teacherFirstName : "") +
                (teacherLastName != null && !teacherLastName.isEmpty() ? " " + teacherLastName : "");
        this.teacherEmail = teacherEmail;
        this.departmentCode = departmentCode;
        this.departmentName = departmentName;
        this.isPrimary = isPrimary;
        this.assignedAt = assignedAt;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCourseOfferingId() { return courseOfferingId; }
    public void setCourseOfferingId(Long courseOfferingId) { this.courseOfferingId = courseOfferingId; }

    public String getCourseCode() { return courseCode; }
    public void setCourseCode(String courseCode) { this.courseCode = courseCode; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public Long getTeacherProfileId() { return teacherProfileId; }
    public void setTeacherProfileId(Long teacherProfileId) { this.teacherProfileId = teacherProfileId; }

    public String getTeacherEmployeeId() { return teacherEmployeeId; }
    public void setTeacherEmployeeId(String teacherEmployeeId) { this.teacherEmployeeId = teacherEmployeeId; }

    public String getTeacherFirstName() { return teacherFirstName; }
    public void setTeacherFirstName(String teacherFirstName) { this.teacherFirstName = teacherFirstName; }

    public String getTeacherLastName() { return teacherLastName; }
    public void setTeacherLastName(String teacherLastName) { this.teacherLastName = teacherLastName; }

    public String getTeacherFullName() { return teacherFullName; }
    public void setTeacherFullName(String teacherFullName) { this.teacherFullName = teacherFullName; }

    public String getTeacherEmail() { return teacherEmail; }
    public void setTeacherEmail(String teacherEmail) { this.teacherEmail = teacherEmail; }

    public String getDepartmentCode() { return departmentCode; }
    public void setDepartmentCode(String departmentCode) { this.departmentCode = departmentCode; }

    public String getDepartmentName() { return departmentName; }
    public void setDepartmentName(String departmentName) { this.departmentName = departmentName; }

    public Boolean getIsPrimary() { return isPrimary; }
    public void setIsPrimary(Boolean isPrimary) { this.isPrimary = isPrimary; }

    public Instant getAssignedAt() { return assignedAt; }
    public void setAssignedAt(Instant assignedAt) { this.assignedAt = assignedAt; }
}
