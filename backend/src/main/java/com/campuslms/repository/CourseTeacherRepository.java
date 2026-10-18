package com.campuslms.repository;

import com.campuslms.entity.CourseTeacher;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseTeacherRepository extends JpaRepository<CourseTeacher, Long> {
    boolean existsByCourseOfferingIdAndTeacherProfileId(Long courseOfferingId, Long teacherProfileId);
    boolean existsByCourseOfferingId(Long courseOfferingId);
    boolean existsByTeacherProfileId(Long teacherProfileId);

    List<CourseTeacher> findByCourseOfferingId(Long courseOfferingId);
    List<CourseTeacher> findByTeacherProfileId(Long teacherProfileId);

    Optional<CourseTeacher> findByCourseOfferingIdAndTeacherProfileId(Long courseOfferingId, Long teacherProfileId);
    Optional<CourseTeacher> findByCourseOfferingIdAndIsPrimaryTrue(Long courseOfferingId);

    void deleteByCourseOfferingIdAndTeacherProfileId(Long courseOfferingId, Long teacherProfileId);

    long countByCourseOfferingId(Long courseOfferingId);
    long countByTeacherProfileId(Long teacherProfileId);

    @Query("SELECT ct FROM CourseTeacher ct " +
           "JOIN FETCH ct.teacherProfile tp " +
           "JOIN FETCH tp.user u " +
           "LEFT JOIN FETCH tp.department d " +
           "WHERE ct.courseOffering.id = :courseOfferingId " +
           "ORDER BY ct.isPrimary DESC, tp.lastName ASC, tp.firstName ASC")
    List<CourseTeacher> findWithDetailsByCourseOfferingId(@Param("courseOfferingId") Long courseOfferingId);

    @Query("SELECT ct FROM CourseTeacher ct " +
           "JOIN FETCH ct.courseOffering co " +
           "JOIN FETCH co.course c " +
           "JOIN FETCH co.academicTerm at " +
           "JOIN FETCH at.program p " +
           "JOIN FETCH at.academicYear ay " +
           "JOIN FETCH at.semester s " +
           "WHERE ct.teacherProfile.id = :teacherProfileId " +
           "ORDER BY ay.startDate DESC, s.semesterNumber ASC, c.code ASC")
    List<CourseTeacher> findWithDetailsByTeacherProfileId(@Param("teacherProfileId") Long teacherProfileId);
}
