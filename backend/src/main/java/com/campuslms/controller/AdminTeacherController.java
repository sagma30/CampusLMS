package com.campuslms.controller;

import com.campuslms.dto.admin.CreateTeacherRequest;
import com.campuslms.dto.admin.TeacherResponse;
import com.campuslms.dto.admin.UpdateStudentStatusRequest;
import com.campuslms.dto.admin.UpdateTeacherRequest;
import com.campuslms.service.AdminTeacherService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/teachers")
@PreAuthorize("hasRole('ADMIN')")
public class AdminTeacherController {

    private final AdminTeacherService adminTeacherService;

    public AdminTeacherController(AdminTeacherService adminTeacherService) {
        this.adminTeacherService = adminTeacherService;
    }

    @GetMapping
    public ResponseEntity<List<TeacherResponse>> getAllTeachers() {
        return ResponseEntity.ok(adminTeacherService.getAllTeachers());
    }

    @GetMapping("/{id}")
    public ResponseEntity<TeacherResponse> getTeacherById(@PathVariable("id") Long id) {
        return ResponseEntity.ok(adminTeacherService.getTeacherById(id));
    }

    @PostMapping
    public ResponseEntity<TeacherResponse> createTeacher(@Valid @RequestBody CreateTeacherRequest request) {
        TeacherResponse response = adminTeacherService.createTeacher(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping("/{id}")
    public ResponseEntity<TeacherResponse> updateTeacher(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateTeacherRequest request
    ) {
        TeacherResponse response = adminTeacherService.updateTeacher(id, request);
        return ResponseEntity.ok(response);
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<TeacherResponse> updateTeacherStatus(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateStudentStatusRequest request
    ) {
        return ResponseEntity.ok(adminTeacherService.updateTeacherStatus(id, request));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        String msg = ex.getMessage();
        HttpStatus status;
        if (msg != null && (msg.contains("already registered") || msg.contains("Duplicate"))) {
            status = HttpStatus.CONFLICT;
        } else if (msg != null && (msg.contains("Teacher not found") || msg.contains("teacher not found"))) {
            status = HttpStatus.NOT_FOUND;
        } else {
            status = HttpStatus.BAD_REQUEST;
        }

        return ResponseEntity.status(status).body(Map.of(
                "error", status.getReasonPhrase(),
                "message", msg != null ? msg : "Invalid request"
        ));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, String>> handleValidation(MethodArgumentNotValidException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", "Validation failed for one or more fields"
        ));
    }
}
