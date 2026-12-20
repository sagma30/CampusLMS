package com.campuslms.attendance;

import com.campuslms.dto.attendance.AttendanceItem;
import com.campuslms.dto.attendance.GrantAttendanceExtensionRequest;
import com.campuslms.dto.attendance.RecordAttendanceRequest;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.security.JwtService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AttendanceDeadlineExtensionControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private RoleRepository roleRepository;

    @MockBean
    private LoginIdentifierRepository loginIdentifierRepository;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private CourseOfferingRepository courseOfferingRepository;

    @MockBean
    private CourseTeacherRepository courseTeacherRepository;

    @MockBean
    private EnrollmentRepository enrollmentRepository;

    @MockBean
    private LectureSessionRepository lectureSessionRepository;

    @MockBean
    private AttendanceRecordRepository attendanceRecordRepository;

    @MockBean
    private AttendanceAuditLogRepository attendanceAuditLogRepository;

    @MockBean
    private AttendanceDeadlineExtensionRepository extensionRepository;

    @MockBean
    private ProgramRepository programRepository;

    @MockBean
    private AcademicYearRepository academicYearRepository;

    @MockBean
    private SemesterRepository semesterRepository;

    @MockBean
    private AcademicTermRepository academicTermRepository;

    @MockBean
    private com.campuslms.service.AdminTeacherService adminTeacherService;

    @MockBean
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    private User adminUser;
    private User teacherUser;
    private User unassignedTeacherUser;
    private User studentUser;
    private String adminToken;
    private String teacherToken;
    private String unassignedTeacherToken;
    private String studentToken;

    private TeacherProfile teacherProfile;
    private TeacherProfile unassignedTeacherProfile;
    private StudentProfile studentProfile;
    private CourseOffering courseOffering;
    private LectureSession oldLectureSession;

    @BeforeEach
    void setUp() {
        Role adminRole = new Role("ADMIN", "Administrator", "Institutional administrator");
        Role teacherRole = new Role("TEACHER", "Teacher", "Teacher role");
        Role studentRole = new Role("STUDENT", "Student", "Student role");

        adminUser = new User();
        adminUser.setId(1L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);
        adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");

        teacherUser = new User();
        teacherUser.setId(2L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);
        teacherToken = jwtService.generateToken(teacherUser, "teacher@campus.edu");

        unassignedTeacherUser = new User();
        unassignedTeacherUser.setId(3L);
        unassignedTeacherUser.setEmail("otherteacher@campus.edu");
        unassignedTeacherUser.setRole(teacherRole);
        unassignedTeacherUser.setIsActive(true);
        unassignedTeacherToken = jwtService.generateToken(unassignedTeacherUser, "otherteacher@campus.edu");

        studentUser = new User();
        studentUser.setId(4L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);
        studentToken = jwtService.generateToken(studentUser, "STU-2026-001");

        teacherProfile = new TeacherProfile();
        teacherProfile.setId(20L);
        teacherProfile.setUser(teacherUser);
        teacherProfile.setEmployeeId("EMP-001");
        teacherProfile.setFirstName("Rajesh");
        teacherProfile.setLastName("Sharma");

        unassignedTeacherProfile = new TeacherProfile();
        unassignedTeacherProfile.setId(30L);
        unassignedTeacherProfile.setUser(unassignedTeacherUser);
        unassignedTeacherProfile.setEmployeeId("EMP-002");
        unassignedTeacherProfile.setFirstName("Vikram");
        unassignedTeacherProfile.setLastName("Verma");

        studentProfile = new StudentProfile();
        studentProfile.setId(40L);
        studentProfile.setUser(studentUser);
        studentProfile.setStudentId("STU-2026-001");
        studentProfile.setFirstName("Saniya");
        studentProfile.setLastName("Khan");

        Course course = new Course();
        course.setCode("BCA-501");
        course.setName("Java Programming");
        courseOffering = new CourseOffering();
        courseOffering.setId(200L);
        courseOffering.setCourse(course);

        // Session conducted 10 days ago (past the 7-day window)
        oldLectureSession = new LectureSession();
        oldLectureSession.setId(300L);
        oldLectureSession.setCourseOffering(courseOffering);
        oldLectureSession.setTeacherProfile(teacherProfile);
        oldLectureSession.setSessionDate(LocalDate.now().minusDays(10));
        oldLectureSession.setStartTime(LocalTime.of(10, 0));
        oldLectureSession.setEndTime(LocalTime.of(11, 0));
        oldLectureSession.setStatus("CONDUCTED");

        // Common mocks
        when(userRepository.findById(1L)).thenReturn(Optional.of(adminUser));
        when(userRepository.findById(2L)).thenReturn(Optional.of(teacherUser));
        when(userRepository.findById(3L)).thenReturn(Optional.of(unassignedTeacherUser));
        when(userRepository.findById(4L)).thenReturn(Optional.of(studentUser));

        when(teacherProfileRepository.findByUserId(2L)).thenReturn(Optional.of(teacherProfile));
        when(teacherProfileRepository.findByUserId(3L)).thenReturn(Optional.of(unassignedTeacherProfile));
        when(studentProfileRepository.findById(40L)).thenReturn(Optional.of(studentProfile));

        when(lectureSessionRepository.findById(300L)).thenReturn(Optional.of(oldLectureSession));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 20L)).thenReturn(true);
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 30L)).thenReturn(false);

        Enrollment activeEnrollment = new Enrollment();
        activeEnrollment.setId(500L);
        activeEnrollment.setCourseOffering(courseOffering);
        activeEnrollment.setStudentProfile(studentProfile);
        activeEnrollment.setStatus("ACTIVE");

        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(activeEnrollment));
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(40L, 200L, "ACTIVE"))
                .thenReturn(true);
    }

    @Test
    @DisplayName("EXT-01: Admin grants a valid extension beyond standard deadline")
    void adminGrantsValidExtension() throws Exception {
        Instant futureDeadline = Instant.now().plus(3, ChronoUnit.DAYS);
        GrantAttendanceExtensionRequest request = new GrantAttendanceExtensionRequest(
                futureDeadline,
                "Approved administrative extension due to ERP server maintenance."
        );

        when(extensionRepository.findTopByLectureSessionIdOrderByExtendedDeadlineDesc(300L))
                .thenReturn(Optional.empty());
        when(extensionRepository.save(any(AttendanceDeadlineExtension.class)))
                .thenAnswer(inv -> {
                    AttendanceDeadlineExtension ext = inv.getArgument(0);
                    ext.setId(1001L);
                    return ext;
                });

        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(1001))
                .andExpect(jsonPath("$.lectureSessionId").value(300))
                .andExpect(jsonPath("$.reason").value("Approved administrative extension due to ERP server maintenance."))
                .andExpect(jsonPath("$.active").value(true));

        verify(extensionRepository, times(1)).save(any(AttendanceDeadlineExtension.class));
    }

    @Test
    @DisplayName("EXT-02: Mandatory reason validation rejects empty or whitespace-only reason")
    void mandatoryReasonValidation() throws Exception {
        Instant futureDeadline = Instant.now().plus(3, ChronoUnit.DAYS);

        // Empty reason
        GrantAttendanceExtensionRequest emptyReq = new GrantAttendanceExtensionRequest(futureDeadline, "");
        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(emptyReq)))
                .andExpect(status().isBadRequest());

        // Whitespace reason
        GrantAttendanceExtensionRequest wsReq = new GrantAttendanceExtensionRequest(futureDeadline, "         ");
        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(wsReq)))
                .andExpect(status().isBadRequest());

        // Less than 10 characters
        GrantAttendanceExtensionRequest shortReq = new GrantAttendanceExtensionRequest(futureDeadline, "Too short");
        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(shortReq)))
                .andExpect(status().isBadRequest());
    }

    @Test
    @DisplayName("EXT-03: Past deadline or ineffective deadline rejected")
    void pastOrIneffectiveDeadlineRejected() throws Exception {
        // Past deadline
        GrantAttendanceExtensionRequest pastReq = new GrantAttendanceExtensionRequest(
                Instant.now().minus(1, ChronoUnit.HOURS),
                "Reason is fine but deadline is in past."
        );
        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(pastReq)))
                .andExpect(status().isBadRequest());
    }

    @Test
    @DisplayName("EXT-04: Non-admin users are rejected with 403 Forbidden")
    void nonAdminUsersRejected() throws Exception {
        Instant futureDeadline = Instant.now().plus(3, ChronoUnit.DAYS);
        GrantAttendanceExtensionRequest req = new GrantAttendanceExtensionRequest(
                futureDeadline,
                "Unauthorized attempt by teacher or student to extend deadline."
        );

        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/admin/attendance/deadline-extensions/sessions/300")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("EXT-05: Attendance submission on expired session without extension is rejected")
    void submissionOnExpiredSessionWithoutExtensionRejected() throws Exception {
        when(extensionRepository.findActiveExtensions(eq(300L), any(Instant.class)))
                .thenReturn(Collections.emptyList());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(40L, "PRESENT")),
                "Attempt on expired lecture"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict());
    }

    @Test
    @DisplayName("EXT-06: Assigned teacher can submit attendance when extension is active")
    void assignedTeacherCanSubmitWithActiveExtension() throws Exception {
        Instant futureDeadline = Instant.now().plus(2, ChronoUnit.DAYS);
        AttendanceDeadlineExtension activeExt = new AttendanceDeadlineExtension(
                oldLectureSession,
                adminUser,
                Instant.now().minus(3, ChronoUnit.DAYS),
                futureDeadline,
                "Approved administrative extension for technical glitch"
        );

        when(extensionRepository.findActiveExtensions(eq(300L), any(Instant.class)))
                .thenReturn(List.of(activeExt));
        when(attendanceRecordRepository.findByLectureSessionId(300L))
                .thenReturn(Collections.emptyList());
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 40L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(40L, "PRESENT")),
                "Marking during approved extension"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.presentCount").value(1))
                .andExpect(jsonPath("$.absentCount").value(0));

        verify(attendanceRecordRepository, times(1)).save(any(AttendanceRecord.class));
    }

    @Test
    @DisplayName("EXT-07: Assigned teacher can correct attendance during active extension and records audit log")
    void assignedTeacherCanCorrectWithActiveExtensionAndAuditLog() throws Exception {
        Instant futureDeadline = Instant.now().plus(2, ChronoUnit.DAYS);
        AttendanceDeadlineExtension activeExt = new AttendanceDeadlineExtension(
                oldLectureSession,
                adminUser,
                Instant.now().minus(3, ChronoUnit.DAYS),
                futureDeadline,
                "Approved administrative extension for attendance correction"
        );

        when(extensionRepository.findActiveExtensions(eq(300L), any(Instant.class)))
                .thenReturn(List.of(activeExt));

        AttendanceRecord existingRecord = new AttendanceRecord();
        existingRecord.setId(700L);
        existingRecord.setLectureSession(oldLectureSession);
        existingRecord.setStudentProfile(studentProfile);
        existingRecord.setStatus("ABSENT");
        existingRecord.setMarkedByTeacher(teacherProfile);

        when(attendanceRecordRepository.findByLectureSessionId(300L))
                .thenReturn(List.of(existingRecord));
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 40L))
                .thenReturn(Optional.of(existingRecord));

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(40L, "PRESENT")),
                "Medical slip verified under extension"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.presentCount").value(1));

        // Verify audit log was recorded
        verify(attendanceAuditLogRepository, times(1)).save(any(AttendanceAuditLog.class));
        verify(attendanceRecordRepository, times(1)).save(existingRecord);
        assertEquals("PRESENT", existingRecord.getStatus());
    }

    @Test
    @DisplayName("EXT-08: Unassigned teacher is rejected with 403 Forbidden even if extension is active")
    void unassignedTeacherRejectedWithActiveExtension() throws Exception {
        Instant futureDeadline = Instant.now().plus(2, ChronoUnit.DAYS);
        AttendanceDeadlineExtension activeExt = new AttendanceDeadlineExtension(
                oldLectureSession,
                adminUser,
                Instant.now().minus(3, ChronoUnit.DAYS),
                futureDeadline,
                "Approved administrative extension"
        );

        when(extensionRepository.findActiveExtensions(eq(300L), any(Instant.class)))
                .thenReturn(List.of(activeExt));

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(40L, "PRESENT")),
                "Unauthorized attempt"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + unassignedTeacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("EXT-09: Direct admin student attendance modification endpoints do not exist")
    void directAdminAttendanceEndpointsProhibited() throws Exception {
        mockMvc.perform(post("/api/admin/attendance/records")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"studentId\": 40, \"status\": \"PRESENT\"}"))
                .andExpect(status().isNotFound());

        mockMvc.perform(put("/api/admin/attendance/records/700")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"status\": \"PRESENT\"}"))
                .andExpect(status().isNotFound());
    }
}
