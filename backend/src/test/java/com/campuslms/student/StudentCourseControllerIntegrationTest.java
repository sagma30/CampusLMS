package com.campuslms.student;

import com.campuslms.entity.*;
import com.campuslms.repository.*;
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

import java.util.Collections;
import java.util.List;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class StudentCourseControllerIntegrationTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private JwtService jwtService;

    @MockBean
    private StudentProfileRepository studentProfileRepository;

    @MockBean
    private TeacherProfileRepository teacherProfileRepository;

    @MockBean
    private EnrollmentRepository enrollmentRepository;

    @MockBean
    private CourseOfferingRepository courseOfferingRepository;

    @MockBean
    private CourseTeacherRepository courseTeacherRepository;

    @MockBean
    private LectureSessionRepository lectureSessionRepository;

    @MockBean
    private UserRepository userRepository;

    @MockBean
    private LoginIdentifierRepository loginIdentifierRepository;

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

    private User studentUser1;
    private User studentUser2;
    private User teacherUser;
    private User adminUser;
    private Role studentRole;
    private Role teacherRole;
    private Role adminRole;
    private StudentProfile studentProfile1;
    private StudentProfile studentProfile2;
    private CourseOffering offering1;
    private CourseOffering offering2;
    private Enrollment enrollment1;

    @BeforeEach
    void setUp() {
        studentRole = new Role("STUDENT", "Student", "Enrolled Student");
        teacherRole = new Role("TEACHER", "Teacher", "Faculty Member");
        adminRole = new Role("ADMIN", "Admin", "System Administrator");

        studentUser1 = new User();
        studentUser1.setId(101L);
        studentUser1.setEmail("rohan.verma@campus.edu");
        studentUser1.setPasswordHash("HASH");
        studentUser1.setRole(studentRole);
        studentUser1.setIsActive(true);

        studentUser2 = new User();
        studentUser2.setId(102L);
        studentUser2.setEmail("saniya.khan@campus.edu");
        studentUser2.setPasswordHash("HASH");
        studentUser2.setRole(studentRole);
        studentUser2.setIsActive(true);

        teacherUser = new User();
        teacherUser.setId(201L);
        teacherUser.setEmail("teacher@campus.edu");
        teacherUser.setRole(teacherRole);
        teacherUser.setIsActive(true);

        adminUser = new User();
        adminUser.setId(301L);
        adminUser.setEmail("admin@campus.edu");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);

        Program program = new Program();
        program.setId(1L);
        program.setCode("BCA");
        program.setName("Bachelor of Computer Applications");

        Semester semester = new Semester();
        semester.setId(5L);
        semester.setSemesterNumber(5);

        AcademicYear academicYear = new AcademicYear();
        academicYear.setId(1L);
        academicYear.setName("2026-2027");

        AcademicTerm academicTerm = new AcademicTerm();
        academicTerm.setId(10L);
        academicTerm.setProgram(program);
        academicTerm.setSemester(semester);
        academicTerm.setAcademicYear(academicYear);

        Department dept = new Department();
        dept.setId(1L);
        dept.setName("Information Technology");

        Course course1 = new Course();
        course1.setId(1L);
        course1.setCode("MJ-302");
        course1.setName("UI/UX Design");
        course1.setDepartment(dept);
        course1.setProgram(program);
        course1.setCourseType("THEORY");
        course1.setCredits(4);

        Course course2 = new Course();
        course2.setId(2L);
        course2.setCode("CS-304P");
        course2.setName("Java LAB (P)");
        course2.setDepartment(dept);
        course2.setProgram(program);
        course2.setCourseType("PRACTICAL");
        course2.setCredits(2);

        offering1 = new CourseOffering();
        offering1.setId(1001L);
        offering1.setCourse(course1);
        offering1.setAcademicTerm(academicTerm);

        offering2 = new CourseOffering();
        offering2.setId(1002L);
        offering2.setCourse(course2);
        offering2.setAcademicTerm(academicTerm);

        studentProfile1 = new StudentProfile();
        studentProfile1.setId(501L);
        studentProfile1.setStudentId("STU-2026-001");
        studentProfile1.setFirstName("Rohan");
        studentProfile1.setLastName("Verma");
        studentProfile1.setUser(studentUser1);
        studentProfile1.setProgram(program);
        studentProfile1.setCurrentTerm(academicTerm);

        studentProfile2 = new StudentProfile();
        studentProfile2.setId(502L);
        studentProfile2.setStudentId("STU-2026-002");
        studentProfile2.setFirstName("Saniya");
        studentProfile2.setLastName("Khan");
        studentProfile2.setUser(studentUser2);
        studentProfile2.setProgram(program);
        studentProfile2.setCurrentTerm(academicTerm);

        enrollment1 = new Enrollment();
        enrollment1.setId(901L);
        enrollment1.setStudentProfile(studentProfile1);
        enrollment1.setCourseOffering(offering1);
        enrollment1.setStatus("ACTIVE");

        when(userRepository.findById(101L)).thenReturn(Optional.of(studentUser1));
        when(userRepository.findById(102L)).thenReturn(Optional.of(studentUser2));
        when(userRepository.findById(201L)).thenReturn(Optional.of(teacherUser));
        when(userRepository.findById(301L)).thenReturn(Optional.of(adminUser));

        when(studentProfileRepository.findByUserId(101L)).thenReturn(Optional.of(studentProfile1));
        when(studentProfileRepository.findByUserId(102L)).thenReturn(Optional.of(studentProfile2));
    }

    @Test
    @DisplayName("GET /api/student/courses returns 200 with enrolled courses for authenticated student")
    void testGetEnrolledCourses_Success() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        when(enrollmentRepository.findWithDetailsByStudentProfileIdAndStatus(501L, "ACTIVE"))
                .thenReturn(List.of(enrollment1));
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(1001L, "CONDUCTED"))
                .thenReturn(14L);

        mockMvc.perform(get("/api/student/courses")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isArray())
                .andExpect(jsonPath("$.length()").value(1))
                .andExpect(jsonPath("$[0].courseOfferingId").value(1001))
                .andExpect(jsonPath("$[0].courseCode").value("MJ-302"))
                .andExpect(jsonPath("$[0].courseTitle").value("UI/UX Design"))
                .andExpect(jsonPath("$[0].termName").value("BCA Semester 5"))
                .andExpect(jsonPath("$[0].department").value("Information Technology"))
                .andExpect(jsonPath("$[0].credits").value(4))
                .andExpect(jsonPath("$[0].conductedLectures").value(14))
                .andExpect(jsonPath("$[0].totalLecturesPlanned").doesNotExist());
    }

    @Test
    @DisplayName("GET /api/student/courses returns empty list for student with zero active enrollments")
    void testGetEnrolledCourses_Empty() throws Exception {
        String token = jwtService.generateToken(studentUser2, "STU-2026-002");

        when(enrollmentRepository.findWithDetailsByStudentProfileIdAndStatus(502L, "ACTIVE"))
                .thenReturn(Collections.emptyList());

        mockMvc.perform(get("/api/student/courses")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$").isArray())
                .andExpect(jsonPath("$.length()").value(0));
    }

    @Test
    @DisplayName("GET /api/student/courses without token returns 401 Unauthorized")
    void testGetEnrolledCourses_Unauthenticated() throws Exception {
        mockMvc.perform(get("/api/student/courses")
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("GET /api/student/courses with TEACHER token returns 403 Forbidden")
    void testGetEnrolledCourses_TeacherForbidden() throws Exception {
        String teacherToken = jwtService.generateToken(teacherUser, "TCH-001");

        mockMvc.perform(get("/api/student/courses")
                        .header("Authorization", "Bearer " + teacherToken)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /api/student/courses with ADMIN token returns 403 Forbidden")
    void testGetEnrolledCourses_AdminForbidden() throws Exception {
        String adminToken = jwtService.generateToken(adminUser, "ADM-001");

        mockMvc.perform(get("/api/student/courses")
                        .header("Authorization", "Bearer " + adminToken)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} returns 200 with empty units array when no units exist")
    void testGetCourseDetail_Success_ZeroUnits() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 1001L, "ACTIVE"))
                .thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(1001L))
                .thenReturn(Optional.of(offering1));
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(1001L, "CONDUCTED"))
                .thenReturn(14L);

        mockMvc.perform(get("/api/student/courses/1001")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.courseOfferingId").value(1001))
                .andExpect(jsonPath("$.courseCode").value("MJ-302"))
                .andExpect(jsonPath("$.courseTitle").value("UI/UX Design"))
                .andExpect(jsonPath("$.conductedLectures").value(14))
                .andExpect(jsonPath("$.totalLecturesPlanned").doesNotExist())
                .andExpect(jsonPath("$.units").isArray())
                .andExpect(jsonPath("$.units.length()").value(0));
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} without token returns 401 Unauthorized")
    void testGetCourseDetail_Unauthenticated() throws Exception {
        mockMvc.perform(get("/api/student/courses/1001")
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isUnauthorized());
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} with TEACHER token returns 403 Forbidden")
    void testGetCourseDetail_TeacherForbidden() throws Exception {
        String teacherToken = jwtService.generateToken(teacherUser, "TCH-001");

        mockMvc.perform(get("/api/student/courses/1001")
                        .header("Authorization", "Bearer " + teacherToken)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isForbidden());
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} returns 404 when course offering does not exist")
    void testGetCourseDetail_NotFound() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 9999L, "ACTIVE"))
                .thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(9999L))
                .thenReturn(Optional.empty());

        mockMvc.perform(get("/api/student/courses/9999")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isNotFound());
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} returns 403 Forbidden when student is not actively enrolled")
    void testGetCourseDetail_NotEnrolled_Forbidden() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 1002L, "ACTIVE"))
                .thenReturn(false);

        mockMvc.perform(get("/api/student/courses/1002")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.error").value("Forbidden"))
                .andExpect(jsonPath("$.message").value("Student is not actively enrolled in this course offering"));
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} with PUBLISHED curriculum returns units and topics")
    void testGetCourseDetail_PublishedCurriculum_ReturnsUnitsAndTopics() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        CourseCurriculum publishedCurriculum = new CourseCurriculum();
        publishedCurriculum.setId(2001L);
        publishedCurriculum.setTitle("Official BCA-501 Java Syllabus");
        publishedCurriculum.setSyllabusOverview("Comprehensive Java object-oriented programming syllabus.");
        publishedCurriculum.setStatus("DRAFT");

        CurriculumUnit unit1 = new CurriculumUnit();
        unit1.setId(3001L);
        unit1.setUnitNumber(1);
        unit1.setTitle("Introduction to Java");
        unit1.setDescription("Core concepts and syntax");
        unit1.setPlannedLectures(9);

        CurriculumTopic topic1 = new CurriculumTopic();
        topic1.setId(4001L);
        topic1.setTopicCode("1.1");
        topic1.setTitle("Java Basics");
        topic1.setSubtopics("JVM, JRE, JDK");
        topic1.setSequenceOrder(1);

        CurriculumTopic topic2 = new CurriculumTopic();
        topic2.setId(4002L);
        topic2.setTopicCode("1.2");
        topic2.setTitle("OOP Concepts");
        topic2.setSubtopics("Inheritance, Polymorphism");
        topic2.setSequenceOrder(2);

        unit1.addTopic(topic1);
        unit1.addTopic(topic2);
        publishedCurriculum.addUnit(unit1);
        publishedCurriculum.setStatus("PUBLISHED");

        offering1.setCurriculum(publishedCurriculum);

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 1001L, "ACTIVE"))
                .thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(1001L))
                .thenReturn(Optional.of(offering1));
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(1001L, "CONDUCTED"))
                .thenReturn(10L);

        mockMvc.perform(get("/api/student/courses/1001")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.courseOfferingId").value(1001))
                .andExpect(jsonPath("$.syllabusOverview").value("Comprehensive Java object-oriented programming syllabus."))
                .andExpect(jsonPath("$.conductedLectures").value(10))
                .andExpect(jsonPath("$.totalLecturesPlanned").value(9))
                .andExpect(jsonPath("$.units.length()").value(1))
                .andExpect(jsonPath("$.units[0].unitNumber").value(1))
                .andExpect(jsonPath("$.units[0].title").value("Introduction to Java"))
                .andExpect(jsonPath("$.units[0].plannedLectures").value(9))
                .andExpect(jsonPath("$.units[0].topics.length()").value(2))
                .andExpect(jsonPath("$.units[0].topics[0].topicCode").value("1.1"))
                .andExpect(jsonPath("$.units[0].topics[0].title").value("Java Basics"))
                .andExpect(jsonPath("$.units[0].topics[0].subtopics").value("JVM, JRE, JDK"))
                .andExpect(jsonPath("$.units[0].topics[1].topicCode").value("1.2"))
                .andExpect(jsonPath("$.units[0].topics[1].title").value("OOP Concepts"));

        offering1.setCurriculum(null);
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} with DRAFT curriculum isolates and hides content from students")
    void testGetCourseDetail_DraftCurriculum_IsolatedAndHiddenFromStudent() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        CourseCurriculum draftCurriculum = new CourseCurriculum();
        draftCurriculum.setId(2002L);
        draftCurriculum.setTitle("Unpublished Draft Java Syllabus");
        draftCurriculum.setSyllabusOverview("Secret unapproved overview");
        draftCurriculum.setStatus("DRAFT");

        CurriculumUnit unitDraft = new CurriculumUnit();
        unitDraft.setUnitNumber(1);
        unitDraft.setTitle("Draft Unit");
        unitDraft.setPlannedLectures(15);
        draftCurriculum.addUnit(unitDraft);

        offering1.setCurriculum(draftCurriculum);

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 1001L, "ACTIVE"))
                .thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(1001L))
                .thenReturn(Optional.of(offering1));
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(1001L, "CONDUCTED"))
                .thenReturn(5L);

        mockMvc.perform(get("/api/student/courses/1001")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.courseOfferingId").value(1001))
                .andExpect(jsonPath("$.syllabusOverview").value("Curriculum units and syllabus outlines have not been published for this course offering yet."))
                .andExpect(jsonPath("$.totalLecturesPlanned").doesNotExist())
                .andExpect(jsonPath("$.units.length()").value(0));

        offering1.setCurriculum(null);
    }

    @Test
    @DisplayName("GET /api/student/courses/{offeringId} with ARCHIVED curriculum isolates and hides content from students")
    void testGetCourseDetail_ArchivedCurriculum_IsolatedAndHiddenFromStudent() throws Exception {
        String token = jwtService.generateToken(studentUser1, "STU-2026-001");

        CourseCurriculum archivedCurriculum = new CourseCurriculum();
        archivedCurriculum.setId(2003L);
        archivedCurriculum.setTitle("Old Archived Java Syllabus");
        archivedCurriculum.setSyllabusOverview("Archived overview");
        archivedCurriculum.setStatus("ARCHIVED");

        offering1.setCurriculum(archivedCurriculum);

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(501L, 1001L, "ACTIVE"))
                .thenReturn(true);
        when(courseOfferingRepository.findWithDetailsById(1001L))
                .thenReturn(Optional.of(offering1));
        when(lectureSessionRepository.countByCourseOfferingIdAndStatus(1001L, "CONDUCTED"))
                .thenReturn(5L);

        mockMvc.perform(get("/api/student/courses/1001")
                        .header("Authorization", "Bearer " + token)
                        .accept(MediaType.APPLICATION_JSON))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.courseOfferingId").value(1001))
                .andExpect(jsonPath("$.syllabusOverview").value("Curriculum units and syllabus outlines have not been published for this course offering yet."))
                .andExpect(jsonPath("$.totalLecturesPlanned").doesNotExist())
                .andExpect(jsonPath("$.units.length()").value(0));

        offering1.setCurriculum(null);
    }
}
