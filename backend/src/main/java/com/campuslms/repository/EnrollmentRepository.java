package com.campuslms.repository;

import com.campuslms.entity.Enrollment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface EnrollmentRepository extends JpaRepository<Enrollment, Long> {
    List<Enrollment> findByCourseOfferingIdAndStatus(Long courseOfferingId, String status);
    List<Enrollment> findByStudentProfileIdAndStatus(Long studentProfileId, String status);
    List<Enrollment> findByCourseOfferingId(Long courseOfferingId);
    List<Enrollment> findByStudentProfileId(Long studentProfileId);
    Optional<Enrollment> findByStudentProfileIdAndCourseOfferingId(Long studentProfileId, Long courseOfferingId);
    boolean existsByStudentProfileIdAndCourseOfferingIdAndStatus(Long studentProfileId, Long courseOfferingId, String status);
    boolean existsByStudentProfileIdAndCourseOfferingId(Long studentProfileId, Long courseOfferingId);
    long countByCourseOfferingIdAndStatus(Long courseOfferingId, String status);
    boolean existsByCourseOfferingId(Long courseOfferingId);
    boolean existsByStudentProfileId(Long studentProfileId);

    @org.springframework.data.jpa.repository.Query("SELECT e FROM Enrollment e " +
           "JOIN FETCH e.courseOffering co " +
           "JOIN FETCH co.course c " +
           "LEFT JOIN FETCH c.department d " +
           "JOIN FETCH co.academicTerm at " +
           "LEFT JOIN FETCH at.program p " +
           "LEFT JOIN FETCH at.semester s " +
           "LEFT JOIN FETCH at.academicYear ay " +
           "WHERE e.studentProfile.id = :studentProfileId AND e.status = :status " +
           "ORDER BY c.code ASC")
    List<Enrollment> findWithDetailsByStudentProfileIdAndStatus(
            @org.springframework.data.repository.query.Param("studentProfileId") Long studentProfileId,
            @org.springframework.data.repository.query.Param("status") String status
    );
}
