package com.campuslms.admin;

import com.campuslms.dto.admin.CreateStudentRequest;
import com.campuslms.dto.auth.LoginRequest;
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
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.web.servlet.MockMvc;

import com.campuslms.dto.admin.UpdateStudentStatusRequest;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AdminStudentControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private JwtService jwtService;

    @Autowired
    private PasswordEncoder passwordEncoder;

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
    private EnrollmentRepository enrollmentRepository;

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
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.StudentCourseService studentCourseService;

    private User adminUser;
    private User studentUser;
    private User teacherUser;
    private Role adminRole;
    private Role studentRole;
    private Role teacherRole;
    private Program mcaProgram;
    private AcademicYear academicYear2627;
    private Semester semester1;
    private AcademicTerm academicTerm1;
    private String adminToken;
    private String studentToken;
    private String teacherToken;

    @BeforeEach
    void setUp() {
        adminRole = new Role("ADMIN", "Administrator", "Admin role");
        studentRole = new Role("STUDENT", "Student", "Student role");
        teacherRole = new Role("TEACHER", "Teacher", "Teacher role");

        adminUser = new User();
        adminUser.setId(1L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        studentUser = new User();
        studentUser.setId(2L);
        studentUser.setEmail("student@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(3L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        mcaProgram = new Program();
        mcaProgram.setId(10L);
        mcaProgram.setCode("MCA");
        mcaProgram.setName("Master of Computer Applications");
        mcaProgram.setDegreeType("POSTGRADUATE");
        mcaProgram.setTotalSemesters(4);

        academicYear2627 = new AcademicYear();
        academicYear2627.setId(20L);
        academicYear2627.setName("2026-2027");
        academicYear2627.setStartDate(LocalDate.of(2026, 7, 1));
        academicYear2627.setEndDate(LocalDate.of(2027, 6, 30));
        academicYear2627.setIsCurrent(true);

        semester1 = new Semester();
        semester1.setId(1L);
        semester1.setSemesterNumber(1);
        semester1.setTermType("ODD");

        academicTerm1 = new AcademicTerm();
        academicTerm1.setId(100L);
        academicTerm1.setProgram(mcaProgram);
        academicTerm1.setAcademicYear(academicYear2627);
        academicTerm1.setSemester(semester1);
        academicTerm1.setStartDate(LocalDate.of(2026, 7, 1));
        academicTerm1.setEndDate(LocalDate.of(2026, 12, 15));
        academicTerm1.setIsActive(true);

        adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");
        studentToken = jwtService.generateToken(studentUser, "student@campus.edu");
        teacherToken = jwtService.generateToken(teacherUser, "teacher@campus.edu");
    }

    private CreateStudentRequest createValidRequest() {
        return new CreateStudentRequest(
                "STU-2026-001",
                "Aarav",
                "Sharma",
                "aarav.sharma@campus.edu",
                "InitialPass123!",
                "MCA",
                "2026-2027",
                1,
                "A"
        );
    }

    @Test
    @DisplayName("ADMIN can create student: stores BCrypt hash, creates identifiers, returns safe details without password")
    void adminCanCreateStudentSuccessfully() throws Exception {
        CreateStudentRequest request = createValidRequest();

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.of(semester1));
        when(academicTermRepository.findByProgramAndAcademicYearAndSemester(mcaProgram, academicYear2627, semester1))
                .thenReturn(Optional.of(academicTerm1));

        when(userRepository.save(any(User.class))).thenAnswer(inv -> {
            User u = inv.getArgument(0);
            u.setId(501L);
            return u;
        });

        when(loginIdentifierRepository.save(any(LoginIdentifier.class))).thenAnswer(inv -> {
            LoginIdentifier li = inv.getArgument(0);
            li.setId(601L);
            return li;
        });

        when(studentProfileRepository.save(any(StudentProfile.class))).thenAnswer(inv -> {
            StudentProfile sp = inv.getArgument(0);
            sp.setId(701L);
            return sp;
        });

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(701))
                .andExpect(jsonPath("$.userId").value(501))
                .andExpect(jsonPath("$.studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.firstName").value("Aarav"))
                .andExpect(jsonPath("$.lastName").value("Sharma"))
                .andExpect(jsonPath("$.email").value("aarav.sharma@campus.edu"))
                .andExpect(jsonPath("$.programCode").value("MCA"))
                .andExpect(jsonPath("$.academicYear").value("2026-2027"))
                .andExpect(jsonPath("$.semesterNumber").value(1))
                .andExpect(jsonPath("$.division").value("A"))
                .andExpect(jsonPath("$.isActive").value(true))
                // Confirm no sensitive fields are present in response
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        // Verify that the password stored in User was BCrypt encoded
        verify(userRepository).save(argThat(savedUser -> {
            return savedUser.getPasswordHash() != null
                    && passwordEncoder.matches("InitialPass123!", savedUser.getPasswordHash())
                    && !savedUser.getPasswordHash().equals("InitialPass123!");
        }));

        // Verify STUDENT_ID login identifier was created
        verify(loginIdentifierRepository, atLeastOnce()).save(argThat(savedId -> {
            return "STU-2026-001".equals(savedId.getIdentifierValue())
                    && "STUDENT_ID".equals(savedId.getIdentifierType());
        }));
    }

    @Test
    @DisplayName("Created student can log in through POST /api/auth/login")
    void createdStudentCanLogin() throws Exception {
        User createdUser = new User();
        createdUser.setId(501L);
        createdUser.setEmail("aarav.sharma@campus.edu");
        createdUser.setPasswordHash(passwordEncoder.encode("InitialPass123!"));
        createdUser.setRole(studentRole);
        createdUser.setIsActive(true);

        LoginIdentifier studentIdIdentifier = new LoginIdentifier();
        studentIdIdentifier.setUser(createdUser);
        studentIdIdentifier.setIdentifierValue("STU-2026-001");
        studentIdIdentifier.setIdentifierType("STUDENT_ID");

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("STU-2026-001"))
                .thenReturn(Optional.of(studentIdIdentifier));

        LoginRequest loginRequest = new LoginRequest("STU-2026-001", "InitialPass123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.role").value("STUDENT"))
                .andExpect(jsonPath("$.userId").value(501))
                .andExpect(jsonPath("$.identifier").value("STU-2026-001"));
    }

    @Test
    @DisplayName("STUDENT role is rejected with 403 Forbidden")
    void studentCannotCreateStudents() throws Exception {
        CreateStudentRequest request = createValidRequest();

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("TEACHER role is rejected with 403 Forbidden")
    void teacherCannotCreateStudents() throws Exception {
        CreateStudentRequest request = createValidRequest();

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("Missing authentication token is rejected with 401 Unauthorized")
    void unauthenticatedCannotCreateStudents() throws Exception {
        CreateStudentRequest request = createValidRequest();

        mockMvc.perform(post("/api/admin/students")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Unauthorized"));
    }

    @Test
    @DisplayName("Duplicate email is rejected with 409 Conflict")
    void duplicateEmailRejected() throws Exception {
        CreateStudentRequest request = createValidRequest();

        when(userRepository.existsByEmailIgnoreCase("aarav.sharma@campus.edu")).thenReturn(true);

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Email is already registered: aarav.sharma@campus.edu"));
    }

    @Test
    @DisplayName("Duplicate student ID is rejected with 409 Conflict")
    void duplicateStudentIdRejected() throws Exception {
        CreateStudentRequest request = createValidRequest();

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase("STU-2026-001")).thenReturn(true);

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Student ID is already registered: STU-2026-001"));
    }

    @Test
    @DisplayName("Missing required fields rejected with 400 Bad Request")
    void missingFieldsRejected() throws Exception {
        CreateStudentRequest invalidRequest = new CreateStudentRequest(
                "", "", "", "not-an-email", "", "", "", null, ""
        );

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalidRequest)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"));
    }

    @Test
    @DisplayName("ADMIN can get overview metrics with counts for students, teachers, and active students")
    void adminCanGetOverviewMetrics() throws Exception {
        when(studentProfileRepository.count()).thenReturn(15L);
        when(teacherProfileRepository.count()).thenReturn(5L);
        when(studentProfileRepository.countActiveStudents()).thenReturn(14L);

        mockMvc.perform(get("/api/admin/overview")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.totalStudents").value(15))
                .andExpect(jsonPath("$.totalTeachers").value(5))
                .andExpect(jsonPath("$.activeStudents").value(14));
    }

    @Test
    @DisplayName("Non-admin roles cannot access GET /api/admin/overview (403 Forbidden)")
    void nonAdminCannotAccessOverview() throws Exception {
        mockMvc.perform(get("/api/admin/overview")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/admin/overview")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Unauthenticated request to GET /api/admin/overview returns 401 Unauthorized")
    void unauthenticatedCannotAccessOverview() throws Exception {
        mockMvc.perform(get("/api/admin/overview"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("ADMIN can get all registered students with safe non-sensitive details")
    void adminCanGetAllStudents() throws Exception {
        AcademicYear ay = new AcademicYear();
        ay.setId(1L);
        ay.setName("2026-2027");
        ay.setStartDate(LocalDate.of(2026, 7, 1));
        ay.setEndDate(LocalDate.of(2027, 6, 30));

        Semester sem = new Semester();
        sem.setId(1L);
        sem.setSemesterNumber(1);
        sem.setTermType("ODD");

        AcademicTerm term = new AcademicTerm();
        term.setId(1L);
        term.setAcademicYear(ay);
        term.setSemester(sem);

        StudentProfile profile = new StudentProfile();
        profile.setId(101L);
        profile.setUser(studentUser);
        profile.setStudentId("STU-2026-001");
        profile.setFirstName("Aarav");
        profile.setLastName("Sharma");
        profile.setProgram(mcaProgram);
        profile.setCurrentTerm(term);
        profile.setDivision("A");
        profile.setCreatedAt(Instant.now());

        when(studentProfileRepository.findAllWithDetails()).thenReturn(List.of(profile));

        mockMvc.perform(get("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$[0].firstName").value("Aarav"))
                .andExpect(jsonPath("$[0].lastName").value("Sharma"))
                .andExpect(jsonPath("$[0].email").value("student@campus.edu"))
                .andExpect(jsonPath("$[0].programCode").value("MCA"))
                .andExpect(jsonPath("$[0].programName").value("Master of Computer Applications"))
                .andExpect(jsonPath("$[0].academicYear").value("2026-2027"))
                .andExpect(jsonPath("$[0].semesterNumber").value(1))
                .andExpect(jsonPath("$[0].division").value("A"))
                .andExpect(jsonPath("$[0].isActive").value(true))
                .andExpect(jsonPath("$[0].password").doesNotExist())
                .andExpect(jsonPath("$[0].passwordHash").doesNotExist())
                .andExpect(jsonPath("$[0].token").doesNotExist());
    }

    @Test
    @DisplayName("Non-admin roles cannot access GET /api/admin/students (403 Forbidden)")
    void nonAdminCannotAccessStudentsList() throws Exception {
        mockMvc.perform(get("/api/admin/students")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/admin/students")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Unauthenticated request to GET /api/admin/students returns 401 Unauthorized")
    void unauthenticatedCannotAccessStudentsList() throws Exception {
        mockMvc.perform(get("/api/admin/students"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("ADMIN can deactivate a student account successfully")
    void adminCanDeactivateStudent() throws Exception {
        AcademicYear ay = new AcademicYear();
        ay.setId(1L);
        ay.setName("2026-2027");

        Semester sem = new Semester();
        sem.setId(1L);
        sem.setSemesterNumber(1);
        sem.setTermType("ODD");

        AcademicTerm term = new AcademicTerm();
        term.setId(1L);
        term.setAcademicYear(ay);
        term.setSemester(sem);

        StudentProfile profile = new StudentProfile();
        profile.setId(101L);
        profile.setUser(studentUser);
        profile.setStudentId("STU-2026-001");
        profile.setFirstName("Aarav");
        profile.setLastName("Sharma");
        profile.setProgram(mcaProgram);
        profile.setCurrentTerm(term);
        profile.setDivision("A");
        profile.setCreatedAt(Instant.now());

        when(studentProfileRepository.findById(101L)).thenReturn(Optional.of(profile));
        when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        mockMvc.perform(patch("/api/admin/students/101/status")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(101))
                .andExpect(jsonPath("$.studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.isActive").value(false));

        verify(userRepository, atLeastOnce()).save(argThat(u -> Boolean.FALSE.equals(u.getIsActive())));
    }

    @Test
    @DisplayName("ADMIN can reactivate a student account successfully")
    void adminCanReactivateStudent() throws Exception {
        studentUser.setIsActive(false);

        AcademicYear ay = new AcademicYear();
        ay.setId(1L);
        ay.setName("2026-2027");

        Semester sem = new Semester();
        sem.setId(1L);
        sem.setSemesterNumber(1);
        sem.setTermType("ODD");

        AcademicTerm term = new AcademicTerm();
        term.setId(1L);
        term.setAcademicYear(ay);
        term.setSemester(sem);

        StudentProfile profile = new StudentProfile();
        profile.setId(101L);
        profile.setUser(studentUser);
        profile.setStudentId("STU-2026-001");
        profile.setFirstName("Aarav");
        profile.setLastName("Sharma");
        profile.setProgram(mcaProgram);
        profile.setCurrentTerm(term);
        profile.setDivision("A");
        profile.setCreatedAt(Instant.now());

        when(studentProfileRepository.findById(101L)).thenReturn(Optional.of(profile));
        when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        mockMvc.perform(patch("/api/admin/students/101/status")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(101))
                .andExpect(jsonPath("$.studentId").value("STU-2026-001"))
                .andExpect(jsonPath("$.isActive").value(true));

        verify(userRepository, atLeastOnce()).save(argThat(u -> Boolean.TRUE.equals(u.getIsActive())));
    }

    @Test
    @DisplayName("Updating status of non-existent student returns 404 Not Found")
    void updateStatusOfNonExistentStudentReturns404() throws Exception {
        when(studentProfileRepository.findById(999L)).thenReturn(Optional.empty());

        mockMvc.perform(patch("/api/admin/students/999/status")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Student not found with ID: 999"));
    }

    @Test
    @DisplayName("Non-admin roles cannot access PATCH /api/admin/students/{id}/status (403 Forbidden)")
    void nonAdminCannotUpdateStudentStatus() throws Exception {
        mockMvc.perform(patch("/api/admin/students/101/status")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isForbidden());

        mockMvc.perform(patch("/api/admin/students/101/status")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Unauthenticated request to PATCH /api/admin/students/{id}/status returns 401 Unauthorized")
    void unauthenticatedCannotUpdateStudentStatus() throws Exception {
        mockMvc.perform(patch("/api/admin/students/101/status")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("ADMIN can create student with explicit valid academicTermId")
    void createStudentWithValidAcademicTermId_succeeds() throws Exception {
        CreateStudentRequest request = new CreateStudentRequest(
                "STU-2026-002",
                "Priya",
                "Nair",
                "priya.nair@campus.edu",
                "SecurePass123!",
                "MCA",
                "2026-2027",
                1,
                "B",
                100L
        );

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.of(semester1));
        when(academicTermRepository.findById(100L)).thenReturn(Optional.of(academicTerm1));

        when(userRepository.save(any(User.class))).thenAnswer(inv -> {
            User u = inv.getArgument(0);
            u.setId(502L);
            return u;
        });

        when(studentProfileRepository.save(any(StudentProfile.class))).thenAnswer(inv -> {
            StudentProfile sp = inv.getArgument(0);
            sp.setId(702L);
            return sp;
        });

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(702))
                .andExpect(jsonPath("$.studentId").value("STU-2026-002"))
                .andExpect(jsonPath("$.programCode").value("MCA"));
    }

    @Test
    @DisplayName("Create student with non-existent program returns 404 Not Found")
    void createStudentWithNonExistentProgram_returns404() throws Exception {
        CreateStudentRequest request = createValidRequest();
        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.empty());

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Program not found with code: MCA"));
    }

    @Test
    @DisplayName("Create student with non-existent academic year returns 404 Not Found")
    void createStudentWithNonExistentAcademicYear_returns404() throws Exception {
        CreateStudentRequest request = createValidRequest();
        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.empty());

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Academic year not found: 2026-2027"));
    }

    @Test
    @DisplayName("Create student with non-existent semester returns 404 Not Found")
    void createStudentWithNonExistentSemester_returns404() throws Exception {
        CreateStudentRequest request = createValidRequest();
        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.empty());

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Semester number not found: 1"));
    }

    @Test
    @DisplayName("Create student when academic term does not exist returns 404 Not Found")
    void createStudentWithNonExistentAcademicTerm_returns404() throws Exception {
        CreateStudentRequest request = createValidRequest();
        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.of(semester1));
        when(academicTermRepository.findByProgramAndAcademicYearAndSemester(mcaProgram, academicYear2627, semester1))
                .thenReturn(Optional.empty());

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Academic term not found for program 'MCA', academic year '2026-2027', and semester 1"));
    }

    @Test
    @DisplayName("Create student in inactive academic term returns 400 Bad Request")
    void createStudentWithInactiveAcademicTerm_returns400() throws Exception {
        CreateStudentRequest request = createValidRequest();
        AcademicTerm inactiveTerm = new AcademicTerm();
        inactiveTerm.setId(101L);
        inactiveTerm.setProgram(mcaProgram);
        inactiveTerm.setAcademicYear(academicYear2627);
        inactiveTerm.setSemester(semester1);
        inactiveTerm.setIsActive(false);

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.of(semester1));
        when(academicTermRepository.findByProgramAndAcademicYearAndSemester(mcaProgram, academicYear2627, semester1))
                .thenReturn(Optional.of(inactiveTerm));

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Cannot enroll student in inactive academic term for program 'MCA', academic year '2026-2027', semester 1"));
    }

    @Test
    @DisplayName("Create student with semester exceeding program total semesters returns 400 Bad Request")
    void createStudentWithSemesterExceedingProgramLimit_returns400() throws Exception {
        // MCA has 4 semesters, request has semester 5
        CreateStudentRequest request = new CreateStudentRequest(
                "STU-2026-003",
                "Rohan",
                "Verma",
                "rohan.verma@campus.edu",
                "Password123!",
                "MCA",
                "2026-2027",
                5,
                "A"
        );

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Semester number 5 exceeds total semesters (4) for program 'MCA'"));
    }

    @Test
    @DisplayName("Create student with academicTermId belonging to another program returns 400 Bad Request")
    void createStudentWithMismatchedAcademicTermId_returns400() throws Exception {
        Program otherProg = new Program();
        otherProg.setId(99L);
        otherProg.setCode("BBA");

        AcademicTerm otherTerm = new AcademicTerm();
        otherTerm.setId(200L);
        otherTerm.setProgram(otherProg);
        otherTerm.setAcademicYear(academicYear2627);
        otherTerm.setSemester(semester1);
        otherTerm.setIsActive(true);

        CreateStudentRequest request = new CreateStudentRequest(
                "STU-2026-004",
                "Sneha",
                "Patel",
                "sneha.patel@campus.edu",
                "Password123!",
                "MCA",
                "2026-2027",
                1,
                "A",
                200L
        );

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(studentProfileRepository.existsByStudentIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));
        when(programRepository.findByCodeIgnoreCase("MCA")).thenReturn(Optional.of(mcaProgram));
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear2627));
        when(semesterRepository.findBySemesterNumber(1)).thenReturn(Optional.of(semester1));
        when(academicTermRepository.findById(200L)).thenReturn(Optional.of(otherTerm));

        mockMvc.perform(post("/api/admin/students")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Academic term does not belong to program 'MCA'"));
    }

    @Test
    @DisplayName("Admin can permanently delete student with no protected academic records")
    void adminCanPermanentlyDeleteEligibleStudent() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");
        User userToDelete = new User();
        userToDelete.setId(500L);
        profile.setUser(userToDelete);

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(attendanceRecordRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByStudentProfileId(50L)).thenReturn(false);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(studentProfileRepository).delete(profile);
        verify(loginIdentifierRepository).deleteByUserId(500L);
        verify(userRepository).delete(userToDelete);
    }

    @Test
    @DisplayName("Admin permanent delete fails with 409 Conflict when enrollments exist")
    void adminDeleteStudentFailsWhenEnrollmentsExist() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete student 'STU-DEL-001' because academic course enrollments exist. Use account deactivation instead."));

        verify(studentProfileRepository, never()).delete(any());
        verify(userRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Admin permanent delete fails with 409 Conflict when attendance records exist")
    void adminDeleteStudentFailsWhenAttendanceRecordsExist() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(attendanceRecordRepository.existsByStudentProfileId(50L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete student 'STU-DEL-001' because attendance records exist. Use account deactivation instead."));

        verify(studentProfileRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Admin permanent delete fails with 409 Conflict when assignment submissions exist")
    void adminDeleteStudentFailsWhenAssignmentSubmissionsExist() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(attendanceRecordRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionRepository.existsByStudentProfileId(50L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete student 'STU-DEL-001' because assignment submissions exist. Use account deactivation instead."));

        verify(studentProfileRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Admin permanent delete fails with 409 Conflict when assignment submission history exists")
    void adminDeleteStudentFailsWhenAssignmentSubmissionHistoryExists() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(attendanceRecordRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByStudentProfileId(50L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete student 'STU-DEL-001' because assignment submission history exists. Use account deactivation instead."));

        verify(studentProfileRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Admin permanent delete returns 404 Not Found when student does not exist")
    void adminDeleteStudentReturns404WhenNotFound() throws Exception {
        when(studentProfileRepository.findById(999L)).thenReturn(Optional.empty());

        mockMvc.perform(delete("/api/admin/students/999")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Student not found with ID: 999"));
    }

    @Test
    @DisplayName("Unauthenticated request to delete student returns 401 Unauthorized")
    void unauthenticatedCannotDeleteStudent() throws Exception {
        mockMvc.perform(delete("/api/admin/students/50"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("Teacher role cannot delete student returns 403 Forbidden")
    void teacherCannotDeleteStudent() throws Exception {
        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("DataIntegrityViolationException during deletion maps to 409 Conflict")
    void adminDeleteStudentReturns409OnDataIntegrityViolation() throws Exception {
        StudentProfile profile = new StudentProfile();
        profile.setId(50L);
        profile.setStudentId("STU-DEL-001");
        User userToDelete = new User();
        userToDelete.setId(500L);
        profile.setUser(userToDelete);

        when(studentProfileRepository.findById(50L)).thenReturn(Optional.of(profile));
        when(enrollmentRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(attendanceRecordRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionRepository.existsByStudentProfileId(50L)).thenReturn(false);
        when(assignmentSubmissionHistoryRepository.existsByStudentProfileId(50L)).thenReturn(false);
        doThrow(new org.springframework.dao.DataIntegrityViolationException("FK constraint violation"))
                .when(studentProfileRepository).delete(profile);

        mockMvc.perform(delete("/api/admin/students/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete student 'STU-DEL-001' due to existing academic references. Use account deactivation instead."));
    }
}
