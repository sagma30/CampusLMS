package com.campuslms.dto.admin;

public class DepartmentResponse {

    private Long id;
    private String code;
    private String name;

    private Long headTeacherId;
    private String headTeacherName;
    private String headTeacherEmployeeId;

    public DepartmentResponse() {}

    public DepartmentResponse(Long id, String code, String name) {
        this.id = id;
        this.code = code;
        this.name = name;
    }

    public DepartmentResponse(Long id, String code, String name, Long headTeacherId, String headTeacherName, String headTeacherEmployeeId) {
        this.id = id;
        this.code = code;
        this.name = name;
        this.headTeacherId = headTeacherId;
        this.headTeacherName = headTeacherName;
        this.headTeacherEmployeeId = headTeacherEmployeeId;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public Long getHeadTeacherId() { return headTeacherId; }
    public void setHeadTeacherId(Long headTeacherId) { this.headTeacherId = headTeacherId; }

    public String getHeadTeacherName() { return headTeacherName; }
    public void setHeadTeacherName(String headTeacherName) { this.headTeacherName = headTeacherName; }

    public String getHeadTeacherEmployeeId() { return headTeacherEmployeeId; }
    public void setHeadTeacherEmployeeId(String headTeacherEmployeeId) { this.headTeacherEmployeeId = headTeacherEmployeeId; }
}
