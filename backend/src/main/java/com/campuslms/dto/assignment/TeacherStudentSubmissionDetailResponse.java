package com.campuslms.dto.assignment;

import java.math.BigDecimal;
import java.time.Instant;

public record TeacherStudentSubmissionDetailResponse(
        Long submissionId,
        Long assignmentId,
        String assignmentTitle,
        String courseCode,
        String courseTitle,
        Integer unitNumber,
        String unitTitle,
        Long studentProfileId,
        String studentId,
        String fullName,
        String rollNumber,
        String programSemesterLabel,
        Instant submittedAt,
        Instant deadline,
        boolean isLate,
        String studentNote,
        String fileName,
        Long fileSizeBytes,
        String mimeType,
        Long version,
        Instant reviewedAt,
        BigDecimal score,
        BigDecimal maxScore,
        String feedback,
        Long nextStudentProfileId
) {}
