package com.campuslms.controller;

import com.campuslms.dto.admin.*;
import com.campuslms.service.AdminAcademicStructureService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/academic-structure")
@PreAuthorize("hasRole('ADMIN')")
public class AdminAcademicStructureController {

    private final AdminAcademicStructureService adminAcademicStructureService;

    public AdminAcademicStructureController(AdminAcademicStructureService adminAcademicStructureService) {
        this.adminAcademicStructureService = adminAcademicStructureService;
    }

    @GetMapping("/departments")
    public ResponseEntity<List<DepartmentResponse>> getDepartments() {
        return ResponseEntity.ok(adminAcademicStructureService.getAllDepartments());
    }

    @PutMapping("/departments/{id}/head")
    public ResponseEntity<DepartmentResponse> assignDepartmentHead(
            @PathVariable("id") Long id,
            @RequestBody(required = false) Map<String, Long> payload
    ) {
        Long teacherProfileId = payload != null ? payload.get("teacherProfileId") : null;
        DepartmentResponse response = adminAcademicStructureService.assignDepartmentHead(id, teacherProfileId);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/programs")
    public ResponseEntity<List<ProgramResponse>> getPrograms() {
        return ResponseEntity.ok(adminAcademicStructureService.getAllPrograms());
    }

    @PostMapping("/programs")
    public ResponseEntity<ProgramResponse> createProgram(@Valid @RequestBody CreateProgramRequest request) {
        ProgramResponse response = adminAcademicStructureService.createProgram(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping("/programs/{id}")
    public ResponseEntity<ProgramResponse> updateProgram(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateProgramRequest request
    ) {
        ProgramResponse response = adminAcademicStructureService.updateProgram(id, request);
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/programs/{id}")
    public ResponseEntity<Void> deleteProgram(@PathVariable("id") Long id) {
        adminAcademicStructureService.deleteProgram(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/academic-years")
    public ResponseEntity<List<AcademicYearResponse>> getAcademicYears() {
        return ResponseEntity.ok(adminAcademicStructureService.getAllAcademicYears());
    }

    @PostMapping("/academic-years")
    public ResponseEntity<AcademicYearResponse> createAcademicYear(@Valid @RequestBody CreateAcademicYearRequest request) {
        AcademicYearResponse response = adminAcademicStructureService.createAcademicYear(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping("/academic-years/{id}/current")
    public ResponseEntity<AcademicYearResponse> setCurrentAcademicYear(@PathVariable("id") Long id) {
        AcademicYearResponse response = adminAcademicStructureService.setCurrentAcademicYear(id);
        return ResponseEntity.ok(response);
    }

    @GetMapping("/terms")
    public ResponseEntity<List<AcademicTermResponse>> getAcademicTerms() {
        return ResponseEntity.ok(adminAcademicStructureService.getAllAcademicTerms());
    }

    @PostMapping("/terms")
    public ResponseEntity<AcademicTermResponse> createAcademicTerm(@Valid @RequestBody CreateAcademicTermRequest request) {
        AcademicTermResponse response = adminAcademicStructureService.createAcademicTerm(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping("/terms/{id}/status")
    public ResponseEntity<AcademicTermResponse> updateTermStatus(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateTermStatusRequest request
    ) {
        AcademicTermResponse response = adminAcademicStructureService.updateTermStatus(id, request.getIsActive());
        return ResponseEntity.ok(response);
    }

    @PatchMapping("/terms/{id}/status")
    public ResponseEntity<AcademicTermResponse> patchTermStatus(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateTermStatusRequest request
    ) {
        AcademicTermResponse response = adminAcademicStructureService.updateTermStatus(id, request.getIsActive());
        return ResponseEntity.ok(response);
    }

    @GetMapping("/courses")
    public ResponseEntity<List<CourseResponse>> getCourses() {
        return ResponseEntity.ok(adminAcademicStructureService.getAllCourses());
    }

    @PostMapping("/courses")
    public ResponseEntity<CourseResponse> createCourse(@Valid @RequestBody CreateCourseRequest request) {
        CourseResponse response = adminAcademicStructureService.createCourse(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @PutMapping("/courses/{id}")
    public ResponseEntity<CourseResponse> updateCourse(
            @PathVariable("id") Long id,
            @Valid @RequestBody UpdateCourseRequest request
    ) {
        CourseResponse response = adminAcademicStructureService.updateCourse(id, request);
        return ResponseEntity.ok(response);
    }

    @DeleteMapping("/courses/{id}")
    public ResponseEntity<Void> deleteCourse(@PathVariable("id") Long id) {
        adminAcademicStructureService.deleteCourse(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/offerings")
    public ResponseEntity<List<CourseOfferingResponse>> getCourseOfferings(
            @RequestParam(value = "termId", required = false) Long termId,
            @RequestParam(value = "courseId", required = false) Long courseId
    ) {
        return ResponseEntity.ok(adminAcademicStructureService.getCourseOfferings(termId, courseId));
    }

    @PostMapping("/offerings")
    public ResponseEntity<CourseOfferingResponse> createCourseOffering(
            @Valid @RequestBody CreateCourseOfferingRequest request
    ) {
        CourseOfferingResponse response = adminAcademicStructureService.createCourseOffering(request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @DeleteMapping("/offerings/{id}")
    public ResponseEntity<Void> deleteCourseOffering(@PathVariable("id") Long id) {
        adminAcademicStructureService.deleteCourseOffering(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/offerings/{offeringId}/teachers")
    public ResponseEntity<List<CourseTeacherResponse>> getTeachersForOffering(@PathVariable("offeringId") Long offeringId) {
        return ResponseEntity.ok(adminAcademicStructureService.getTeachersForOffering(offeringId));
    }

    @PostMapping("/offerings/{offeringId}/teachers")
    public ResponseEntity<CourseTeacherResponse> assignTeacherToOffering(
            @PathVariable("offeringId") Long offeringId,
            @Valid @RequestBody AssignTeacherRequest request
    ) {
        CourseTeacherResponse response = adminAcademicStructureService.assignTeacherToOffering(offeringId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @DeleteMapping("/offerings/{offeringId}/teachers/{teacherProfileId}")
    public ResponseEntity<Void> removeTeacherFromOffering(
            @PathVariable("offeringId") Long offeringId,
            @PathVariable("teacherProfileId") Long teacherProfileId
    ) {
        adminAcademicStructureService.removeTeacherFromOffering(offeringId, teacherProfileId);
        return ResponseEntity.noContent().build();
    }

    @PutMapping("/offerings/{offeringId}/teachers/{teacherProfileId}/replace")
    public ResponseEntity<CourseTeacherResponse> replaceTeacherInOffering(
            @PathVariable("offeringId") Long offeringId,
            @PathVariable("teacherProfileId") Long teacherProfileId,
            @Valid @RequestBody ReplaceTeacherRequest request
    ) {
        CourseTeacherResponse response = adminAcademicStructureService.replaceTeacherInOffering(offeringId, teacherProfileId, request);
        return ResponseEntity.ok(response);
    }

    @PatchMapping("/offerings/{offeringId}/teachers/{teacherProfileId}/primary")
    public ResponseEntity<CourseTeacherResponse> updateTeacherPrimaryStatus(
            @PathVariable("offeringId") Long offeringId,
            @PathVariable("teacherProfileId") Long teacherProfileId,
            @Valid @RequestBody UpdateCourseTeacherRequest request
    ) {
        CourseTeacherResponse response = adminAcademicStructureService.updateTeacherPrimaryStatus(
                offeringId, teacherProfileId, request.getIsPrimary());
        return ResponseEntity.ok(response);
    }

    @GetMapping("/teachers/{teacherProfileId}/offerings")
    public ResponseEntity<List<CourseTeacherResponse>> getOfferingsForTeacher(
            @PathVariable("teacherProfileId") Long teacherProfileId
    ) {
        return ResponseEntity.ok(adminAcademicStructureService.getOfferingsForTeacher(teacherProfileId));
    }

    // --- ENROLLMENTS ---

    @GetMapping("/offerings/{offeringId}/enrollments")
    public ResponseEntity<List<EnrollmentResponse>> getEnrollmentsForOffering(
            @PathVariable("offeringId") Long offeringId
    ) {
        return ResponseEntity.ok(adminAcademicStructureService.getEnrollmentsForOffering(offeringId));
    }

    @PostMapping("/offerings/{offeringId}/enrollments")
    public ResponseEntity<EnrollmentResponse> enrollStudentInOffering(
            @PathVariable("offeringId") Long offeringId,
            @Valid @RequestBody EnrollStudentRequest request
    ) {
        EnrollmentResponse response = adminAcademicStructureService.enrollStudent(offeringId, request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @DeleteMapping("/offerings/{offeringId}/enrollments/{studentProfileId}")
    public ResponseEntity<Void> removeEnrollment(
            @PathVariable("offeringId") Long offeringId,
            @PathVariable("studentProfileId") Long studentProfileId
    ) {
        adminAcademicStructureService.removeEnrollment(offeringId, studentProfileId);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/students/{studentProfileId}/enrollments")
    public ResponseEntity<List<EnrollmentResponse>> getEnrollmentsForStudent(
            @PathVariable("studentProfileId") Long studentProfileId
    ) {
        return ResponseEntity.ok(adminAcademicStructureService.getEnrollmentsForStudent(studentProfileId));
    }

    @GetMapping("/enrollments")
    public ResponseEntity<List<EnrollmentResponse>> getEnrollments(
            @RequestParam(name = "offeringId", required = false) Long offeringId,
            @RequestParam(name = "studentProfileId", required = false) Long studentProfileId
    ) {
        return ResponseEntity.ok(adminAcademicStructureService.getEnrollments(offeringId, studentProfileId));
    }

    @PostMapping("/enrollments")
    public ResponseEntity<EnrollmentResponse> enrollStudentDirect(
            @Valid @RequestBody EnrollStudentRequest request
    ) {
        EnrollmentResponse response = adminAcademicStructureService.enrollStudent(request.getCourseOfferingId(), request);
        return ResponseEntity.status(HttpStatus.CREATED).body(response);
    }

    @DeleteMapping("/enrollments/{id}")
    public ResponseEntity<Void> deleteEnrollmentById(@PathVariable("id") Long id) {
        adminAcademicStructureService.removeEnrollmentById(id);
        return ResponseEntity.noContent().build();
    }

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, String>> handleIllegalArgument(IllegalArgumentException ex) {
        String msg = ex.getMessage();
        HttpStatus status;
        if (msg != null && (msg.contains("already exists") || msg.contains("Duplicate") || msg.contains("already registered")
                || msg.contains("already assigned") || msg.contains("already enrolled")
                || msg.contains("Cannot delete") || msg.contains("Cannot change") || msg.contains("Cannot reduce")
                || msg.contains("Cannot remove") || msg.contains("Cannot replace")
                || msg.contains("Enrollment cannot be removed"))) {
            status = HttpStatus.CONFLICT;
        } else if (msg != null && (msg.contains("not found") || msg.contains("Not found"))) {
            status = HttpStatus.NOT_FOUND;
        } else {
            status = HttpStatus.BAD_REQUEST;
        }

        return ResponseEntity.status(status).body(Map.of(
                "error", status.getReasonPhrase(),
                "message", msg != null ? msg : "Invalid request"
        ));
    }

    @ExceptionHandler(org.springframework.dao.DataIntegrityViolationException.class)
    public ResponseEntity<Map<String, String>> handleDataIntegrity(org.springframework.dao.DataIntegrityViolationException ex) {
        return ResponseEntity.status(HttpStatus.CONFLICT).body(Map.of(
                "error", "Conflict",
                "message", "Database constraint violation occurred"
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
