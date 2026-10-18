package com.campuslms.admin;

import com.campuslms.dto.admin.CreateTeacherRequest;
import com.campuslms.dto.admin.UpdateTeacherRequest;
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

import java.time.Instant;
import java.util.List;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AdminTeacherControllerIntegrationTest {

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
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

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
    private com.campuslms.service.TeacherAttendanceService teacherAttendanceService;

    @MockBean
    private com.campuslms.service.StudentAttendanceService studentAttendanceService;

    @MockBean
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    @MockBean
    private com.campuslms.service.StudentCourseService studentCourseService;

    private User adminUser;
    private User studentUser;
    private User teacherUser;
    private Role adminRole;
    private Role studentRole;
    private Role teacherRole;
    private Department caDepartment;
    private Department itDepartment;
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

        caDepartment = new Department();
        caDepartment.setId(10L);
        caDepartment.setCode("CA");
        caDepartment.setName("Computer Applications");

        itDepartment = new Department();
        itDepartment.setId(11L);
        itDepartment.setCode("IT");
        itDepartment.setName("Information Technology");

        adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");
        studentToken = jwtService.generateToken(studentUser, "student@campus.edu");
        teacherToken = jwtService.generateToken(teacherUser, "teacher@campus.edu");
    }

    private TeacherProfile createSampleProfile(Long id, String employeeId, String firstName, String lastName, boolean active) {
        User u = new User();
        u.setId(id + 100);
        u.setEmail(firstName.toLowerCase() + "." + lastName.toLowerCase() + "@campus.edu");
        u.setRole(teacherRole);
        u.setIsActive(active);

        TeacherProfile tp = new TeacherProfile();
        tp.setId(id);
        tp.setUser(u);
        tp.setEmployeeId(employeeId);
        tp.setFirstName(firstName);
        tp.setLastName(lastName);
        tp.setDepartment(caDepartment);
        tp.setQualification("M.Tech Computer Science");
        tp.setCreatedAt(Instant.now());
        tp.setUpdatedAt(Instant.now());
        return tp;
    }

    @Test
    @DisplayName("ADMIN can get all registered faculty with department details")
    void adminCanGetAllTeachers() throws Exception {
        TeacherProfile tp1 = createSampleProfile(101L, "TCH-2026-001", "Rajesh", "Sharma", true);
        TeacherProfile tp2 = createSampleProfile(102L, "TCH-2026-002", "Priya", "Nair", false);

        when(teacherProfileRepository.findAllWithDetails()).thenReturn(List.of(tp1, tp2));

        mockMvc.perform(get("/api/admin/teachers")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].employeeId").value("TCH-2026-001"))
                .andExpect(jsonPath("$[0].firstName").value("Rajesh"))
                .andExpect(jsonPath("$[0].lastName").value("Sharma"))
                .andExpect(jsonPath("$[0].departmentCode").value("CA"))
                .andExpect(jsonPath("$[0].departmentName").value("Computer Applications"))
                .andExpect(jsonPath("$[0].qualification").value("M.Tech Computer Science"))
                .andExpect(jsonPath("$[0].isActive").value(true))
                .andExpect(jsonPath("$[1].employeeId").value("TCH-2026-002"))
                .andExpect(jsonPath("$[1].isActive").value(false))
                .andExpect(jsonPath("$[0].password").doesNotExist())
                .andExpect(jsonPath("$[0].passwordHash").doesNotExist());
    }

    @Test
    @DisplayName("ADMIN can get faculty details by ID")
    void adminCanGetTeacherById() throws Exception {
        TeacherProfile tp = createSampleProfile(101L, "TCH-2026-001", "Rajesh", "Sharma", true);
        when(teacherProfileRepository.findByIdWithDetails(101L)).thenReturn(Optional.of(tp));

        mockMvc.perform(get("/api/admin/teachers/101")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(101))
                .andExpect(jsonPath("$.employeeId").value("TCH-2026-001"))
                .andExpect(jsonPath("$.fullName").value("Rajesh Sharma"))
                .andExpect(jsonPath("$.departmentCode").value("CA"));
    }

    @Test
    @DisplayName("Getting non-existent faculty by ID returns 404 Not Found")
    void getNonExistentTeacherReturns404() throws Exception {
        when(teacherProfileRepository.findByIdWithDetails(999L)).thenReturn(Optional.empty());

        mockMvc.perform(get("/api/admin/teachers/999")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"));
    }

    @Test
    @DisplayName("ADMIN can provision new faculty account with BCrypt hash and identifiers")
    void adminCanCreateTeacherSuccessfully() throws Exception {
        CreateTeacherRequest request = new CreateTeacherRequest(
                "TCH-2026-005", "Anita", "Deshmukh", "anita.deshmukh@campus.edu",
                "TeacherPass123!", "CA", "Ph.D in AI & Data Science"
        );

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(teacherProfileRepository.existsByEmployeeIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("TEACHER")).thenReturn(Optional.of(teacherRole));
        when(departmentRepository.findByCodeIgnoreCase("CA")).thenReturn(Optional.of(caDepartment));

        when(userRepository.save(any(User.class))).thenAnswer(inv -> {
            User u = inv.getArgument(0);
            u.setId(701L);
            return u;
        });

        when(teacherProfileRepository.save(any(TeacherProfile.class))).thenAnswer(inv -> {
            TeacherProfile tp = inv.getArgument(0);
            tp.setId(801L);
            return tp;
        });

        mockMvc.perform(post("/api/admin/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(801))
                .andExpect(jsonPath("$.userId").value(701))
                .andExpect(jsonPath("$.employeeId").value("TCH-2026-005"))
                .andExpect(jsonPath("$.firstName").value("Anita"))
                .andExpect(jsonPath("$.lastName").value("Deshmukh"))
                .andExpect(jsonPath("$.email").value("anita.deshmukh@campus.edu"))
                .andExpect(jsonPath("$.departmentCode").value("CA"))
                .andExpect(jsonPath("$.qualification").value("Ph.D in AI & Data Science"))
                .andExpect(jsonPath("$.isActive").value(true))
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());

        // Verify password was BCrypt encoded
        verify(userRepository).save(argThat(savedUser ->
                savedUser.getPasswordHash() != null
                && passwordEncoder.matches("TeacherPass123!", savedUser.getPasswordHash())
        ));

        // Verify EMPLOYEE_ID login identifier was created
        verify(loginIdentifierRepository, atLeastOnce()).save(argThat(idRec ->
                "TCH-2026-005".equals(idRec.getIdentifierValue())
                && "EMPLOYEE_ID".equals(idRec.getIdentifierType())
        ));
    }

    @Test
    @DisplayName("Created faculty member can log in through POST /api/auth/login")
    void createdTeacherCanLogin() throws Exception {
        User createdUser = new User();
        createdUser.setId(701L);
        createdUser.setEmail("anita.deshmukh@campus.edu");
        createdUser.setPasswordHash(passwordEncoder.encode("TeacherPass123!"));
        createdUser.setRole(teacherRole);
        createdUser.setIsActive(true);

        LoginIdentifier empIdentifier = new LoginIdentifier();
        empIdentifier.setUser(createdUser);
        empIdentifier.setIdentifierValue("TCH-2026-005");
        empIdentifier.setIdentifierType("EMPLOYEE_ID");

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("TCH-2026-005"))
                .thenReturn(Optional.of(empIdentifier));

        LoginRequest loginRequest = new LoginRequest("TCH-2026-005", "TeacherPass123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginRequest)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.role").value("TEACHER"))
                .andExpect(jsonPath("$.userId").value(701))
                .andExpect(jsonPath("$.identifier").value("TCH-2026-005"));
    }

    @Test
    @DisplayName("ADMIN can edit faculty details (name, department, qualification)")
    void adminCanUpdateTeacherDetails() throws Exception {
        TeacherProfile tp = createSampleProfile(101L, "TCH-2026-001", "Rajesh", "Sharma", true);
        when(teacherProfileRepository.findByIdWithDetails(101L)).thenReturn(Optional.of(tp));
        when(departmentRepository.findByCodeIgnoreCase("IT")).thenReturn(Optional.of(itDepartment));
        when(teacherProfileRepository.save(any(TeacherProfile.class))).thenAnswer(inv -> inv.getArgument(0));

        UpdateTeacherRequest request = new UpdateTeacherRequest("Rajesh", "Kumar Sharma", "IT", "Ph.D in Cloud Computing");

        mockMvc.perform(put("/api/admin/teachers/101")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.id").value(101))
                .andExpect(jsonPath("$.employeeId").value("TCH-2026-001")) // Preserved immutable
                .andExpect(jsonPath("$.lastName").value("Kumar Sharma"))
                .andExpect(jsonPath("$.departmentCode").value("IT"))
                .andExpect(jsonPath("$.qualification").value("Ph.D in Cloud Computing"));
    }

    @Test
    @DisplayName("ADMIN can deactivate and reactivate faculty account")
    void adminCanDeactivateAndReactivateTeacher() throws Exception {
        TeacherProfile tp = createSampleProfile(101L, "TCH-2026-001", "Rajesh", "Sharma", true);
        when(teacherProfileRepository.findByIdWithDetails(101L)).thenReturn(Optional.of(tp));
        when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        // Deactivate
        mockMvc.perform(patch("/api/admin/teachers/101/status")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": false}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isActive").value(false));

        // Reactivate
        mockMvc.perform(patch("/api/admin/teachers/101/status")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"isActive\": true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isActive").value(true));
    }

    @Test
    @DisplayName("Deactivated faculty login is rejected with 403 Forbidden")
    void deactivatedTeacherLoginFails() throws Exception {
        User deactivatedTeacher = new User();
        deactivatedTeacher.setId(901L);
        deactivatedTeacher.setEmail("inactive.teacher@campus.edu");
        deactivatedTeacher.setPasswordHash(passwordEncoder.encode("Pass123!"));
        deactivatedTeacher.setRole(teacherRole);
        deactivatedTeacher.setIsActive(false);

        LoginIdentifier empIdentifier = new LoginIdentifier();
        empIdentifier.setUser(deactivatedTeacher);
        empIdentifier.setIdentifierValue("TCH-2026-999");
        empIdentifier.setIdentifierType("EMPLOYEE_ID");

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("TCH-2026-999"))
                .thenReturn(Optional.of(empIdentifier));

        LoginRequest loginRequest = new LoginRequest("TCH-2026-999", "Pass123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(loginRequest)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.message").value("Account is deactivated. Contact administration."));
    }

    @Test
    @DisplayName("Duplicate employee ID or email is rejected with 409 Conflict")
    void duplicateTeacherRejected() throws Exception {
        CreateTeacherRequest request = new CreateTeacherRequest(
                "TCH-2026-001", "Rajesh", "Sharma", "rajesh.sharma@campus.edu",
                "Pass12345!", "CA", null
        );

        when(userRepository.existsByEmailIgnoreCase("rajesh.sharma@campus.edu")).thenReturn(true);

        mockMvc.perform(post("/api/admin/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Email is already registered: rajesh.sharma@campus.edu"));
    }

    @Test
    @DisplayName("Invalid department code is rejected with 400 Bad Request")
    void invalidDepartmentRejected() throws Exception {
        CreateTeacherRequest request = new CreateTeacherRequest(
                "TCH-2026-099", "Test", "Teacher", "test.teacher@campus.edu",
                "Pass12345!", "NON_EXISTENT", null
        );

        when(userRepository.existsByEmailIgnoreCase(anyString())).thenReturn(false);
        when(teacherProfileRepository.existsByEmployeeIdIgnoreCase(anyString())).thenReturn(false);
        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(false);
        when(roleRepository.findByCode("TEACHER")).thenReturn(Optional.of(teacherRole));
        when(departmentRepository.findByCodeIgnoreCase("NON_EXISTENT")).thenReturn(Optional.empty());

        mockMvc.perform(post("/api/admin/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Department not found with code: NON_EXISTENT"));
    }

    @Test
    @DisplayName("ADMIN can get departments list")
    void adminCanGetDepartments() throws Exception {
        when(departmentRepository.findAll()).thenReturn(List.of(caDepartment, itDepartment));

        mockMvc.perform(get("/api/admin/departments")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].code").value("CA"))
                .andExpect(jsonPath("$[1].code").value("IT"));
    }

    @Test
    @DisplayName("Non-admin roles cannot access admin teacher endpoints (403 Forbidden)")
    void nonAdminCannotAccessTeacherEndpoints() throws Exception {
        mockMvc.perform(get("/api/admin/teachers")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/admin/teachers")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(get("/api/admin/departments")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Unauthenticated request returns 401 Unauthorized")
    void unauthenticatedCannotAccessTeacherEndpoints() throws Exception {
        mockMvc.perform(get("/api/admin/teachers"))
                .andExpect(status().isUnauthorized());

        mockMvc.perform(get("/api/admin/departments"))
                .andExpect(status().isUnauthorized());
    }
}
