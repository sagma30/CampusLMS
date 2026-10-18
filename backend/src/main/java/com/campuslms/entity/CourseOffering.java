package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "course_offerings", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"course_id", "academic_term_id"})
})
public class CourseOffering {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "course_id", nullable = false)
    private Course course;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "academic_term_id", nullable = false)
    private AcademicTerm academicTerm;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "curriculum_id")
    private CourseCurriculum curriculum;

    public CourseOffering() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public Course getCourse() { return course; }
    public void setCourse(Course course) { this.course = course; }

    public AcademicTerm getAcademicTerm() { return academicTerm; }
    public void setAcademicTerm(AcademicTerm academicTerm) { this.academicTerm = academicTerm; }

    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }

    public CourseCurriculum getCurriculum() { return curriculum; }
    public void setCurriculum(CourseCurriculum curriculum) { this.curriculum = curriculum; }
}
