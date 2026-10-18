package com.campuslms.dto.curriculum;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class CreateCurriculumTopicRequest {

    @NotBlank(message = "Topic code is required")
    @Size(max = 30, message = "Topic code cannot exceed 30 characters")
    private String topicCode;

    @NotBlank(message = "Title is required")
    @Size(max = 200, message = "Title cannot exceed 200 characters")
    private String title;

    @NotBlank(message = "Subtopics content is required")
    private String subtopics;

    private Integer sequenceOrder;

    public CreateCurriculumTopicRequest() {}

    public String getTopicCode() { return topicCode; }
    public void setTopicCode(String topicCode) { this.topicCode = topicCode; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSubtopics() { return subtopics; }
    public void setSubtopics(String subtopics) { this.subtopics = subtopics; }

    public Integer getSequenceOrder() { return sequenceOrder; }
    public void setSequenceOrder(Integer sequenceOrder) { this.sequenceOrder = sequenceOrder; }
}
