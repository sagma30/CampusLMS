package com.campuslms.dto.curriculum;

import java.util.ArrayList;
import java.util.List;

public class CurriculumUnitResponse {

    private Long id;
    private Long curriculumId;
    private Integer unitNumber;
    private String title;
    private String description;
    private Integer plannedLectures;
    private Integer sequenceOrder;
    private List<CurriculumTopicResponse> topics = new ArrayList<>();

    public CurriculumUnitResponse() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getCurriculumId() { return curriculumId; }
    public void setCurriculumId(Long curriculumId) { this.curriculumId = curriculumId; }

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

    public List<CurriculumTopicResponse> getTopics() { return topics; }
    public void setTopics(List<CurriculumTopicResponse> topics) { this.topics = topics; }
}
