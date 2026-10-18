package com.campuslms.repository;

import com.campuslms.entity.AcademicYear;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AcademicYearRepository extends JpaRepository<AcademicYear, Long> {
    Optional<AcademicYear> findByNameIgnoreCase(String name);

    boolean existsByNameIgnoreCase(String name);

    List<AcademicYear> findAllByOrderByStartDateDesc();

    @Modifying
    @Query("UPDATE AcademicYear y SET y.isCurrent = false WHERE y.id <> :activeId")
    void clearOtherCurrentYears(@Param("activeId") Long activeId);

    @Modifying
    @Query("UPDATE AcademicYear y SET y.isCurrent = false")
    void clearAllCurrentYears();
}
