package com.campuslms.auth;

import com.campuslms.dto.auth.LoginRequest;
import com.campuslms.entity.LoginIdentifier;
import com.campuslms.entity.Role;
import com.campuslms.entity.User;
import com.campuslms.repository.LoginIdentifierRepository;
import com.campuslms.repository.TeacherProfileRepository;
import com.campuslms.repository.UserRepository;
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

import java.util.Optional;

import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class AuthControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private LoginIdentifierRepository loginIdentifierRepository;

    @MockBean
    private com.campuslms.service.AdminStudentService adminStudentService;

    @MockBean
    private com.campuslms.service.TeacherAttendanceService teacherAttendanceService;

    @MockBean
    private com.campuslms.service.StudentAttendanceService studentAttendanceService;

    @MockBean
    private com.campuslms.repository.StudentProfileRepository studentProfileRepository;

    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private com.campuslms.service.AdminTeacherService adminTeacherService;

    @MockBean
    private com.campuslms.service.AdminAcademicStructureService adminAcademicStructureService;

    @MockBean
    private com.campuslms.service.StudentCourseService studentCourseService;

    private User activeStudent;
    private Role studentRole;

    @BeforeEach
    void setUp() {
        studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        activeStudent = new User();
        activeStudent.setId(101L);
        activeStudent.setEmail("student101@campus.edu");
        activeStudent.setPasswordHash(passwordEncoder.encode("ValidPassword123!"));
        activeStudent.setRole(studentRole);
        activeStudent.setIsActive(true);
    }

    @Test
    @DisplayName("POST /api/auth/login succeeds with valid student ID and returns signed JWT with STUDENT role")
    void loginWithStudentIdSuccess() throws Exception {
        LoginIdentifier studentIdRecord = new LoginIdentifier();
        studentIdRecord.setUser(activeStudent);
        studentIdRecord.setIdentifierValue("STU-101");
        studentIdRecord.setIdentifierType("STUDENT_ID");

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("STU-101"))
                .thenReturn(Optional.of(studentIdRecord));

        LoginRequest request = new LoginRequest("STU-101", "ValidPassword123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.role").value("STUDENT"))
                .andExpect(jsonPath("$.userId").value(101))
                .andExpect(jsonPath("$.email").value("student101@campus.edu"))
                .andExpect(jsonPath("$.identifier").value("STU-101"));
    }

    @Test
    @DisplayName("POST /api/auth/login succeeds with college email (case-insensitive)")
    void loginWithCollegeEmailSuccess() throws Exception {
        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole(anyString()))
                .thenReturn(Optional.empty());
        when(userRepository.findByEmailIgnoreCaseWithRole(anyString()))
                .thenReturn(Optional.of(activeStudent));


        LoginRequest request = new LoginRequest("STUDENT101@CAMPUS.EDU", "ValidPassword123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.role").value("STUDENT"));
    }

    @Test
    @DisplayName("POST /api/auth/login succeeds with admin email and returns signed JWT with ADMIN role")
    void loginWithAdminCredentialsSuccess() throws Exception {
        Role adminRole = new Role("ADMIN", "Admin", "System Administrator");
        User adminUser = new User();
        adminUser.setId(1L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setPasswordHash(passwordEncoder.encode("DemoPass123!"));
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        LoginIdentifier adminIdRecord = new LoginIdentifier();
        adminIdRecord.setUser(adminUser);
        adminIdRecord.setIdentifierValue("admin@campus.edu");
        adminIdRecord.setIdentifierType("COLLEGE_EMAIL");

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("admin@campus.edu"))
                .thenReturn(Optional.of(adminIdRecord));

        LoginRequest request = new LoginRequest("admin@campus.edu", "DemoPass123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.token").isString())
                .andExpect(jsonPath("$.tokenType").value("Bearer"))
                .andExpect(jsonPath("$.role").value("ADMIN"))
                .andExpect(jsonPath("$.userId").value(1))
                .andExpect(jsonPath("$.email").value("admin@campus.edu"))
                .andExpect(jsonPath("$.identifier").value("admin@campus.edu"));
    }

    @Test
    @DisplayName("POST /api/auth/login rejects incorrect password with generic 401 error")
    void loginWithWrongPasswordFails() throws Exception {
        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("STU-101"))
                .thenReturn(Optional.empty());
        when(userRepository.findByEmailIgnoreCaseWithRole("STU-101"))
                .thenReturn(Optional.of(activeStudent));

        LoginRequest request = new LoginRequest("STU-101", "WrongPassword!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Invalid identifier or password"));
    }

    @Test
    @DisplayName("POST /api/auth/login rejects unknown identifier with identical generic 401 error")
    void loginWithUnknownIdentifierFails() throws Exception {
        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole(anyString()))
                .thenReturn(Optional.empty());
        when(userRepository.findByEmailIgnoreCaseWithRole(anyString()))
                .thenReturn(Optional.empty());

        LoginRequest request = new LoginRequest("nonexistent@campus.edu", "AnyPassword123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.message").value("Invalid identifier or password"));
    }

    @Test
    @DisplayName("POST /api/auth/login rejects deactivated account with 403 Forbidden")
    void loginWithDeactivatedAccountFails() throws Exception {
        activeStudent.setIsActive(false);

        when(loginIdentifierRepository.findByIdentifierValueIgnoreCaseWithUserAndRole("STU-101"))
                .thenReturn(Optional.empty());
        when(userRepository.findByEmailIgnoreCaseWithRole("STU-101"))
                .thenReturn(Optional.of(activeStudent));

        LoginRequest request = new LoginRequest("STU-101", "ValidPassword123!");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.message").value("Account is deactivated. Contact administration."));
    }

    @Test
    @DisplayName("POST /api/auth/login rejects blank fields with 400 Bad Request")
    void loginWithBlankFieldsFails() throws Exception {
        LoginRequest request = new LoginRequest("", "");

        mockMvc.perform(post("/api/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value("Bad Request"));
    }

    @Test
    @DisplayName("GET /api/auth/me succeeds with valid Bearer token and returns user details")
    void getMeWithValidTokenSuccess() throws Exception {
        when(userRepository.findByIdWithRole(101L)).thenReturn(Optional.of(activeStudent));

        String token = jwtService.generateToken(activeStudent, "STU-101");

        mockMvc.perform(get("/api/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.userId").value(101))
                .andExpect(jsonPath("$.email").value("student101@campus.edu"))
                .andExpect(jsonPath("$.role").value("STUDENT"))
                .andExpect(jsonPath("$.isActive").value(true));
    }

    @Test
    @DisplayName("GET /api/auth/me rejects requests without token with 401 Unauthorized")
    void getMeWithoutTokenFails() throws Exception {
        mockMvc.perform(get("/api/auth/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Unauthorized"));
    }

    @Test
    @DisplayName("GET /api/auth/me rejects tampered token with 401 Unauthorized")
    void getMeWithTamperedTokenFails() throws Exception {
        String token = jwtService.generateToken(activeStudent, "STU-101");
        String tamperedToken = token + "xyz";

        mockMvc.perform(get("/api/auth/me")
                        .header("Authorization", "Bearer " + tamperedToken))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Unauthorized"));
    }

    @Test
    @DisplayName("Role restriction: STUDENT token is rejected on /api/admin/** with 403 Forbidden")
    void studentTokenOnAdminEndpointForbidden() throws Exception {
        String token = jwtService.generateToken(activeStudent, "STU-101");

        mockMvc.perform(get("/api/admin/users")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("GET /api/health is permitted without authentication")
    void healthEndpointPermittedPublicly() throws Exception {
        mockMvc.perform(get("/api/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("UP"));
    }
}
