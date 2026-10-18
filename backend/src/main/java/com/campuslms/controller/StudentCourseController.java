package com.campuslms.controller;

import com.campuslms.dto.student.StudentCourseDetailResponse;
import com.campuslms.dto.student.StudentCourseResponse;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.StudentCourseService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

@RestController
@RequestMapping("/api/student/courses")
@PreAuthorize("hasRole('STUDENT')")
public class StudentCourseController {

    private final StudentCourseService studentCourseService;

    public StudentCourseController(StudentCourseService studentCourseService) {
        this.studentCourseService = studentCourseService;
    }

    @GetMapping
    public ResponseEntity<List<StudentCourseResponse>> getCourses(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        if (principal == null || principal.getUserId() == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        List<StudentCourseResponse> courses = studentCourseService.getEnrolledCourses(principal.getUserId());
        return ResponseEntity.ok(courses);
    }

    @GetMapping("/{offeringId}")
    public ResponseEntity<StudentCourseDetailResponse> getCourseDetail(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId
    ) {
        if (principal == null || principal.getUserId() == null) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).build();
        }
        StudentCourseDetailResponse detail = studentCourseService.getCourseDetail(principal.getUserId(), offeringId);
        return ResponseEntity.ok(detail);
    }

    @ExceptionHandler(NoSuchElementException.class)
    public ResponseEntity<Map<String, String>> handleNotFound(NoSuchElementException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of(
                "error", "Not Found",
                "message", ex.getMessage() != null ? ex.getMessage() : "Course resource not found"
        ));
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, String>> handleAccessDenied(AccessDeniedException ex) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of(
                "error", "Forbidden",
                "message", ex.getMessage() != null ? ex.getMessage() : "Access denied"
        ));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleBadRequest(IllegalArgumentException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", ex.getMessage() != null ? ex.getMessage() : "Invalid request parameters"
        ));
    }
}
