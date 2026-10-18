package com.campuslms.controller;

import com.campuslms.dto.admin.CreateStudentRequest;
import com.campuslms.dto.admin.StudentResponse;
import com.campuslms.dto.admin.UpdateStudentStatusRequest;
import com.campuslms.service.AdminStudentService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/students")
@PreAuthorize("hasRole('ADMIN')")
public class AdminStudentController {

    private final AdminStudentService adminStudentService;

    public AdminStudentController(AdminStudentService adminStudentService) {
        this.adminStudentService = adminStudentService;
    }

    @GetMapping
    public ResponseEntity<List<StudentResponse>> getAllStudents() {
        return ResponseEntity.ok(adminStudentService.getAllStudents());
    }

    @PostMapping
    public ResponseEntity<StudentResponse> createStudent(@Valid @RequestBody CreateStudentRequest request) {
        StudentResponse response = adminStudentService.createStudent(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<StudentResponse> updateStudentStatus(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateStudentStatusRequest request
    ) {
        return ResponseEntity.ok(adminStudentService.updateStudentStatus(id, request));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteStudent(@PathVariable("id") Long id) {
        adminStudentService.deleteStudent(id);
        return ResponseEntity.noContent().build();
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        String msg = ex.getMessage();
        HttpStatus status = (msg != null && (msg.contains("already registered") || msg.contains("Duplicate") || msg.contains("Cannot delete")))
                ? HttpStatus.CONFLICT
                : ((msg != null && (msg.contains("not found") || msg.contains("Not found")))
                    ? HttpStatus.NOT_FOUND
                    : HttpStatus.BAD_REQUEST);

        return ResponseEntity.status(status).body(Map.of(
                "error", status.getReasonPhrase(),
                "message", msg != null ? msg : "Invalid request"
        ));
    }

    @ExceptionHandler(org.springframework.dao.DataIntegrityViolationException.class)
    public ResponseEntity<Map<String, String>> handleDataIntegrityViolation(org.springframework.dao.DataIntegrityViolationException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                "error", "Conflict",
                "message", "Cannot delete student because dependent academic records exist. Use account deactivation instead."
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
