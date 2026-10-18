package com.campuslms.dto.curriculum;

import jakarta.validation.constraints.NotNull;

public class BindCurriculumOfferingRequest {

    @NotNull(message = "Curriculum ID is required")
    private Long curriculumId;

    public BindCurriculumOfferingRequest() {}

    public BindCurriculumOfferingRequest(Long curriculumId) {
        this.curriculumId = curriculumId;
    }

    public Long getCurriculumId() { return curriculumId; }
    public void setCurriculumId(Long curriculumId) { this.curriculumId = curriculumId; }
}
