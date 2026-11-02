package com.campuslms.service;

import com.campuslms.dto.assignment.*;
import com.campuslms.dto.teacher.TeacherCourseOfferingResponse;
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

import java.math.BigDecimal;
import java.time.Instant;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class TeacherAssignmentService {

    private static final Logger log = LoggerFactory.getLogger(TeacherAssignmentService.class);

    private final TeacherProfileRepository teacherProfileRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final CurriculumUnitRepository curriculumUnitRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final AssignmentRepository assignmentRepository;
    private final AssignmentSubmissionRepository assignmentSubmissionRepository;
    private final FileStorageService fileStorageService;

    public TeacherAssignmentService(
            TeacherProfileRepository teacherProfileRepository,
            CourseOfferingRepository courseOfferingRepository,
            CourseTeacherRepository courseTeacherRepository,
            CurriculumUnitRepository curriculumUnitRepository,
            EnrollmentRepository enrollmentRepository,
            AssignmentRepository assignmentRepository,
            AssignmentSubmissionRepository assignmentSubmissionRepository,
            FileStorageService fileStorageService
    ) {
        this.teacherProfileRepository = teacherProfileRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.curriculumUnitRepository = curriculumUnitRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.assignmentRepository = assignmentRepository;
        this.assignmentSubmissionRepository = assignmentSubmissionRepository;
        this.fileStorageService = fileStorageService;
    }

    private TeacherProfile getAuthorizedTeacher(Long userId) {
        return teacherProfileRepository.findByUserId(userId)
                .orElseThrow(() -> new AccessDeniedException("User is not registered as faculty."));
    }

    private void verifyTeacherAssignedToOffering(TeacherProfile teacher, Long courseOfferingId) {
        boolean isAssigned = courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(
                courseOfferingId, teacher.getId()
        );
        if (!isAssigned) {
            throw new AccessDeniedException("Access denied: You are not an assigned instructor for this course offering.");
        }
    }

    @Transactional(readOnly = true)
    public List<TeacherCourseOfferingResponse> getAssignedCourses(Long userId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        List<CourseTeacher> assignments = courseTeacherRepository.findWithDetailsByTeacherProfileId(teacher.getId());

        return assignments.stream().map(ct -> {
            CourseOffering offering = ct.getCourseOffering();
            Course course = offering != null ? offering.getCourse() : null;
            AcademicTerm term = offering != null ? offering.getAcademicTerm() : null;

            Long offeringId = offering != null ? offering.getId() : null;
            String courseCode = course != null ? course.getCode() : "";
            String courseTitle = course != null ? course.getName() : "";

            String year = (term != null && term.getAcademicYear() != null) ? term.getAcademicYear().getName() : "";
            String sem = (term != null && term.getSemester() != null) ? "Sem " + term.getSemester().getSemesterNumber() : "";
            String termName = (year + " " + sem).trim();

            String programName = (term != null && term.getProgram() != null) ? term.getProgram().getName() : "";

            int enrolledCount = offeringId != null
                    ? (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offeringId, "ACTIVE")
                    : 0;

            boolean isPrimary = Boolean.TRUE.equals(ct.getIsPrimary());

            return new TeacherCourseOfferingResponse(
                    offeringId,
                    courseCode,
                    courseTitle,
                    termName,
                    programName,
                    enrolledCount,
                    isPrimary
            );
        }).collect(Collectors.toList());
    }

    @Transactional(readOnly = true)
    public List<TeacherAssignmentSummaryResponse> getAssignmentsOverview(Long userId, Long courseOfferingId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        verifyTeacherAssignedToOffering(teacher, courseOfferingId);

        List<Assignment> assignments = assignmentRepository.findWithDetailsByCourseOfferingId(courseOfferingId);
        int enrolledCount = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(courseOfferingId, "ACTIVE");

        return assignments.stream().map(a -> {
            int submittedCount = (int) assignmentSubmissionRepository.countByAssignmentId(a.getId());
            int pendingCount = Math.max(0, enrolledCount - submittedCount);
            int completionPercentage = enrolledCount > 0 ? (int) Math.round((submittedCount * 100.0) / enrolledCount) : 0;
            String status = Instant.now().isAfter(a.getDeadline()) ? "CLOSED" : "ACTIVE";

            Integer unitNumber = a.getCurriculumUnit() != null ? a.getCurriculumUnit().getUnitNumber() : null;
            String unitTitle = a.getCurriculumUnit() != null ? a.getCurriculumUnit().getTitle() : null;
            String courseCode = a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getCode() : "";
            String courseTitle = a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getName() : "";

            return new TeacherAssignmentSummaryResponse(
                    a.getId(),
                    courseOfferingId,
                    courseCode,
                    courseTitle,
                    unitNumber,
                    unitTitle,
                    a.getTitle(),
                    a.getDescription(),
                    a.getDeadline(),
                    a.getMaxScore(),
                    status,
                    enrolledCount,
                    submittedCount,
                    pendingCount,
                    completionPercentage,
                    a.getReferenceFilePath() != null,
                    a.getReferenceFileName()
            );
        }).collect(Collectors.toList());
    }

    @Transactional
    public TeacherAssignmentDetailResponse createAssignment(
            Long userId,
            Long courseOfferingId,
            CreateAssignmentRequest request,
            MultipartFile referenceFile
    ) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        verifyTeacherAssignedToOffering(teacher, courseOfferingId);

        CourseOffering offering = courseOfferingRepository.findWithDetailsById(courseOfferingId)
                .orElseThrow(() -> new NoSuchElementException("Course offering not found: " + courseOfferingId));

        Assignment assignment = new Assignment();
        assignment.setCourseOffering(offering);
        assignment.setCreatedByTeacher(teacher);
        assignment.setTitle(request.title().trim());
        assignment.setDescription(request.description() != null ? request.description().trim() : null);
        assignment.setDeadline(request.deadline());
        assignment.setMaxScore(request.maxScore());

        if (request.curriculumUnitId() != null) {
            CurriculumUnit unit = curriculumUnitRepository.findById(request.curriculumUnitId())
                    .orElseThrow(() -> new NoSuchElementException("Curriculum unit not found: " + request.curriculumUnitId()));
            assignment.setCurriculumUnit(unit);
        }

        StoredFile stored = null;
        if (referenceFile != null && !referenceFile.isEmpty()) {
            stored = fileStorageService.store(referenceFile, "assignments/" + courseOfferingId + "/reference");
            assignment.setReferenceFilePath(stored.filePath());
            assignment.setReferenceFileName(stored.fileName());
            assignment.setReferenceFileSizeBytes(stored.fileSizeBytes());
            assignment.setReferenceMimeType(stored.mimeType());

            registerRollbackCleanup(stored.filePath());
        }

        try {
            Assignment saved = assignmentRepository.save(assignment);
            int enrolledCount = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(courseOfferingId, "ACTIVE");
            return mapToDetailResponse(saved, enrolledCount, 0, 0);
        } catch (Exception ex) {
            if (stored != null) {
                safelyDeleteStoredFile(stored.filePath());
            }
            throw ex;
        }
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
            log.info("Cleaned up stored file after transaction rollback or failure: {}", filePath);
        } catch (Exception cleanupEx) {
            log.warn("Failed to clean up stored file at '{}' after failure: {}", filePath, cleanupEx.getMessage());
        }
    }

    @Transactional(readOnly = true)
    public TeacherAssignmentDetailResponse getAssignmentDetails(Long userId, Long assignmentId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        Long offeringId = assignment.getCourseOffering().getId();
        int enrolledCount = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offeringId, "ACTIVE");
        int submittedCount = (int) assignmentSubmissionRepository.countByAssignmentId(assignmentId);
        int reviewedCount = (int) assignmentSubmissionRepository.countByAssignmentIdAndReviewedAtIsNotNull(assignmentId);

        return mapToDetailResponse(assignment, enrolledCount, submittedCount, reviewedCount);
    }

    @Transactional
    public TeacherAssignmentDetailResponse updateAssignment(
            Long userId,
            Long assignmentId,
            UpdateAssignmentRequest request
    ) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        assignment.setTitle(request.title().trim());
        assignment.setDescription(request.description() != null ? request.description().trim() : null);
        assignment.setDeadline(request.deadline());
        assignment.setMaxScore(request.maxScore());
        assignment.setUpdatedAt(Instant.now());

        if (request.curriculumUnitId() != null) {
            CurriculumUnit unit = curriculumUnitRepository.findById(request.curriculumUnitId())
                    .orElseThrow(() -> new NoSuchElementException("Curriculum unit not found: " + request.curriculumUnitId()));
            assignment.setCurriculumUnit(unit);
        } else {
            assignment.setCurriculumUnit(null);
        }

        Assignment saved = assignmentRepository.save(assignment);
        Long offeringId = saved.getCourseOffering().getId();
        int enrolledCount = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offeringId, "ACTIVE");
        int submittedCount = (int) assignmentSubmissionRepository.countByAssignmentId(assignmentId);
        int reviewedCount = (int) assignmentSubmissionRepository.countByAssignmentIdAndReviewedAtIsNotNull(assignmentId);

        return mapToDetailResponse(saved, enrolledCount, submittedCount, reviewedCount);
    }

    @Transactional(readOnly = true)
    public List<StudentSubmissionRosterItemResponse> getStudentSubmissions(Long userId, Long assignmentId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        Long offeringId = assignment.getCourseOffering().getId();
        List<Enrollment> enrollments = enrollmentRepository.findByCourseOfferingIdAndStatus(offeringId, "ACTIVE");
        List<AssignmentSubmission> submissions = assignmentSubmissionRepository.findWithStudentDetailsByAssignmentId(assignmentId);

        Map<Long, AssignmentSubmission> submissionMap = submissions.stream()
                .collect(Collectors.toMap(s -> s.getStudentProfile().getId(), s -> s));

        List<StudentSubmissionRosterItemResponse> result = new ArrayList<>();

        for (Enrollment e : enrollments) {
            StudentProfile sp = e.getStudentProfile();
            AssignmentSubmission sub = submissionMap.get(sp.getId());

            String fullName = sp.getFirstName() + " " + sp.getLastName();
            String roll = sp.getDivision() != null ? sp.getDivision() + "-" + sp.getStudentId() : sp.getStudentId();

            if (sub != null) {
                boolean isLate = sub.getSubmittedAt().isAfter(assignment.getDeadline());
                result.add(new StudentSubmissionRosterItemResponse(
                        sp.getId(),
                        sp.getStudentId(),
                        sp.getFirstName(),
                        sp.getLastName(),
                        fullName,
                        roll,
                        sub.getId(),
                        "SUBMITTED",
                        sub.getSubmittedAt(),
                        isLate,
                        sub.getFileName(),
                        sub.getFileSizeBytes(),
                        sub.getMimeType(),
                        sub.getVersion(),
                        sub.getReviewedAt() != null,
                        sub.getScore()
                ));
            } else {
                result.add(new StudentSubmissionRosterItemResponse(
                        sp.getId(),
                        sp.getStudentId(),
                        sp.getFirstName(),
                        sp.getLastName(),
                        fullName,
                        roll,
                        null,
                        "PENDING",
                        null,
                        false,
                        null,
                        null,
                        null,
                        null,
                        false,
                        null
                ));
            }
        }

        // Sort: Submitted first, then alphabetically
        result.sort((a, b) -> {
            if ("SUBMITTED".equals(a.submissionStatus()) && !"SUBMITTED".equals(b.submissionStatus())) return -1;
            if (!"SUBMITTED".equals(a.submissionStatus()) && "SUBMITTED".equals(b.submissionStatus())) return 1;
            return a.fullName().compareToIgnoreCase(b.fullName());
        });

        return result;
    }

    @Transactional(readOnly = true)
    public AssignmentStatusBreakdownResponse getStatusBreakdown(Long userId, Long assignmentId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        Long offeringId = assignment.getCourseOffering().getId();
        int totalEnrolled = (int) enrollmentRepository.countByCourseOfferingIdAndStatus(offeringId, "ACTIVE");
        List<AssignmentSubmission> submissions = assignmentSubmissionRepository.findWithStudentDetailsByAssignmentId(assignmentId);

        int submittedCount = submissions.size();
        int pendingCount = Math.max(0, totalEnrolled - submittedCount);
        int reviewedCount = (int) submissions.stream().filter(s -> s.getReviewedAt() != null).count();

        int submissionPercentage = totalEnrolled > 0 ? (int) Math.round((submittedCount * 100.0) / totalEnrolled) : 0;

        long onTimeCount = submissions.stream()
                .filter(s -> !s.getSubmittedAt().isAfter(assignment.getDeadline()))
                .count();
        int onTimeRatePercentage = submittedCount > 0 ? (int) Math.round((onTimeCount * 100.0) / submittedCount) : 100;

        String courseCode = assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getCode() : "";
        String courseTitle = assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getName() : "";
        String termBatchLabel = buildTermBatchLabel(assignment.getCourseOffering());

        Comparator<AssignmentSubmission> recentComparator = Comparator
                .comparing(AssignmentSubmission::getSubmittedAt, Comparator.nullsLast(Comparator.reverseOrder()))
                .thenComparing(AssignmentSubmission::getId, Comparator.nullsLast(Comparator.reverseOrder()));

        List<StudentSubmissionRosterItemResponse> recentTurnIns = submissions.stream()
                .filter(s -> s.getSubmittedAt() != null)
                .sorted(recentComparator)
                .limit(10)
                .map(s -> {
                    StudentProfile sp = s.getStudentProfile();
                    boolean isLate = s.getSubmittedAt().isAfter(assignment.getDeadline());
                    return new StudentSubmissionRosterItemResponse(
                            sp.getId(),
                            sp.getStudentId(),
                            sp.getFirstName(),
                            sp.getLastName(),
                            sp.getFirstName() + " " + sp.getLastName(),
                            sp.getDivision() != null ? sp.getDivision() + "-" + sp.getStudentId() : sp.getStudentId(),
                            s.getId(),
                            "SUBMITTED",
                            s.getSubmittedAt(),
                            isLate,
                            s.getFileName(),
                            s.getFileSizeBytes(),
                            s.getMimeType(),
                            s.getVersion(),
                            s.getReviewedAt() != null,
                            s.getScore()
                    );
                })
                .collect(Collectors.toList());

        return new AssignmentStatusBreakdownResponse(
                assignment.getId(),
                assignment.getTitle(),
                courseCode,
                courseTitle,
                termBatchLabel,
                totalEnrolled,
                submittedCount,
                pendingCount,
                reviewedCount,
                submissionPercentage,
                onTimeRatePercentage,
                assignment.getCreatedAt(),
                assignment.getDeadline(),
                recentTurnIns
        );
    }

    @Transactional(readOnly = true)
    public TeacherStudentSubmissionDetailResponse getStudentSubmissionDetail(
            Long userId,
            Long assignmentId,
            Long studentProfileId
    ) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        AssignmentSubmission submission = assignmentSubmissionRepository
                .findWithDetailsByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId)
                .orElseThrow(() -> new NoSuchElementException("Submission not found for student " + studentProfileId));

        // Find next student in roster with a submission for sequential navigation
        List<AssignmentSubmission> allSubmissions = assignmentSubmissionRepository.findWithStudentDetailsByAssignmentId(assignmentId);
        Long nextStudentProfileId = null;
        for (int i = 0; i < allSubmissions.size(); i++) {
            if (allSubmissions.get(i).getStudentProfile().getId().equals(studentProfileId)) {
                if (i + 1 < allSubmissions.size()) {
                    nextStudentProfileId = allSubmissions.get(i + 1).getStudentProfile().getId();
                }
                break;
            }
        }

        StudentProfile sp = submission.getStudentProfile();
        String fullName = sp.getFirstName() + " " + sp.getLastName();
        String programSemesterLabel = buildProgramSemesterLabel(assignment.getCourseOffering());

        boolean isLate = submission.getSubmittedAt().isAfter(assignment.getDeadline());
        Integer unitNumber = assignment.getCurriculumUnit() != null ? assignment.getCurriculumUnit().getUnitNumber() : null;
        String unitTitle = assignment.getCurriculumUnit() != null ? assignment.getCurriculumUnit().getTitle() : null;

        return new TeacherStudentSubmissionDetailResponse(
                submission.getId(),
                assignment.getId(),
                assignment.getTitle(),
                assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getCode() : "",
                assignment.getCourseOffering().getCourse() != null ? assignment.getCourseOffering().getCourse().getName() : "",
                unitNumber,
                unitTitle,
                sp.getId(),
                sp.getStudentId(),
                fullName,
                sp.getDivision() != null ? sp.getDivision() + "-" + sp.getStudentId() : sp.getStudentId(),
                programSemesterLabel,
                submission.getSubmittedAt(),
                assignment.getDeadline(),
                isLate,
                submission.getStudentNote(),
                submission.getFileName(),
                submission.getFileSizeBytes(),
                submission.getMimeType(),
                submission.getVersion(),
                submission.getReviewedAt(),
                submission.getScore(),
                assignment.getMaxScore(),
                submission.getFeedback(),
                nextStudentProfileId
        );
    }

    @Transactional
    public void reviewSubmission(
            Long userId,
            Long assignmentId,
            Long studentProfileId,
            ReviewSubmissionRequest request
    ) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        if (request.score() != null) {
            if (request.score().compareTo(BigDecimal.ZERO) < 0) {
                throw new IllegalArgumentException("Score cannot be negative: " + request.score());
            }
            if (assignment.getMaxScore() != null && request.score().compareTo(assignment.getMaxScore()) > 0) {
                throw new IllegalArgumentException("Score cannot exceed assignment maximum score of "
                        + assignment.getMaxScore() + ". Provided: " + request.score());
            }
        }

        AssignmentSubmission submission = assignmentSubmissionRepository
                .findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId)
                .orElseThrow(() -> new NoSuchElementException("Submission not found for student " + studentProfileId));

        submission.setScore(request.score());
        submission.setFeedback(request.feedback() != null ? request.feedback().trim() : null);
        submission.setReviewedAt(Instant.now());
        submission.setReviewedByTeacher(teacher);

        assignmentSubmissionRepository.save(submission);
    }

    @Transactional(readOnly = true)
    public Resource loadReferenceFileResource(Long userId, Long assignmentId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        Assignment assignment = assignmentRepository.findWithDetailsById(assignmentId)
                .orElseThrow(() -> new NoSuchElementException("Assignment not found: " + assignmentId));

        verifyTeacherAssignedToOffering(teacher, assignment.getCourseOffering().getId());

        if (assignment.getReferenceFilePath() == null) {
            throw new NoSuchElementException("No reference specification attached to this assignment.");
        }

        return fileStorageService.loadAsResource(assignment.getReferenceFilePath());
    }

    @Transactional(readOnly = true)
    public Resource loadSubmissionFileResource(Long userId, Long submissionId) {
        TeacherProfile teacher = getAuthorizedTeacher(userId);
        AssignmentSubmission submission = assignmentSubmissionRepository.findById(submissionId)
                .orElseThrow(() -> new NoSuchElementException("Submission not found: " + submissionId));

        verifyTeacherAssignedToOffering(teacher, submission.getAssignment().getCourseOffering().getId());

        return fileStorageService.loadAsResource(submission.getFilePath());
    }

    private TeacherAssignmentDetailResponse mapToDetailResponse(
            Assignment a,
            int enrolledCount,
            int submittedCount,
            int reviewedCount
    ) {
        int pendingCount = Math.max(0, enrolledCount - submittedCount);
        int completionPercentage = enrolledCount > 0 ? (int) Math.round((submittedCount * 100.0) / enrolledCount) : 0;
        String status = Instant.now().isAfter(a.getDeadline()) ? "CLOSED" : "ACTIVE";

        Integer unitNumber = a.getCurriculumUnit() != null ? a.getCurriculumUnit().getUnitNumber() : null;
        String unitTitle = a.getCurriculumUnit() != null ? a.getCurriculumUnit().getTitle() : null;
        String courseCode = a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getCode() : "";
        String courseTitle = a.getCourseOffering().getCourse() != null ? a.getCourseOffering().getCourse().getName() : "";

        String termName = (a.getCourseOffering().getAcademicTerm() != null && a.getCourseOffering().getAcademicTerm().getAcademicYear() != null)
                ? a.getCourseOffering().getAcademicTerm().getAcademicYear().getName() : "";
        String programName = (a.getCourseOffering().getAcademicTerm() != null && a.getCourseOffering().getAcademicTerm().getProgram() != null)
                ? a.getCourseOffering().getAcademicTerm().getProgram().getName() : "";
        String semesterName = (a.getCourseOffering().getAcademicTerm() != null && a.getCourseOffering().getAcademicTerm().getSemester() != null)
                ? "Semester " + a.getCourseOffering().getAcademicTerm().getSemester().getSemesterNumber() : "";

        return new TeacherAssignmentDetailResponse(
                a.getId(),
                a.getCourseOffering().getId(),
                courseCode,
                courseTitle,
                termName,
                programName,
                semesterName,
                unitNumber,
                unitTitle,
                a.getTitle(),
                a.getDescription(),
                a.getDeadline(),
                a.getMaxScore(),
                a.getReferenceFileName(),
                a.getReferenceFileSizeBytes(),
                a.getReferenceMimeType(),
                enrolledCount,
                submittedCount,
                pendingCount,
                completionPercentage,
                reviewedCount,
                status
        );
    }

    private String buildTermBatchLabel(CourseOffering co) {
        if (co == null || co.getAcademicTerm() == null) return "";
        AcademicTerm term = co.getAcademicTerm();
        String program = term.getProgram() != null ? term.getProgram().getCode() : "";
        String sem = term.getSemester() != null ? "Semester " + term.getSemester().getSemesterNumber() : "";
        return program + " · " + sem;
    }

    private String buildProgramSemesterLabel(CourseOffering co) {
        if (co == null || co.getAcademicTerm() == null) return "";
        AcademicTerm term = co.getAcademicTerm();
        String program = term.getProgram() != null ? term.getProgram().getName() : "";
        String sem = term.getSemester() != null ? "Semester " + term.getSemester().getSemesterNumber() : "";
        return program + " · " + sem;
    }
}
