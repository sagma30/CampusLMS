package com.campuslms.repository;

import com.campuslms.entity.TeacherProfile;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface TeacherProfileRepository extends JpaRepository<TeacherProfile, Long> {
    Optional<TeacherProfile> findByUserId(Long userId);
    Optional<TeacherProfile> findByEmployeeIdIgnoreCase(String employeeId);
    boolean existsByEmployeeIdIgnoreCase(String employeeId);

    @Query("SELECT DISTINCT tp FROM TeacherProfile tp " +
           "LEFT JOIN FETCH tp.user u " +
           "LEFT JOIN FETCH tp.department d " +
           "ORDER BY tp.employeeId ASC")
    List<TeacherProfile> findAllWithDetails();

    @Query("SELECT tp FROM TeacherProfile tp " +
           "LEFT JOIN FETCH tp.user u " +
           "LEFT JOIN FETCH tp.department d " +
           "WHERE tp.id = :id")
    Optional<TeacherProfile> findByIdWithDetails(@Param("id") Long id);

    @Query("SELECT tp FROM TeacherProfile tp " +
           "LEFT JOIN FETCH tp.user u " +
           "LEFT JOIN FETCH tp.department d " +
           "WHERE tp.user.id = :userId")
    Optional<TeacherProfile> findByUserIdWithDetails(@Param("userId") Long userId);
}
