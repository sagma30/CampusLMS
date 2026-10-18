package com.campuslms.admin;

import com.campuslms.dto.admin.*;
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
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
class AdminAcademicStructureControllerIntegrationTest {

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

    private Department caDepartment;
    private Program bcaProgram;
    private Program mcaProgram;
    private AcademicYear academicYear2026;
    private Semester sem5;
    private AcademicTerm academicTerm;
    private Course javaCourse;
    private CourseOffering courseOffering;

    @BeforeEach
    void setUp() {
        Role adminRole = new Role("ADMIN", "Administrator", "Administrator role");
        Role studentRole = new Role("STUDENT", "Student", "Student role");
        Role teacherRole = new Role("TEACHER", "Teacher", "Teacher role");

        adminUser = new User();
        adminUser.setId(1L);
        adminUser.setEmail("admin@met.edu");
        adminUser.setPasswordHash("hashed_pwd");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        studentUser = new User();
        studentUser.setId(2L);
        studentUser.setEmail("student@met.edu");
        studentUser.setPasswordHash("hashed_pwd");
        studentUser.setRole(studentRole);
        studentUser.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(3L);
        teacherUser.setEmail("teacher@met.edu");
        teacherUser.setPasswordHash("hashed_pwd");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        when(userRepository.findById(1L)).thenReturn(Optional.of(adminUser));
        when(userRepository.findById(2L)).thenReturn(Optional.of(studentUser));
        when(userRepository.findById(3L)).thenReturn(Optional.of(teacherUser));

        when(userRepository.findByEmailIgnoreCase("admin@met.edu")).thenReturn(Optional.of(adminUser));
        when(userRepository.findByEmailIgnoreCase("student@met.edu")).thenReturn(Optional.of(studentUser));
        when(userRepository.findByEmailIgnoreCase("teacher@met.edu")).thenReturn(Optional.of(teacherUser));

        adminToken = jwtService.generateToken(adminUser, "admin@met.edu");
        studentToken = jwtService.generateToken(studentUser, "student@met.edu");
        teacherToken = jwtService.generateToken(teacherUser, "teacher@met.edu");

        caDepartment = new Department();
        caDepartment.setId(1L);
        caDepartment.setCode("CA");
        caDepartment.setName("Computer Applications");
        caDepartment.setCreatedAt(Instant.parse("2026-01-01T00:00:00Z"));
        caDepartment.setUpdatedAt(Instant.parse("2026-01-01T00:00:00Z"));

        bcaProgram = new Program();
        bcaProgram.setId(10L);
        bcaProgram.setCode("BCA");
        bcaProgram.setName("Bachelor of Computer Applications");
        bcaProgram.setDegreeType("UNDERGRADUATE");
        bcaProgram.setTotalSemesters(6);
        bcaProgram.setDepartment(caDepartment);
        bcaProgram.setCreatedAt(Instant.parse("2026-01-01T00:00:00Z"));
        bcaProgram.setUpdatedAt(Instant.parse("2026-01-01T00:00:00Z"));

        mcaProgram = new Program();
        mcaProgram.setId(11L);
        mcaProgram.setCode("MCA");
        mcaProgram.setName("Master of Computer Applications");
        mcaProgram.setDegreeType("POSTGRADUATE");
        mcaProgram.setTotalSemesters(4);
        mcaProgram.setDepartment(caDepartment);
        mcaProgram.setCreatedAt(Instant.parse("2026-01-01T00:00:00Z"));
        mcaProgram.setUpdatedAt(Instant.parse("2026-01-01T00:00:00Z"));

        academicYear2026 = new AcademicYear();
        academicYear2026.setId(20L);
        academicYear2026.setName("2026-2027");
        academicYear2026.setStartDate(LocalDate.of(2026, 7, 1));
        academicYear2026.setEndDate(LocalDate.of(2027, 6, 30));
        academicYear2026.setIsCurrent(true);
        academicYear2026.setCreatedAt(Instant.parse("2026-01-01T00:00:00Z"));

        sem5 = new Semester();
        sem5.setId(30L);
        sem5.setSemesterNumber(5);
        sem5.setTermType("ODD");
        sem5.setCreatedAt(Instant.parse("2026-01-01T00:00:00Z"));

        academicTerm = new AcademicTerm();
        academicTerm.setId(40L);
        academicTerm.setProgram(bcaProgram);
        academicTerm.setAcademicYear(academicYear2026);
        academicTerm.setSemester(sem5);
        academicTerm.setStartDate(LocalDate.of(2026, 7, 15));
        academicTerm.setEndDate(LocalDate.of(2026, 12, 15));
        academicTerm.setIsActive(true);
        academicTerm.setCreatedAt(Instant.parse("2026-06-01T00:00:00Z"));
        academicTerm.setUpdatedAt(Instant.parse("2026-06-01T00:00:00Z"));

        javaCourse = new Course();
        javaCourse.setId(50L);
        javaCourse.setCode("BCA-501");
        javaCourse.setName("Java Programming");
        javaCourse.setDepartment(caDepartment);
        javaCourse.setProgram(bcaProgram);
        javaCourse.setCourseType("THEORY");
        javaCourse.setCredits(4);
        javaCourse.setCreatedAt(Instant.parse("2026-06-10T10:00:00Z"));
        javaCourse.setUpdatedAt(Instant.parse("2026-06-10T10:00:00Z"));

        courseOffering = new CourseOffering();
        courseOffering.setId(60L);
        courseOffering.setCourse(javaCourse);
        courseOffering.setAcademicTerm(academicTerm);
        courseOffering.setCreatedAt(Instant.parse("2026-06-15T10:00:00Z"));
    }

    // =========================================================================
    // 1. PROGRAMS ENDPOINTS TESTS
    // =========================================================================

    @Test
    @DisplayName("ADMIN can get all programs")
    void adminCanGetAllProgramsSuccessfully() throws Exception {
        when(programRepository.findAllWithDepartment()).thenReturn(List.of(bcaProgram));

        mockMvc.perform(get("/api/admin/academic-structure/programs")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].code").value("BCA"))
                .andExpect(jsonPath("$[0].totalSemesters").value(6));
    }

    @Test
    @DisplayName("ADMIN can create program successfully")
    void adminCanCreateProgramSuccessfully() throws Exception {
        CreateProgramRequest request = new CreateProgramRequest("BBA", "Bachelor of Business Administration", 1L, "UNDERGRADUATE", 6);

        when(programRepository.existsByCodeIgnoreCase("BBA")).thenReturn(false);
        when(departmentRepository.findById(1L)).thenReturn(Optional.of(caDepartment));
        when(programRepository.save(any(Program.class))).thenAnswer(inv -> {
            Program p = inv.getArgument(0);
            p.setId(99L);
            return p;
        });

        mockMvc.perform(post("/api/admin/academic-structure/programs")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(99))
                .andExpect(jsonPath("$.code").value("BBA"))
                .andExpect(jsonPath("$.departmentCode").value("CA"));
    }

    @Test
    @DisplayName("Creating duplicate program code rejected with 409 Conflict")
    void duplicateProgramCodeRejected() throws Exception {
        CreateProgramRequest request = new CreateProgramRequest("BCA", "Bachelor of Computer Applications", 1L, "UNDERGRADUATE", 6);
        when(programRepository.existsByCodeIgnoreCase("BCA")).thenReturn(true);

        mockMvc.perform(post("/api/admin/academic-structure/programs")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Program code 'BCA' already exists"));
    }

    @Test
    @DisplayName("ADMIN can update program details successfully")
    void adminCanUpdateProgramSuccessfully() throws Exception {
        UpdateProgramRequest request = new UpdateProgramRequest("BCA Honors", 1L, "UNDERGRADUATE", 8);

        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(departmentRepository.findById(1L)).thenReturn(Optional.of(caDepartment));
        when(academicTermRepository.findAll()).thenReturn(List.of(academicTerm)); // sem 5
        when(programRepository.save(any(Program.class))).thenAnswer(inv -> inv.getArgument(0));

        mockMvc.perform(put("/api/admin/academic-structure/programs/10")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("BCA Honors"))
                .andExpect(jsonPath("$.totalSemesters").value(8));
    }

    @Test
    @DisplayName("Reducing program semesters below existing term semester rejected with 409 Conflict")
    void reducingSemestersBelowExistingTermsRejected() throws Exception {
        UpdateProgramRequest request = new UpdateProgramRequest("BCA Accelerated", 1L, "UNDERGRADUATE", 4); // term is sem 5!

        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(departmentRepository.findById(1L)).thenReturn(Optional.of(caDepartment));
        when(academicTermRepository.findAll()).thenReturn(List.of(academicTerm));

        mockMvc.perform(put("/api/admin/academic-structure/programs/10")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot reduce total semesters to 4 because existing academic terms use semester 5"));
    }

    @Test
    @DisplayName("Deleting program with enrolled students rejected with 409 Conflict")
    void deletingProgramWithStudentsRejected() throws Exception {
        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(studentProfileRepository.existsByProgramId(10L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/programs/10")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete program 'BCA' because students are enrolled in it"));
    }

    @Test
    @DisplayName("ADMIN can delete unreferenced program successfully")
    void adminCanDeleteUnreferencedProgramSuccessfully() throws Exception {
        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(studentProfileRepository.existsByProgramId(10L)).thenReturn(false);
        when(courseRepository.existsByProgramId(10L)).thenReturn(false);
        when(academicTermRepository.existsByProgramId(10L)).thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/programs/10")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(programRepository).delete(bcaProgram);
    }

    // =========================================================================
    // 2. ACADEMIC YEARS & TERMS TESTS
    // =========================================================================

    @Test
    @DisplayName("ADMIN can get all academic years")
    void adminCanGetAllAcademicYearsSuccessfully() throws Exception {
        when(academicYearRepository.findAllByOrderByStartDateDesc()).thenReturn(List.of(academicYear2026));

        mockMvc.perform(get("/api/admin/academic-structure/academic-years")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].name").value("2026-2027"));
    }

    @Test
    @DisplayName("ADMIN can create academic year successfully")
    void adminCanCreateAcademicYearSuccessfully() throws Exception {
        CreateAcademicYearRequest request = new CreateAcademicYearRequest(
                "2027-2028",
                LocalDate.of(2027, 7, 1),
                LocalDate.of(2028, 6, 30),
                false
        );

        when(academicYearRepository.existsByNameIgnoreCase("2027-2028")).thenReturn(false);
        when(academicYearRepository.save(any(AcademicYear.class))).thenAnswer(inv -> {
            AcademicYear y = inv.getArgument(0);
            y.setId(21L);
            return y;
        });

        mockMvc.perform(post("/api/admin/academic-structure/academic-years")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(21))
                .andExpect(jsonPath("$.name").value("2027-2028"));
    }

    @Test
    @DisplayName("ADMIN can create academic term successfully")
    void adminCanCreateAcademicTermSuccessfully() throws Exception {
        CreateAcademicTermRequest request = new CreateAcademicTermRequest(
                10L, 20L, 5, LocalDate.of(2026, 7, 15), LocalDate.of(2026, 12, 15), true
        );

        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(academicYearRepository.findById(20L)).thenReturn(Optional.of(academicYear2026));
        when(semesterRepository.findBySemesterNumber(5)).thenReturn(Optional.of(sem5));
        when(academicTermRepository.existsByProgramAndAcademicYearAndSemester(any(), any(), any())).thenReturn(false);
        when(academicTermRepository.save(any(AcademicTerm.class))).thenAnswer(inv -> {
            AcademicTerm t = inv.getArgument(0);
            t.setId(45L);
            return t;
        });

        mockMvc.perform(post("/api/admin/academic-structure/terms")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(45))
                .andExpect(jsonPath("$.semesterNumber").value(5));
    }

    // =========================================================================
    // 3. COURSES ENDPOINTS TESTS
    // =========================================================================

    @Test
    @DisplayName("ADMIN can get all courses")
    void adminCanGetAllCoursesSuccessfully() throws Exception {
        when(courseRepository.findAllWithDetails()).thenReturn(List.of(javaCourse));

        mockMvc.perform(get("/api/admin/academic-structure/courses")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].code").value("BCA-501"));
    }

    @Test
    @DisplayName("ADMIN can create course successfully")
    void adminCanCreateCourseSuccessfully() throws Exception {
        CreateCourseRequest request = new CreateCourseRequest("BCA-502", "Web Development", 1L, 10L, "PRACTICAL", 3);

        when(courseRepository.existsByCodeIgnoreCase("BCA-502")).thenReturn(false);
        when(departmentRepository.findById(1L)).thenReturn(Optional.of(caDepartment));
        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(courseRepository.save(any(Course.class))).thenAnswer(inv -> {
            Course c = inv.getArgument(0);
            c.setId(55L);
            return c;
        });

        mockMvc.perform(post("/api/admin/academic-structure/courses")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(55))
                .andExpect(jsonPath("$.code").value("BCA-502"))
                .andExpect(jsonPath("$.courseType").value("PRACTICAL"))
                .andExpect(jsonPath("$.credits").value(3));
    }

    @Test
    @DisplayName("Creating course with duplicate code rejected with 409 Conflict")
    void duplicateCourseCodeRejected() throws Exception {
        CreateCourseRequest request = new CreateCourseRequest("BCA-501", "Java Programming", 1L, 10L, "THEORY", 4);
        when(courseRepository.existsByCodeIgnoreCase("BCA-501")).thenReturn(true);

        mockMvc.perform(post("/api/admin/academic-structure/courses")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Course code 'BCA-501' already exists"));
    }

    @Test
    @DisplayName("ADMIN can update course details successfully")
    void adminCanUpdateCourseSuccessfully() throws Exception {
        UpdateCourseRequest request = new UpdateCourseRequest("Advanced Java", 1L, 10L, "THEORY", 5);

        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(departmentRepository.findById(1L)).thenReturn(Optional.of(caDepartment));
        when(programRepository.findById(10L)).thenReturn(Optional.of(bcaProgram));
        when(courseRepository.save(any(Course.class))).thenAnswer(inv -> inv.getArgument(0));

        mockMvc.perform(put("/api/admin/academic-structure/courses/50")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value("Advanced Java"))
                .andExpect(jsonPath("$.credits").value(5));
    }

    @Test
    @DisplayName("Deleting course referenced by course offering rejected with 409 Conflict")
    void deletingCourseWithOfferingsRejected() throws Exception {
        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(courseOfferingRepository.existsByCourseId(50L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/courses/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete course 'BCA-501' because course offerings exist for it"));
    }

    @Test
    @DisplayName("ADMIN can delete unreferenced course successfully")
    void adminCanDeleteUnreferencedCourseSuccessfully() throws Exception {
        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(courseOfferingRepository.existsByCourseId(50L)).thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/courses/50")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(courseRepository).delete(javaCourse);
    }

    // =========================================================================
    // 4. COURSE OFFERINGS ENDPOINTS TESTS
    // =========================================================================

    @Test
    @DisplayName("ADMIN can get all course offerings")
    void adminCanGetAllCourseOfferings() throws Exception {
        when(courseOfferingRepository.findAllWithDetails()).thenReturn(List.of(courseOffering));

        mockMvc.perform(get("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].id").value(60))
                .andExpect(jsonPath("$[0].courseCode").value("BCA-501"))
                .andExpect(jsonPath("$[0].programCode").value("BCA"))
                .andExpect(jsonPath("$[0].semesterNumber").value(5));
    }

    @Test
    @DisplayName("ADMIN can filter course offerings by academic term")
    void adminCanFilterCourseOfferingsByTerm() throws Exception {
        when(courseOfferingRepository.findWithDetailsByAcademicTermId(40L)).thenReturn(List.of(courseOffering));

        mockMvc.perform(get("/api/admin/academic-structure/offerings?termId=40")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].academicTermId").value(40));
    }

    @Test
    @DisplayName("ADMIN can create course offering successfully")
    void adminCanCreateCourseOfferingSuccessfully() throws Exception {
        CreateCourseOfferingRequest request = new CreateCourseOfferingRequest(50L, 40L);

        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(academicTermRepository.findWithDetailsById(40L)).thenReturn(Optional.of(academicTerm));
        when(courseOfferingRepository.existsByCourseIdAndAcademicTermId(50L, 40L)).thenReturn(false);
        when(courseOfferingRepository.save(any(CourseOffering.class))).thenAnswer(inv -> {
            CourseOffering co = inv.getArgument(0);
            co.setId(70L);
            return co;
        });

        mockMvc.perform(post("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.id").value(70))
                .andExpect(jsonPath("$.courseCode").value("BCA-501"))
                .andExpect(jsonPath("$.academicTermId").value(40));
    }

    @Test
    @DisplayName("Course offering creation rejected when course program does not match term program")
    void courseTermProgramMismatchRejected() throws Exception {
        // Course belongs to BCA (id 10), term belongs to MCA (id 11)
        AcademicTerm mcaTerm = new AcademicTerm();
        mcaTerm.setId(80L);
        mcaTerm.setProgram(mcaProgram);
        mcaTerm.setAcademicYear(academicYear2026);
        mcaTerm.setSemester(sem5);
        mcaTerm.setIsActive(true);

        CreateCourseOfferingRequest request = new CreateCourseOfferingRequest(50L, 80L);

        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(academicTermRepository.findWithDetailsById(80L)).thenReturn(Optional.of(mcaTerm));

        mockMvc.perform(post("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Course program (BCA) does not match academic term program (MCA)"));
    }

    @Test
    @DisplayName("Course offering creation rejected for inactive academic term")
    void inactiveAcademicTermOfferingRejected() throws Exception {
        AcademicTerm inactiveTerm = new AcademicTerm();
        inactiveTerm.setId(85L);
        inactiveTerm.setProgram(bcaProgram);
        inactiveTerm.setAcademicYear(academicYear2026);
        inactiveTerm.setSemester(sem5);
        inactiveTerm.setIsActive(false);

        CreateCourseOfferingRequest request = new CreateCourseOfferingRequest(50L, 85L);

        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(academicTermRepository.findWithDetailsById(85L)).thenReturn(Optional.of(inactiveTerm));

        mockMvc.perform(post("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Cannot create course offering for inactive academic term (ID: 85)"));
    }

    @Test
    @DisplayName("Duplicate course offering creation rejected with 409 Conflict")
    void duplicateOfferingRejected() throws Exception {
        CreateCourseOfferingRequest request = new CreateCourseOfferingRequest(50L, 40L);

        when(courseRepository.findById(50L)).thenReturn(Optional.of(javaCourse));
        when(academicTermRepository.findWithDetailsById(40L)).thenReturn(Optional.of(academicTerm));
        when(courseOfferingRepository.existsByCourseIdAndAcademicTermId(50L, 40L)).thenReturn(true);

        mockMvc.perform(post("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Course offering already exists for course BCA-501 in academic term 40"));
    }

    @Test
    @DisplayName("Deleting offering with active student enrollments rejected with 409 Conflict")
    void deletingOfferingWithEnrollmentsRejected() throws Exception {
        when(courseOfferingRepository.findById(60L)).thenReturn(Optional.of(courseOffering));
        when(enrollmentRepository.existsByCourseOfferingId(60L)).thenReturn(true);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/60")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.message").value("Cannot delete course offering because students are actively enrolled in it"));
    }

    @Test
    @DisplayName("ADMIN can delete unreferenced course offering successfully")
    void adminCanDeleteUnreferencedOfferingSuccessfully() throws Exception {
        when(courseOfferingRepository.findById(60L)).thenReturn(Optional.of(courseOffering));
        when(enrollmentRepository.existsByCourseOfferingId(60L)).thenReturn(false);
        when(lectureSessionRepository.existsByCourseOfferingId(60L)).thenReturn(false);
        when(courseTeacherRepository.existsByCourseOfferingId(60L)).thenReturn(false);

        mockMvc.perform(delete("/api/admin/academic-structure/offerings/60")
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isNoContent());

        verify(courseOfferingRepository).delete(courseOffering);
    }

    // =========================================================================
    // 5. SECURITY & ROLE-BASED ACCESS CONTROL
    // =========================================================================

    @Test
    @DisplayName("STUDENT role rejected from creating programs with 403 Forbidden")
    void studentCannotCreateProgram() throws Exception {
        CreateProgramRequest request = new CreateProgramRequest("BBA", "Bachelor of Business Administration", 1L, "UNDERGRADUATE", 6);

        mockMvc.perform(post("/api/admin/academic-structure/programs")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("TEACHER role rejected from creating courses with 403 Forbidden")
    void teacherCannotCreateCourse() throws Exception {
        CreateCourseRequest request = new CreateCourseRequest("BCA-502", "Web Dev", 1L, 10L, "THEORY", 4);

        mockMvc.perform(post("/api/admin/academic-structure/courses")
                        .header("Authorization", "Bearer " + teacherToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }

    @Test
    @DisplayName("STUDENT role rejected from creating course offerings with 403 Forbidden")
    void studentCannotCreateOffering() throws Exception {
        CreateCourseOfferingRequest request = new CreateCourseOfferingRequest(50L, 40L);

        mockMvc.perform(post("/api/admin/academic-structure/offerings")
                        .header("Authorization", "Bearer " + studentToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"));
    }
}
