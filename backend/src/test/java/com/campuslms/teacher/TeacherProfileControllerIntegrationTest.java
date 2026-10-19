package com.campuslms.teacher;

import com.campuslms.entity.*;
import com.campuslms.repository.TeacherProfileRepository;
import com.campuslms.repository.UserRepository;
import com.campuslms.security.JwtService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.util.Optional;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class TeacherProfileControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private com.campuslms.repository.StudentProfileRepository studentProfileRepository;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private com.campuslms.repository.LoginIdentifierRepository loginIdentifierRepository;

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
    private com.campuslms.service.StudentCourseService studentCourseService;

    @MockBean
    private com.campuslms.service.TeacherAssignmentService teacherAssignmentService;

    private User teacherUser1;
    private User teacherUser2;
    private User studentUser;
    private User adminUser;
    private Role teacherRole;
    private Role studentRole;
    private Role adminRole;
    private TeacherProfile teacherProfile1;
    private TeacherProfile teacherProfile2;

    @BeforeEach
    void setUp() {
        teacherRole = new Role("TEACHER", "Teacher", "Faculty Member");
        studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        adminRole = new Role("ADMIN", "Admin", "System Administrator");

        teacherUser1 = new User();
        teacherUser1.setId(201L);
        teacherUser1.setEmail("rajesh.sharma@campus.edu");
        teacherUser1.setPasswordHash("BCRYPT_SECRET_HASH_DO_NOT_EXPOSE");
        teacherUser1.setRole(teacherRole);
        teacherUser1.setIsActive(true);

        teacherUser2 = new User();
        teacherUser2.setId(202L);
        teacherUser2.setEmail("priya.nair@campus.edu");
        teacherUser2.setPasswordHash("ANOTHER_SECRET_HASH");
        teacherUser2.setRole(teacherRole);
        teacherUser2.setIsActive(true);

        studentUser = new User();
        studentUser.setId(101L);
        studentUser.setEmail("rohan.verma@campus.edu");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        adminUser = new User();
        adminUser.setId(301L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        Department dept = new Department();
        dept.setCode("COMP_APP");
        dept.setName("Computer Applications");

        teacherProfile1 = new TeacherProfile();
        teacherProfile1.setId(1L);
        teacherProfile1.setUser(teacherUser1);
        teacherProfile1.setEmployeeId("TCH-2026-001");
        teacherProfile1.setFirstName("Rajesh");
        teacherProfile1.setLastName("Sharma");
        teacherProfile1.setDepartment(dept);
        teacherProfile1.setQualification("M.Tech, Ph.D in Computer Science");

        teacherProfile2 = new TeacherProfile();
        teacherProfile2.setId(2L);
        teacherProfile2.setUser(teacherUser2);
        teacherProfile2.setEmployeeId("TCH-2026-002");
        teacherProfile2.setFirstName("Priya");
        teacherProfile2.setLastName("Nair");
        teacherProfile2.setDepartment(dept);
        teacherProfile2.setQualification("M.Sc, M.Phil");
    }

    @Test
    @DisplayName("GET /api/teacher/profile succeeds with teacher JWT and returns full, safe profile DTO")
    void getProfile_Success() throws Exception {
        when(teacherProfileRepository.findByUserIdWithDetails(201L)).thenReturn(Optional.of(teacherProfile1));

        String token = jwtService.generateToken(teacherUser1, "TCH-2026-001");

        mockMvc.perform(get("/api/teacher/profile")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.employeeId").value("TCH-2026-001"))
                .andExpect(jsonPath("$.firstName").value("Rajesh"))
                .andExpect(jsonPath("$.lastName").value("Sharma"))
                .andExpect(jsonPath("$.fullName").value("Rajesh Sharma"))
                .andExpect(jsonPath("$.email").value("rajesh.sharma@campus.edu"))
                .andExpect(jsonPath("$.departmentCode").value("COMP_APP"))
                .andExpect(jsonPath("$.departmentName").value("Computer Applications"))
                .andExpect(jsonPath("$.qualification").value("M.Tech, Ph.D in Computer Science"))
                .andExpect(jsonPath("$.isActive").value(true))
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());
    }

    @Test
    @DisplayName("GET /api/teacher/profile strictly uses authenticated token and prevents cross-teacher access")
    void getProfile_NoCrossTeacherAccess() throws Exception {
        when(teacherProfileRepository.findByUserIdWithDetails(201L)).thenReturn(Optional.of(teacherProfile1));
        when(teacherProfileRepository.findByUserIdWithDetails(202L)).thenReturn(Optional.of(teacherProfile2));

        String token = jwtService.generateToken(teacherUser1, "TCH-2026-001");

        mockMvc.perform(get("/api/teacher/profile?employeeId=TCH-2026-002&userId=202")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.employeeId").value("TCH-2026-001"))
                .andExpect(jsonPath("$.firstName").value("Rajesh"));
    }

    @Test
    @DisplayName("GET /api/teacher/profile rejects STUDENT role with 403 Forbidden")
    void getProfile_RejectsStudentRole() throws Exception {
        String studentToken = jwtService.generateToken(studentUser, "STU-2026-003");

        mockMvc.perform(get("/api/teacher/profile")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("GET /api/teacher/profile rejects ADMIN role with 403 Forbidden")
    void getProfile_RejectsAdminRole() throws Exception {
        String adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");

        mockMvc.perform(get("/api/teacher/profile")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("GET /api/teacher/profile returns 404 when teacher profile is missing")
    void getProfile_MissingProfileReturns404() throws Exception {
        when(teacherProfileRepository.findByUserIdWithDetails(201L)).thenReturn(Optional.empty());
        when(teacherProfileRepository.findByUserId(201L)).thenReturn(Optional.empty());

        String token = jwtService.generateToken(teacherUser1, "TCH-2026-001");

        mockMvc.perform(get("/api/teacher/profile")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Teacher profile not found for user ID: 201"));
    }

    @Test
    @DisplayName("GET /api/teacher/profile rejects unauthenticated request with 401 Unauthorized")
    void getProfile_UnauthenticatedReturns401() throws Exception {
        mockMvc.perform(get("/api/teacher/profile"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Unauthorized"));
    }
}
