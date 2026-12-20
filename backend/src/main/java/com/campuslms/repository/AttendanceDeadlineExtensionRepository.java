package com.campuslms.repository;

import com.campuslms.entity.AttendanceDeadlineExtension;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface AttendanceDeadlineExtensionRepository extends JpaRepository<AttendanceDeadlineExtension, Long> {

    List<AttendanceDeadlineExtension> findByLectureSessionIdOrderByCreatedAtDesc(Long lectureSessionId);

    Optional<AttendanceDeadlineExtension> findTopByLectureSessionIdOrderByExtendedDeadlineDesc(Long lectureSessionId);

    @Query("SELECT e FROM AttendanceDeadlineExtension e WHERE e.lectureSession.id = :sessionId AND e.extendedDeadline > :now ORDER BY e.extendedDeadline DESC")
    List<AttendanceDeadlineExtension> findActiveExtensions(@Param("sessionId") Long sessionId, @Param("now") Instant now);

    boolean existsByLectureSessionIdAndExtendedDeadlineAfter(Long lectureSessionId, Instant after);
}

