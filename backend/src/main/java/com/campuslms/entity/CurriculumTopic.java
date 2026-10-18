package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "curriculum_topics", uniqueConstraints = {
    @UniqueConstraint(name = "uq_curriculum_topics_code", columnNames = {"unit_id", "topic_code"})
})
public class CurriculumTopic {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "unit_id", nullable = false)
    private CurriculumUnit unit;

    @Column(name = "topic_code", nullable = false, length = 30)
    private String topicCode;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String subtopics;

    @Column(name = "sequence_order", nullable = false)
    private Integer sequenceOrder = 1;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public CurriculumTopic() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public CurriculumUnit getUnit() { return unit; }
    public void setUnit(CurriculumUnit unit) { this.unit = unit; }

    public String getTopicCode() { return topicCode; }
    public void setTopicCode(String topicCode) { this.topicCode = topicCode; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSubtopics() { return subtopics; }
    public void setSubtopics(String subtopics) { this.subtopics = subtopics; }

    public Integer getSequenceOrder() { return sequenceOrder; }
    public void setSequenceOrder(Integer sequenceOrder) { this.sequenceOrder = sequenceOrder; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
