package com.campuslms.admin;

import com.campuslms.dto.admin.EnrollStudentRequest;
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
import java.util.List;
import java.util.Optional;

import static org.hamcrest.Matchers.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AdminStudentEnrollmentIntegrationTest {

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
    private DepartmentRepository departmentRepository;

    @MockBean
    private ProgramRepository programRepository;

    @MockBean
    private AcademicYearRepository academicYearRepository;

    @MockBean
    private SemesterRepository semesterRepository;

    @MockBean
    private AcademicTermRepository academicTermRepository;

    @MockBean
    private CourseRepository courseRepository;

    @MockBean
    private CourseOfferingRepository courseOfferingRepository;

    @MockBean
    private EnrollmentRepository enrollmentRepository;

    @MockBean
    private LectureSessionRepository lectureSessionRepository;

    @MockBean
    private CourseTeacherRepository courseTeacherRepository;

    @MockBean
    private TimetableEntryRepository timetableEntryRepository;

    @MockBean
    private AttendanceRecordRepository attendanceRecordRepository;

    @MockBean
    private AssignmentSubmissionRepository assignmentSubmissionRepository;

    @MockBean
    private AssignmentSubmissionHistoryRepository assignmentSubmissionHistoryRepository;

    @MockBean
    private com.campuslms.service.TeacherAttendanceService teacherAttendanceService;

    @MockBean
    private com.campuslms.service.StudentAttendanceService studentAttendanceService;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    @MockBean
    private com.campuslms.service.AdminTeacherService adminTeacherService;

    @MockBean
    private com.campuslms.service.StudentCourseService studentCourseService;

    private User adminUser;
    private User studentUser;
    private User teacherUser;
    private String adminToken;
    private String studentToken;
    private String teacherToken;

    private Department department;
    private Program bcaProgram;
    private Program mcaProgram;
    private AcademicYear academicYear;
    private Semester semester;
    private AcademicTerm activeTerm;
    private AcademicTerm inactiveTerm;
    private Course bcaCourse;
    private CourseOffering bcaOffering;
    private CourseOffering inactiveOffering;

    private User activeStudentUser;
    private User inactiveStudentUser;
    private StudentProfile activeStudent;
    private StudentProfile inactiveStudent;
    private StudentProfile mcaStudent;

    @BeforeEach
    void setUp() {
        Role adminRole = new Role("ADMIN", "Administrator", "Administrator role");
        Role studentRole = new Role("STUDENT", "Student", "Student role");
        Role teacherRole = new Role("TEACHER", "Teacher", "Teacher role");

        adminUser = new User();
        adminUser.setId(1L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setPasswordHash("hash");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        studentUser = new User();
        studentUser.setId(2L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setPasswordHash("hash");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(3L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setPasswordHash("hash");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        when(userRepository.findById(1L)).thenReturn(Optional.of(adminUser));
        when(userRepository.findById(2L)).thenReturn(Optional.of(studentUser));
        when(userRepository.findById(3L)).thenReturn(Optional.of(teacherUser));

        when(userRepository.findByEmailIgnoreCase("admin@campus.edu")).thenReturn(Optional.of(adminUser));
        when(userRepository.findByEmailIgnoreCase("student@campus.edu")).thenReturn(Optional.of(studentUser));
        when(userRepository.findByEmailIgnoreCase("teacher@campus.edu")).thenReturn(Optional.of(teacherUser));

        adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");
        studentToken = jwtService.generateToken(studentUser, "student@campus.edu");
        teacherToken = jwtService.generateToken(teacherUser, "teacher@campus.edu");

        department = new Department();
        department.setId(10L);
        department.setCode("CS");
        department.setName("Computer Science");

        bcaProgram = new Program();
        bcaProgram.setId(20L);
        bcaProgram.setCode("BCA");
        bcaProgram.setName("Bachelor of Computer Applications");
        bcaProgram.setDepartment(department);

        mcaProgram = new Program();
        mcaProgram.setId(21L);
        mcaProgram.setCode("MCA");
        mcaProgram.setName("Master of Computer Applications");
        mcaProgram.setDepartment(department);

        academicYear = new AcademicYear();
        academicYear.setId(30L);
        academicYear.setName("2026-2027");

        semester = new Semester();
        semester.setId(40L);
        semester.setSemesterNumber(1);

        activeTerm = new AcademicTerm();
        activeTerm.setId(50L);
        activeTerm.setAcademicYear(academicYear);
        activeTerm.setSemester(semester);
        activeTerm.setIsActive(true);
        activeTerm.setStartDate(LocalDate.of(2026, 8, 1));
        activeTerm.setEndDate(LocalDate.of(2026, 12, 15));

        inactiveTerm = new AcademicTerm();
        inactiveTerm.setId(51L);
        inactiveTerm.setAcademicYear(academicYear);
        inactiveTerm.setSemester(semester);
        inactiveTerm.setIsActive(false);

        bcaCourse = new Course();
        bcaCourse.setId(60L);
        bcaCourse.setCode("BCA101");
        bcaCourse.setName("Programming in C");
        bcaCourse.setProgram(bcaProgram);
        bcaCourse.setDepartment(department);
        bcaCourse.setCredits(4);
        bcaCourse.setCourseType("THEORY");

        bcaOffering = new CourseOffering();
        bcaOffering.setId(100L);
        bcaOffering.setCourse(bcaCourse);
        bcaOffering.setAcademicTerm(activeTerm);

        inactiveOffering = new CourseOffering();
        inactiveOffering.setId(101L);
        inactiveOffering.setCourse(bcaCourse);
        inactiveOffering.setAcademicTerm(inactiveTerm);

        activeStudentUser = new User();
        activeStudentUser.setId(201L);
        activeStudentUser.setEmail("aarav.sharma@campus.edu");
        activeStudentUser.setIsActive(true);

        activeStudent = new StudentProfile();
        activeStudent.setId(301L);
        activeStudent.setUser(activeStudentUser);
        activeStudent.setStudentId("STU-2026-001");
        activeStudent.setFirstName("Aarav");
        activeStudent.setLastName("Sharma");
        activeStudent.setProgram(bcaProgram);
        activeStudent.setCurrentTerm(activeTerm);
        activeStudent.setDivision("A");

        inactiveStudentUser = new User();
        inactiveStudentUser.setId(202L);
        inactiveStudentUser.setEmail("inactive.student@campus.edu");
        inactiveStudentUser.setIsActive(false);

        inactiveStudent = new StudentProfile();
        inactiveStudent.setId(302L);
        inactiveStudent.setUser(inactiveStudentUser);
        inactiveStudent.setStudentId("STU-2026-002");
        inactiveStudent.setFirstName("Inactive");
        inactiveStudent.setLastName("Student");
        inactiveStudent.setProgram(bcaProgram);
        inactiveStudent.setCurrentTerm(activeTerm);

        mcaStudent = new StudentProfile();
        mcaStudent.setId(303L);
        mcaStudent.setUser(activeStudentUser);
        mcaStudent.setStudentId("STU-2026-003");
        mcaStudent.setFirstName("Rohan");
        mcaStudent.setLastName("Verma");
        mcaStudent.setProgram(mcaProgram);
        mcaStudent.setCurrentTerm(activeTerm);

        when(courseOfferingRepository.findById(100L)).thenReturn(Optional.of(bcaOffering));
        when(courseOfferingRepository.existsById(100L)).thenReturn(true);
        when(courseOfferingRepository.findById(101L)).thenReturn(Optional.of(inactiveOffering));
        when(courseOfferingRepository.existsById(101L)).thenReturn(true);

        when(studentProfileRepository.findById(301L)).thenReturn(Optional.of(activeStudent));
        when(studentProfileRepository.existsById(301L)).thenReturn(true);
        when(studentProfileRepository.findById(302L)).thenReturn(Optional.of(inactiveStudent));
        when(studentProfileRepository.existsById(302L)).thenReturn(true);
        when(studentProfileRepository.findById(303L)).thenReturn(Optional.of(mcaStudent));
        when(studentProfileRepository.existsById(303L)).thenReturn(true);
    }

    // =========================================================================
    // 1. AUTHORIZATION TESTS
    // =========================================================================

    @Test
    @DisplayName("GET /offerings/{id}/enrollments without token returns 401")
    void getEnrollments_unauthenticated_returns401() throws Exception {
        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/enrollments"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("GET /offerings/{id}/enrollments as STUDENT returns 403")
    void getEnrollments_asStudent_returns403() throws Exception {
        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /offerings/{id}/enrollments as TEACHER returns 403")
    void getEnrollments_asTeacher_returns403() throws Exception {
        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments as TEACHER returns 403")
    void enrollStudent_asTeacher_returns403() throws Exception {
        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} as TEACHER returns 403")
    void removeEnrollment_asTeacher_returns403() throws Exception {
        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    // =========================================================================
    // 2. QUERY ENROLLMENTS TESTS
    // =========================================================================

    @Test
    @DisplayName("GET /offerings/{id}/enrollments returns 404 when offering not found")
    void getEnrollments_offeringNotFound_returns404() throws Exception {
        when(courseOfferingRepository.existsById(999L)).thenReturn(false);

        mockMvc.perform(get("/api/admin/academic-structure/offerings/999/enrollments")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message", containsString("Course offering not found")));
    }

    @Test
    @DisplayName("GET /offerings/{id}/enrollments as ADMIN returns list of enrolled students")
    void getEnrollments_asAdmin_returnsList() throws Exception {
        Enrollment enrollment = new Enrollment();
        enrollment.setId(501L);
        enrollment.setCourseOffering(bcaOffering);
        enrollment.setStudentProfile(activeStudent);
        enrollment.setStatus("ACTIVE");
        enrollment.setEnrolledAt(Instant.now());

        when(enrollmentRepository.findByCourseOfferingId(100L)).thenReturn(List.of(enrollment));

        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].id").value(501))
                .andExpect(jsonPath("$[0].courseCode").value("BCA101"))
                .andExpect(jsonPath("$[0].studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$[0].studentFullName").value("Aarav Sharma"))
                .andExpect(jsonPath("$[0].status").value("ACTIVE"));
    }

    @Test
    @DisplayName("GET /students/{studentProfileId}/enrollments returns offerings for student")
    void getEnrollmentsForStudent_asAdmin_returnsList() throws Exception {
        Enrollment enrollment = new Enrollment();
        enrollment.setId(501L);
        enrollment.setCourseOffering(bcaOffering);
        enrollment.setStudentProfile(activeStudent);
        enrollment.setStatus("ACTIVE");
        enrollment.setEnrolledAt(Instant.now());

        when(enrollmentRepository.findByStudentProfileId(301L)).thenReturn(List.of(enrollment));

        mockMvc.perform(get("/api/admin/academic-structure/students/301/enrollments")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].courseCode").value("BCA101"));
    }

    @Test
    @DisplayName("GET /students/{studentProfileId}/enrollments returns 404 when student not found")
    void getEnrollmentsForStudent_notFound_returns404() throws Exception {
        when(studentProfileRepository.existsById(999L)).thenReturn(false);

        mockMvc.perform(get("/api/admin/academic-structure/students/999/enrollments")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound());
    }

    // =========================================================================
    // 3. ENROLL STUDENT TESTS & VALIDATIONS
    // =========================================================================

    @Test
    @DisplayName("POST /offerings/{id}/enrollments successfully enrolls eligible student")
    void enrollStudent_validRequest_returns201() throws Exception {
        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.empty());

        Enrollment saved = new Enrollment();
        saved.setId(501L);
        saved.setCourseOffering(bcaOffering);
        saved.setStudentProfile(activeStudent);
        saved.setStatus("ACTIVE");
        saved.setEnrolledAt(Instant.now());

        when(enrollmentRepository.save(any(Enrollment.class))).thenReturn(saved);

        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(501))
                .andExpect(jsonPath("$.courseCode").value("BCA101"))
                .andExpect(jsonPath("$.studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.studentFullName").value("Aarav Sharma"))
                .andExpect(jsonPath("$.status").value("ACTIVE"));

        verify(enrollmentRepository).save(any(Enrollment.class));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with missing offering returns 404")
    void enrollStudent_missingOffering_returns404() throws Exception {
        when(courseOfferingRepository.findById(999L)).thenReturn(Optional.empty());

        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/999/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message", containsString("Course offering not found")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with missing student returns 404")
    void enrollStudent_missingStudent_returns404() throws Exception {
        when(studentProfileRepository.findById(999L)).thenReturn(Optional.empty());

        EnrollStudentRequest request = new EnrollStudentRequest(999L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message", containsString("Student profile not found")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with inactive student account returns 400")
    void enrollStudent_inactiveStudent_returns400() throws Exception {
        EnrollStudentRequest request = new EnrollStudentRequest(302L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("Cannot enroll inactive student account")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with inactive academic term returns 400")
    void enrollStudent_inactiveTerm_returns400() throws Exception {
        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/101/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("Course offering academic term is inactive")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with mismatched program returns 400")
    void enrollStudent_programMismatch_returns400() throws Exception {
        EnrollStudentRequest request = new EnrollStudentRequest(303L); // MCA student into BCA course
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("Student program (MCA) does not match course program (BCA)")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with mismatched academic term returns 400")
    void enrollStudent_termMismatch_returns400() throws Exception {
        AcademicTerm differentTerm = new AcademicTerm();
        differentTerm.setId(99L);
        differentTerm.setIsActive(true);

        StudentProfile differentTermStudent = new StudentProfile();
        differentTermStudent.setId(304L);
        differentTermStudent.setUser(activeStudentUser);
        differentTermStudent.setStudentId("STU-2026-004");
        differentTermStudent.setFirstName("Term");
        differentTermStudent.setLastName("Mismatch");
        differentTermStudent.setProgram(bcaProgram);
        differentTermStudent.setCurrentTerm(differentTerm);

        when(studentProfileRepository.findById(304L)).thenReturn(Optional.of(differentTermStudent));

        EnrollStudentRequest request = new EnrollStudentRequest(304L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message", containsString("Student current academic term does not match course offering academic term")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with duplicate active enrollment returns 409 Conflict")
    void enrollStudent_duplicateActive_returns409() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);
        existing.setStatus("ACTIVE");

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));

        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message", containsString("Student is already enrolled in this course offering")));
    }

    @Test
    @DisplayName("POST /offerings/{id}/enrollments with dropped enrollment reactivates to ACTIVE")
    void enrollStudent_droppedEnrollment_reactivates() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);
        existing.setStatus("DROPPED");

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(enrollmentRepository.save(any(Enrollment.class))).thenAnswer(i -> i.getArgument(0));

        EnrollStudentRequest request = new EnrollStudentRequest(301L);
        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("ACTIVE"));
    }

    // =========================================================================
    // 4. REMOVE ENROLLMENT TESTS & HISTORICAL SAFETY
    // =========================================================================

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} when safe removes enrollment")
    void removeEnrollment_safe_returns204() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);
        existing.setStatus("ACTIVE");

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(enrollmentRepository).delete(existing);
    }

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} when not found returns 404")
    void removeEnrollment_notFound_returns404() throws Exception {
        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.empty());

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message", containsString("Enrollment not found")));
    }

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} with existing attendance returns 409 Conflict")
    void removeEnrollment_withAttendance_returns409() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message", containsString("student has existing attendance records")));

        verify(enrollmentRepository, never()).delete(any());
    }

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} with assignment submissions returns 409 Conflict")
    void removeEnrollment_withSubmissions_returns409() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message", containsString("student has existing assignment submissions")));

        verify(enrollmentRepository, never()).delete(any());
    }

    @Test
    @DisplayName("DELETE /offerings/{id}/enrollments/{studentId} with assignment submission history returns 409 Conflict")
    void removeEnrollment_withSubmissionHistory_returns409() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(501L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);

        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/enrollments/301")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message", containsString("student has existing assignment submissions")));

        verify(enrollmentRepository, never()).delete(any());
    }

    // =========================================================================
    // 5. DIRECT ENROLLMENTS ENDPOINTS TESTS
    // =========================================================================

    @Test
    @DisplayName("POST /enrollments direct creates enrollment and returns 201")
    void enrollStudentDirect_returns201() throws Exception {
        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.empty());

        Enrollment saved = new Enrollment();
        saved.setId(601L);
        saved.setCourseOffering(bcaOffering);
        saved.setStudentProfile(activeStudent);
        saved.setStatus("ACTIVE");
        saved.setEnrolledAt(Instant.now());

        when(enrollmentRepository.save(any(Enrollment.class))).thenReturn(saved);

        EnrollStudentRequest request = new EnrollStudentRequest(301L, 100L);
        mockMvc.perform(post("/api/admin/academic-structure/enrollments")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(601));
    }

    @Test
    @DisplayName("DELETE /enrollments/{id} direct deletes enrollment when safe")
    void deleteEnrollmentById_returns204() throws Exception {
        Enrollment existing = new Enrollment();
        existing.setId(601L);
        existing.setCourseOffering(bcaOffering);
        existing.setStudentProfile(activeStudent);

        when(enrollmentRepository.findById(601L)).thenReturn(Optional.of(existing));
        when(enrollmentRepository.findByStudentProfileIdAndCourseOfferingId(301L, 100L))
                .thenReturn(Optional.of(existing));
        when(attendanceRecordRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByCourseOfferingIdAndStudentProfileId(100L, 301L))
                .thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/enrollments/601")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(enrollmentRepository).delete(existing);
    }
}
