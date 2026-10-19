package com.campuslms.entity;

import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;

@Entity
@Table(name = "assignments")
public class Assignment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_offering_id", nullable = false)
    private CourseOffering courseOffering;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "created_by_teacher_id", nullable = false)
    private TeacherProfile createdByTeacher;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(nullable = false)
    private Instant deadline;

    @Column(name = "max_score", precision = 5, scale = 2)
    private BigDecimal maxScore;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "curriculum_unit_id")
    private CurriculumUnit curriculumUnit;

    @Column(name = "reference_file_path", length = 500)
    private String referenceFilePath;

    @Column(name = "reference_file_name", length = 255)
    private String referenceFileName;

    @Column(name = "reference_file_size_bytes")
    private Long referenceFileSizeBytes;

    @Column(name = "reference_mime_type", length = 100)
    private String referenceMimeType;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    public Assignment() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public CourseOffering getCourseOffering() { return courseOffering; }
    public void setCourseOffering(CourseOffering courseOffering) { this.courseOffering = courseOffering; }

    public TeacherProfile getCreatedByTeacher() { return createdByTeacher; }
    public void setCreatedByTeacher(TeacherProfile createdByTeacher) { this.createdByTeacher = createdByTeacher; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Instant getDeadline() { return deadline; }
    public void setDeadline(Instant deadline) { this.deadline = deadline; }

    public BigDecimal getMaxScore() { return maxScore; }
    public void setMaxScore(BigDecimal maxScore) { this.maxScore = maxScore; }

    public CurriculumUnit getCurriculumUnit() { return curriculumUnit; }
    public void setCurriculumUnit(CurriculumUnit curriculumUnit) { this.curriculumUnit = curriculumUnit; }

    public String getReferenceFilePath() { return referenceFilePath; }
    public void setReferenceFilePath(String referenceFilePath) { this.referenceFilePath = referenceFilePath; }

    public String getReferenceFileName() { return referenceFileName; }
    public void setReferenceFileName(String referenceFileName) { this.referenceFileName = referenceFileName; }

    public Long getReferenceFileSizeBytes() { return referenceFileSizeBytes; }
    public void setReferenceFileSizeBytes(Long referenceFileSizeBytes) { this.referenceFileSizeBytes = referenceFileSizeBytes; }

    public String getReferenceMimeType() { return referenceMimeType; }
    public void setReferenceMimeType(String referenceMimeType) { this.referenceMimeType = referenceMimeType; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
