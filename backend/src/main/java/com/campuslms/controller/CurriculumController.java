package com.campuslms.controller;

import com.campuslms.dto.admin.CourseOfferingResponse;
import com.campuslms.dto.curriculum.*;
import com.campuslms.service.CurriculumService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/curriculum")
public class CurriculumController {

    private final CurriculumService curriculumService;

    public CurriculumController(@org.springframework.context.annotation.Lazy CurriculumService curriculumService) {
        this.curriculumService = curriculumService;
    }

    @GetMapping
    public ResponseEntity<List<CurriculumSummaryResponse>> listCurricula(
            @RequestParam(name = "courseId", required = false) Long courseId,
            @RequestParam(name = "departmentId", required = false) Long departmentId,
            @RequestParam(name = "status", required = false) String status,
            Authentication auth
    ) {
        List<CurriculumSummaryResponse> result = curriculumService.listCurricula(courseId, departmentId, status, auth);
        return ResponseEntity.ok(result);
    }

    @GetMapping("/{id}")
    public ResponseEntity<CurriculumDetailResponse> getCurriculum(
            @PathVariable("id") Long id,
            Authentication auth
    ) {
        CurriculumDetailResponse result = curriculumService.getCurriculumDetails(id, auth);
        return ResponseEntity.ok(result);
    }

    @PostMapping
    public ResponseEntity<CurriculumDetailResponse> createDraftCurriculum(
            @Valid @RequestBody CreateCurriculumRequest request,
            Authentication auth
    ) {
        CurriculumDetailResponse result = curriculumService.createDraftCurriculum(request, auth);
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @PutMapping("/{id}")
    public ResponseEntity<CurriculumDetailResponse> updateDraftCurriculum(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateCurriculumRequest request,
            Authentication auth
    ) {
        CurriculumDetailResponse result = curriculumService.updateDraftCurriculum(id, request, auth);
        return ResponseEntity.ok(result);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteCurriculum(
            @PathVariable("id") Long id,
            Authentication auth
    ) {
        curriculumService.deleteCurriculum(id, auth);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/publish")
    public ResponseEntity<CurriculumDetailResponse> publishCurriculum(
            @PathVariable("id") Long id,
            Authentication auth
    ) {
        CurriculumDetailResponse result = curriculumService.publishCurriculum(id, auth);
        return ResponseEntity.ok(result);
    }

    @PostMapping("/{id}/revisions")
    public ResponseEntity<CurriculumDetailResponse> createRevision(
            @PathVariable("id") Long id,
            Authentication auth
    ) {
        CurriculumDetailResponse result = curriculumService.createRevision(id, auth);
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @PostMapping("/{id}/units")
    public ResponseEntity<CurriculumUnitResponse> addUnit(
            @PathVariable("id") Long id,
            @Valid @RequestBody CreateCurriculumUnitRequest request,
            Authentication auth
    ) {
        CurriculumUnitResponse result = curriculumService.addUnit(id, request, auth);
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @PutMapping("/{id}/units/{unitId}")
    public ResponseEntity<CurriculumUnitResponse> updateUnit(
            @PathVariable("id") Long id,
            @PathVariable("unitId") Long unitId,
            @Valid @RequestBody UpdateCurriculumUnitRequest request,
            Authentication auth
    ) {
        CurriculumUnitResponse result = curriculumService.updateUnit(id, unitId, request, auth);
        return ResponseEntity.ok(result);
    }

    @DeleteMapping("/{id}/units/{unitId}")
    public ResponseEntity<Void> deleteUnit(
            @PathVariable("id") Long id,
            @PathVariable("unitId") Long unitId,
            Authentication auth
    ) {
        curriculumService.deleteUnit(id, unitId, auth);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{id}/units/{unitId}/topics")
    public ResponseEntity<CurriculumTopicResponse> addTopic(
            @PathVariable("id") Long id,
            @PathVariable("unitId") Long unitId,
            @Valid @RequestBody CreateCurriculumTopicRequest request,
            Authentication auth
    ) {
        CurriculumTopicResponse result = curriculumService.addTopic(id, unitId, request, auth);
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }

    @PutMapping("/{id}/units/{unitId}/topics/{topicId}")
    public ResponseEntity<CurriculumTopicResponse> updateTopic(
            @PathVariable("id") Long id,
            @PathVariable("unitId") Long unitId,
            @PathVariable("topicId") Long topicId,
            @Valid @RequestBody UpdateCurriculumTopicRequest request,
            Authentication auth
    ) {
        CurriculumTopicResponse result = curriculumService.updateTopic(id, unitId, topicId, request, auth);
        return ResponseEntity.ok(result);
    }

    @DeleteMapping("/{id}/units/{unitId}/topics/{topicId}")
    public ResponseEntity<Void> deleteTopic(
            @PathVariable("id") Long id,
            @PathVariable("unitId") Long unitId,
            @PathVariable("topicId") Long topicId,
            Authentication auth
    ) {
        curriculumService.deleteTopic(id, unitId, topicId, auth);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/offerings/{offeringId}/bind")
    public ResponseEntity<CourseOfferingResponse> bindCurriculumToOffering(
            @PathVariable("offeringId") Long offeringId,
            @Valid @RequestBody BindCurriculumOfferingRequest request,
            Authentication auth
    ) {
        CourseOfferingResponse result = curriculumService.bindCurriculumToOffering(offeringId, request.getCurriculumId(), auth);
        return ResponseEntity.ok(result);
    }

    @ExceptionHandler(org.springframework.security.access.AccessDeniedException.class)
    public ResponseEntity<java.util.Map<String, String>> handleAccessDenied(org.springframework.security.access.AccessDeniedException ex) {
        return ResponseEntity.status(HttpStatus.FORBIDDEN).body(java.util.Map.of(
                "error", "Forbidden",
                "message", ex.getMessage()
        ));
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<java.util.Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(java.util.Map.of(
                "error", "Bad Request",
                "message", ex.getMessage()
        ));
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<java.util.Map<String, String>> handleIllegalState(IllegalStateException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(java.util.Map.of(
                "error", "Conflict",
                "message", ex.getMessage()
        ));
    }

    @ExceptionHandler(org.springframework.web.bind.MethodArgumentNotValidException.class)
    public ResponseEntity<java.util.Map<String, String>> handleValidation(org.springframework.web.bind.MethodArgumentNotValidException ex) {
        String msg = ex.getBindingResult().getFieldErrors().stream()
                .map(e -> e.getField() + ": " + e.getDefaultMessage())
                .reduce((a, b) -> a + "; " + b)
                .orElse("Validation failed");
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(java.util.Map.of(
                "error", "Bad Request",
                "message", msg
        ));
    }
}
