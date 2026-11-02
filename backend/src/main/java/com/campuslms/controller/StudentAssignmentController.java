package com.campuslms.controller;

import com.campuslms.dto.assignment.*;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.StudentAssignmentService;
import com.campuslms.storage.StorageException;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

@RestController
@RequestMapping("/api/student")
@PreAuthorize("hasRole('STUDENT')")
public class StudentAssignmentController {

    private final StudentAssignmentService studentAssignmentService;

    public StudentAssignmentController(StudentAssignmentService studentAssignmentService) {
        this.studentAssignmentService = studentAssignmentService;
    }

    @GetMapping("/assignments")
    public ResponseEntity<List<StudentAssignmentSummaryResponse>> getAssignmentsOverview(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        List<StudentAssignmentSummaryResponse> response = studentAssignmentService.getAssignmentsOverview(
                principal.getUserId()
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/courses/{offeringId}/assignments")
    public ResponseEntity<List<StudentAssignmentSummaryResponse>> getCourseAssignments(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId
    ) {
        List<StudentAssignmentSummaryResponse> response = studentAssignmentService.getAssignmentsForCourseOffering(
                principal.getUserId(), offeringId
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}")
    public ResponseEntity<StudentAssignmentDetailResponse> getAssignmentDetail(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        StudentAssignmentDetailResponse response = studentAssignmentService.getAssignmentDetail(
                principal.getUserId(), assignmentId
        );
        return ResponseEntity.ok(response);
    }

    @PostMapping(value = "/assignments/{assignmentId}/submissions", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<StudentSubmissionResponse> submitInitialAssignment(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @RequestPart("file") MultipartFile file,
            @RequestParam(value = "studentNote", required = false) String studentNote
    ) {
        StudentSubmissionResponse response = studentAssignmentService.submitInitialAssignment(
                principal.getUserId(), assignmentId, file, studentNote
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping(value = "/assignments/{assignmentId}/submissions", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<StudentSubmissionResponse> replaceAssignmentSubmission(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @RequestPart("file") MultipartFile file,
            @RequestParam(value = "studentNote", required = false) String studentNote
    ) {
        StudentSubmissionResponse response = studentAssignmentService.replaceAssignmentSubmission(
                principal.getUserId(), assignmentId, file, studentNote
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}/reference-file")
    public ResponseEntity<Resource> downloadReferenceFile(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        Resource file = studentAssignmentService.loadReferenceFileResource(principal.getUserId(), assignmentId);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + file.getFilename() + "\"")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(file);
    }

    @GetMapping("/assignments/{assignmentId}/submission/file")
    public ResponseEntity<Resource> downloadSubmissionFile(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        Resource file = studentAssignmentService.loadSubmissionFileResource(principal.getUserId(), assignmentId);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + file.getFilename() + "\"")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(file);
    }

    @GetMapping("/assignments/{assignmentId}/submission/history")
    public ResponseEntity<List<StudentSubmissionHistoryResponse>> getSubmissionHistory(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        List<StudentSubmissionHistoryResponse> response = studentAssignmentService.getSubmissionHistory(
                principal.getUserId(), assignmentId
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}/submission/history/{historyId}/file")
    public ResponseEntity<Resource> downloadHistoricalSubmissionFile(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @PathVariable Long historyId
    ) {
        Resource file = studentAssignmentService.loadHistoricalSubmissionFileResource(
                principal.getUserId(), assignmentId, historyId
        );
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + file.getFilename() + "\"")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(file);
    }

    @ExceptionHandler(NoSuchElementException.class)
    public ResponseEntity<Map<String, String>> handleNotFound(NoSuchElementException ex) {
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of(
                "error", "Not Found",
                "message", ex.getMessage() != null ? ex.getMessage() : "Resource not found"
        ));
    }

    @ExceptionHandler(AccessDeniedException.class)
    public ResponseEntity<Map<String, String>> handleAccessDenied(AccessDeniedException ex) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(Map.of(
                "error", "Forbidden",
                "message", ex.getMessage() != null ? ex.getMessage() : "Access denied"
        ));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, String>> handleConflict(IllegalStateException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                "error", "Conflict",
                "message", ex.getMessage() != null ? ex.getMessage() : "Conflict"
        ));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        String msg = ex.getMessage();
        if (msg != null && msg.toLowerCase().contains("not found")) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of(
                    "error", "Not Found",
                    "message", msg
            ));
        }
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", msg != null ? msg : "Invalid request"
        ));
    }

    @ExceptionHandler(StorageException.class)
    public ResponseEntity<Map<String, String>> handleStorageException(StorageException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", ex.getMessage() != null ? ex.getMessage() : "File operation failed"
        ));
    }

    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, String>> handleValidation(MethodArgumentNotValidException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", "Validation failed for request"
        ));
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<Map<String, String>> handleMaxUploadSize(MaxUploadSizeExceededException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of(
                "error", "Bad Request",
                "message", "Uploaded file exceeds the maximum permitted limit of 20 MB."
        ));
    }
}
