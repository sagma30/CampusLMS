package com.campuslms.student;

import com.campuslms.dto.assignment.*;
import com.campuslms.entity.Role;
import com.campuslms.entity.User;
import com.campuslms.repository.*;
import com.campuslms.security.JwtService;
import com.campuslms.service.StudentAssignmentService;
import com.campuslms.storage.StorageException;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.NoSuchElementException;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class StudentAssignmentControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private StudentAssignmentService studentAssignmentService;

    // Required mock beans for context initialization
    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private LoginIdentifierRepository loginIdentifierRepository;

    @MockBean
    private com.campuslms.service.TeacherAttendanceService teacherAttendanceService;

    @MockBean
    private com.campuslms.service.StudentAttendanceService studentAttendanceService;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    @MockBean
    private com.campuslms.service.AdminTeacherService adminTeacherService;

    @MockBean
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.OfficialCurriculumDataService officialCurriculumDataService;

    @MockBean
    private com.campuslms.service.TeacherProfileService teacherProfileService;

    @MockBean
    private com.campuslms.service.StudentCourseService studentCourseService;

    @MockBean
    private com.campuslms.service.TeacherAssignmentService teacherAssignmentService;

    private String studentToken;
    private String studentBToken;
    private String teacherToken;

    @BeforeEach
    void setUp() {
        Role studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        User studentUser = new User();
        studentUser.setId(30L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        User studentB = new User();
        studentB.setId(31L);
        studentB.setEmail("studentB@campus.edu");
        studentB.setRole(studentRole);
        studentB.setIsActive(true);

        Role teacherRole = new Role("TEACHER", "Teacher", "Faculty Member");
        User teacherUser = new User();
        teacherUser.setId(20L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        studentToken = jwtService.generateToken(studentUser, "STU-2026-001");
        studentBToken = jwtService.generateToken(studentB, "STU-2026-002");
        teacherToken = jwtService.generateToken(teacherUser, "TCH-2026-001");
    }

    @Test
    @DisplayName("GET /api/student/assignments returns 200 with list of enrolled assignments")
    void getAssignmentsOverview_Success() throws Exception {
        StudentAssignmentSummaryResponse summary = new StudentAssignmentSummaryResponse(
                101L,
                50L,
                "MJ-302",
                "UI/UX Design",
                3,
                "Interaction Design",
                "Interactive Mobile Wireframes",
                "Design 5 wireframe screens",
                Instant.now().plus(2, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                "Mrs. Shubhangi Phade",
                true,
                "Spec.pdf",
                "PENDING",
                false,
                null,
                null,
                null,
                null,
                null,
                null,
                true
        );

        when(studentAssignmentService.getAssignmentsOverview(eq(30L)))
                .thenReturn(List.of(summary));

        mockMvc.perform(get("/api/student/assignments")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].assignmentId").value(101))
                .andExpect(jsonPath("$[0].courseCode").value("MJ-302"))
                .andExpect(jsonPath("$[0].status").value("PENDING"))
                .andExpect(jsonPath("$[0].canSubmitOrReplace").value(true));
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId}/assignments rejects unenrolled student with 403 Forbidden")
    void getCourseAssignments_ForbiddenWhenUnenrolled() throws Exception {
        when(studentAssignmentService.getAssignmentsForCourseOffering(eq(30L), eq(99L)))
                .thenThrow(new AccessDeniedException("Access denied: You are not enrolled in this course offering."));

        mockMvc.perform(get("/api/student/courses/99/assignments")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"))
                .andExpect(jsonPath("$.message").value("Access denied: You are not enrolled in this course offering."));
    }

    @Test
    @DisplayName("GET /api/student/assignments rejects teacher token with 403 Forbidden")
    void getAssignmentsOverview_ForbiddenForTeacher() throws Exception {
        mockMvc.perform(get("/api/student/assignments")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id} returns 200 with assignment details")
    void getAssignmentDetail_Success() throws Exception {
        StudentAssignmentDetailResponse detail = new StudentAssignmentDetailResponse(
                101L,
                50L,
                "MJ-302",
                "UI/UX Design",
                "Fall Term 2026",
                "BCA",
                "Semester V",
                3,
                "Interaction Design",
                "Interactive Mobile Wireframes",
                "Detailed instructions",
                Instant.now().plus(2, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                "Mrs. Shubhangi Phade",
                true,
                "Spec.pdf",
                1024L,
                "application/pdf",
                "PENDING",
                false,
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                null,
                0,
                true
        );

        when(studentAssignmentService.getAssignmentDetail(eq(30L), eq(101L)))
                .thenReturn(detail);

        mockMvc.perform(get("/api/student/assignments/101")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.assignmentId").value(101))
                .andExpect(jsonPath("$.title").value("Interactive Mobile Wireframes"))
                .andExpect(jsonPath("$.historyCount").value(0))
                .andExpect(jsonPath("$.canSubmitOrReplace").value(true));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id} returns 404 Not Found when assignment does not exist")
    void getAssignmentDetail_NotFound() throws Exception {
        when(studentAssignmentService.getAssignmentDetail(eq(30L), eq(999L)))
                .thenThrow(new NoSuchElementException("Assignment not found: 999"));

        mockMvc.perform(get("/api/student/assignments/999")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Assignment not found: 999"));
    }

    @Test
    @DisplayName("POST /api/student/assignments/{id}/submissions creates initial submission and returns 201 Created")
    void submitInitialAssignment_Success() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "my_wireframes.pdf", "application/pdf", "%PDF-1.4 spec".getBytes()
        );

        StudentSubmissionResponse response = new StudentSubmissionResponse(
                501L,
                101L,
                "my_wireframes.pdf",
                1024L,
                "application/pdf",
                Instant.now(),
                1L,
                "Here is my work",
                false,
                "SUBMITTED"
        );

        when(studentAssignmentService.submitInitialAssignment(eq(30L), eq(101L), any(), eq("Here is my work")))
                .thenReturn(response);

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .param("studentNote", "Here is my work")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.submissionId").value(501))
                .andExpect(jsonPath("$.version").value(1))
                .andExpect(jsonPath("$.status").value("SUBMITTED"));
    }

    @Test
    @DisplayName("POST /api/student/assignments/{id}/submissions returns 409 Conflict if submission already exists")
    void submitInitialAssignment_ConflictWhenAlreadySubmitted() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "my_wireframes.pdf", "application/pdf", "%PDF-1.4 spec".getBytes()
        );

        when(studentAssignmentService.submitInitialAssignment(eq(30L), eq(101L), any(), any()))
                .thenThrow(new IllegalStateException("A submission already exists for this assignment. Use the replacement endpoint (PUT) to replace your submission before the deadline."));

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Conflict"))
                .andExpect(jsonPath("$.message").value("A submission already exists for this assignment. Use the replacement endpoint (PUT) to replace your submission before the deadline."));
    }

    @Test
    @DisplayName("POST /api/student/assignments/{id}/submissions returns 409 Conflict if deadline has passed")
    void submitInitialAssignment_ConflictWhenPastDeadline() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "my_wireframes.pdf", "application/pdf", "%PDF-1.4 spec".getBytes()
        );

        when(studentAssignmentService.submitInitialAssignment(eq(30L), eq(101L), any(), any()))
                .thenThrow(new IllegalStateException("Submissions are locked because the deadline has passed: 2026-10-18T10:00:00Z"));

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Conflict"))
                .andExpect(jsonPath("$.message").value("Submissions are locked because the deadline has passed: 2026-10-18T10:00:00Z"));
    }

    @Test
    @DisplayName("PUT /api/student/assignments/{id}/submissions replaces submission and returns 200 OK")
    void replaceAssignmentSubmission_Success() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "my_wireframes_v2.pdf", "application/pdf", "%PDF-1.4 spec v2".getBytes()
        );

        StudentSubmissionResponse response = new StudentSubmissionResponse(
                501L,
                101L,
                "my_wireframes_v2.pdf",
                2048L,
                "application/pdf",
                Instant.now(),
                2L,
                "Updated deliverable",
                false,
                "SUBMITTED"
        );

        when(studentAssignmentService.replaceAssignmentSubmission(eq(30L), eq(101L), any(), eq("Updated deliverable")))
                .thenReturn(response);

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .param("studentNote", "Updated deliverable")
                        .with(request -> { request.setMethod("PUT"); return request; })
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.version").value(2))
                .andExpect(jsonPath("$.fileName").value("my_wireframes_v2.pdf"));
    }

    @Test
    @DisplayName("PUT /api/student/assignments/{id}/submissions returns 404 Not Found if no active submission exists")
    void replaceAssignmentSubmission_NotFoundWhenNoPriorSubmission() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "my_wireframes_v2.pdf", "application/pdf", "%PDF-1.4 spec v2".getBytes()
        );

        when(studentAssignmentService.replaceAssignmentSubmission(eq(30L), eq(101L), any(), any()))
                .thenThrow(new NoSuchElementException("No active submission found to replace for this assignment. Use initial submission (POST)."));

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .with(request -> { request.setMethod("PUT"); return request; })
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("No active submission found to replace for this assignment. Use initial submission (POST)."));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/submission/file downloads student's own submission file")
    void downloadSubmissionFile_Success() throws Exception {
        ByteArrayResource resource = new ByteArrayResource("Student PDF Content".getBytes()) {
            @Override
            public String getFilename() {
                return "my_wireframes.pdf";
            }
        };

        when(studentAssignmentService.loadSubmissionFileResource(eq(30L), eq(101L)))
                .thenReturn(resource);

        mockMvc.perform(get("/api/student/assignments/101/submission/file")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", "attachment; filename=\"my_wireframes.pdf\""))
                .andExpect(content().string("Student PDF Content"));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/reference-file downloads teacher's specification file")
    void downloadReferenceFile_Success() throws Exception {
        ByteArrayResource resource = new ByteArrayResource("Teacher Spec PDF Content".getBytes()) {
            @Override
            public String getFilename() {
                return "Assignment_Spec.pdf";
            }
        };

        when(studentAssignmentService.loadReferenceFileResource(eq(30L), eq(101L)))
                .thenReturn(resource);

        mockMvc.perform(get("/api/student/assignments/101/reference-file")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", "attachment; filename=\"Assignment_Spec.pdf\""))
                .andExpect(content().string("Teacher Spec PDF Content"));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/submission/history returns version history array")
    void getSubmissionHistory_Success() throws Exception {
        StudentSubmissionHistoryResponse h1 = new StudentSubmissionHistoryResponse(
                1L,
                501L,
                101L,
                "wireframes_v1.pdf",
                1000L,
                "application/pdf",
                Instant.now().minus(2, ChronoUnit.DAYS),
                Instant.now().minus(1, ChronoUnit.DAYS),
                "Version 1 note"
        );

        when(studentAssignmentService.getSubmissionHistory(eq(30L), eq(101L)))
                .thenReturn(List.of(h1));

        mockMvc.perform(get("/api/student/assignments/101/submission/history")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].historyId").value(1))
                .andExpect(jsonPath("$[0].fileName").value("wireframes_v1.pdf"))
                .andExpect(jsonPath("$[0].studentNote").value("Version 1 note"));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/submission/history/{historyId}/file downloads archived historical file")
    void downloadHistoricalSubmissionFile_Success() throws Exception {
        ByteArrayResource resource = new ByteArrayResource("Historical V1 PDF Content".getBytes()) {
            @Override
            public String getFilename() {
                return "wireframes_v1.pdf";
            }
        };

        when(studentAssignmentService.loadHistoricalSubmissionFileResource(eq(30L), eq(101L), eq(1L)))
                .thenReturn(resource);

        mockMvc.perform(get("/api/student/assignments/101/submission/history/1/file")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", "attachment; filename=\"wireframes_v1.pdf\""))
                .andExpect(content().string("Historical V1 PDF Content"));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/submission/file returns 404 when Student B attempts to download Student A's submission")
    void downloadSubmissionFile_NotFoundForUnauthorizedStudent() throws Exception {
        when(studentAssignmentService.loadSubmissionFileResource(eq(31L), eq(101L)))
                .thenThrow(new NoSuchElementException("Submission not found for this assignment: 101"));

        mockMvc.perform(get("/api/student/assignments/101/submission/file")
                        .header("Authorization", "Bearer " + studentBToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Submission not found for this assignment: 101"));
    }

    @Test
    @DisplayName("GET /api/student/assignments/{id}/submission/history/{historyId}/file returns 404 when Student B attempts to download Student A's historical submission")
    void downloadHistoricalSubmissionFile_NotFoundForUnauthorizedStudent() throws Exception {
        when(studentAssignmentService.loadHistoricalSubmissionFileResource(eq(31L), eq(101L), eq(1L)))
                .thenThrow(new NoSuchElementException("Historical submission not found: 1"));

        mockMvc.perform(get("/api/student/assignments/101/submission/history/1/file")
                        .header("Authorization", "Bearer " + studentBToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Historical submission not found: 1"));
    }

    @Test
    @DisplayName("POST /api/student/assignments/{id}/submissions returns 400 Bad Request when an executable is disguised as a PDF")
    void submitInitialAssignment_BadRequestWhenExecutableDisguisedAsPdf() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "disguised_malware.pdf", "application/pdf", "MZ executable binary".getBytes()
        );

        when(studentAssignmentService.submitInitialAssignment(eq(30L), eq(101L), any(), any()))
                .thenThrow(new StorageException("File content does not match PDF signature (%PDF). Rejected disguised file: disguised_malware.pdf"));

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value("File content does not match PDF signature (%PDF). Rejected disguised file: disguised_malware.pdf"));
    }

    @Test
    @DisplayName("POST /api/student/assignments/{id}/submissions handles MaxUploadSizeExceededException cleanly")
    void submitInitialAssignment_MaxUploadSizeExceeded() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file", "large_video.pdf", "application/pdf", new byte[10]
        );

        when(studentAssignmentService.submitInitialAssignment(eq(30L), eq(101L), any(), any()))
                .thenThrow(new org.springframework.web.multipart.MaxUploadSizeExceededException(25 * 1024 * 1024));

        mockMvc.perform(multipart("/api/student/assignments/101/submissions")
                        .file(file)
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value("Uploaded file exceeds the maximum permitted limit of 20 MB."));
    }
}
