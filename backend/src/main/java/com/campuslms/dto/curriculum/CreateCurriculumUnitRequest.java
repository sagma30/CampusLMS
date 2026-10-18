package com.campuslms.dto.curriculum;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public class CreateCurriculumUnitRequest {

    @NotNull(message = "Unit number is required")
    @Min(value = 1, message = "Unit number must be greater than 0")
    private Integer unitNumber;

    @NotBlank(message = "Title is required")
    @Size(max = 200, message = "Title cannot exceed 200 characters")
    private String title;

    private String description;

    @Min(value = 1, message = "Planned lectures must be greater than 0 if provided")
    private Integer plannedLectures;

    private Integer sequenceOrder;

    public CreateCurriculumUnitRequest() {}

    public Integer getUnitNumber() { return unitNumber; }
    public void setUnitNumber(Integer unitNumber) { this.unitNumber = unitNumber; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Integer getPlannedLectures() { return plannedLectures; }
    public void setPlannedLectures(Integer plannedLectures) { this.plannedLectures = plannedLectures; }

    public Integer getSequenceOrder() { return sequenceOrder; }
    public void setSequenceOrder(Integer sequenceOrder) { this.sequenceOrder = sequenceOrder; }
}
