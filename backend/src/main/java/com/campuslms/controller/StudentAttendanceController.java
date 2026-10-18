package com.campuslms.controller;

import com.campuslms.dto.attendance.SessionRecordResponse;
import com.campuslms.dto.attendance.StudentAttendanceOverviewResponse;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.StudentAttendanceService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/student/attendance")
@PreAuthorize("hasRole('STUDENT')")
public class StudentAttendanceController {

    private final StudentAttendanceService studentAttendanceService;

    public StudentAttendanceController(StudentAttendanceService studentAttendanceService) {
        this.studentAttendanceService = studentAttendanceService;
    }

    @GetMapping("/overview")
    public ResponseEntity<StudentAttendanceOverviewResponse> getOverview(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        StudentAttendanceOverviewResponse response = studentAttendanceService.getStudentAttendanceOverview(
                principal.getUserId()
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/courses/{offeringId}/history")
    public ResponseEntity<List<SessionRecordResponse>> getSubjectHistory(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId,
            @RequestParam(required = false, defaultValue = "ALL") String filter
    ) {
        List<SessionRecordResponse> response = studentAttendanceService.getSubjectAttendanceHistory(
                principal.getUserId(), offeringId, filter
        );
        return ResponseEntity.ok(response);
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, String>> handleAccessDenied(AccessDeniedException ex) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of(
                "error", "Forbidden",
                "message", ex.getMessage()
        ));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", ex.getMessage()
        ));
    }
}
