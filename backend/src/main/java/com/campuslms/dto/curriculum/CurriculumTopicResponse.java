package com.campuslms.dto.curriculum;

public class CurriculumTopicResponse {

    private Long id;
    private Long unitId;
    private String topicCode;
    private String title;
    private String subtopics;
    private Integer sequenceOrder;

    public CurriculumTopicResponse() {}

    public CurriculumTopicResponse(Long id, Long unitId, String topicCode, String title, String subtopics, Integer sequenceOrder) {
        this.id = id;
        this.unitId = unitId;
        this.topicCode = topicCode;
        this.title = title;
        this.subtopics = subtopics;
        this.sequenceOrder = sequenceOrder;
    }

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Long getUnitId() { return unitId; }
    public void setUnitId(Long unitId) { this.unitId = unitId; }

    public String getTopicCode() { return topicCode; }
    public void setTopicCode(String topicCode) { this.topicCode = topicCode; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSubtopics() { return subtopics; }
    public void setSubtopics(String subtopics) { this.subtopics = subtopics; }

    public Integer getSequenceOrder() { return sequenceOrder; }
    public void setSequenceOrder(Integer sequenceOrder) { this.sequenceOrder = sequenceOrder; }
}
