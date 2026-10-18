package com.campuslms.student;

import com.campuslms.entity.*;
import com.campuslms.repository.StudentProfileRepository;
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

import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class StudentProfileControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

    @MockBean
    private com.campuslms.repository.TeacherProfileRepository teacherProfileRepository;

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

    private User studentUser1;
    private User studentUser2;
    private User teacherUser;
    private User adminUser;
    private Role studentRole;
    private Role teacherRole;
    private Role adminRole;
    private StudentProfile studentProfile1;
    private StudentProfile studentProfile2;

    @BeforeEach
    void setUp() {
        studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        teacherRole = new Role("TEACHER", "Teacher", "Faculty Member");
        adminRole = new Role("ADMIN", "Admin", "System Administrator");

        studentUser1 = new User();
        studentUser1.setId(101L);
        studentUser1.setEmail("rohan.verma@campus.edu");
        studentUser1.setPasswordHash("BCRYPT_SECRET_HASH_DO_NOT_EXPOSE");
        studentUser1.setRole(studentRole);
        studentUser1.setIsActive(true);

        studentUser2 = new User();
        studentUser2.setId(102L);
        studentUser2.setEmail("saniya.khan@campus.edu");
        studentUser2.setPasswordHash("ANOTHER_SECRET_HASH");
        studentUser2.setRole(studentRole);
        studentUser2.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(201L);
        teacherUser.setEmail("teacher.sharma@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        adminUser = new User();
        adminUser.setId(301L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        Program bcaProgram = new Program();
        bcaProgram.setCode("BCA");
        bcaProgram.setName("Bachelor of Computer Applications");

        AcademicYear academicYear = new AcademicYear();
        academicYear.setName("2026-2027");

        Semester semester5 = new Semester();
        semester5.setSemesterNumber(5);

        AcademicTerm term = new AcademicTerm();
        term.setProgram(bcaProgram);
        term.setAcademicYear(academicYear);
        term.setSemester(semester5);

        studentProfile1 = new StudentProfile();
        studentProfile1.setId(1L);
        studentProfile1.setUser(studentUser1);
        studentProfile1.setStudentId("STU-2026-003");
        studentProfile1.setFirstName("Rohan");
        studentProfile1.setLastName("Verma");
        studentProfile1.setProgram(bcaProgram);
        studentProfile1.setCurrentTerm(term);
        studentProfile1.setDivision("A");

        studentProfile2 = new StudentProfile();
        studentProfile2.setId(2L);
        studentProfile2.setUser(studentUser2);
        studentProfile2.setStudentId("STU-2026-001");
        studentProfile2.setFirstName("Saniya");
        studentProfile2.setLastName("Khan");
        studentProfile2.setProgram(bcaProgram);
        studentProfile2.setCurrentTerm(term);
        studentProfile2.setDivision("B");
    }

    @Test
    @DisplayName("GET /api/student/profile succeeds with student JWT and returns full, safe profile DTO")
    void getProfile_Success() throws Exception {
        when(studentProfileRepository.findByUserIdWithDetails(101L)).thenReturn(Optional.of(studentProfile1));
        when(studentProfileRepository.findByUserId(101L)).thenReturn(Optional.of(studentProfile1));

        String token = jwtService.generateToken(studentUser1, "STU-2026-003");

        mockMvc.perform(get("/api/student/profile")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.studentId").value("STU-2026-003"))
                .andExpect(jsonPath("$.firstName").value("Rohan"))
                .andExpect(jsonPath("$.lastName").value("Verma"))
                .andExpect(jsonPath("$.collegeEmail").value("rohan.verma@campus.edu"))
                .andExpect(jsonPath("$.email").value("rohan.verma@campus.edu"))
                .andExpect(jsonPath("$.programCode").value("BCA"))
                .andExpect(jsonPath("$.programName").value("Bachelor of Computer Applications"))
                .andExpect(jsonPath("$.academicYear").value("2026-2027"))
                .andExpect(jsonPath("$.semester").value(5))
                .andExpect(jsonPath("$.semesterNumber").value(5))
                .andExpect(jsonPath("$.division").value("A"))
                .andExpect(jsonPath("$.isActive").value(true))
                // Ensure no password hashes or sensitive fields exposed
                .andExpect(jsonPath("$.password").doesNotExist())
                .andExpect(jsonPath("$.passwordHash").doesNotExist());
    }

    @Test
    @DisplayName("GET /api/student/profile strictly uses authenticated token and prevents cross-student access")
    void getProfile_NoCrossStudentAccess() throws Exception {
        // Mock both profiles
        when(studentProfileRepository.findByUserIdWithDetails(101L)).thenReturn(Optional.of(studentProfile1));
        when(studentProfileRepository.findByUserIdWithDetails(102L)).thenReturn(Optional.of(studentProfile2));

        // Authenticated as student 1 (Rohan)
        String token = jwtService.generateToken(studentUser1, "STU-2026-003");

        // Attempt to pass student 2's ID via query parameter or header - backend must ignore and return student 1's profile
        mockMvc.perform(get("/api/student/profile?studentId=STU-2026-001&userId=102")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.studentId").value("STU-2026-003"))
                .andExpect(jsonPath("$.firstName").value("Rohan"));
    }

    @Test
    @DisplayName("GET /api/student/profile rejects TEACHER role with 403 Forbidden")
    void getProfile_RejectsTeacherRole() throws Exception {
        String teacherToken = jwtService.generateToken(teacherUser, "TCH-001");

        mockMvc.perform(get("/api/student/profile")
                        .header("Authorization", "Bearer " + teacherToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("GET /api/student/profile rejects ADMIN role with 403 Forbidden")
    void getProfile_RejectsAdminRole() throws Exception {
        String adminToken = jwtService.generateToken(adminUser, "admin@campus.edu");

        mockMvc.perform(get("/api/student/profile")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("GET /api/student/profile returns 404 when student profile is missing")
    void getProfile_MissingProfileReturns404() throws Exception {
        when(studentProfileRepository.findByUserIdWithDetails(101L)).thenReturn(Optional.empty());
        when(studentProfileRepository.findByUserId(101L)).thenReturn(Optional.empty());

        String token = jwtService.generateToken(studentUser1, "STU-2026-003");

        mockMvc.perform(get("/api/student/profile")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.error").value("Not Found"))
                .andExpect(jsonPath("$.message").value("Student profile not found for user ID: 101"));
    }

    @Test
    @DisplayName("GET /api/student/profile rejects unauthenticated request with 401 Unauthorized")
    void getProfile_UnauthenticatedReturns401() throws Exception {
        mockMvc.perform(get("/api/student/profile"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.error").value("Unauthorized"));
    }
}
