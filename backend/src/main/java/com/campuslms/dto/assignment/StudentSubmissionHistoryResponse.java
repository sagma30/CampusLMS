package com.campuslms.dto.assignment;

import java.time.Instant;

public record StudentSubmissionHistoryResponse(
        Long historyId,
        Long assignmentSubmissionId,
        Long assignmentId,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Instant submittedAt,
        Instant replacedAt,
        String studentNote
) {}
