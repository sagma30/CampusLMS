package com.campuslms.teacher;

import com.campuslms.dto.assignment.AssignmentStatusBreakdownResponse;
import com.campuslms.dto.assignment.CreateAssignmentRequest;
import com.campuslms.dto.assignment.ReviewSubmissionRequest;
import com.campuslms.dto.teacher.TeacherCourseOfferingResponse;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.service.TeacherAssignmentService;
import com.campuslms.storage.FileStorageService;
import com.campuslms.storage.StoredFile;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.NoSuchElementException;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class TeacherAssignmentServiceTest {

    @Mock
    private TeacherProfileRepository teacherProfileRepository;

    @Mock
    private CourseOfferingRepository courseOfferingRepository;

    @Mock
    private CourseTeacherRepository courseTeacherRepository;

    @Mock
    private CurriculumUnitRepository curriculumUnitRepository;

    @Mock
    private EnrollmentRepository enrollmentRepository;

    @Mock
    private AssignmentRepository assignmentRepository;

    @Mock
    private AssignmentSubmissionRepository assignmentSubmissionRepository;

    @Mock
    private FileStorageService fileStorageService;

    @InjectMocks
    private TeacherAssignmentService service;

    private TeacherProfile teacherProfile;
    private CourseOffering courseOffering;

    @BeforeEach
    void setUp() {
        teacherProfile = new TeacherProfile();
        teacherProfile.setId(10L);

        courseOffering = new CourseOffering();
        courseOffering.setId(50L);
    }

    @Test
    @DisplayName("Deletes stored file immediately if assignmentRepository.save fails with exception")
    void createAssignment_CleansUpStoredFileOnDatabaseFailure() {
        Long userId = 100L;
        Long offeringId = 50L;
        CreateAssignmentRequest request = new CreateAssignmentRequest(
                "Project 1",
                "Description",
                Instant.now().plusSeconds(86400),
                BigDecimal.valueOf(100),
                null
        );

        MockMultipartFile file = new MockMultipartFile(
                "referenceFile", "spec.pdf", "application/pdf", "%PDF-1.4 spec".getBytes()
        );

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfile.getId())).thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(offeringId)).thenReturn(Optional.of(courseOffering));

        StoredFile stored = new StoredFile("assignments/50/reference/spec.pdf", "spec.pdf", 100L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(stored);

        // Simulate database persistence failure
        when(assignmentRepository.save(any())).thenThrow(new RuntimeException("Database constraint violation"));

        RuntimeException thrown = assertThrows(RuntimeException.class, () ->
                service.createAssignment(userId, offeringId, request, file)
        );

        assertEquals("Database constraint violation", thrown.getMessage());
        // Verify that cleanup was executed
        verify(fileStorageService, times(1)).delete("assignments/50/reference/spec.pdf");
    }

    @Test
    @DisplayName("Handles file cleanup errors safely without masking original database exception")
    void createAssignment_HandlesCleanupErrorSafely() {
        Long userId = 100L;
        Long offeringId = 50L;
        CreateAssignmentRequest request = new CreateAssignmentRequest(
                "Project 1",
                "Description",
                Instant.now().plusSeconds(86400),
                BigDecimal.valueOf(100),
                null
        );

        MockMultipartFile file = new MockMultipartFile(
                "referenceFile", "spec.pdf", "application/pdf", "%PDF-1.4 spec".getBytes()
        );

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offeringId, teacherProfile.getId())).thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(offeringId)).thenReturn(Optional.of(courseOffering));

        StoredFile stored = new StoredFile("assignments/50/reference/spec.pdf", "spec.pdf", 100L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(stored);

        // Simulate database persistence failure
        when(assignmentRepository.save(any())).thenThrow(new RuntimeException("Database timeout"));
        // Simulate cleanup failure as well (e.g. disk/io error during delete)
        doThrow(new RuntimeException("IO error during delete")).when(fileStorageService).delete(anyString());

        // Must still throw the original Database timeout, NOT the cleanup error
        RuntimeException thrown = assertThrows(RuntimeException.class, () ->
                service.createAssignment(userId, offeringId, request, file)
        );

        assertEquals("Database timeout", thrown.getMessage());
        verify(fileStorageService, times(1)).delete("assignments/50/reference/spec.pdf");
    }

    @Test
    @DisplayName("getAssignmentDetails throws NoSuchElementException when assignment does not exist")
    void getAssignmentDetails_ThrowsNoSuchElementException_WhenNotFound() {
        Long userId = 100L;
        Long nonexistentAssignmentId = 999L;

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(nonexistentAssignmentId)).thenReturn(Optional.empty());

        assertThrows(NoSuchElementException.class, () ->
                service.getAssignmentDetails(userId, nonexistentAssignmentId)
        );
    }

    @Test
    @DisplayName("getStudentSubmissionDetail throws NoSuchElementException when submission does not exist")
    void getStudentSubmissionDetail_ThrowsNoSuchElementException_WhenNotFound() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 555L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findWithDetailsByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.empty());

        assertThrows(NoSuchElementException.class, () ->
                service.getStudentSubmissionDetail(userId, assignmentId, studentProfileId)
        );
    }

    @Test
    @DisplayName("getStatusBreakdown orders recentTurnIns by submittedAt descending and limits to 10")
    void getStatusBreakdown_OrdersRecentTurnInsBySubmittedAtDescending_AndLimitsTo10() {
        Long userId = 100L;
        Long assignmentId = 101L;

        Course course = new Course();
        course.setCode("CS-301");
        course.setName("Database Systems");
        courseOffering.setCourse(course);

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setTitle("SQL Project");
        assignment.setCourseOffering(courseOffering);
        assignment.setDeadline(Instant.now().plus(2, ChronoUnit.DAYS));

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(enrollmentRepository.countByCourseOfferingIdAndStatus(50L, "ACTIVE")).thenReturn(20L);

        // Build 12 submissions with intentionally scrambled submittedAt timestamps
        Instant baseTime = Instant.now().minus(1, ChronoUnit.DAYS);
        List<AssignmentSubmission> submissions = new ArrayList<>();
        // Minutes offsets: intentionally non-sequential / scrambled
        int[] offsetsInMinutes = {10, 50, 5, 120, 30, 80, 200, 15, 95, 40, 300, 2};

        for (int i = 0; i < offsetsInMinutes.length; i++) {
            StudentProfile sp = new StudentProfile();
            sp.setId((long) (i + 1));
            sp.setStudentId("STU-" + (100 + i));
            sp.setFirstName("Student" + i);
            sp.setLastName("Test");

            AssignmentSubmission sub = new AssignmentSubmission();
            sub.setId((long) (1000 + i));
            sub.setAssignment(assignment);
            sub.setStudentProfile(sp);
            sub.setSubmittedAt(baseTime.plus(offsetsInMinutes[i], ChronoUnit.MINUTES));
            sub.setFileName("submission_" + i + ".pdf");
            sub.setFileSizeBytes(1024L);
            sub.setMimeType("application/pdf");
            sub.setVersion(1L);

            submissions.add(sub);
        }

        when(assignmentSubmissionRepository.findWithStudentDetailsByAssignmentId(assignmentId))
                .thenReturn(submissions);

        AssignmentStatusBreakdownResponse breakdown = service.getStatusBreakdown(userId, assignmentId);

        assertNotNull(breakdown);
        assertEquals(12, breakdown.submittedCount());
        // Verify exactly 10 recent turn-ins returned
        assertEquals(10, breakdown.recentTurnIns().size());

        // Verify strictly descending order of submittedAt
        for (int i = 0; i < breakdown.recentTurnIns().size() - 1; i++) {
            Instant current = breakdown.recentTurnIns().get(i).submittedAt();
            Instant next = breakdown.recentTurnIns().get(i + 1).submittedAt();
            assertFalse(current.isBefore(next),
                    "Expected recent turn-ins to be ordered descending by submittedAt. At index " + i +
                            ": current=" + current + ", next=" + next);
        }

        // The newest offset was 300 minutes, which corresponds to student index 10
        assertEquals("Student10 Test", breakdown.recentTurnIns().get(0).fullName());
    }

    @Test
    @DisplayName("reviewSubmission updates score and feedback successfully when score is valid and within maxScore")
    void reviewSubmission_Success_ValidScoreWithinMax() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        AssignmentSubmission submission = new AssignmentSubmission();
        submission.setId(501L);

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.of(submission));

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.valueOf(18.5), "Great work!");
        service.reviewSubmission(userId, assignmentId, studentProfileId, request);

        assertEquals(BigDecimal.valueOf(18.5), submission.getScore());
        assertEquals("Great work!", submission.getFeedback());
        assertEquals(teacherProfile, submission.getReviewedByTeacher());
        assertNotNull(submission.getReviewedAt());
        verify(assignmentSubmissionRepository, times(1)).save(submission);
    }

    @Test
    @DisplayName("reviewSubmission succeeds when score equals exact configured maximum score")
    void reviewSubmission_Success_BoundaryExactMaxScore() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        AssignmentSubmission submission = new AssignmentSubmission();

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.of(submission));

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.valueOf(20), "Perfect score!");
        service.reviewSubmission(userId, assignmentId, studentProfileId, request);

        assertEquals(BigDecimal.valueOf(20), submission.getScore());
        verify(assignmentSubmissionRepository, times(1)).save(submission);
    }

    @Test
    @DisplayName("reviewSubmission succeeds when score is exactly zero (lower boundary)")
    void reviewSubmission_Success_BoundaryZeroScore() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        AssignmentSubmission submission = new AssignmentSubmission();

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.of(submission));

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.ZERO, "Needs complete rework.");
        service.reviewSubmission(userId, assignmentId, studentProfileId, request);

        assertEquals(BigDecimal.ZERO, submission.getScore());
        verify(assignmentSubmissionRepository, times(1)).save(submission);
    }

    @Test
    @DisplayName("reviewSubmission preserves permitted null score (feedback only)")
    void reviewSubmission_Success_PermittedNullScore() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        AssignmentSubmission submission = new AssignmentSubmission();

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.of(submission));

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(null, "Feedback without grade");
        service.reviewSubmission(userId, assignmentId, studentProfileId, request);

        assertNull(submission.getScore());
        assertEquals("Feedback without grade", submission.getFeedback());
        verify(assignmentSubmissionRepository, times(1)).save(submission);
    }

    @Test
    @DisplayName("reviewSubmission throws IllegalArgumentException when score exceeds configured maximum score")
    void reviewSubmission_ThrowsIllegalArgumentException_WhenScoreExceedsMax() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.valueOf(20.01), "Too high score");

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () ->
                service.reviewSubmission(userId, assignmentId, studentProfileId, request)
        );

        assertTrue(ex.getMessage().contains("Score cannot exceed assignment maximum score of 20"));
        verify(assignmentSubmissionRepository, never()).save(any());
    }

    @Test
    @DisplayName("reviewSubmission throws IllegalArgumentException when score is negative")
    void reviewSubmission_ThrowsIllegalArgumentException_WhenScoreIsNegative() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(BigDecimal.valueOf(20));

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.valueOf(-0.5), "Negative score");

        IllegalArgumentException ex = assertThrows(IllegalArgumentException.class, () ->
                service.reviewSubmission(userId, assignmentId, studentProfileId, request)
        );

        assertTrue(ex.getMessage().contains("Score cannot be negative"));
        verify(assignmentSubmissionRepository, never()).save(any());
    }

    @Test
    @DisplayName("reviewSubmission succeeds when assignment has no maxScore configured")
    void reviewSubmission_Success_WhenAssignmentHasNoMaxScoreConfigured() {
        Long userId = 100L;
        Long assignmentId = 101L;
        Long studentProfileId = 1L;

        Assignment assignment = new Assignment();
        assignment.setId(assignmentId);
        assignment.setCourseOffering(courseOffering);
        assignment.setMaxScore(null); // Unconfigured / null max score

        AssignmentSubmission submission = new AssignmentSubmission();

        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));
        when(assignmentRepository.findWithDetailsById(assignmentId)).thenReturn(Optional.of(assignment));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(50L, teacherProfile.getId())).thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(assignmentId, studentProfileId))
                .thenReturn(Optional.of(submission));

        ReviewSubmissionRequest request = new ReviewSubmissionRequest(BigDecimal.valueOf(100), "Score when max is null");
        service.reviewSubmission(userId, assignmentId, studentProfileId, request);

        assertEquals(BigDecimal.valueOf(100), submission.getScore());
        verify(assignmentSubmissionRepository, times(1)).save(submission);
    }

    @Test
    @DisplayName("getAssignedCourses returns course offerings for authorized teacher")
    void getAssignedCourses_ReturnsCourses_WhenAuthorized() {
        Long userId = 100L;
        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.of(teacherProfile));

        Course course = new Course();
        course.setId(1L);
        course.setCode("CS-301");
        course.setName("Core Java Programming");

        AcademicYear year = new AcademicYear();
        year.setName("2026-2027");

        Semester sem = new Semester();
        sem.setSemesterNumber(5);

        Program prog = new Program();
        prog.setName("BCA");

        AcademicTerm term = new AcademicTerm();
        term.setAcademicYear(year);
        term.setSemester(sem);
        term.setProgram(prog);

        CourseOffering offering = new CourseOffering();
        offering.setId(50L);
        offering.setCourse(course);
        offering.setAcademicTerm(term);

        CourseTeacher ct = new CourseTeacher();
        ct.setId(10L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacherProfile);
        ct.setIsPrimary(true);

        when(courseTeacherRepository.findWithDetailsByTeacherProfileId(teacherProfile.getId()))
                .thenReturn(List.of(ct));
        when(enrollmentRepository.countByCourseOfferingIdAndStatus(50L, "ACTIVE"))
                .thenReturn(25L);

        List<TeacherCourseOfferingResponse> result = service.getAssignedCourses(userId);

        assertNotNull(result);
        assertEquals(1, result.size());
        TeacherCourseOfferingResponse item = result.get(0);
        assertEquals(50L, item.courseOfferingId());
        assertEquals("CS-301", item.courseCode());
        assertEquals("Core Java Programming", item.courseTitle());
        assertEquals("2026-2027 Sem 5", item.termName());
        assertEquals("BCA", item.programName());
        assertEquals(25, item.enrolledCount());
        assertTrue(item.isPrimary());
    }

    @Test
    @DisplayName("getAssignedCourses throws AccessDeniedException when user is not faculty")
    void getAssignedCourses_ThrowsAccessDenied_WhenUserNotTeacher() {
        Long userId = 999L;
        when(teacherProfileRepository.findByUserId(userId)).thenReturn(Optional.empty());

        assertThrows(org.springframework.security.access.AccessDeniedException.class, () ->
                service.getAssignedCourses(userId)
        );
        verify(courseTeacherRepository, never()).findWithDetailsByTeacherProfileId(any());
    }
}
