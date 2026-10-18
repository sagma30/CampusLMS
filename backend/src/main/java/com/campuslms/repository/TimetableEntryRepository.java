package com.campuslms.repository;

import com.campuslms.entity.TimetableEntry;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TimetableEntryRepository extends JpaRepository<TimetableEntry, Long> {
    boolean existsByCourseOfferingIdAndTeacherProfileId(Long courseOfferingId, Long teacherProfileId);
    List<TimetableEntry> findByCourseOfferingId(Long courseOfferingId);
    List<TimetableEntry> findByTeacherProfileId(Long teacherProfileId);
}
