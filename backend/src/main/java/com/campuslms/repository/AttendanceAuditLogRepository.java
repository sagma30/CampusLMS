package com.campuslms.repository;

import com.campuslms.entity.AttendanceAuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AttendanceAuditLogRepository extends JpaRepository<AttendanceAuditLog, Long> {
    List<AttendanceAuditLog> findByAttendanceRecordIdOrderByChangedAtDesc(Long attendanceRecordId);
}
