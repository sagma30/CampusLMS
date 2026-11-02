package com.campuslms.controller;

import com.campuslms.dto.assignment.*;
import com.campuslms.dto.teacher.TeacherCourseOfferingResponse;
import com.campuslms.security.UserPrincipal;
import com.campuslms.service.TeacherAssignmentService;
import jakarta.validation.Valid;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.multipart.MaxUploadSizeExceededException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import com.campuslms.storage.StorageException;

import java.util.List;
import java.util.Map;
import java.util.NoSuchElementException;

@RestController
@RequestMapping("/api/teacher")
@PreAuthorize("hasRole('TEACHER')")
public class TeacherAssignmentController {

    private final TeacherAssignmentService teacherAssignmentService;

    public TeacherAssignmentController(TeacherAssignmentService teacherAssignmentService) {
        this.teacherAssignmentService = teacherAssignmentService;
    }

    @GetMapping("/courses")
    public ResponseEntity<List<TeacherCourseOfferingResponse>> getAssignedCourses(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        List<TeacherCourseOfferingResponse> response = teacherAssignmentService.getAssignedCourses(
                principal.getUserId()
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/courses/{offeringId}/assignments")
    public ResponseEntity<List<TeacherAssignmentSummaryResponse>> getAssignmentsOverview(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId
    ) {
        List<TeacherAssignmentSummaryResponse> response = teacherAssignmentService.getAssignmentsOverview(
                principal.getUserId(), offeringId
        );
        return ResponseEntity.ok(response);
    }

    @PostMapping(value = "/courses/{offeringId}/assignments", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<TeacherAssignmentDetailResponse> createAssignmentJson(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId,
            @Valid @RequestBody CreateAssignmentRequest request
    ) {
        TeacherAssignmentDetailResponse response = teacherAssignmentService.createAssignment(
                principal.getUserId(), offeringId, request, null
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PostMapping(value = "/courses/{offeringId}/assignments", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<TeacherAssignmentDetailResponse> createAssignmentMultipart(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long offeringId,
            @Valid @RequestPart("request") CreateAssignmentRequest request,
            @RequestPart(value = "referenceFile", required = false) MultipartFile referenceFile
    ) {
        TeacherAssignmentDetailResponse response = teacherAssignmentService.createAssignment(
                principal.getUserId(), offeringId, request, referenceFile
        );
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @GetMapping("/assignments/{assignmentId}")
    public ResponseEntity<TeacherAssignmentDetailResponse> getAssignmentDetails(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        TeacherAssignmentDetailResponse response = teacherAssignmentService.getAssignmentDetails(
                principal.getUserId(), assignmentId
        );
        return ResponseEntity.ok(response);
    }

    @PutMapping("/assignments/{assignmentId}")
    public ResponseEntity<TeacherAssignmentDetailResponse> updateAssignment(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @Valid @RequestBody UpdateAssignmentRequest request
    ) {
        TeacherAssignmentDetailResponse response = teacherAssignmentService.updateAssignment(
                principal.getUserId(), assignmentId, request
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}/submissions")
    public ResponseEntity<List<StudentSubmissionRosterItemResponse>> getStudentSubmissions(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        List<StudentSubmissionRosterItemResponse> response = teacherAssignmentService.getStudentSubmissions(
                principal.getUserId(), assignmentId
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}/status-breakdown")
    public ResponseEntity<AssignmentStatusBreakdownResponse> getStatusBreakdown(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        AssignmentStatusBreakdownResponse response = teacherAssignmentService.getStatusBreakdown(
                principal.getUserId(), assignmentId
        );
        return ResponseEntity.ok(response);
    }

    @GetMapping("/assignments/{assignmentId}/submissions/{studentProfileId}")
    public ResponseEntity<TeacherStudentSubmissionDetailResponse> getStudentSubmissionDetail(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @PathVariable Long studentProfileId
    ) {
        TeacherStudentSubmissionDetailResponse response = teacherAssignmentService.getStudentSubmissionDetail(
                principal.getUserId(), assignmentId, studentProfileId
        );
        return ResponseEntity.ok(response);
    }

    @PutMapping("/assignments/{assignmentId}/submissions/{studentProfileId}/review")
    public ResponseEntity<Void> reviewSubmission(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId,
            @PathVariable Long studentProfileId,
            @Valid @RequestBody ReviewSubmissionRequest request
    ) {
        teacherAssignmentService.reviewSubmission(
                principal.getUserId(), assignmentId, studentProfileId, request
        );
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/assignments/{assignmentId}/reference-file")
    public ResponseEntity<Resource> downloadReferenceFile(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long assignmentId
    ) {
        Resource file = teacherAssignmentService.loadReferenceFileResource(principal.getUserId(), assignmentId);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"" + file.getFilename() + "\"")
                .contentType(MediaType.APPLICATION_OCTET_STREAM)
                .body(file);
    }

    @GetMapping("/assignments/submissions/{submissionId}/file")
    public ResponseEntity<Resource> downloadSubmissionFile(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long submissionId
    ) {
        Resource file = teacherAssignmentService.loadSubmissionFileResource(principal.getUserId(), submissionId);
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
