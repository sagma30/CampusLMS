package com.campuslms.student;

import com.campuslms.dto.assignment.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.service.StudentAssignmentService;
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
import org.springframework.security.access.AccessDeniedException;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.*;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class StudentAssignmentServiceTest {

    @Mock
    private StudentProfileRepository studentProfileRepository;

    @Mock
    private EnrollmentRepository enrollmentRepository;

    @Mock
    private AssignmentRepository assignmentRepository;

    @Mock
    private AssignmentSubmissionRepository assignmentSubmissionRepository;

    @Mock
    private AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository;

    @Mock
    private FileStorageService fileStorageService;

    @InjectMocks
    private StudentAssignmentService service;

    private StudentProfile studentProfile;
    private CourseOffering courseOffering;
    private Assignment assignment;

    @BeforeEach
    void setUp() {
        studentProfile = new StudentProfile();
        studentProfile.setId(10L);
        studentProfile.setStudentId("STU-001");
        studentProfile.setFirstName("Saniya");
        studentProfile.setLastName("Khan");

        Course course = new Course();
        course.setCode("MJ-302");
        course.setName("UI/UX Design");

        courseOffering = new CourseOffering();
        courseOffering.setId(50L);
        courseOffering.setCourse(course);

        assignment = new Assignment();
        assignment.setId(101L);
        assignment.setTitle("Interactive Mobile Wireframes");
        assignment.setCourseOffering(courseOffering);
        assignment.setDeadline(Instant.now().plus(2, ChronoUnit.DAYS));
        assignment.setMaxScore(BigDecimal.valueOf(20));
    }

    @Test
    @DisplayName("getAssignmentsOverview returns active enrolled assignments with computed statuses")
    void getAssignmentsOverview_Success() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findAssignmentsForEnrolledStudent(studentProfile.getId()))
                .thenReturn(List.of(assignment));

        AssignmentSubmission sub = new AssignmentSubmission();
        sub.setId(501L);
        sub.setAssignment(assignment);
        sub.setStudentProfile(studentProfile);
        sub.setSubmittedAt(Instant.now().minus(1, ChronoUnit.HOURS));
        sub.setFileName("wireframes.pdf");
        sub.setFileSizeBytes(1024L);
        sub.setVersion(1L);

        when(assignmentSubmissionRepository.findByStudentProfileId(studentProfile.getId()))
                .thenReturn(List.of(sub));

        List<StudentAssignmentSummaryResponse> list = service.getAssignmentsOverview(userId);

        assertEquals(1, list.size());
        assertEquals("Interactive Mobile Wireframes", list.get(0).title());
        assertEquals("SUBMITTED", list.get(0).status());
        assertFalse(list.get(0).isLate());
        assertTrue(list.get(0).canSubmitOrReplace());
    }

    @Test
    @DisplayName("getAssignmentsForCourseOffering throws AccessDeniedException when student is not enrolled")
    void getAssignmentsForCourseOffering_ThrowsAccessDenied_WhenNotEnrolled() {
        Long userId = 100L;
        Long courseOfferingId = 99L;

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), courseOfferingId, "ACTIVE"))
                .thenReturn(false);

        assertThrows(AccessDeniedException.class, () ->
                service.getAssignmentsForCourseOffering(userId, courseOfferingId)
        );
    }

    @Test
    @DisplayName("getAssignmentDetail returns complete metadata, reference info, and submission history count")
    void getAssignmentDetail_Success() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.empty());
        when(assignmentSubmissionHistoryRepository.findByAssignmentIdAndStudentProfileIdOrderByReplacedAtDesc(101L, studentProfile.getId()))
                .thenReturn(Collections.emptyList());

        StudentAssignmentDetailResponse detail = service.getAssignmentDetail(userId, 101L);

        assertEquals(101L, detail.assignmentId());
        assertEquals("PENDING", detail.status());
        assertEquals(0, detail.historyCount());
        assertTrue(detail.canSubmitOrReplace());
    }

    @Test
    @DisplayName("submitInitialAssignment creates submission and sets version to 1")
    void submitInitialAssignment_Success() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes.pdf", "application/pdf", "%PDF-1.4 test".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.empty());

        StoredFile stored = new StoredFile("assignments/50/submissions/101/10/wireframes.pdf", "wireframes.pdf", 1024L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(stored);
        when(assignmentSubmissionRepository.save(any(AssignmentSubmission.class))).thenAnswer(invocation -> {
            AssignmentSubmission s = invocation.getArgument(0);
            s.setId(601L);
            return s;
        });

        StudentSubmissionResponse response = service.submitInitialAssignment(userId, 101L, file, "Initial submission note");

        assertNotNull(response);
        assertEquals(601L, response.submissionId());
        assertEquals(1L, response.version());
        assertEquals("wireframes.pdf", response.fileName());
        assertEquals("Initial submission note", response.studentNote());
        assertEquals("SUBMITTED", response.status());
    }

    @Test
    @DisplayName("submitInitialAssignment throws IllegalStateException when prior submission already exists")
    void submitInitialAssignment_ThrowsConflict_WhenAlreadySubmitted() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes.pdf", "application/pdf", "%PDF-1.4 test".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);

        AssignmentSubmission existing = new AssignmentSubmission();
        existing.setId(601L);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.of(existing));

        IllegalStateException ex = assertThrows(IllegalStateException.class, () ->
                service.submitInitialAssignment(userId, 101L, file, null)
        );
        assertTrue(ex.getMessage().contains("A submission already exists"));
        verify(fileStorageService, never()).store(any(), any());
    }

    @Test
    @DisplayName("submitInitialAssignment strictly enforces deadline boundary and locks submissions after deadline")
    void submitInitialAssignment_StrictDeadlineBoundary() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes.pdf", "application/pdf", "%PDF-1.4 test".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));

        // Case 1: Deadline expired in the past
        assignment.setDeadline(Instant.now().minus(1, ChronoUnit.HOURS));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);

        IllegalStateException ex1 = assertThrows(IllegalStateException.class, () ->
                service.submitInitialAssignment(userId, 101L, file, null)
        );
        assertTrue(ex1.getMessage().contains("Submissions are locked"));

        // Case 2: Deadline at exact current instant
        assignment.setDeadline(Instant.now().minusMillis(1));
        assertThrows(IllegalStateException.class, () ->
                service.submitInitialAssignment(userId, 101L, file, null)
        );
    }

    @Test
    @DisplayName("submitInitialAssignment cleans up newly stored file on database failure")
    void submitInitialAssignment_CleansUpFileOnDatabaseFailure() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes.pdf", "application/pdf", "%PDF-1.4 test".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.empty());

        StoredFile stored = new StoredFile("assignments/50/submissions/101/10/wireframes.pdf", "wireframes.pdf", 1024L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(stored);
        when(assignmentSubmissionRepository.save(any(AssignmentSubmission.class)))
                .thenThrow(new RuntimeException("Database constraint violation"));

        assertThrows(RuntimeException.class, () ->
                service.submitInitialAssignment(userId, 101L, file, null)
        );

        verify(fileStorageService, times(1)).delete("assignments/50/submissions/101/10/wireframes.pdf");
    }

    @Test
    @DisplayName("replaceAssignmentSubmission archives previous version to history, increments version, and resets grading")
    void replaceAssignmentSubmission_Success_ArchivesHistoryAndResetsGrading() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes_v2.pdf", "application/pdf", "%PDF-1.4 test v2".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);

        AssignmentSubmission existing = new AssignmentSubmission();
        existing.setId(601L);
        existing.setAssignment(assignment);
        existing.setStudentProfile(studentProfile);
        existing.setFilePath("assignments/50/submissions/101/10/wireframes_v1.pdf");
        existing.setFileName("wireframes_v1.pdf");
        existing.setFileSizeBytes(1000L);
        existing.setMimeType("application/pdf");
        existing.setSubmittedAt(Instant.now().minus(1, ChronoUnit.DAYS));
        existing.setVersion(1L);
        existing.setStudentNote("V1 note");
        TeacherProfile teacher = new TeacherProfile();
        teacher.setId(201L);
        teacher.setFirstName("John");
        teacher.setLastName("Doe");

        Instant reviewedAt = Instant.now().minus(12, ChronoUnit.HOURS);
        existing.setReviewedAt(reviewedAt);
        existing.setReviewedByTeacher(teacher);
        existing.setScore(BigDecimal.valueOf(15));
        existing.setFeedback("Initial feedback");

        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.of(existing));

        StoredFile storedNew = new StoredFile("assignments/50/submissions/101/10/wireframes_v2.pdf", "wireframes_v2.pdf", 2000L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(storedNew);
        when(assignmentSubmissionRepository.save(any(AssignmentSubmission.class))).thenAnswer(invocation -> invocation.getArgument(0));

        StudentSubmissionResponse response = service.replaceAssignmentSubmission(userId, 101L, file, "Updated wireframes V2");

        assertNotNull(response);
        assertEquals(2L, response.version());
        assertEquals("wireframes_v2.pdf", response.fileName());
        assertEquals("Updated wireframes V2", response.studentNote());

        // Verify that history record was created and snapshotted previous grading
        verify(assignmentSubmissionHistoryRepository, times(1)).save(argThat(h ->
                h.getAssignmentSubmission().getId().equals(601L) &&
                h.getFileName().equals("wireframes_v1.pdf") &&
                h.getFilePath().equals("assignments/50/submissions/101/10/wireframes_v1.pdf") &&
                h.getStudentNote().equals("V1 note") &&
                BigDecimal.valueOf(15).equals(h.getScore()) &&
                "Initial feedback".equals(h.getFeedback()) &&
                reviewedAt.equals(h.getReviewedAt()) &&
                teacher.equals(h.getReviewedByTeacher())
        ));

        // Verify that evaluation fields were reset on active submission
        assertNull(existing.getReviewedAt());
        assertNull(existing.getReviewedByTeacher());
        assertNull(existing.getScore());
        assertNull(existing.getFeedback());
    }

    @Test
    @DisplayName("replaceAssignmentSubmission with unreviewed submission archives null grading fields and resets active submission")
    void replaceAssignmentSubmission_WhenPreviouslyUngraded_ArchivesWithNullGradingAndResets() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes_v2.pdf", "application/pdf", "%PDF-1.4 test v2".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);

        AssignmentSubmission existing = new AssignmentSubmission();
        existing.setId(602L);
        existing.setAssignment(assignment);
        existing.setStudentProfile(studentProfile);
        existing.setFilePath("assignments/50/submissions/101/10/wireframes_v1.pdf");
        existing.setFileName("wireframes_v1.pdf");
        existing.setFileSizeBytes(1000L);
        existing.setMimeType("application/pdf");
        existing.setSubmittedAt(Instant.now().minus(1, ChronoUnit.DAYS));
        existing.setVersion(1L);
        existing.setStudentNote(null);
        existing.setReviewedAt(null);
        existing.setReviewedByTeacher(null);
        existing.setScore(null);
        existing.setFeedback(null);

        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.of(existing));

        StoredFile storedNew = new StoredFile("assignments/50/submissions/101/10/wireframes_v2.pdf", "wireframes_v2.pdf", 2000L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(storedNew);
        when(assignmentSubmissionRepository.save(any(AssignmentSubmission.class))).thenAnswer(invocation -> invocation.getArgument(0));

        StudentSubmissionResponse response = service.replaceAssignmentSubmission(userId, 101L, file, "Updated note");

        assertNotNull(response);
        assertEquals(2L, response.version());

        verify(assignmentSubmissionHistoryRepository, times(1)).save(argThat(h ->
                h.getAssignmentSubmission().getId().equals(602L) &&
                h.getScore() == null &&
                h.getFeedback() == null &&
                h.getReviewedAt() == null &&
                h.getReviewedByTeacher() == null
        ));

        assertNull(existing.getReviewedAt());
        assertNull(existing.getReviewedByTeacher());
        assertNull(existing.getScore());
        assertNull(existing.getFeedback());
    }

    @Test
    @DisplayName("replaceAssignmentSubmission throws NoSuchElementException when no prior submission exists")
    void replaceAssignmentSubmission_ThrowsNotFound_WhenNoPriorSubmission() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes_v2.pdf", "application/pdf", "%PDF-1.4 test v2".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.empty());

        NoSuchElementException ex = assertThrows(NoSuchElementException.class, () ->
                service.replaceAssignmentSubmission(userId, 101L, file, null)
        );
        assertTrue(ex.getMessage().contains("No active submission found to replace"));
        verify(fileStorageService, never()).store(any(), any());
    }

    @Test
    @DisplayName("replaceAssignmentSubmission deletes ONLY new file on database rollback, preserving existing file")
    void replaceAssignmentSubmission_DeletesOnlyNewFileOnRollback() {
        Long userId = 100L;
        MockMultipartFile file = new MockMultipartFile("file", "wireframes_v2.pdf", "application/pdf", "%PDF-1.4 test v2".getBytes());

        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);

        AssignmentSubmission existing = new AssignmentSubmission();
        existing.setId(601L);
        existing.setAssignment(assignment);
        existing.setStudentProfile(studentProfile);
        existing.setFilePath("assignments/50/submissions/101/10/wireframes_v1.pdf");
        existing.setFileName("wireframes_v1.pdf");
        existing.setFileSizeBytes(1000L);
        existing.setMimeType("application/pdf");
        existing.setSubmittedAt(Instant.now().minus(1, ChronoUnit.DAYS));
        existing.setVersion(1L);

        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.of(existing));

        StoredFile storedNew = new StoredFile("assignments/50/submissions/101/10/wireframes_v2.pdf", "wireframes_v2.pdf", 2000L, "application/pdf");
        when(fileStorageService.store(eq(file), anyString())).thenReturn(storedNew);
        when(assignmentSubmissionHistoryRepository.save(any(AssignmentSubmissionHistory.class)))
                .thenThrow(new RuntimeException("Database error during history archival"));

        assertThrows(RuntimeException.class, () ->
                service.replaceAssignmentSubmission(userId, 101L, file, null)
        );

        // Verify only new file is cleaned up
        verify(fileStorageService, times(1)).delete("assignments/50/submissions/101/10/wireframes_v2.pdf");
        // Verify historical/previous file was NOT deleted
        verify(fileStorageService, never()).delete("assignments/50/submissions/101/10/wireframes_v1.pdf");
    }

    @Test
    @DisplayName("loadSubmissionFileResource only loads the authenticated student's own submission")
    void loadSubmissionFileResource_OwnershipEnforced() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionRepository.findByAssignmentIdAndStudentProfileId(101L, studentProfile.getId()))
                .thenReturn(Optional.empty());

        assertThrows(NoSuchElementException.class, () ->
                service.loadSubmissionFileResource(userId, 101L)
        );
    }

    @Test
    @DisplayName("loadSubmissionFileResource throws AccessDeniedException when student is not enrolled")
    void loadSubmissionFileResource_ThrowsAccessDenied_WhenNotEnrolled() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(false);

        assertThrows(AccessDeniedException.class, () ->
                service.loadSubmissionFileResource(userId, 101L)
        );
        verify(assignmentSubmissionRepository, never()).findByAssignmentIdAndStudentProfileId(any(), any());
    }

    @Test
    @DisplayName("loadHistoricalSubmissionFileResource strictly isolates historical downloads to owning student")
    void loadHistoricalSubmissionFileResource_OwnershipEnforced() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(true);
        when(assignmentSubmissionHistoryRepository.findByIdAndAssignmentIdAndStudentProfileId(999L, 101L, studentProfile.getId()))
                .thenReturn(Optional.empty());

        assertThrows(NoSuchElementException.class, () ->
                service.loadHistoricalSubmissionFileResource(userId, 101L, 999L)
        );
    }

    @Test
    @DisplayName("loadHistoricalSubmissionFileResource throws AccessDeniedException when student is not enrolled")
    void loadHistoricalSubmissionFileResource_ThrowsAccessDenied_WhenNotEnrolled() {
        Long userId = 100L;
        when(studentProfileRepository.findByUserId(userId)).thenReturn(Optional.of(studentProfile));
        when(assignmentRepository.findWithDetailsById(101L)).thenReturn(Optional.of(assignment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile.getId(), 50L, "ACTIVE"))
                .thenReturn(false);

        assertThrows(AccessDeniedException.class, () ->
                service.loadHistoricalSubmissionFileResource(userId, 101L, 1L)
        );
        verify(assignmentSubmissionHistoryRepository, never()).findByIdAndAssignmentIdAndStudentProfileId(any(), any(), any());
    }
}
