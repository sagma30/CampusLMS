package com.campuslms.dto.assignment;

import java.time.Instant;

public record StudentSubmissionResponse(
        Long submissionId,
        Long assignmentId,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Instant submittedAt,
        Long version,
        String studentNote,
        boolean isLate,
        String status
) {}
