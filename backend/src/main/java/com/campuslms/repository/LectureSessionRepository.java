package com.campuslms.repository;

import com.campuslms.entity.LectureSession;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LectureSessionRepository extends JpaRepository<LectureSession, Long> {
    List<LectureSession> findByCourseOfferingIdAndStatusOrderBySessionDateDescStartTimeDesc(Long courseOfferingId, String status);
    long countByCourseOfferingIdAndStatus(Long courseOfferingId, String status);
    boolean existsByCourseOfferingId(Long courseOfferingId);

    @org.springframework.data.jpa.repository.Query("SELECT DISTINCT ls FROM LectureSession ls " +
           "WHERE ls.teacherProfile.id = :teacherProfileId " +
           "   OR ls.courseOffering.id IN (SELECT ct.courseOffering.id FROM CourseTeacher ct WHERE ct.teacherProfile.id = :teacherProfileId) " +
           "ORDER BY ls.sessionDate DESC, ls.startTime DESC")
    List<LectureSession> findAuthorizedSessionsForTeacher(@org.springframework.data.repository.query.Param("teacherProfileId") Long teacherProfileId);

    boolean existsByCourseOfferingIdAndTeacherProfileId(Long courseOfferingId, Long teacherProfileId);

    List<LectureSession> findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(Long courseOfferingId, Long teacherProfileId, java.time.LocalDate sessionDate);
}
