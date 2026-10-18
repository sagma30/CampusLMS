package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "course_curricula", uniqueConstraints = {
    @UniqueConstraint(name = "uq_course_curricula_version", columnNames = {"course_id", "semester_id", "scheme_version", "revision_number"})
})
public class CourseCurriculum {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "semester_id", nullable = false)
    private Semester semester;

    @Column(name = "scheme_version", nullable = false, length = 50)
    private String schemeVersion;

    @Column(name = "revision_number", nullable = false)
    private Integer revisionNumber = 1;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(name = "syllabus_overview", nullable = false, columnDefinition = "TEXT")
    private String syllabusOverview;

    @Column(nullable = false, length = 20)
    private String status = "DRAFT";

    @Column(name = "published_at")
    private Instant publishedAt;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "published_by_user_id")
    private User publishedBy;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @OneToMany(mappedBy = "curriculum", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sequenceOrder ASC, unitNumber ASC")
    private List<CurriculumUnit> units = new ArrayList<>();

    public CourseCurriculum() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }

    public Semester getSemester() { return semester; }
    public void setSemester(Semester semester) { this.semester = semester; }

    public String getSchemeVersion() { return schemeVersion; }
    public void setSchemeVersion(String schemeVersion) { this.schemeVersion = schemeVersion; }

    public Integer getRevisionNumber() { return revisionNumber; }
    public void setRevisionNumber(Integer revisionNumber) { this.revisionNumber = revisionNumber; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getSyllabusOverview() { return syllabusOverview; }
    public void setSyllabusOverview(String syllabusOverview) { this.syllabusOverview = syllabusOverview; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public Instant getPublishedAt() { return publishedAt; }
    public void setPublishedAt(Instant publishedAt) { this.publishedAt = publishedAt; }

    public User getPublishedBy() { return publishedBy; }
    public void setPublishedBy(User publishedBy) { this.publishedBy = publishedBy; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }

    public List<CurriculumUnit> getUnits() { return units; }
    public void setUnits(List<CurriculumUnit> units) {
        if (this.id != null && !"DRAFT".equals(this.status)) {
            throw new IllegalStateException("Cannot modify units of a curriculum with status '" + this.status + "'. Published and archived curricula are immutable.");
        }
        this.units = units;
    }

    public void addUnit(CurriculumUnit unit) {
        if (!"DRAFT".equals(this.status)) {
            throw new IllegalStateException("Cannot add units to a curriculum with status '" + this.status + "'. Published and archived curricula are immutable.");
        }
        units.add(unit);
        unit.setCurriculum(this);
    }

    public void removeUnit(CurriculumUnit unit) {
        if (!"DRAFT".equals(this.status)) {
            throw new IllegalStateException("Cannot remove units from a curriculum with status '" + this.status + "'. Published and archived curricula are immutable.");
        }
        units.remove(unit);
        unit.setCurriculum(null);
    }
}
