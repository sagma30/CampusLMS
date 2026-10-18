package com.campuslms.admin;

import com.campuslms.dto.admin.AssignTeacherRequest;
import com.campuslms.dto.admin.ReplaceTeacherRequest;
import com.campuslms.dto.admin.UpdateCourseTeacherRequest;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.security.JwtService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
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

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AdminTeacherAssignmentIntegrationTest {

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
    private Program program;
    private AcademicYear academicYear;
    private Semester semester;
    private AcademicTerm activeTerm;
    private AcademicTerm inactiveTerm;
    private Course course;
    private CourseOffering offering;
    private CourseOffering inactiveOffering;

    private User activeTeacherUser1;
    private User activeTeacherUser2;
    private User inactiveTeacherUser;
    private TeacherProfile teacher1;
    private TeacherProfile teacher2;
    private TeacherProfile inactiveTeacher;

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
        department.setCode("CA");
        department.setName("Computer Applications");

        program = new Program();
        program.setId(20L);
        program.setCode("BCA");
        program.setName("Bachelor of Computer Applications");
        program.setDepartment(department);
        program.setDegreeType("UNDERGRADUATE");
        program.setTotalSemesters(6);

        academicYear = new AcademicYear();
        academicYear.setId(30L);
        academicYear.setName("2026-2027");
        academicYear.setStartDate(LocalDate.of(2026, 7, 1));
        academicYear.setEndDate(LocalDate.of(2027, 6, 30));
        academicYear.setIsCurrent(true);

        semester = new Semester();
        semester.setId(40L);
        semester.setSemesterNumber(5);
        semester.setTermType("ODD");

        activeTerm = new AcademicTerm();
        activeTerm.setId(50L);
        activeTerm.setProgram(program);
        activeTerm.setAcademicYear(academicYear);
        activeTerm.setSemester(semester);
        activeTerm.setStartDate(LocalDate.of(2026, 7, 1));
        activeTerm.setEndDate(LocalDate.of(2026, 12, 31));
        activeTerm.setIsActive(true);

        inactiveTerm = new AcademicTerm();
        inactiveTerm.setId(51L);
        inactiveTerm.setProgram(program);
        inactiveTerm.setAcademicYear(academicYear);
        inactiveTerm.setSemester(semester);
        inactiveTerm.setStartDate(LocalDate.of(2025, 7, 1));
        inactiveTerm.setEndDate(LocalDate.of(2025, 12, 31));
        inactiveTerm.setIsActive(false);

        course = new Course();
        course.setId(60L);
        course.setCode("MJ-301-JP");
        course.setName("Java Programming");
        course.setDepartment(department);
        course.setProgram(program);
        course.setCourseType("THEORY");
        course.setCredits(4);

        offering = new CourseOffering();
        offering.setId(100L);
        offering.setCourse(course);
        offering.setAcademicTerm(activeTerm);
        offering.setCreatedAt(Instant.now());

        inactiveOffering = new CourseOffering();
        inactiveOffering.setId(101L);
        inactiveOffering.setCourse(course);
        inactiveOffering.setAcademicTerm(inactiveTerm);
        inactiveOffering.setCreatedAt(Instant.now());

        when(courseOfferingRepository.findById(100L)).thenReturn(Optional.of(offering));
        when(courseOfferingRepository.existsById(100L)).thenReturn(true);
        when(courseOfferingRepository.findById(101L)).thenReturn(Optional.of(inactiveOffering));
        when(courseOfferingRepository.existsById(101L)).thenReturn(true);
        when(courseOfferingRepository.findById(999L)).thenReturn(Optional.empty());
        when(courseOfferingRepository.existsById(999L)).thenReturn(false);

        activeTeacherUser1 = new User();
        activeTeacherUser1.setId(101L);
        activeTeacherUser1.setEmail("shubhangi.phade@met.edu");
        activeTeacherUser1.setIsActive(true);

        teacher1 = new TeacherProfile();
        teacher1.setId(201L);
        teacher1.setUser(activeTeacherUser1);
        teacher1.setEmployeeId("FAC-001");
        teacher1.setFirstName("Shubhangi");
        teacher1.setLastName("Phade");
        teacher1.setDepartment(department);

        activeTeacherUser2 = new User();
        activeTeacherUser2.setId(102L);
        activeTeacherUser2.setEmail("nikhil.deshmukh@met.edu");
        activeTeacherUser2.setIsActive(true);

        teacher2 = new TeacherProfile();
        teacher2.setId(202L);
        teacher2.setUser(activeTeacherUser2);
        teacher2.setEmployeeId("FAC-002");
        teacher2.setFirstName("Nikhil");
        teacher2.setLastName("Deshmukh");
        teacher2.setDepartment(department);

        inactiveTeacherUser = new User();
        inactiveTeacherUser.setId(103L);
        inactiveTeacherUser.setEmail("retired.prof@met.edu");
        inactiveTeacherUser.setIsActive(false);

        inactiveTeacher = new TeacherProfile();
        inactiveTeacher.setId(203L);
        inactiveTeacher.setUser(inactiveTeacherUser);
        inactiveTeacher.setEmployeeId("FAC-003");
        inactiveTeacher.setFirstName("Retired");
        inactiveTeacher.setLastName("Professor");
        inactiveTeacher.setDepartment(department);

        when(teacherProfileRepository.findById(201L)).thenReturn(Optional.of(teacher1));
        when(teacherProfileRepository.existsById(201L)).thenReturn(true);
        when(teacherProfileRepository.findById(202L)).thenReturn(Optional.of(teacher2));
        when(teacherProfileRepository.existsById(202L)).thenReturn(true);
        when(teacherProfileRepository.findById(203L)).thenReturn(Optional.of(inactiveTeacher));
        when(teacherProfileRepository.existsById(203L)).thenReturn(true);
        when(teacherProfileRepository.findById(999L)).thenReturn(Optional.empty());
        when(teacherProfileRepository.existsById(999L)).thenReturn(false);
    }

    // =========================================================================
    // 1. ROLE-BASED AUTHORIZATION TESTS
    // =========================================================================

    @Test
    @DisplayName("Unauthenticated request to list teachers for offering returns 401 Unauthorized")
    void testGetTeachersForOffering_unauthenticated() throws Exception {
        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/teachers"))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("Student token attempting to assign teacher returns 403 Forbidden")
    void testAssignTeacher_studentForbidden() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Teacher token attempting to assign teacher returns 403 Forbidden")
    void testAssignTeacher_teacherForbidden() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Student token attempting to remove teacher returns 403 Forbidden")
    void testRemoveTeacher_studentForbidden() throws Exception {
        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + studentToken))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Teacher token attempting to replace teacher returns 403 Forbidden")
    void testReplaceTeacher_teacherForbidden() throws Exception {
        ReplaceTeacherRequest req = new ReplaceTeacherRequest(202L, true);

        mockMvc.perform(put("/api/admin/academic-structure/offerings/100/teachers/201/replace")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("Student token attempting to update primary flag returns 403 Forbidden")
    void testUpdatePrimary_studentForbidden() throws Exception {
        UpdateCourseTeacherRequest req = new UpdateCourseTeacherRequest(true);

        mockMvc.perform(patch("/api/admin/academic-structure/offerings/100/teachers/201/primary")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isForbidden());
    }

    // =========================================================================
    // 2. REFERENCE VALIDATION TESTS
    // =========================================================================

    @Test
    @DisplayName("Assigning teacher to non-existent course offering returns 404 Not Found")
    void testAssignTeacher_offeringNotFound() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/999/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Course offering not found with ID: 999"));
    }

    @Test
    @DisplayName("Assigning non-existent teacher to course offering returns 404 Not Found")
    void testAssignTeacher_teacherNotFound() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(999L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Teacher profile not found with ID: 999"));
    }

    @Test
    @DisplayName("Removing teacher from non-existent course offering returns 404 Not Found")
    void testRemoveTeacher_offeringNotFound() throws Exception {
        mockMvc.perform(delete("/api/admin/academic-structure/offerings/999/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Course offering not found with ID: 999"));
    }

    @Test
    @DisplayName("Removing non-existent teacher returns 404 Not Found")
    void testRemoveTeacher_teacherNotFound() throws Exception {
        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/999")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Teacher profile not found with ID: 999"));
    }

    @Test
    @DisplayName("Removing teacher not assigned to offering returns 404 Not Found")
    void testRemoveTeacher_assignmentNotFound() throws Exception {
        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.empty());

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.message").value("Teacher assignment not found for course offering ID 100 and teacher profile ID 201"));
    }

    // =========================================================================
    // 3. ACTIVE STATUS & DUPLICATE VALIDATION TESTS
    // =========================================================================

    @Test
    @DisplayName("Assigning teacher to course offering in inactive academic term returns 400 Bad Request")
    void testAssignTeacher_inactiveTerm() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/101/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Cannot assign teacher to course offering in an inactive academic term (ID: 51)"));
    }

    @Test
    @DisplayName("Assigning inactive teacher returns 400 Bad Request")
    void testAssignTeacher_inactiveTeacher() throws Exception {
        AssignTeacherRequest req = new AssignTeacherRequest(203L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Cannot assign inactive teacher 'Retired Professor' (Employee ID: FAC-003) to course offering"));
    }

    @Test
    @DisplayName("Assigning duplicate teacher to same course offering returns 409 Conflict")
    void testAssignTeacher_duplicateAssignment() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(true);

        AssignTeacherRequest req = new AssignTeacherRequest(201L, false);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Teacher 'Shubhangi Phade' is already assigned to this course offering"));
    }

    // =========================================================================
    // 4. SUCCESSFUL ASSIGNMENT & PRIMARY CONSTRAINT TESTS
    // =========================================================================

    @Test
    @DisplayName("Admin assigns teacher as primary successfully (201 Created)")
    void testAssignTeacher_asPrimarySuccess() throws Exception {
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(100L)).thenReturn(Optional.empty());

        when(courseTeacherRepository.save(any(CourseTeacher.class))).thenAnswer(invocation -> {
            CourseTeacher ct = invocation.getArgument(0);
            ct.setId(301L);
            return ct;
        });

        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(301))
                .andExpect(jsonPath("$.courseOfferingId").value(100))
                .andExpect(jsonPath("$.courseCode").value("MJ-301-JP"))
                .andExpect(jsonPath("$.teacherProfileId").value(201))
                .andExpect(jsonPath("$.teacherEmployeeId").value("FAC-001"))
                .andExpect(jsonPath("$.teacherFullName").value("Shubhangi Phade"))
                .andExpect(jsonPath("$.isPrimary").value(true));
    }

    @Test
    @DisplayName("Assigning new primary teacher automatically demotes previous primary teacher")
    void testAssignTeacher_demotesPreviousPrimary() throws Exception {
        CourseTeacher prevPrimary = new CourseTeacher();
        prevPrimary.setId(300L);
        prevPrimary.setCourseOffering(offering);
        prevPrimary.setTeacherProfile(teacher2);
        prevPrimary.setIsPrimary(true);

        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(100L)).thenReturn(Optional.of(prevPrimary));

        when(courseTeacherRepository.save(any(CourseTeacher.class))).thenAnswer(invocation -> {
            CourseTeacher ct = invocation.getArgument(0);
            if (ct.getId() == null) ct.setId(301L);
            return ct;
        });

        AssignTeacherRequest req = new AssignTeacherRequest(201L, true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.isPrimary").value(true));

        assertFalse(prevPrimary.getIsPrimary(), "Previous primary teacher must be demoted to isPrimary = false");
        verify(courseTeacherRepository, times(2)).save(any(CourseTeacher.class));
    }

    // =========================================================================
    // 5. HISTORICAL RECORD SAFETY TESTS (REMOVAL & REPLACEMENT)
    // =========================================================================

    @Test
    @DisplayName("Removing teacher rejected with 409 Conflict when teacher has conducted lecture sessions")
    void testRemoveTeacher_rejectedDueToLectureSessions() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(ct));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot remove teacher assignment: Teacher has conducted lecture sessions and recorded attendance for this course offering"));

        verify(courseTeacherRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Removing teacher rejected with 409 Conflict when teacher has marked attendance records")
    void testRemoveTeacher_rejectedDueToAttendanceRecords() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(ct));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(100L, 201L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot remove teacher assignment: Teacher has marked attendance records for this course offering"));

        verify(courseTeacherRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Removing teacher rejected with 409 Conflict when teacher has scheduled timetable entries")
    void testRemoveTeacher_rejectedDueToTimetableEntries() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(ct));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(100L, 201L)).thenReturn(false);
        when(timetableEntryRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot remove teacher assignment: Teacher has scheduled timetable entries for this course offering"));

        verify(courseTeacherRepository, never()).delete(any());
    }

    @Test
    @DisplayName("Removing unreferenced teacher succeeds (204 No Content)")
    void testRemoveTeacher_successWhenUnreferenced() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(ct));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(100L, 201L)).thenReturn(false);
        when(timetableEntryRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/100/teachers/201")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(courseTeacherRepository, times(1)).delete(ct);
    }

    @Test
    @DisplayName("Replacing teacher rejected with 409 Conflict when current teacher has conducted lecture sessions")
    void testReplaceTeacher_rejectedDueToHistoricalLectures() throws Exception {
        CourseTeacher currentCt = new CourseTeacher();
        currentCt.setId(301L);
        currentCt.setCourseOffering(offering);
        currentCt.setTeacherProfile(teacher1);
        currentCt.setIsPrimary(true);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(currentCt));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(true);

        ReplaceTeacherRequest req = new ReplaceTeacherRequest(202L, true);

        mockMvc.perform(put("/api/admin/academic-structure/offerings/100/teachers/201/replace")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot replace teacher assignment: Current teacher has conducted lecture sessions and recorded attendance for this course offering. Co-assign the new teacher instead"));
    }

    @Test
    @DisplayName("Replacing unreferenced teacher with valid active teacher succeeds (200 OK)")
    void testReplaceTeacher_successWhenUnreferenced() throws Exception {
        CourseTeacher currentCt = new CourseTeacher();
        currentCt.setId(301L);
        currentCt.setCourseOffering(offering);
        currentCt.setTeacherProfile(teacher1);
        currentCt.setIsPrimary(true);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(currentCt));
        when(lectureSessionRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(attendanceRecordRepository.existsByCourseOfferingIdAndMarkedByTeacherId(100L, 201L)).thenReturn(false);
        when(timetableEntryRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(false);
        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(100L, 202L)).thenReturn(false);
        when(courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(100L)).thenReturn(Optional.of(currentCt));

        when(courseTeacherRepository.save(any(CourseTeacher.class))).thenAnswer(invocation -> invocation.getArgument(0));

        ReplaceTeacherRequest req = new ReplaceTeacherRequest(202L, true);

        mockMvc.perform(put("/api/admin/academic-structure/offerings/100/teachers/201/replace")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.teacherProfileId").value(202))
                .andExpect(jsonPath("$.teacherEmployeeId").value("FAC-002"))
                .andExpect(jsonPath("$.teacherFullName").value("Nikhil Deshmukh"))
                .andExpect(jsonPath("$.isPrimary").value(true));
    }

    // =========================================================================
    // 6. TOGGLE PRIMARY STATUS & QUERIES
    // =========================================================================

    @Test
    @DisplayName("Admin patches teacher primary status successfully (200 OK)")
    void testUpdatePrimaryStatus_success() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);
        ct.setIsPrimary(false);

        when(courseTeacherRepository.findByCourseOfferingIdAndTeacherProfileId(100L, 201L)).thenReturn(Optional.of(ct));
        when(courseTeacherRepository.findByCourseOfferingIdAndIsPrimaryTrue(100L)).thenReturn(Optional.empty());
        when(courseTeacherRepository.save(any(CourseTeacher.class))).thenAnswer(invocation -> invocation.getArgument(0));

        UpdateCourseTeacherRequest req = new UpdateCourseTeacherRequest(true);

        mockMvc.perform(patch("/api/admin/academic-structure/offerings/100/teachers/201/primary")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(req)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.isPrimary").value(true));
    }

    @Test
    @DisplayName("Admin lists teachers assigned to a course offering")
    void testGetTeachersForOffering_success() throws Exception {
        CourseTeacher ct1 = new CourseTeacher();
        ct1.setId(301L);
        ct1.setCourseOffering(offering);
        ct1.setTeacherProfile(teacher1);
        ct1.setIsPrimary(true);

        CourseTeacher ct2 = new CourseTeacher();
        ct2.setId(302L);
        ct2.setCourseOffering(offering);
        ct2.setTeacherProfile(teacher2);
        ct2.setIsPrimary(false);

        when(courseTeacherRepository.findWithDetailsByCourseOfferingId(100L)).thenReturn(List.of(ct1, ct2));

        mockMvc.perform(get("/api/admin/academic-structure/offerings/100/teachers")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(2)))
                .andExpect(jsonPath("$[0].teacherEmployeeId").value("FAC-001"))
                .andExpect(jsonPath("$[0].isPrimary").value(true))
                .andExpect(jsonPath("$[1].teacherEmployeeId").value("FAC-002"))
                .andExpect(jsonPath("$[1].isPrimary").value(false));
    }

    @Test
    @DisplayName("Admin lists course offerings assigned to a specific teacher")
    void testGetOfferingsForTeacher_success() throws Exception {
        CourseTeacher ct = new CourseTeacher();
        ct.setId(301L);
        ct.setCourseOffering(offering);
        ct.setTeacherProfile(teacher1);
        ct.setIsPrimary(true);

        when(courseTeacherRepository.findWithDetailsByTeacherProfileId(201L)).thenReturn(List.of(ct));

        mockMvc.perform(get("/api/admin/academic-structure/teachers/201/offerings")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].courseOfferingId").value(100))
                .andExpect(jsonPath("$[0].courseCode").value("MJ-301-JP"))
                .andExpect(jsonPath("$[0].isPrimary").value(true));
    }
}
