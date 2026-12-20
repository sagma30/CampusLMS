package com.campuslms.attendance;

import com.campuslms.dto.attendance.AttendanceItem;
import com.campuslms.dto.attendance.CreateLectureSessionRequest;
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
import java.util.List;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AttendanceControllerIntegrationTest {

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
    private AttendanceDeadlineExtensionRepository attendanceDeadlineExtensionRepository;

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

    private User teacherUser;
    private User studentUser;
    private User adminUser;
    private String teacherToken;
    private String otherTeacherToken;
    private String studentToken;
    private String adminToken;

    private TeacherProfile authorizedTeacher;
    private TeacherProfile otherTeacher;
    private StudentProfile enrolledStudent1;
    private StudentProfile enrolledStudent2;
    private StudentProfile nonEnrolledStudent;
    private CourseOffering courseOffering;
    private LectureSession lectureSession;

    @BeforeEach
    void setUp() {
        Role teacherRole = new Role("TEACHER", "Teacher", "Teacher role");
        Role studentRole = new Role("STUDENT", "Student", "Student role");
        Role adminRole = new Role("ADMIN", "Admin", "Admin role");

        teacherUser = new User();
        teacherUser.setId(10L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        User otherTeacherUser = new User();
        otherTeacherUser.setId(11L);
        otherTeacherUser.setEmail("other.teacher@campus.edu");
        otherTeacherUser.setRole(teacherRole);
        otherTeacherUser.setIsActive(true);

        studentUser = new User();
        studentUser.setId(20L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        adminUser = new User();
        adminUser.setId(30L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        teacherToken = jwtService.generateToken(teacherUser, "teacher@campus.edu");
        otherTeacherToken = jwtService.generateToken(otherTeacherUser, "other.teacher@campus.edu");
        studentToken = jwtService.generateToken(studentUser, "STU-2026-001");
        adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");

        authorizedTeacher = new TeacherProfile();
        authorizedTeacher.setId(100L);
        authorizedTeacher.setUser(teacherUser);
        authorizedTeacher.setFirstName("Ramesh");
        authorizedTeacher.setLastName("Deshmukh");
        authorizedTeacher.setEmployeeId("TCH-100");

        otherTeacher = new TeacherProfile();
        otherTeacher.setId(101L);
        otherTeacher.setUser(otherTeacherUser);
        otherTeacher.setFirstName("Sunil");
        otherTeacher.setLastName("Patil");
        otherTeacher.setEmployeeId("TCH-101");

        Course course = new Course();
        course.setId(50L);
        course.setCode("MCA101");
        course.setName("Data Structures & Algorithms");

        AcademicTerm term = new AcademicTerm();
        term.setId(5L);
        Semester semester = new Semester();
        semester.setSemesterNumber(1);
        term.setSemester(semester);
        AcademicYear year = new AcademicYear();
        year.setName("2026-2027");
        term.setAcademicYear(year);

        courseOffering = new CourseOffering();
        courseOffering.setId(200L);
        courseOffering.setCourse(course);
        courseOffering.setAcademicTerm(term);

        lectureSession = new LectureSession();
        lectureSession.setId(300L);
        lectureSession.setCourseOffering(courseOffering);
        lectureSession.setTeacherProfile(authorizedTeacher);
        lectureSession.setSessionDate(LocalDate.now());
        lectureSession.setStartTime(LocalTime.of(9, 30));
        lectureSession.setEndTime(LocalTime.of(10, 30));
        lectureSession.setStatus("CONDUCTED");
        lectureSession.setConductedAt(Instant.now().minusSeconds(3600));

        enrolledStudent1 = new StudentProfile();
        enrolledStudent1.setId(1L);
        enrolledStudent1.setUser(studentUser);
        enrolledStudent1.setStudentId("STU-2026-001");
        enrolledStudent1.setFirstName("Aarav");
        enrolledStudent1.setLastName("Sharma");
        enrolledStudent1.setCurrentTerm(term);

        User studentUser2 = new User();
        studentUser2.setId(21L);
        studentUser2.setEmail("student2@campus.edu");
        studentUser2.setRole(studentRole);
        studentUser2.setIsActive(true);

        enrolledStudent2 = new StudentProfile();
        enrolledStudent2.setId(2L);
        enrolledStudent2.setUser(studentUser2);
        enrolledStudent2.setStudentId("STU-2026-002");
        enrolledStudent2.setFirstName("Pooja");
        enrolledStudent2.setLastName("Verma");
        enrolledStudent2.setCurrentTerm(term);

        nonEnrolledStudent = new StudentProfile();
        nonEnrolledStudent.setId(99L);
        nonEnrolledStudent.setStudentId("STU-2026-099");
        nonEnrolledStudent.setFirstName("Stranger");
        nonEnrolledStudent.setLastName("Student");

        when(teacherProfileRepository.findByUserId(10L)).thenReturn(Optional.of(authorizedTeacher));
        when(teacherProfileRepository.findByUserId(11L)).thenReturn(Optional.of(otherTeacher));
        when(studentProfileRepository.findByUserId(20L)).thenReturn(Optional.of(enrolledStudent1));
        when(lectureSessionRepository.findById(300L)).thenReturn(Optional.of(lectureSession));
        when(studentProfileRepository.findById(1L)).thenReturn(Optional.of(enrolledStudent1));
        when(studentProfileRepository.findById(2L)).thenReturn(Optional.of(enrolledStudent2));
        when(studentProfileRepository.findById(99L)).thenReturn(Optional.of(nonEnrolledStudent));
    }

    @Test
    @DisplayName("Authorized teacher retrieves authorized lectures list successfully")
    void authorizedTeacher_RetrievesLectures_Success() throws Exception {
        when(lectureSessionRepository.findAuthorizedSessionsForTeacher(100L))
                .thenReturn(List.of(lectureSession));
        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(new Enrollment(), new Enrollment()));
        when(attendanceRecordRepository.findByLectureSessionId(300L))
                .thenReturn(List.of());

        mockMvc.perform(get("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].lectureSessionId").value(300))
                .andExpect(jsonPath("$[0].courseCode").value("MCA101"))
                .andExpect(jsonPath("$[0].enrolledCount").value(2))
                .andExpect(jsonPath("$[0].markedCount").value(0));
    }

    @Test
    @DisplayName("Student calling teacher lectures list is forbidden (403)")
    void student_CallsTeacherLectures_Forbidden() throws Exception {
        mockMvc.perform(get("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Authorized teacher retrieves roster successfully")
    void authorizedTeacher_RetrievesRoster_Success() throws Exception {
        Enrollment e1 = new Enrollment();
        e1.setCourseOffering(courseOffering);
        e1.setStudentProfile(enrolledStudent1);
        e1.setStatus("ACTIVE");

        Enrollment e2 = new Enrollment();
        e2.setCourseOffering(courseOffering);
        e2.setStudentProfile(enrolledStudent2);
        e2.setStatus("ACTIVE");

        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(e1, e2));
        when(attendanceRecordRepository.findByLectureSessionId(300L))
                .thenReturn(List.of());

        mockMvc.perform(get("/api/teacher/lectures/300/roster")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.lectureSessionId").value(300))
                .andExpect(jsonPath("$.courseCode").value("MCA101"))
                .andExpect(jsonPath("$.students.length()").value(2))
                .andExpect(jsonPath("$.students[0].studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.students[1].studentId").value("STU-2026-002"));
    }

    @Test
    @DisplayName("Unauthorized teacher is blocked from roster (403 Forbidden)")
    void unauthorizedTeacher_RetrievesRoster_Forbidden() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 101L))
                .thenReturn(false);

        mockMvc.perform(get("/api/teacher/lectures/300/roster")
                        .header("Authorization", "Bearer " + otherTeacherToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("Student calling teacher roster is forbidden (403)")
    void student_CallsTeacherRoster_Forbidden() throws Exception {
        mockMvc.perform(get("/api/teacher/lectures/300/roster")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Admin calling teacher roster is forbidden (403)")
    void admin_CallsTeacherRoster_Forbidden() throws Exception {
        mockMvc.perform(get("/api/teacher/lectures/300/roster")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Authorized teacher marks attendance successfully")
    void authorizedTeacher_MarksAttendance_Success() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(2L, 200L, "ACTIVE"))
                .thenReturn(true);

        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.empty());
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 2L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(
                        new AttendanceItem(1L, "PRESENT"),
                        new AttendanceItem(2L, "ABSENT")
                ),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.lectureSessionId").value(300))
                .andExpect(jsonPath("$.totalProcessed").value(2))
                .andExpect(jsonPath("$.presentCount").value(1))
                .andExpect(jsonPath("$.absentCount").value(1))
                .andExpect(jsonPath("$.message").value("Attendance successfully recorded"));

        verify(attendanceRecordRepository, times(2)).save(any(AttendanceRecord.class));
    }

    @Test
    @DisplayName("Non-enrolled student attendance submission rejected with 400 Bad Request")
    void attendance_NonEnrolledStudent_BadRequest() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(99L, 200L, "ACTIVE"))
                .thenReturn(false);

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(99L, "PRESENT")),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("not actively enrolled")));
    }

    @Test
    @DisplayName("Invalid attendance status rejected with 400 Bad Request")
    void attendance_InvalidStatus_BadRequest() throws Exception {
        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "LATE")),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest());
    }

    @Test
    @DisplayName("Attendance correction within 7 days updates record and creates audit log")
    void attendance_CorrectionWithin7Days_UpdatesAndCreatesAuditLog() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);

        AttendanceRecord existing = new AttendanceRecord();
        existing.setId(500L);
        existing.setLectureSession(lectureSession);
        existing.setStudentProfile(enrolledStudent1);
        existing.setStatus("ABSENT");
        existing.setMarkedByTeacher(authorizedTeacher);

        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.of(existing));

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "PRESENT")),
                "Student arrived with approved medical slip"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.presentCount").value(1));

        verify(attendanceAuditLogRepository, times(1)).save(any(AttendanceAuditLog.class));
        verify(attendanceRecordRepository, times(1)).save(existing);
    }

    @Test
    @DisplayName("Attendance correction rejected after 7-day correction window (409 Conflict)")
    void attendance_CorrectionExpired_Conflict() throws Exception {
        // Lecture date 10 days in the past
        lectureSession.setSessionDate(LocalDate.now().minusDays(10));

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);

        AttendanceRecord existing = new AttendanceRecord();
        existing.setId(500L);
        existing.setLectureSession(lectureSession);
        existing.setStudentProfile(enrolledStudent1);
        existing.setStatus("ABSENT");

        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.of(existing));

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "PRESENT")),
                "Late correction attempt"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("7-day correction window has expired")));
    }

    @Test
    @DisplayName("New attendance submission for expired lecture (> 7 days) without existing records is rejected (409 Conflict)")
    void attendance_NewSubmissionExpired_Conflict() throws Exception {
        // Lecture session 12 days ago with NO prior attendance records (SCHEDULED status)
        lectureSession.setSessionDate(LocalDate.now().minusDays(12));
        lectureSession.setStatus("SCHEDULED");

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);

        // Crucial: No existing attendance record exists in database
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "PRESENT")),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("7-day correction window has expired")));

        // Verify that no records or audits were saved
        verify(attendanceRecordRepository, never()).save(any(AttendanceRecord.class));
        verify(attendanceAuditLogRepository, never()).save(any(AttendanceAuditLog.class));
    }

    @Test
    @DisplayName("Attendance submission within seven-day window is accepted (200 OK)")
    void attendance_SubmissionWithin7Days_Success() throws Exception {
        // Lecture conducted 3 days ago (well within 7-day window)
        lectureSession.setSessionDate(LocalDate.now().minusDays(3));

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "PRESENT")),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.presentCount").value(1))
                .andExpect(jsonPath("$.message").value("Attendance successfully recorded"));

        verify(attendanceRecordRepository, atLeastOnce()).save(any(AttendanceRecord.class));
    }

    @Test
    @DisplayName("Boundary verification at seven days: within 7 days succeeds, strictly after 7 days is rejected")
    void attendance_BoundaryAtSevenDays_SemanticsVerified() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(new AttendanceItem(1L, "PRESENT")),
                null
        );

        // Case 1: Session 6 days ago (strictly < 7 days from now) -> MUST succeed
        lectureSession.setSessionDate(LocalDate.now().minusDays(6));
        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());

        // Case 2: Session 8 days ago (strictly > 7 days from now) -> MUST fail with 409 Conflict
        lectureSession.setSessionDate(LocalDate.now().minusDays(8));
        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("7-day correction window has expired")));
    }

    @Test
    @DisplayName("Student queries own overview with authoritative calculations")
    void student_QueriesAttendanceOverview_Success() throws Exception {
        Enrollment enrollment = new Enrollment();
        enrollment.setCourseOffering(courseOffering);
        enrollment.setStudentProfile(enrolledStudent1);
        enrollment.setStatus("ACTIVE");

        when(enrollmentRepository.findByStudentProfileIdAndStatus(1L, "ACTIVE"))
                .thenReturn(List.of(enrollment));

        // 10 conducted lectures, 8 attended -> 80.0% -> GOOD standing
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(200L, "CONDUCTED"))
                .thenReturn(10L);
        when(attendanceRecordRepository.countByStudentAndCourseOfferingAndStatus(1L, 200L, "PRESENT"))
                .thenReturn(8L);

        mockMvc.perform(get("/api/student/attendance/overview")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.overallAttended").value(8))
                .andExpect(jsonPath("$.overallTotal").value(10))
                .andExpect(jsonPath("$.overallPercentage").value(80.0))
                .andExpect(jsonPath("$.overallStanding").value("GOOD"))
                .andExpect(jsonPath("$.subjects.length()").value(1))
                .andExpect(jsonPath("$.subjects[0].courseCode").value("MCA101"))
                .andExpect(jsonPath("$.subjects[0].percentage").value(80.0))
                .andExpect(jsonPath("$.subjects[0].standing").value("GOOD"))
                .andExpect(jsonPath("$.subjects[0].isBelowCutoff").value(false));
    }

    @Test
    @DisplayName("Student queries own subject history with filter")
    void student_QueriesSubjectHistory_Success() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);

        AttendanceRecord r1 = new AttendanceRecord();
        r1.setId(1001L);
        r1.setLectureSession(lectureSession);
        r1.setStatus("PRESENT");

        AttendanceRecord r2 = new AttendanceRecord();
        r2.setId(1002L);
        r2.setLectureSession(lectureSession);
        r2.setStatus("ABSENT");

        when(attendanceRecordRepository.findByStudentAndCourseOfferingConducted(1L, 200L))
                .thenReturn(List.of(r1, r2));

        // Filter PRESENT only
        mockMvc.perform(get("/api/student/attendance/courses/200/history?filter=PRESENT")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].status").value("PRESENT"));
    }

    @Test
    @DisplayName("Student cannot access history of subject they are not enrolled in (403 Forbidden)")
    void student_UnenrolledSubjectHistory_Forbidden() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 999L, "ACTIVE"))
                .thenReturn(false);

        mockMvc.perform(get("/api/student/attendance/courses/999/history")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("Authorized teacher retrieves assigned course options for dropdown")
    void authorizedTeacher_RetrievesAssignedCourseOptions_Success() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setCourseOffering(courseOffering);
        ct.setTeacherProfile(authorizedTeacher);

        when(courseTeacherRepository.findWithDetailsByTeacherProfileId(100L))
                .thenReturn(List.of(ct));
        when(enrollmentRepository.countByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(45L);

        mockMvc.perform(get("/api/teacher/lectures/assigned-courses")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].courseOfferingId").value(200))
                .andExpect(jsonPath("$[0].courseCode").value("MCA101"))
                .andExpect(jsonPath("$[0].enrolledCount").value(45));
    }

    @Test
    @DisplayName("Authorized teacher creates a SCHEDULED lecture session successfully")
    void authorizedTeacher_CreatesScheduledLectureSession_Success() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 100L))
                .thenReturn(true);
        when(courseOfferingRepository.findById(200L))
                .thenReturn(Optional.of(courseOffering));
        when(lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(eq(200L), eq(100L), any(LocalDate.class)))
                .thenReturn(List.of());
        when(enrollmentRepository.countByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(45L);

        LectureSession savedSession = new LectureSession();
        savedSession.setId(505L);
        savedSession.setCourseOffering(courseOffering);
        savedSession.setTeacherProfile(authorizedTeacher);
        savedSession.setSessionDate(LocalDate.now());
        savedSession.setStartTime(LocalTime.of(10, 0));
        savedSession.setEndTime(LocalTime.of(11, 0));
        savedSession.setStatus("SCHEDULED");
        savedSession.setConductedAt(null);

        when(lectureSessionRepository.save(any(LectureSession.class)))
                .thenReturn(savedSession);

        CreateLectureSessionRequest request = new CreateLectureSessionRequest(
                200L,
                LocalDate.now(),
                LocalTime.of(10, 0),
                LocalTime.of(11, 0)
        );

        mockMvc.perform(post("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.lectureSessionId").value(505))
                .andExpect(jsonPath("$.courseOfferingId").value(200))
                .andExpect(jsonPath("$.status").value("SCHEDULED"))
                .andExpect(jsonPath("$.markedCount").value(0))
                .andExpect(jsonPath("$.enrolledCount").value(45));

        verify(lectureSessionRepository, times(1)).save(argThat(s -> "SCHEDULED".equals(s.getStatus()) && s.getConductedAt() == null));
    }

    @Test
    @DisplayName("Unauthorized teacher is forbidden from creating lecture session (403)")
    void unauthorizedTeacher_CreatesLectureSession_Forbidden() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 101L))
                .thenReturn(false);

        CreateLectureSessionRequest request = new CreateLectureSessionRequest(
                200L,
                LocalDate.now(),
                LocalTime.of(10, 0),
                LocalTime.of(11, 0)
        );

        mockMvc.perform(post("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + otherTeacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));

        verify(lectureSessionRepository, never()).save(any(LectureSession.class));
    }

    @Test
    @DisplayName("Lecture session creation rejected if start time is after end time (400 Bad Request)")
    void createLectureSession_StartTimeAfterEndTime_BadRequest() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 100L))
                .thenReturn(true);

        CreateLectureSessionRequest request = new CreateLectureSessionRequest(
                200L,
                LocalDate.now(),
                LocalTime.of(12, 0),
                LocalTime.of(11, 0)
        );

        mockMvc.perform(post("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("Start time must be before end time")));

        verify(lectureSessionRepository, never()).save(any(LectureSession.class));
    }

    @Test
    @DisplayName("Lecture session creation rejected if overlapping session exists (409 Conflict)")
    void createLectureSession_TimeSlotOverlap_Conflict() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 100L))
                .thenReturn(true);
        when(courseOfferingRepository.findById(200L))
                .thenReturn(Optional.of(courseOffering));

        LectureSession existing = new LectureSession();
        existing.setId(301L);
        existing.setSessionDate(LocalDate.now());
        existing.setStartTime(LocalTime.of(10, 0));
        existing.setEndTime(LocalTime.of(11, 0));
        existing.setStatus("SCHEDULED");

        when(lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(eq(200L), eq(100L), any(LocalDate.class)))
                .thenReturn(List.of(existing));

        // Overlapping request from 10:30 to 11:30
        CreateLectureSessionRequest request = new CreateLectureSessionRequest(
                200L,
                LocalDate.now(),
                LocalTime.of(10, 30),
                LocalTime.of(11, 30)
        );

        mockMvc.perform(post("/api/teacher/lectures")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("Conflict"))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("overlapping")));

        verify(lectureSessionRepository, never()).save(any(LectureSession.class));
    }

    @Test
    @DisplayName("Recording attendance for SCHEDULED session transitions its status to CONDUCTED")
    void recordAttendance_ScheduledSession_TransitionsToConducted() throws Exception {
        LectureSession scheduledSession = new LectureSession();
        scheduledSession.setId(300L);
        scheduledSession.setCourseOffering(courseOffering);
        scheduledSession.setTeacherProfile(authorizedTeacher);
        scheduledSession.setSessionDate(LocalDate.now());
        scheduledSession.setStartTime(LocalTime.of(10, 0));
        scheduledSession.setEndTime(LocalTime.of(11, 0));
        scheduledSession.setStatus("SCHEDULED");
        scheduledSession.setConductedAt(null);

        when(lectureSessionRepository.findById(300L)).thenReturn(Optional.of(scheduledSession));
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(200L, 100L)).thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE")).thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(2L, 200L, "ACTIVE")).thenReturn(true);

        Enrollment e1 = new Enrollment();
        e1.setStudentProfile(enrolledStudent1);
        Enrollment e2 = new Enrollment();
        e2.setStudentProfile(enrolledStudent2);
        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(e1, e2));

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(
                        new AttendanceItem(1L, "PRESENT"),
                        new AttendanceItem(2L, "ABSENT")
                ),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.presentCount").value(1))
                .andExpect(jsonPath("$.absentCount").value(1));

        verify(lectureSessionRepository, times(1)).save(argThat(s -> "CONDUCTED".equals(s.getStatus()) && s.getConductedAt() != null));
    }

    @Test
    @DisplayName("Incomplete roster submission is rejected with 400 Bad Request")
    void incompleteRosterSubmission_RejectedWithBadRequest() throws Exception {
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE")).thenReturn(true);

        Enrollment e1 = new Enrollment();
        e1.setStudentProfile(enrolledStudent1);
        Enrollment e2 = new Enrollment();
        e2.setStudentProfile(enrolledStudent2);
        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(e1, e2));

        // Submit roster with only student 1, omitting student 2
        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(
                        new AttendanceItem(1L, "PRESENT")
                ),
                null
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"))
                .andExpect(jsonPath("$.message").value(org.hamcrest.Matchers.containsString("Incomplete roster submission")));

        verify(attendanceRecordRepository, never()).save(any(AttendanceRecord.class));
    }

    @Test
    @DisplayName("Attendance correction on already conducted session preserves original conductedAt timestamp")
    void attendance_CorrectionOnConductedSession_PreservesOriginalConductedAtTimestamp() throws Exception {
        Instant originalConductedAt = Instant.now().minusSeconds(7200);
        lectureSession.setStatus("CONDUCTED");
        lectureSession.setConductedAt(originalConductedAt);

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(1L, 200L, "ACTIVE"))
                .thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(2L, 200L, "ACTIVE"))
                .thenReturn(true);

        Enrollment e1 = new Enrollment();
        e1.setStudentProfile(enrolledStudent1);
        Enrollment e2 = new Enrollment();
        e2.setStudentProfile(enrolledStudent2);
        when(enrollmentRepository.findByCourseOfferingIdAndStatus(200L, "ACTIVE"))
                .thenReturn(List.of(e1, e2));

        AttendanceRecord existing1 = new AttendanceRecord();
        existing1.setId(501L);
        existing1.setLectureSession(lectureSession);
        existing1.setStudentProfile(enrolledStudent1);
        existing1.setStatus("ABSENT");
        existing1.setMarkedByTeacher(authorizedTeacher);

        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 1L))
                .thenReturn(Optional.of(existing1));
        when(attendanceRecordRepository.findByLectureSessionIdAndStudentProfileId(300L, 2L))
                .thenReturn(Optional.empty());

        RecordAttendanceRequest request = new RecordAttendanceRequest(
                List.of(
                        new AttendanceItem(1L, "PRESENT"),
                        new AttendanceItem(2L, "PRESENT")
                ),
                "Correction of attendance"
        );

        mockMvc.perform(post("/api/teacher/lectures/300/attendance")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk());

        // Since lecture was already CONDUCTED, lectureSessionRepository.save is not invoked, preserving original conductedAt
        verify(lectureSessionRepository, never()).save(any(LectureSession.class));
        org.junit.jupiter.api.Assertions.assertEquals(originalConductedAt, lectureSession.getConductedAt());
    }
}
