package com.campuslms.teacher;

import com.campuslms.controller.TeacherAssignmentController;
import com.campuslms.dto.assignment.*;
import com.campuslms.dto.teacher.TeacherCourseOfferingResponse;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.security.JwtService;
import com.campuslms.service.TeacherAssignmentService;
import com.campuslms.storage.FileStorageService;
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
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.NoSuchElementException;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class TeacherAssignmentControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private TeacherAssignmentService teacherAssignmentService;

    // Mock beans required by security and context initialization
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

    private String teacherToken;
    private String studentToken;

    @BeforeEach
    void setUp() {
        Role teacherRole = new Role("TEACHER", "Teacher", "Faculty Member");
        User teacherUser = new User();
        teacherUser.setId(20L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        Role studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        User studentUser = new User();
        studentUser.setId(30L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        teacherToken = jwtService.generateToken(teacherUser, "TCH-2026-001");
        studentToken = jwtService.generateToken(studentUser, "STU-2026-001");
    }

    @Test
    @DisplayName("GET /api/teacher/courses/{offeringId}/assignments returns 200 with summary metrics")
    void getAssignmentsOverview_Success() throws Exception {
        TeacherAssignmentSummaryResponse summary = new TeacherAssignmentSummaryResponse(
                101L,
                50L,
                "MJ-302",
                "UI/UX Design",
                4,
                "Interaction Design",
                "Interactive Mobile Wireframes",
                "Design interactive wireframes",
                Instant.now().plus(2, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                "ACTIVE",
                45,
                32,
                13,
                71,
                true,
                "Brief_Wireframing_Spec.pdf"
        );

        when(teacherAssignmentService.getAssignmentsOverview(eq(20L), eq(50L)))
                .thenReturn(List.of(summary));

        mockMvc.perform(get("/api/teacher/courses/50/assignments")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].id").value(101))
                .andExpect(jsonPath("$[0].title").value("Interactive Mobile Wireframes"))
                .andExpect(jsonPath("$[0].enrolledCount").value(45))
                .andExpect(jsonPath("$[0].submittedCount").value(32))
                .andExpect(jsonPath("$[0].pendingCount").value(13))
                .andExpect(jsonPath("$[0].completionPercentage").value(71))
                .andExpect(jsonPath("$[0].status").value("ACTIVE"));
    }

    @Test
    @DisplayName("GET /api/teacher/courses/{offeringId}/assignments rejects unassigned teacher with 403 Forbidden")
    void getAssignmentsOverview_ForbiddenForUnassignedTeacher() throws Exception {
        when(teacherAssignmentService.getAssignmentsOverview(eq(20L), eq(99L)))
                .thenThrow(new AccessDeniedException("Access denied: You are not an assigned instructor for this course offering."));

        mockMvc.perform(get("/api/teacher/courses/99/assignments")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /api/teacher/courses/{offeringId}/assignments rejects student token with 403 Forbidden")
    void getAssignmentsOverview_ForbiddenForStudent() throws Exception {
        mockMvc.perform(get("/api/teacher/courses/50/assignments")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("POST /api/teacher/courses/{offeringId}/assignments creates assignment and returns 201 Created")
    void createAssignment_Success() throws Exception {
        CreateAssignmentRequest request = new CreateAssignmentRequest(
                "Interactive Mobile Wireframes",
                "Create five wireframe artboards",
                Instant.now().plus(2, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                10L
        );

        TeacherAssignmentDetailResponse detail = new TeacherAssignmentDetailResponse(
                201L,
                50L,
                "MJ-302",
                "UI/UX Design",
                "Fall Term 2026",
                "BCA",
                "Semester V",
                4,
                "Interaction Design",
                "Interactive Mobile Wireframes",
                "Create five wireframe artboards",
                request.deadline(),
                BigDecimal.valueOf(20),
                null,
                null,
                null,
                45,
                0,
                45,
                0,
                0,
                "ACTIVE"
        );

        when(teacherAssignmentService.createAssignment(eq(20L), eq(50L), any(CreateAssignmentRequest.class), any()))
                .thenReturn(detail);

        mockMvc.perform(post("/api/teacher/courses/50/assignments")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(201))
                .andExpect(jsonPath("$.title").value("Interactive Mobile Wireframes"))
                .andExpect(jsonPath("$.enrolledCount").value(45))
                .andExpect(jsonPath("$.submittedCount").value(0))
                .andExpect(jsonPath("$.pendingCount").value(45));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId} returns 200 with complete assignment details")
    void getAssignmentDetails_Success() throws Exception {
        TeacherAssignmentDetailResponse detail = new TeacherAssignmentDetailResponse(
                101L,
                50L,
                "MJ-302",
                "UI/UX Design",
                "Fall Term 2026",
                "BCA",
                "Semester V",
                4,
                "Interaction Design",
                "Interactive Mobile Wireframes",
                "Assignment scope instructions",
                Instant.now().plus(1, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                "Brief_Wireframing_Spec.pdf",
                1258291L,
                "application/pdf",
                45,
                32,
                13,
                71,
                15,
                "ACTIVE"
        );

        when(teacherAssignmentService.getAssignmentDetails(eq(20L), eq(101L)))
                .thenReturn(detail);

        mockMvc.perform(get("/api/teacher/assignments/101")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(101))
                .andExpect(jsonPath("$.referenceFileName").value("Brief_Wireframing_Spec.pdf"))
                .andExpect(jsonPath("$.submittedCount").value(32))
                .andExpect(jsonPath("$.pendingCount").value(13))
                .andExpect(jsonPath("$.completionPercentage").value(71));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId}/submissions returns student roster with status badges")
    void getStudentSubmissions_Success() throws Exception {
        StudentSubmissionRosterItemResponse student1 = new StudentSubmissionRosterItemResponse(
                1L,
                "STU-001",
                "Aarav",
                "Patil",
                "Aarav Patil",
                "BCA-24-001",
                501L,
                "SUBMITTED",
                Instant.now().minus(10, ChronoUnit.MINUTES),
                false,
                "wireframes.pdf",
                4800000L,
                "application/pdf",
                1L,
                true,
                BigDecimal.valueOf(18)
        );

        StudentSubmissionRosterItemResponse student2 = new StudentSubmissionRosterItemResponse(
                2L,
                "STU-002",
                "Rohan",
                "Kulkarni",
                "Rohan Kulkarni",
                "BCA-24-004",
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
        );

        when(teacherAssignmentService.getStudentSubmissions(eq(20L), eq(101L)))
                .thenReturn(List.of(student1, student2));

        mockMvc.perform(get("/api/teacher/assignments/101/submissions")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].fullName").value("Aarav Patil"))
                .andExpect(jsonPath("$[0].submissionStatus").value("SUBMITTED"))
                .andExpect(jsonPath("$[0].fileName").value("wireframes.pdf"))
                .andExpect(jsonPath("$[1].fullName").value("Rohan Kulkarni"))
                .andExpect(jsonPath("$[1].submissionStatus").value("PENDING"));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId}/status-breakdown returns review progress and on-time rate")
    void getStatusBreakdown_Success() throws Exception {
        AssignmentStatusBreakdownResponse breakdown = new AssignmentStatusBreakdownResponse(
                101L,
                "Interactive Mobile Wireframes",
                "MJ-302",
                "UI/UX Design",
                "BCA · Semester V",
                45,
                32,
                13,
                32,
                71,
                94,
                Instant.now().minus(1, ChronoUnit.DAYS),
                Instant.now().plus(1, ChronoUnit.DAYS),
                List.of()
        );

        when(teacherAssignmentService.getStatusBreakdown(eq(20L), eq(101L)))
                .thenReturn(breakdown);

        mockMvc.perform(get("/api/teacher/assignments/101/status-breakdown")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalEnrolled").value(45))
                .andExpect(jsonPath("$.submittedCount").value(32))
                .andExpect(jsonPath("$.pendingCount").value(13))
                .andExpect(jsonPath("$.submissionPercentage").value(71))
                .andExpect(jsonPath("$.onTimeRatePercentage").value(94));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId}/submissions/{studentId} returns student note and deliverable")
    void getStudentSubmissionDetail_Success() throws Exception {
        TeacherStudentSubmissionDetailResponse detail = new TeacherStudentSubmissionDetailResponse(
                501L,
                101L,
                "Interactive Mobile Wireframes",
                "MJ-302",
                "UI/UX Design",
                4,
                "Interaction Design",
                1L,
                "STU-001",
                "Aarav Patil",
                "BCA-24-001",
                "BCA · Semester V",
                Instant.now().minus(1, ChronoUnit.HOURS),
                Instant.now().plus(1, ChronoUnit.DAYS),
                false,
                "Added 5 wireframe artboards covering login and checkout.",
                "wireframes.pdf",
                4800000L,
                "application/pdf",
                1L,
                null,
                null,
                BigDecimal.valueOf(20),
                null,
                2L
        );

        when(teacherAssignmentService.getStudentSubmissionDetail(eq(20L), eq(101L), eq(1L)))
                .thenReturn(detail);

        mockMvc.perform(get("/api/teacher/assignments/101/submissions/1")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.fullName").value("Aarav Patil"))
                .andExpect(jsonPath("$.studentNote").value("Added 5 wireframe artboards covering login and checkout."))
                .andExpect(jsonPath("$.fileName").value("wireframes.pdf"))
                .andExpect(jsonPath("$.nextStudentProfileId").value(2));
    }

    @Test
    @DisplayName("PUT /api/teacher/assignments/{assignmentId}/submissions/{studentId}/review updates score and feedback")
    void reviewSubmission_Success() throws Exception {
        ReviewSubmissionRequest request = new ReviewSubmissionRequest(
                BigDecimal.valueOf(18.5),
                "Excellent layout and clean hierarchy."
        );

        doNothing().when(teacherAssignmentService).reviewSubmission(
                eq(20L), eq(101L), eq(1L), any(ReviewSubmissionRequest.class)
        );

        mockMvc.perform(put("/api/teacher/assignments/101/submissions/1/review")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNoContent());
    }

    @Test
    @DisplayName("PUT /api/teacher/assignments/{assignmentId}/submissions/{studentId}/review returns 400 when score exceeds max")
    void reviewSubmission_FailsWith400_WhenScoreExceedsMax() throws Exception {
        ReviewSubmissionRequest request = new ReviewSubmissionRequest(
                BigDecimal.valueOf(25),
                "Score higher than max"
        );

        doThrow(new IllegalArgumentException("Score cannot exceed assignment maximum score of 20. Provided: 25"))
                .when(teacherAssignmentService).reviewSubmission(
                        eq(20L), eq(101L), eq(1L), any(ReviewSubmissionRequest.class)
                );

        mockMvc.perform(put("/api/teacher/assignments/101/submissions/1/review")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value("Score cannot exceed assignment maximum score of 20. Provided: 25"));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId}/reference-file downloads specification resource")
    void downloadReferenceFile_Success() throws Exception {
        ByteArrayResource resource = new ByteArrayResource("PDF Content Dummy".getBytes()) {
            @Override
            public String getFilename() {
                return "Brief_Wireframing_Spec.pdf";
            }
        };

        when(teacherAssignmentService.loadReferenceFileResource(eq(20L), eq(101L)))
                .thenReturn(resource);

        mockMvc.perform(get("/api/teacher/assignments/101/reference-file")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(header().string("Content-Disposition", "attachment; filename=\"Brief_Wireframing_Spec.pdf\""))
                .andExpect(content().string("PDF Content Dummy"));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId} returns 404 Not Found when assignment does not exist")
    void getAssignmentDetails_NotFound_WhenAssignmentDoesNotExist() throws Exception {
        when(teacherAssignmentService.getAssignmentDetails(eq(20L), eq(999L)))
                .thenThrow(new NoSuchElementException("Assignment not found: 999"));

        mockMvc.perform(get("/api/teacher/assignments/999")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Assignment not found: 999"));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/{assignmentId}/submissions/{studentId} returns 404 Not Found when submission does not exist")
    void getStudentSubmissionDetail_NotFound_WhenSubmissionDoesNotExist() throws Exception {
        when(teacherAssignmentService.getStudentSubmissionDetail(eq(20L), eq(101L), eq(888L)))
                .thenThrow(new NoSuchElementException("Submission not found for student 888"));

        mockMvc.perform(get("/api/teacher/assignments/101/submissions/888")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Submission not found for student 888"));
    }

    @Test
    @DisplayName("GET /api/teacher/assignments/submissions/{submissionId}/file returns 404 Not Found when submission does not exist")
    void downloadSubmissionFile_NotFound_WhenSubmissionDoesNotExist() throws Exception {
        when(teacherAssignmentService.loadSubmissionFileResource(eq(20L), eq(777L)))
                .thenThrow(new NoSuchElementException("Submission not found: 777"));

        mockMvc.perform(get("/api/teacher/assignments/submissions/777/file")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Submission not found: 777"));
    }

    @Test
    @DisplayName("GET /api/teacher/courses returns 200 OK with teacher's assigned course offerings")
    void getAssignedCourses_Success() throws Exception {
        TeacherCourseOfferingResponse offering = new TeacherCourseOfferingResponse(
                50L,
                "CS-301",
                "Core Java Programming",
                "2026-2027 Sem 5",
                "BCA",
                45,
                true
        );

        when(teacherAssignmentService.getAssignedCourses(eq(20L)))
                .thenReturn(List.of(offering));

        mockMvc.perform(get("/api/teacher/courses")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].courseOfferingId").value(50))
                .andExpect(jsonPath("$[0].courseCode").value("CS-301"))
                .andExpect(jsonPath("$[0].courseTitle").value("Core Java Programming"))
                .andExpect(jsonPath("$[0].termName").value("2026-2027 Sem 5"))
                .andExpect(jsonPath("$[0].programName").value("BCA"))
                .andExpect(jsonPath("$[0].enrolledCount").value(45))
                .andExpect(jsonPath("$[0].isPrimary").value(true));
    }

    @Test
    @DisplayName("GET /api/teacher/courses rejects student with 403 Forbidden")
    void getAssignedCourses_ForbiddenForStudent() throws Exception {
        mockMvc.perform(get("/api/teacher/courses")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("POST /api/teacher/courses/{offeringId}/assignments with multipart reference file succeeds")
    void createAssignmentMultipart_Success() throws Exception {
        CreateAssignmentRequest request = new CreateAssignmentRequest(
                "Interactive Mobile Wireframes",
                "Assignment instructions",
                Instant.now().plus(7, ChronoUnit.DAYS),
                BigDecimal.valueOf(20),
                4L
        );

        TeacherAssignmentDetailResponse detail = new TeacherAssignmentDetailResponse(
                202L, 50L, "CS-301", "Core Java Programming", "Fall 2026", "BCA", "Sem 5",
                4, "Unit 4", "Interactive Mobile Wireframes", "Assignment instructions",
                Instant.now().plus(7, ChronoUnit.DAYS), BigDecimal.valueOf(20),
                "Spec.pdf", 1024L, "application/pdf", 45, 0, 45, 0, 0, "ACTIVE"
        );

        when(teacherAssignmentService.createAssignment(eq(20L), eq(50L), any(CreateAssignmentRequest.class), any()))
                .thenReturn(detail);

        org.springframework.mock.web.MockMultipartFile requestPart = new org.springframework.mock.web.MockMultipartFile(
                "request", "", "application/json", objectMapper.writeValueAsBytes(request)
        );
        org.springframework.mock.web.MockMultipartFile filePart = new org.springframework.mock.web.MockMultipartFile(
                "referenceFile", "Spec.pdf", "application/pdf", "%PDF-1.4 sample content".getBytes()
        );

        mockMvc.perform(multipart("/api/teacher/courses/50/assignments")
                        .file(requestPart)
                        .file(filePart)
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(202))
                .andExpect(jsonPath("$.referenceFileName").value("Spec.pdf"));
    }

    @Test
    @DisplayName("POST /api/teacher/courses/{offeringId}/assignments handles MaxUploadSizeExceededException cleanly")
    void createAssignmentMultipart_MaxUploadSizeExceeded() throws Exception {
        CreateAssignmentRequest request = new CreateAssignmentRequest(
                "Oversized Assignment", "Testing max upload size", Instant.now().plus(7, ChronoUnit.DAYS),
                BigDecimal.valueOf(20), 4L
        );
        org.springframework.mock.web.MockMultipartFile requestPart = new org.springframework.mock.web.MockMultipartFile(
                "request", "", "application/json", objectMapper.writeValueAsBytes(request)
        );
        org.springframework.mock.web.MockMultipartFile filePart = new org.springframework.mock.web.MockMultipartFile(
                "referenceFile", "Huge.pdf", "application/pdf", new byte[10]
        );

        when(teacherAssignmentService.createAssignment(any(), any(), any(), any()))
                .thenThrow(new org.springframework.web.multipart.MaxUploadSizeExceededException(25 * 1024 * 1024));

        mockMvc.perform(multipart("/api/teacher/courses/50/assignments")
                        .file(requestPart)
                        .file(filePart)
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value("Uploaded file exceeds the maximum permitted limit of 20 MB."));
    }
}
