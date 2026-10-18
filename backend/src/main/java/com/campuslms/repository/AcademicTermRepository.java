package com.campuslms.repository;

import com.campuslms.entity.AcademicTerm;
import com.campuslms.entity.AcademicYear;
import com.campuslms.entity.Program;
import com.campuslms.entity.Semester;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AcademicTermRepository extends JpaRepository<AcademicTerm, Long> {
    Optional<AcademicTerm> findByProgramAndAcademicYearAndSemester(
            Program program,
            AcademicYear academicYear,
            Semester semester
    );

    boolean existsByProgramAndAcademicYearAndSemester(
            Program program,
            AcademicYear academicYear,
            Semester semester
    );

    boolean existsByProgramId(Long programId);

    @Query("SELECT t FROM AcademicTerm t JOIN FETCH t.program p JOIN FETCH t.academicYear y JOIN FETCH t.semester s ORDER BY y.startDate DESC, p.code ASC, s.semesterNumber ASC")
    List<AcademicTerm> findAllWithDetails();

    @Query("SELECT t FROM AcademicTerm t JOIN FETCH t.program p JOIN FETCH t.academicYear y JOIN FETCH t.semester s WHERE t.id = :id")
    Optional<AcademicTerm> findWithDetailsById(@Param("id") Long id);
}
