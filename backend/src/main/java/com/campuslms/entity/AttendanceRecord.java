package com.campuslms.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "attendance_records", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"lecture_session_id", "student_profile_id"})
})
public class AttendanceRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "lecture_session_id", nullable = false)
    private LectureSession lectureSession;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "student_profile_id", nullable = false)
    private StudentProfile studentProfile;

    @Column(nullable = false, length = 20)
    private String status;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "marked_by_teacher_id", nullable = false)
    private TeacherProfile markedByTeacher;

    @Column(name = "marked_at", nullable = false, updatable = false)
    private Instant markedAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();

    @Column(name = "correction_reason", length = 255)
    private String correctionReason;

    @Version
    @Column(nullable = false)
    private Long version = 0L;

    public AttendanceRecord() {}

    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }

    public LectureSession getLectureSession() { return lectureSession; }
    public void setLectureSession(LectureSession lectureSession) { this.lectureSession = lectureSession; }

    public StudentProfile getStudentProfile() { return studentProfile; }
    public void setStudentProfile(StudentProfile studentProfile) { this.studentProfile = studentProfile; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public TeacherProfile getMarkedByTeacher() { return markedByTeacher; }
    public void setMarkedByTeacher(TeacherProfile markedByTeacher) { this.markedByTeacher = markedByTeacher; }

    public Instant getMarkedAt() { return markedAt; }
    public void setMarkedAt(Instant markedAt) { this.markedAt = markedAt; }

    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }

    public String getCorrectionReason() { return correctionReason; }
    public void setCorrectionReason(String correctionReason) { this.correctionReason = correctionReason; }

    public Long getVersion() { return version; }
    public void setVersion(Long version) { this.version = version; }
}
