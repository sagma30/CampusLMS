package com.campuslms.service;

import com.campuslms.dto.assignment.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.storage.FileStorageService;
import com.campuslms.storage.StoredFile;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.io.Resource;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.multipart.MultipartFile;

import java.time.Instant;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class StudentAssignmentService {

    private static final Logger log = LoggerFactory.getLogger(StudentAssignmentService.class);

    private final StudentProfileRepository studentProfileRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final AssignmentRepository assignmentRepository;
    private final AssignmentSubmissionRepository assignmentSubmissionRepository;
    private final AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository;
    private final FileStorageService fileStorageService;

    public StudentAssignmentService(
            StudentProfileRepository studentProfileRepository,
            EnrollmentRepository enrollmentRepository,
            AssignmentRepository assignmentRepository,
            AssignmentSubmissionRepository assignmentSubmissionRepository,
            AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository,
            FileStorageService fileStorageService
    ) {
        this.studentProfileRepository = studentProfileRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.assignmentRepository = assignmentRepository;
        this.assignmentSubmissionRepository = assignmentSubmissionRepository;
        this.assignmentSubmissionHistoryRepository = assignmentSubmissionHistoryRepository;
        this.fileStorageService = fileStorageService;
    }

    private StudentProfile getAuthorizedStudent(Long userId) {
        return studentProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("User is not registered as student."));
    }

    private void verifyStudentEnrolledInOffering(StudentProfile student, Long courseOfferingId) {
        boolean isEnrolled = enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(
                student.getId(), courseOfferingId, "ACTIVE"
        );
        if (!isEnrolled) {
            throw new AccessDeniedException("Access denied: You are not enrolled in this course offering.");
        }
    }

    private void assertBeforeDeadline(Assignment assignment) {
        Instant now = Instant.now();
        if (!now.isBefore(assignment.getDeadline())) {
            throw new IllegalStateException("Submissions are locked because the deadline has passed: " + assignment.getDeadline());
        }
    }

    private String computeStatus(Assignment assignment, AssignmentSubmission submission) {
        if (submission != null) {
            return submission.getReviewedAt() != null ? "GRADED" : "SUBMITTED";
        }
        return Instant.now().isBefore(assignment.getDeadline()) ? "PENDING" : "OVERDUE";
    }

    @Transactional(readOnly = true)
    public List<StudentAssignmentSummaryResponse> getAssignmentsOverview(Long userId) {
        StudentProfile student = getAuthorizedStudent(userId);
        List<Assignment> assignments = assignmentRepository.findAssignmentsForEnrolledStudent(student.getId());
        List<AssignmentSubmission> submissions = assignmentSubmissionRepository.findByStudentProfileId(student.getId());

        Map<Long, AssignmentSubmission> submissionMap = submissions.stream()
                .collect(Collectors.toMap(s -> s.getAssignment().getId(), s -> s));

        return assignments.stream().map(a -> {
            AssignmentSubmission sub = submissionMap.get(a.getId());
            return mapToSummary(a, sub);
        }).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<StudentAssignmentSummaryResponse> getAssignmentsForCourseOffering(Long userId, Long courseOfferingId) {
        StudentProfile student = getAuthorizedStudent(userId);
        verifyStudentEnrolledInOffering(student, courseOfferingId);

        List<Assignment> assignments = assignmentRepository.findWithDetailsByCourseOfferingId(courseOfferingId);
        List<AssignmentSubmission> submissions = assignmentSubmissionRepository.findByStudentProfileId(student.getId());

        Map<Long, AssignmentSubmission> submissionMap = submissions.stream()
                .collect(Collectors.toMap(s -> s.getAssignment().getId(), s -> s));

        return assignments.stream().map(a -> {
            AssignmentSubmission sub = submissionMap.get(a.getId());
            return mapToSummary(a, sub);
        }).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public StudentAssignmentDetailResponse getAssignmentDetail(Long userId, Long assignmentId) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());

        Optional<AssignmentSubmission> submissionOpt = assignmentSubmissionRepository
                .findByAssignmentIdAndStudentProfileId(assignmentId, student.getId());
        List<AssignmentSubmissionHistory> history = assignmentSubmissionHistoryRepository
                .findByAssignmentIdAndStudentProfileIdOrderByReplacedAtDesc(assignmentId, student.getId());

        AssignmentSubmission sub = submissionOpt.orElse(null);
        String status = computeStatus(assignment, sub);
        boolean isLate = sub != null && sub.getSubmittedAt().isAfter(assignment.getDeadline());
        boolean canSubmitOrReplace = Instant.now().isBefore(assignment.getDeadline());

        TeacherProfile tp = assignment.getCreatedByTeacher();
        String teacherName = tp != null ? (tp.getFirstName() + " " + tp.getLastName()).trim() : "";

        String termName = (assignment.getCourseOffering().getAcademicTerm() != null && assignment.getCourseOffering().getAcademicTerm().getAcademicYear() != null)
                ? assignment.getCourseOffering().getAcademicTerm().getAcademicYear().getName() : "";
        String programName = (assignment.getCourseOffering().getAcademicTerm() != null && assignment.getCourseOffering().getAcademicTerm().getProgram() != null)
                ? assignment.getCourseOffering().getAcademicTerm().getProgram().getName() : "";
        String semesterName = (assignment.getCourseOffering().getAcademicTerm() != null && assignment.getCourseOffering().getAcademicTerm().getSemester() != null)
                ? "Semester " + assignment.getCourseOffering().getAcademicTerm().getSemester().getSemesterNumber() : "";

        return new StudentAssignmentDetailResponse(
                assignment.getId(),
                assignment.getCourseOffering().getId(),
                assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getCode() : "",
                assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getName() : "",
                termName,
                programName,
                semesterName,
                assignment.getCurriculumUnit() != null ? assignment.getCurriculumUnit().getUnitNumber() : null,
                assignment.getCurriculumUnit() != null ? assignment.getCurriculumUnit().getTitle() : null,
                assignment.getTitle(),
                assignment.getDescription(),
                assignment.getDeadline(),
                assignment.getMaxScore(),
                teacherName,
                assignment.getReferenceFilePath() != null,
                assignment.getReferenceFileName(),
                assignment.getReferenceFileSizeBytes(),
                assignment.getReferenceMimeType(),
                status,
                isLate,
                sub != null ? sub.getId() : null,
                sub != null ? sub.getSubmittedAt() : null,
                sub != null ? sub.getFileName() : null,
                sub != null ? sub.getFileSizeBytes() : null,
                sub != null ? sub.getMimeType() : null,
                sub != null ? sub.getVersion() : null,
                sub != null ? sub.getStudentNote() : null,
                sub != null ? sub.getReviewedAt() : null,
                sub != null ? sub.getScore() : null,
                sub != null ? sub.getFeedback() : null,
                history.size(),
                canSubmitOrReplace
        );
    }

    @Transactional
    public StudentSubmissionResponse submitInitialAssignment(
            Long userId,
            Long assignmentId,
            MultipartFile file,
            String studentNote
    ) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());
        assertBeforeDeadline(assignment);

        Optional<AssignmentSubmission> existingOpt = assignmentSubmissionRepository
                .findByAssignmentIdAndStudentProfileId(assignmentId, student.getId());
        if (existingOpt.isPresent()) {
            throw new IllegalStateException("A submission already exists for this assignment. Use the replacement endpoint (PUT) to replace your submission before the deadline.");
        }

        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Submission file is required.");
        }

        String subDir = "assignments/" + assignment.getCourseOffering().getId() + "/submissions/" + assignmentId + "/" + student.getId();
        StoredFile stored = fileStorageService.store(file, subDir);
        registerRollbackCleanup(stored.filePath());

        try {
            AssignmentSubmission submission = new AssignmentSubmission();
            submission.setAssignment(assignment);
            submission.setStudentProfile(student);
            submission.setFilePath(stored.filePath());
            submission.setFileName(stored.fileName());
            submission.setFileSizeBytes(stored.fileSizeBytes());
            submission.setMimeType(stored.mimeType());
            submission.setSubmittedAt(Instant.now());
            submission.setVersion(1L);
            submission.setStudentNote(studentNote != null ? studentNote.trim() : null);

            AssignmentSubmission saved = assignmentSubmissionRepository.save(submission);

            return new StudentSubmissionResponse(
                    saved.getId(),
                    assignment.getId(),
                    saved.getFileName(),
                    saved.getFileSizeBytes(),
                    saved.getMimeType(),
                    saved.getSubmittedAt(),
                    saved.getVersion(),
                    saved.getStudentNote(),
                    false,
                    "SUBMITTED"
            );
        } catch (Exception ex) {
            safelyDeleteStoredFile(stored.filePath());
            throw ex;
        }
    }

    @Transactional
    public StudentSubmissionResponse replaceAssignmentSubmission(
            Long userId,
            Long assignmentId,
            MultipartFile file,
            String studentNote
    ) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());
        assertBeforeDeadline(assignment);

        AssignmentSubmission existing = assignmentSubmissionRepository
                .findByAssignmentIdAndStudentProfileId(assignmentId, student.getId())
                .orElseThrow(() -> new NoSuchElementException("No active submission found to replace for this assignment. Use initial submission (POST)."));

        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Replacement submission file is required.");
        }

        String subDir = "assignments/" + assignment.getCourseOffering().getId() + "/submissions/" + assignmentId + "/" + student.getId();
        StoredFile stored = fileStorageService.store(file, subDir);
        registerRollbackCleanup(stored.filePath());

        try {
            // Archive current submission to history
            AssignmentSubmissionHistory history = new AssignmentSubmissionHistory();
            history.setAssignmentSubmission(existing);
            history.setAssignment(assignment);
            history.setStudentProfile(student);
            history.setFilePath(existing.getFilePath());
            history.setFileName(existing.getFileName());
            history.setFileSizeBytes(existing.getFileSizeBytes());
            history.setMimeType(existing.getMimeType());
            history.setSubmittedAt(existing.getSubmittedAt());
            history.setReplacedAt(Instant.now());
            history.setStudentNote(existing.getStudentNote());
            history.setReviewedAt(existing.getReviewedAt());
            history.setReviewedByTeacher(existing.getReviewedByTeacher());
            history.setScore(existing.getScore());
            history.setFeedback(existing.getFeedback());

            assignmentSubmissionHistoryRepository.save(history);

            // Update active submission with new file and reset evaluation fields
            existing.setFilePath(stored.filePath());
            existing.setFileName(stored.fileName());
            existing.setFileSizeBytes(stored.fileSizeBytes());
            existing.setMimeType(stored.mimeType());
            existing.setSubmittedAt(Instant.now());
            existing.setVersion(existing.getVersion() + 1);
            existing.setStudentNote(studentNote != null ? studentNote.trim() : null);
            existing.setReviewedAt(null);
            existing.setReviewedByTeacher(null);
            existing.setScore(null);
            existing.setFeedback(null);

            AssignmentSubmission updated = assignmentSubmissionRepository.save(existing);

            return new StudentSubmissionResponse(
                    updated.getId(),
                    assignment.getId(),
                    updated.getFileName(),
                    updated.getFileSizeBytes(),
                    updated.getMimeType(),
                    updated.getSubmittedAt(),
                    updated.getVersion(),
                    updated.getStudentNote(),
                    false,
                    "SUBMITTED"
            );
        } catch (Exception ex) {
            safelyDeleteStoredFile(stored.filePath());
            throw ex;
        }
    }

    @Transactional(readOnly = true)
    public Resource loadReferenceFileResource(Long userId, Long assignmentId) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());

        if (assignment.getReferenceFilePath() == null) {
            throw new NoSuchElementException("No reference specification attached to this assignment.");
        }

        return fileStorageService.loadAsResource(assignment.getReferenceFilePath());
    }

    @Transactional(readOnly = true)
    public Resource loadSubmissionFileResource(Long userId, Long assignmentId) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());

        AssignmentSubmission submission = assignmentSubmissionRepository
                .findByAssignmentIdAndStudentProfileId(assignmentId, student.getId())
                .orElseThrow(() -> new NoSuchElementException("Submission not found for this assignment: " + assignmentId));

        return fileStorageService.loadAsResource(submission.getFilePath());
    }

    @Transactional(readOnly = true)
    public List<StudentSubmissionHistoryResponse> getSubmissionHistory(Long userId, Long assignmentId) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());

        List<AssignmentSubmissionHistory> historyList = assignmentSubmissionHistoryRepository
                .findByAssignmentIdAndStudentProfileIdOrderByReplacedAtDesc(assignmentId, student.getId());

        return historyList.stream().map(h -> new StudentSubmissionHistoryResponse(
                h.getId(),
                h.getAssignmentSubmission().getId(),
                h.getAssignment().getId(),
                h.getFileName(),
                h.getFileSizeBytes(),
                h.getMimeType(),
                h.getSubmittedAt(),
                h.getReplacedAt(),
                h.getStudentNote()
        )).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public Resource loadHistoricalSubmissionFileResource(Long userId, Long assignmentId, Long historyId) {
        StudentProfile student = getAuthorizedStudent(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyStudentEnrolledInOffering(student, assignment.getCourseOffering().getId());

        AssignmentSubmissionHistory history = assignmentSubmissionHistoryRepository
                .findByIdAndAssignmentIdAndStudentProfileId(historyId, assignmentId, student.getId())
                .orElseThrow(() -> new NoSuchElementException("Historical submission not found: " + historyId));

        return fileStorageService.loadAsResource(history.getFilePath());
    }

    private StudentAssignmentSummaryResponse mapToSummary(Assignment a, AssignmentSubmission sub) {
        String status = computeStatus(a, sub);
        boolean isLate = sub != null && sub.getSubmittedAt().isAfter(a.getDeadline());
        boolean canSubmitOrReplace = Instant.now().isBefore(a.getDeadline());

        TeacherProfile tp = a.getCreatedByTeacher();
        String teacherName = tp != null ? (tp.getFirstName() + " " + tp.getLastName()).trim() : "";

        return new StudentAssignmentSummaryResponse(
                a.getId(),
                a.getCourseOffering().getId(),
                a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getCode() : "",
                a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getName() : "",
                a.getCurriculumUnit() != null ? a.getCurriculumUnit().getUnitNumber() : null,
                a.getCurriculumUnit() != null ? a.getCurriculumUnit().getTitle() : null,
                a.getTitle(),
                a.getDescription(),
                a.getDeadline(),
                a.getMaxScore(),
                teacherName,
                a.getReferenceFilePath() != null,
                a.getReferenceFileName(),
                status,
                isLate,
                sub != null ? sub.getSubmittedAt() : null,
                sub != null ? sub.getFileName() : null,
                sub != null ? sub.getFileSizeBytes() : null,
                sub != null ? sub.getVersion() : null,
                sub != null ? sub.getScore() : null,
                sub != null ? sub.getFeedback() : null,
                canSubmitOrReplace
        );
    }

    private void registerRollbackCleanup(String filePath) {
        if (filePath != null && TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCompletion(int status) {
                    if (status == STATUS_ROLLED_BACK) {
                        safelyDeleteStoredFile(filePath);
                    }
                }
            });
        }
    }

    private void safelyDeleteStoredFile(String filePath) {
        if (filePath == null || filePath.trim().isEmpty()) {
            return;
        }
        try {
            fileStorageService.delete(filePath);
            log.info("Cleaned up stored student submission file after transaction rollback: {}", filePath);
        } catch (Exception cleanupEx) {
            log.warn("Failed to clean up stored student file at '{}' after rollback: {}", filePath, cleanupEx.getMessage());
        }
    }
}
