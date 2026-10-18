package com.campuslms.dto.student;

import java.util.ArrayList;
import java.util.List;

public class CourseUnitResponse {

    private Integer unitNumber;
    private String title;
    private String description;
    private Integer plannedLectures;
    private List<CourseTopicResponse> topics = new ArrayList<>();

    public CourseUnitResponse() {}

    public CourseUnitResponse(Integer unitNumber, String title, String description, Integer plannedLectures) {
        this.unitNumber = unitNumber;
        this.title = title;
        this.description = description;
        this.plannedLectures = plannedLectures;
        this.topics = new ArrayList<>();
    }

    public CourseUnitResponse(
            Integer unitNumber,
            String title,
            String description,
            Integer plannedLectures,
            List<CourseTopicResponse> topics
    ) {
        this.unitNumber = unitNumber;
        this.title = title;
        this.description = description;
        this.plannedLectures = plannedLectures;
        this.topics = topics != null ? topics : new ArrayList<>();
    }

    public Integer getUnitNumber() { return unitNumber; }
    public void setUnitNumber(Integer unitNumber) { this.unitNumber = unitNumber; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Integer getPlannedLectures() { return plannedLectures; }
    public void setPlannedLectures(Integer plannedLectures) { this.plannedLectures = plannedLectures; }

    public List<CourseTopicResponse> getTopics() { return topics; }
    public void setTopics(List<CourseTopicResponse> topics) {
        this.topics = topics != null ? topics : new ArrayList<>();
    }
}
