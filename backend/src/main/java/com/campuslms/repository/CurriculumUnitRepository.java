package com.campuslms.repository;

import com.campuslms.entity.CurriculumUnit;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CurriculumUnitRepository extends JpaRepository<CurriculumUnit, Long> {

    List<CurriculumUnit> findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(Long curriculumId);

    Optional<CurriculumUnit> findByCurriculumIdAndUnitNumber(Long curriculumId, Integer unitNumber);

    boolean existsByCurriculumIdAndUnitNumber(Long curriculumId, Integer unitNumber);

    @Query("SELECT u FROM CurriculumUnit u LEFT JOIN FETCH u.topics WHERE u.curriculum.id = :curriculumId ORDER BY u.sequenceOrder ASC, u.unitNumber ASC")
    List<CurriculumUnit> findWithTopicsByCurriculumId(@Param("curriculumId") Long curriculumId);
}
