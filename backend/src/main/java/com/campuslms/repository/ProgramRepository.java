package com.campuslms.repository;

import com.campuslms.entity.Program;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ProgramRepository extends JpaRepository<Program, Long> {
    Optional<Program> findByCodeIgnoreCase(String code);
    boolean existsByCodeIgnoreCase(String code);
    boolean existsByDepartmentId(Long departmentId);

    @Query("SELECT p FROM Program p JOIN FETCH p.department d ORDER BY p.code ASC")
    List<Program> findAllWithDepartment();
}
