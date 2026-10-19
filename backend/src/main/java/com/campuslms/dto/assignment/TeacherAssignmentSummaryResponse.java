package com.campuslms.dto.assignment;

import java.math.BigDecimal;
import java.time.Instant;

public record TeacherAssignmentSummaryResponse(
        Long id,
        Long courseOfferingId,
        String courseCode,
        String courseTitle,
        Integer unitNumber,
        String unitTitle,
        String title,
        String description,
        Instant deadline,
        BigDecimal maxScore,
        String status, // "ACTIVE", "CLOSED"
        int enrolledCount,
        int submittedCount,
        int pendingCount,
        int completionPercentage,
        boolean hasReferenceFile,
        String referenceFileName
) {}
