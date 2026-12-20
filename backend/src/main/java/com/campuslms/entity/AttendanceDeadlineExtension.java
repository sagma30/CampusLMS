package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "attendance_deadline_extensions")
public class AttendanceDeadlineExtension {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lecture_session_id", nullable = false)
    private LectureSession lectureSession;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "granted_by_user_id", nullable = false)
    private User grantedByUser;

    @Column(name = "original_deadline", nullable = false)
    private Instant originalDeadline;

    @Column(name = "extended_deadline", nullable = false)
    private Instant extendedDeadline;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String reason;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    public AttendanceDeadlineExtension() {}

    public AttendanceDeadlineExtension(
            LectureSession lectureSession,
            User grantedByUser,
            Instant originalDeadline,
            Instant extendedDeadline,
            String reason
    ) {
        this.lectureSession = lectureSession;
        this.grantedByUser = grantedByUser;
        this.originalDeadline = originalDeadline;
        this.extendedDeadline = extendedDeadline;
        this.reason = reason;
        this.createdAt = Instant.now();
    }

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public LectureSession getLectureSession() {
        return lectureSession;
    }

    public void setLectureSession(LectureSession lectureSession) {
        this.lectureSession = lectureSession;
    }

    public User getGrantedByUser() {
        return grantedByUser;
    }

    public void setGrantedByUser(User grantedByUser) {
        this.grantedByUser = grantedByUser;
    }

    public Instant getOriginalDeadline() {
        return originalDeadline;
    }

    public void setOriginalDeadline(Instant originalDeadline) {
        this.originalDeadline = originalDeadline;
    }

    public Instant getExtendedDeadline() {
        return extendedDeadline;
    }

    public void setExtendedDeadline(Instant extendedDeadline) {
        this.extendedDeadline = extendedDeadline;
    }

    public String getReason() {
        return reason;
    }

    public void setReason(String reason) {
        this.reason = reason;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Instant createdAt) {
        this.createdAt = createdAt;
    }
}

