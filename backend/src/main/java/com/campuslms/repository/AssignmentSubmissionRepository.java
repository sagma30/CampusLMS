package com.campuslms.repository;

import com.campuslms.entity.AssignmentSubmission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AssignmentSubmissionRepository extends JpaRepository<AssignmentSubmission, Long> {

    boolean existsByStudentProfileId(Long studentProfileId);

    @Query("SELECT COUNT(s) > 0 FROM AssignmentSubmission s " +
           "WHERE s.assignment.courseOffering.id = :courseOfferingId " +
           "AND s.studentProfile.id = :studentProfileId")
    boolean existsByCourseOfferingIdAndStudentProfileId(
            @Param("courseOfferingId") Long courseOfferingId,
            @Param("studentProfileId") Long studentProfileId
    );

    Optional<AssignmentSubmission> findByAssignmentIdAndStudentProfileId(Long assignmentId, Long studentProfileId);

    List<AssignmentSubmission> findByStudentProfileId(Long studentProfileId);

    List<AssignmentSubmission> findByAssignmentId(Long assignmentId);

    long countByAssignmentId(Long assignmentId);

    long countByAssignmentIdAndReviewedAtIsNotNull(Long assignmentId);

    @Query("SELECT s FROM AssignmentSubmission s " +
           "JOIN FETCH s.studentProfile sp " +
           "JOIN FETCH sp.user u " +
           "WHERE s.assignment.id = :assignmentId " +
           "ORDER BY s.submittedAt DESC")
    List<AssignmentSubmission> findWithStudentDetailsByAssignmentId(@Param("assignmentId") Long assignmentId);

    @Query("SELECT s FROM AssignmentSubmission s " +
           "JOIN FETCH s.assignment a " +
           "JOIN FETCH s.studentProfile sp " +
           "JOIN FETCH sp.user u " +
           "WHERE s.assignment.id = :assignmentId AND s.studentProfile.id = :studentProfileId")
    Optional<AssignmentSubmission> findWithDetailsByAssignmentIdAndStudentProfileId(
            @Param("assignmentId") Long assignmentId,
            @Param("studentProfileId") Long studentProfileId
    );
}
