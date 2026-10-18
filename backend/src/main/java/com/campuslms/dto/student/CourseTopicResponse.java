package com.campuslms.dto.student;

public class CourseTopicResponse {

    private String topicCode;
    private String title;
    private String subtopics;
    private Integer sequenceOrder;

    public CourseTopicResponse() {}

    public CourseTopicResponse(String topicCode, String title, String subtopics, Integer sequenceOrder) {
        this.topicCode = topicCode;
        this.title = title;
        this.subtopics = subtopics;
        this.sequenceOrder = sequenceOrder;
    }

    public String getTopicCode() {
        return topicCode;
    }

    public void setTopicCode(String topicCode) {
        this.topicCode = topicCode;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getSubtopics() {
        return subtopics;
    }

    public void setSubtopics(String subtopics) {
        this.subtopics = subtopics;
    }

    public Integer getSequenceOrder() {
        return sequenceOrder;
    }

    public void setSequenceOrder(Integer sequenceOrder) {
        this.sequenceOrder = sequenceOrder;
    }
}
