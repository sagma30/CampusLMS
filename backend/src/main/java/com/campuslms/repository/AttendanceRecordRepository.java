package com.campuslms.repository;

import com.campuslms.entity.AttendanceRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AttendanceRecordRepository extends JpaRepository<AttendanceRecord, Long> {

    Optional<AttendanceRecord> findByLectureSessionIdAndStudentProfileId(Long lectureSessionId, Long studentProfileId);

    List<AttendanceRecord> findByLectureSessionId(Long lectureSessionId);

    boolean existsByStudentProfileId(Long studentProfileId);

    @Query("SELECT ar FROM AttendanceRecord ar " +
           "JOIN ar.lectureSession ls " +
           "WHERE ar.studentProfile.id = :studentProfileId " +
           "AND ls.courseOffering.id = :courseOfferingId " +
           "AND ls.status = 'CONDUCTED' " +
           "ORDER BY ls.sessionDate DESC, ls.startTime DESC")
    List<AttendanceRecord> findByStudentAndCourseOfferingConducted(
            @Param("studentProfileId") Long studentProfileId,
            @Param("courseOfferingId") Long courseOfferingId
    );

    @Query("SELECT COUNT(ar) FROM AttendanceRecord ar " +
           "JOIN ar.lectureSession ls " +
           "WHERE ar.studentProfile.id = :studentProfileId " +
           "AND ls.courseOffering.id = :courseOfferingId " +
           "AND ls.status = 'CONDUCTED' " +
           "AND ar.status = :status")
    long countByStudentAndCourseOfferingAndStatus(
            @Param("studentProfileId") Long studentProfileId,
            @Param("courseOfferingId") Long courseOfferingId,
            @Param("status") String status
    );

    @Query("SELECT COUNT(ar) > 0 FROM AttendanceRecord ar " +
           "WHERE ar.lectureSession.courseOffering.id = :courseOfferingId " +
           "AND ar.markedByTeacher.id = :teacherProfileId")
    boolean existsByCourseOfferingIdAndMarkedByTeacherId(
            @Param("courseOfferingId") Long courseOfferingId,
            @Param("teacherProfileId") Long teacherProfileId
    );

    @Query("SELECT COUNT(ar) > 0 FROM AttendanceRecord ar " +
           "WHERE ar.lectureSession.courseOffering.id = :courseOfferingId " +
           "AND ar.studentProfile.id = :studentProfileId")
    boolean existsByCourseOfferingIdAndStudentProfileId(
            @Param("courseOfferingId") Long courseOfferingId,
            @Param("studentProfileId") Long studentProfileId
    );
}
