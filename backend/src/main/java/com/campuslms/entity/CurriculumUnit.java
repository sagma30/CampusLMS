package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "curriculum_units", uniqueConstraints = {
    @UniqueConstraint(name = "uq_curriculum_units_number", columnNames = {"curriculum_id", "unit_number"})
})
public class CurriculumUnit {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "curriculum_id", nullable = false)
    private CourseCurriculum curriculum;

    @Column(name = "unit_number", nullable = false)
    private Integer unitNumber;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "planned_lectures")
    private Integer plannedLectures;

    @Column(name = "sequence_order", nullable = false)
    private Integer sequenceOrder = 1;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @OneToMany(mappedBy = "unit", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sequenceOrder ASC, topicCode ASC")
    private List<CurriculumTopic> topics = new ArrayList<>();

    public CurriculumUnit() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public CourseCurriculum getCurriculum() { return curriculum; }
    public void setCurriculum(CourseCurriculum curriculum) { this.curriculum = curriculum; }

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

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }

    public List<CurriculumTopic> getTopics() { return topics; }
    public void setTopics(List<CurriculumTopic> topics) {
        if (this.curriculum != null && this.id != null && !"DRAFT".equals(this.curriculum.getStatus())) {
            throw new IllegalStateException("Cannot modify topics of a unit in a curriculum with status '" + this.curriculum.getStatus() + "'. Published and archived curricula are immutable.");
        }
        this.topics = topics;
    }

    public void addTopic(CurriculumTopic topic) {
        if (this.curriculum != null && !"DRAFT".equals(this.curriculum.getStatus())) {
            throw new IllegalStateException("Cannot add topics to a unit in a curriculum with status '" + this.curriculum.getStatus() + "'. Published and archived curricula are immutable.");
        }
        topics.add(topic);
        topic.setUnit(this);
    }

    public void removeTopic(CurriculumTopic topic) {
        if (this.curriculum != null && !"DRAFT".equals(this.curriculum.getStatus())) {
            throw new IllegalStateException("Cannot remove topics from a unit in a curriculum with status '" + this.curriculum.getStatus() + "'. Published and archived curricula are immutable.");
        }
        topics.remove(topic);
        topic.setUnit(null);
    }
}
