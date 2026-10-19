package com.campuslms.dto.assignment;

import java.math.BigDecimal;
import java.time.Instant;

public record StudentAssignmentSummaryResponse(
        Long assignmentId,
        Long courseOfferingId,
        String courseCode,
        String courseTitle,
        Integer unitNumber,
        String unitTitle,
        String title,
        String description,
        Instant deadline,
        BigDecimal maxScore,
        String teacherName,
        boolean hasReferenceFile,
        String referenceFileName,
        String status,
        boolean isLate,
        Instant submittedAt,
        String submissionFileName,
        Long submissionFileSizeBytes,
        Long submissionVersion,
        BigDecimal score,
        String feedback,
        boolean canSubmitOrReplace
) {}
