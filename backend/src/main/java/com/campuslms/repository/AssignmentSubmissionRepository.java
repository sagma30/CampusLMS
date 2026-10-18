package com.campuslms.repository;

import com.campuslms.entity.AssignmentSubmission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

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
}
