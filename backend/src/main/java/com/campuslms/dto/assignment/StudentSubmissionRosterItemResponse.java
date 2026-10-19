package com.campuslms.dto.assignment;

import java.math.BigDecimal;
import java.time.Instant;

public record StudentSubmissionRosterItemResponse(
        Long studentProfileId,
        String studentId,
        String firstName,
        String lastName,
        String fullName,
        String rollNumber,
        Long submissionId,
        String submissionStatus, // "SUBMITTED" or "PENDING"
        Instant submittedAt,
        boolean isLate,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Long version,
        boolean isReviewed,
        BigDecimal score
) {}
