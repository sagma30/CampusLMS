package com.campuslms.dto.assignment;

import java.math.BigDecimal;

public record ReviewSubmissionRequest(
        BigDecimal score,
        String feedback
) {}
