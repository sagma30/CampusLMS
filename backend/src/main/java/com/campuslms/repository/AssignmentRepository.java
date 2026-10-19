package com.campuslms.repository;

import com.campuslms.entity.Assignment;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AssignmentRepository extends JpaRepository<Assignment, Long> {

    List<Assignment> findByCourseOfferingIdOrderByDeadlineAsc(Long courseOfferingId);

    Optional<Assignment> findByIdAndCourseOfferingId(Long id, Long courseOfferingId);

    long countByCourseOfferingId(Long courseOfferingId);

    @Query("SELECT a FROM Assignment a " +
           "JOIN FETCH a.courseOffering co " +
           "JOIN FETCH co.course c " +
           "LEFT JOIN FETCH a.curriculumUnit cu " +
           "LEFT JOIN FETCH a.createdByTeacher tp " +
           "WHERE a.id = :assignmentId")
    Optional<Assignment> findWithDetailsById(@Param("assignmentId") Long assignmentId);

    @Query("SELECT a FROM Assignment a " +
           "JOIN FETCH a.courseOffering co " +
           "JOIN FETCH co.course c " +
           "LEFT JOIN FETCH a.curriculumUnit cu " +
           "LEFT JOIN FETCH a.createdByTeacher tp " +
           "WHERE co.id = :courseOfferingId " +
           "ORDER BY a.deadline ASC")
    List<Assignment> findWithDetailsByCourseOfferingId(@Param("courseOfferingId") Long courseOfferingId);

    @Query("SELECT a FROM Assignment a " +
           "JOIN FETCH a.courseOffering co " +
           "JOIN FETCH co.course c " +
           "LEFT JOIN FETCH a.curriculumUnit cu " +
           "LEFT JOIN FETCH a.createdByTeacher tp " +
           "WHERE co.id IN (" +
           "   SELECT e.courseOffering.id FROM Enrollment e " +
           "   WHERE e.studentProfile.id = :studentProfileId AND e.status = 'ACTIVE'" +
           ") " +
           "ORDER BY a.deadline ASC")
    List<Assignment> findAssignmentsForEnrolledStudent(@Param("studentProfileId") Long studentProfileId);
}
