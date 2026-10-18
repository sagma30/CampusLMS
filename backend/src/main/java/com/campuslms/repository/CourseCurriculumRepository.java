package com.campuslms.repository;

import com.campuslms.entity.CourseCurriculum;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseCurriculumRepository extends JpaRepository<CourseCurriculum, Long> {

    Optional<CourseCurriculum> findByCourseIdAndSemesterIdAndSchemeVersionAndRevisionNumber(
            Long courseId, Long semesterId, String schemeVersion, Integer revisionNumber
    );

    List<CourseCurriculum> findByCourseIdOrderByRevisionNumberDesc(Long courseId);

    List<CourseCurriculum> findByCourseIdAndSemesterIdOrderByRevisionNumberDesc(Long courseId, Long semesterId);

    Optional<CourseCurriculum> findFirstByCourseIdAndSemesterIdAndStatusOrderByRevisionNumberDesc(
            Long courseId, Long semesterId, String status
    );

    boolean existsByCourseIdAndSemesterIdAndSchemeVersionAndRevisionNumber(
            Long courseId, Long semesterId, String schemeVersion, Integer revisionNumber
    );

    List<CourseCurriculum> findByCourseIdAndSemesterIdAndSchemeVersionOrderByRevisionNumberDesc(
            Long courseId, Long semesterId, String schemeVersion
    );

    Optional<CourseCurriculum> findFirstByCourseIdAndSemesterIdAndSchemeVersionAndStatusOrderByRevisionNumberDesc(
            Long courseId, Long semesterId, String schemeVersion, String status
    );

    boolean existsByCourseIdAndSemesterIdAndSchemeVersionAndStatus(
            Long courseId, Long semesterId, String schemeVersion, String status
    );

    @Query("SELECT c FROM CourseCurriculum c LEFT JOIN FETCH c.units WHERE c.id = :id")
    Optional<CourseCurriculum> findWithUnitsById(@Param("id") Long id);
}
