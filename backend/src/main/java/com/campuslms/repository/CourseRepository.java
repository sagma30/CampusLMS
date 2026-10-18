package com.campuslms.repository;

import com.campuslms.entity.Course;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CourseRepository extends JpaRepository<Course, Long> {
    Optional<Course> findByCodeIgnoreCase(String code);
    boolean existsByCodeIgnoreCase(String code);
    boolean existsByDepartmentId(Long departmentId);
    boolean existsByProgramId(Long programId);
    List<Course> findByProgramId(Long programId);

    @Query("SELECT c FROM Course c JOIN FETCH c.department d JOIN FETCH c.program p ORDER BY c.code ASC")
    List<Course> findAllWithDetails();
}
