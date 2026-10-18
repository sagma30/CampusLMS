package com.campuslms.repository;

import com.campuslms.entity.CourseOffering;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseOfferingRepository extends JpaRepository<CourseOffering, Long> {

    Optional<CourseOffering> findByCourseIdAndAcademicTermId(Long courseId, Long academicTermId);

    boolean existsByCourseId(Long courseId);

    boolean existsByAcademicTermId(Long academicTermId);

    boolean existsByCourseIdAndAcademicTermId(Long courseId, Long academicTermId);

    boolean existsByCurriculumId(Long curriculumId);

    List<CourseOffering> findByCurriculumId(Long curriculumId);

    List<CourseOffering> findByCourseId(Long courseId);

    @Query("SELECT co FROM CourseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH c.department d " +
           "JOIN FETCH c.program cp " +
           "JOIN FETCH co.academicTerm t " +
           "JOIN FETCH t.program tp " +
           "JOIN FETCH t.academicYear ay " +
           "JOIN FETCH t.semester s " +
           "ORDER BY ay.startDate DESC, tp.code ASC, c.code ASC")
    List<CourseOffering> findAllWithDetails();

    @Query("SELECT co FROM CourseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH c.department d " +
           "JOIN FETCH c.program cp " +
           "JOIN FETCH co.academicTerm t " +
           "JOIN FETCH t.program tp " +
           "JOIN FETCH t.academicYear ay " +
           "JOIN FETCH t.semester s " +
           "WHERE t.id = :termId " +
           "ORDER BY c.code ASC")
    List<CourseOffering> findWithDetailsByAcademicTermId(@Param("termId") Long termId);

    @Query("SELECT co FROM CourseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH c.department d " +
           "JOIN FETCH c.program cp " +
           "JOIN FETCH co.academicTerm t " +
           "JOIN FETCH t.program tp " +
           "JOIN FETCH t.academicYear ay " +
           "JOIN FETCH t.semester s " +
           "WHERE c.id = :courseId " +
           "ORDER BY ay.startDate DESC, s.semesterNumber ASC")
    List<CourseOffering> findWithDetailsByCourseId(@Param("courseId") Long courseId);

    @Query("SELECT co FROM CourseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH c.department d " +
           "JOIN FETCH c.program cp " +
           "JOIN FETCH co.academicTerm t " +
           "JOIN FETCH t.program tp " +
           "JOIN FETCH t.academicYear ay " +
           "JOIN FETCH t.semester s " +
           "WHERE c.id = :courseId AND t.id = :termId")
    Optional<CourseOffering> findWithDetailsByCourseIdAndAcademicTermId(
            @Param("courseId") Long courseId,
            @Param("termId") Long termId
    );

    @Query("SELECT co FROM CourseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH c.department d " +
           "JOIN FETCH c.program cp " +
           "JOIN FETCH co.academicTerm t " +
           "JOIN FETCH t.program tp " +
           "JOIN FETCH t.academicYear ay " +
           "JOIN FETCH t.semester s " +
           "LEFT JOIN FETCH co.curriculum curr " +
           "WHERE co.id = :id")
    Optional<CourseOffering> findWithDetailsById(@Param("id") Long id);
}
