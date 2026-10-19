package com.campuslms.dto.assignment;

import java.math.BigDecimal;
import java.time.Instant;

public record TeacherAssignmentDetailResponse(
        Long id,
        Long courseOfferingId,
        String courseCode,
        String courseTitle,
        String academicTermName,
        String programName,
        String semesterName,
        Integer unitNumber,
        String unitTitle,
        String title,
        String description,
        Instant deadline,
        BigDecimal maxScore,
        String referenceFileName,
        Long referenceFileSizeBytes,
        String referenceMimeType,
        int enrolledCount,
        int submittedCount,
        int pendingCount,
        int completionPercentage,
        int reviewedCount,
        String status
) {}
