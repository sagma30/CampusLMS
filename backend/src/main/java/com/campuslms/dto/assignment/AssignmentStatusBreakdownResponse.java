package com.campuslms.dto.assignment;

import java.time.Instant;
import java.util.List;

public record AssignmentStatusBreakdownResponse(
        Long assignmentId,
        String assignmentTitle,
        String courseCode,
        String courseTitle,
        String termBatchLabel,
        int totalEnrolled,
        int submittedCount,
        int pendingCount,
        int reviewedCount,
        int submissionPercentage,
        int onTimeRatePercentage,
        Instant reviewStartedAt,
        Instant deadline,
        List<StudentSubmissionRosterItemResponse> recentTurnIns
) {}
