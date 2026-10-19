package com.campuslms.repository;

import com.campuslms.entity.AssignmentSubmissionHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AssignmentSubmissionHistoryRepository extends JpaRepository<AssignmentSubmissionHistory, Long> {
    boolean existsByStudentProfileId(Long studentProfileId);

    @Query("SELECT COUNT(h) > 0 FROM AssignmentSubmissionHistory h " +
           "WHERE h.assignment.courseOffering.id = :courseOfferingId " +
           "AND h.studentProfile.id = :studentProfileId")
    boolean existsByCourseOfferingIdAndStudentProfileId(
            @Param("courseOfferingId") Long courseOfferingId,
            @Param("studentProfileId") Long studentProfileId
    );

    List<AssignmentSubmissionHistory> findByAssignmentIdAndStudentProfileIdOrderByReplacedAtDesc(
            Long assignmentId,
            Long studentProfileId
    );

    Optional<AssignmentSubmissionHistory> findByIdAndAssignmentIdAndStudentProfileId(
            Long id,
            Long assignmentId,
            Long studentProfileId
    );
}
