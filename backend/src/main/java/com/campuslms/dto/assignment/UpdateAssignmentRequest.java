package com.campuslms.dto.assignment;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.Instant;

public record UpdateAssignmentRequest(
        @NotBlank(message = "Assignment title is required")
        @Size(max = 200, message = "Assignment title must not exceed 200 characters")
        String title,

        String description,

        @NotNull(message = "Submission deadline is required")
        Instant deadline,

        BigDecimal maxScore,

        Long curriculumUnitId
) {}
