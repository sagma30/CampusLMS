package com.campuslms.controller;

import com.campuslms.dto.attendance.AttendanceRecordResponse;
import com.campuslms.dto.attendance.CreateLectureSessionRequest;
import com.campuslms.dto.attendance.LectureRosterResponse;
import com.campuslms.dto.attendance.RecordAttendanceRequest;
import com.campuslms.dto.attendance.TeacherCourseOptionResponse;
import com.campuslms.dto.attendance.TeacherLectureItemResponse;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.TeacherAttendanceService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/teacher/lectures")
@PreAuthorize("hasRole('TEACHER')")
public class TeacherAttendanceController {

    private final TeacherAttendanceService teacherAttendanceService;

    public TeacherAttendanceController(TeacherAttendanceService teacherAttendanceService) {
        this.teacherAttendanceService = teacherAttendanceService;
    }

    @GetMapping
    public ResponseEntity<List<TeacherLectureItemResponse>> getAuthorizedLectures(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        List<TeacherLectureItemResponse> response = teacherAttendanceService.getAuthorizedLectures(principal.getUserId());
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assigned-courses")
    public ResponseEntity<List<TeacherCourseOptionResponse>> getAssignedCourseOfferings(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        List<TeacherCourseOptionResponse> response = teacherAttendanceService.getAssignedCourseOfferings(principal.getUserId());
        return ResponseEntity.ok(response);
    }

    @PostMapping
    public ResponseEntity<TeacherLectureItemResponse> createLectureSession(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody CreateLectureSessionRequest request
    ) {
        TeacherLectureItemResponse response = teacherAttendanceService.createLectureSession(
                principal.getUserId(), request
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/{lectureSessionId}/roster")
    public ResponseEntity<LectureRosterResponse> getLectureRoster(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long lectureSessionId
    ) {
        LectureRosterResponse response = teacherAttendanceService.getLectureRoster(principal.getUserId(), lectureSessionId);
        return ResponseEntity.ok(response);
    }

    @PostMapping("/{lectureSessionId}/attendance")
    public ResponseEntity<AttendanceRecordResponse> recordAttendance(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long lectureSessionId,
            @Valid @RequestBody RecordAttendanceRequest request
    ) {
        AttendanceRecordResponse response = teacherAttendanceService.recordAttendance(
                principal.getUserId(), lectureSessionId, request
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

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, String>> handleIllegalState(IllegalStateException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                "error", "Conflict",
                "message", ex.getMessage()
        ));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, String>> handleValidation(MethodArgumentNotValidException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", "Validation failed for attendance payload"
        ));
    }
}
