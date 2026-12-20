package com.campuslms.controller;

import com.campuslms.dto.attendance.AttendanceExtensionResponse;
import com.campuslms.dto.attendance.GrantAttendanceExtensionRequest;
import com.campuslms.dto.attendance.LectureSessionExtensionStatusResponse;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.AdminAttendanceDeadlineService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin/attendance/deadline-extensions")
@PreAuthorize("hasRole('ADMIN')")
public class AdminAttendanceDeadlineController {

    private final AdminAttendanceDeadlineService deadlineService;

    public AdminAttendanceDeadlineController(AdminAttendanceDeadlineService deadlineService) {
        this.deadlineService = deadlineService;
    }

    @GetMapping("/sessions")
    public ResponseEntity<List<LectureSessionExtensionStatusResponse>> getAllSessionsWithStatus() {
        return ResponseEntity.ok(deadlineService.getAllSessionsWithStatus());
    }

    @GetMapping("/sessions/{sessionId}")
    public ResponseEntity<LectureSessionExtensionStatusResponse> getSessionStatus(
            @PathVariable("sessionId") Long sessionId
    ) {
        return ResponseEntity.ok(deadlineService.getSessionStatus(sessionId));
    }

    @PostMapping("/sessions/{sessionId}")
    public ResponseEntity<AttendanceExtensionResponse> grantExtension(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable("sessionId") Long sessionId,
            @Valid @RequestBody GrantAttendanceExtensionRequest request
    ) {
        AttendanceExtensionResponse response = deadlineService.grantExtension(
                principal.getUserId(), sessionId, request
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<java.util.Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        String msg = ex.getMessage();
        HttpStatus status;
        if (msg != null && msg.contains("not found")) {
            status = HttpStatus.NOT_FOUND;
        } else {
            status = HttpStatus.BAD_REQUEST;
        }
        return ResponseEntity.status(status).body(java.util.Map.of(
                "error", status.getReasonPhrase(),
                "message", msg != null ? msg : "Invalid argument"
        ));
    }
}
