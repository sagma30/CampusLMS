package com.campuslms.dto.teacher;

public record TeacherCourseOfferingResponse(
        Long courseOfferingId,
        String courseCode,
        String courseTitle,
        String termName,
        String programName,
        int enrolledCount,
        boolean isPrimary
) {}
