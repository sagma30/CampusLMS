package com.campuslms.repository;

import com.campuslms.entity.StudentProfile;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface StudentProfileRepository extends JpaRepository<StudentProfile, Long> {
    Optional<StudentProfile> findByStudentIdIgnoreCase(String studentId);
    boolean existsByStudentIdIgnoreCase(String studentId);
    boolean existsByProgramId(Long programId);
    Optional<StudentProfile> findByUserId(Long userId);

    @Query("SELECT sp FROM StudentProfile sp " +
           "LEFT JOIN FETCH sp.user u " +
           "LEFT JOIN FETCH sp.program p " +
           "LEFT JOIN FETCH sp.currentTerm t " +
           "LEFT JOIN FETCH t.academicYear ay " +
           "LEFT JOIN FETCH t.semester s " +
           "WHERE u.id = :userId")
    Optional<StudentProfile> findByUserIdWithDetails(@Param("userId") Long userId);

    @Query("SELECT COUNT(sp) FROM StudentProfile sp JOIN sp.user u WHERE u.isActive = true")
    long countActiveStudents();

    @Query("SELECT DISTINCT sp FROM StudentProfile sp " +
           "LEFT JOIN FETCH sp.user u " +
           "LEFT JOIN FETCH sp.program p " +
           "LEFT JOIN FETCH sp.currentTerm t " +
           "LEFT JOIN FETCH t.academicYear ay " +
           "LEFT JOIN FETCH t.semester s " +
           "ORDER BY sp.studentId ASC")
    java.util.List<StudentProfile> findAllWithDetails();
}
