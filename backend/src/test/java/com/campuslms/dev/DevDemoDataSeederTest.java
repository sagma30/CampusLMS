package com.campuslms.dev;

import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.util.ReflectionTestUtils;

import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class DevDemoDataSeederTest {

    @Mock
    private UserRepository userRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private LoginIdentifierRepository loginIdentifierRepository;

    @Mock
    private DepartmentRepository departmentRepository;

    @Mock
    private ProgramRepository programRepository;

    @Mock
    private AcademicYearRepository academicYearRepository;

    @Mock
    private SemesterRepository semesterRepository;

    @Mock
    private AcademicTermRepository academicTermRepository;

    @Mock
    private CourseRepository courseRepository;

    @Mock
    private CourseOfferingRepository courseOfferingRepository;

    @Mock
    private CourseTeacherRepository courseTeacherRepository;

    @Mock
    private TeacherProfileRepository teacherProfileRepository;

    @Mock
    private StudentProfileRepository studentProfileRepository;

    @Mock
    private EnrollmentRepository enrollmentRepository;

    @Mock
    private LectureSessionRepository lectureSessionRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private DevDemoDataSeeder seeder;

    @BeforeEach
    void setUp() {
        ReflectionTestUtils.setField(seeder, "defaultPassword", "DemoPass123!");
    }

    @Test
    @DisplayName("SEED-01: Creates all required demo records with hashed passwords and correct relations when empty")
    void testSeedDemoData_InitialCreation() {
        // Mock password hashing
        when(passwordEncoder.encode(anyString())).thenAnswer(inv -> "BCRYPT_HASH_" + inv.getArgument(0));

        // Mock repositories save-to-return-arg
        when(roleRepository.save(any(Role.class))).thenAnswer(inv -> inv.getArgument(0));
        when(departmentRepository.save(any(Department.class))).thenAnswer(inv -> inv.getArgument(0));
        when(programRepository.save(any(Program.class))).thenAnswer(inv -> inv.getArgument(0));
        when(academicYearRepository.save(any(AcademicYear.class))).thenAnswer(inv -> inv.getArgument(0));
        when(semesterRepository.save(any(Semester.class))).thenAnswer(inv -> inv.getArgument(0));
        when(academicTermRepository.save(any(AcademicTerm.class))).thenAnswer(inv -> inv.getArgument(0));

        Course savedCourse = new Course();
        savedCourse.setId(101L);
        savedCourse.setCode("BCA-501");
        when(courseRepository.save(any(Course.class))).thenReturn(savedCourse);

        AcademicTerm savedTerm = new AcademicTerm();
        savedTerm.setId(201L);
        when(academicTermRepository.save(any(AcademicTerm.class))).thenReturn(savedTerm);

        CourseOffering savedOffering = new CourseOffering();
        savedOffering.setId(301L);
        savedOffering.setCourse(savedCourse);
        savedOffering.setAcademicTerm(savedTerm);
        when(courseOfferingRepository.save(any(CourseOffering.class))).thenReturn(savedOffering);

        TeacherProfile savedTeacherProfile = new TeacherProfile();
        savedTeacherProfile.setId(401L);
        savedTeacherProfile.setEmployeeId("TCH-2026-001");
        when(teacherProfileRepository.save(any(TeacherProfile.class))).thenReturn(savedTeacherProfile);

        StudentProfile savedStudentProfile1 = new StudentProfile();
        savedStudentProfile1.setId(501L);
        savedStudentProfile1.setStudentId("STU-2026-001");

        StudentProfile savedStudentProfile2 = new StudentProfile();
        savedStudentProfile2.setId(502L);
        savedStudentProfile2.setStudentId("STU-2026-002");

        when(studentProfileRepository.save(any(StudentProfile.class)))
                .thenReturn(savedStudentProfile1)
                .thenReturn(savedStudentProfile2);

        when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        // Execute seeder
        seeder.seedDemoData();

        // 1. Password encoder must be called for all 4 accounts
        verify(passwordEncoder, times(4)).encode("DemoPass123!");

        // 2. 4 Users saved: 1 Admin, 1 Teacher, 2 Students
        ArgumentCaptor<User> userCaptor = ArgumentCaptor.forClass(User.class);
        verify(userRepository, times(4)).save(userCaptor.capture());
        List<User> savedUsers = userCaptor.getAllValues();
        assertEquals("admin@campus.edu", savedUsers.get(0).getEmail());
        assertEquals("teacher.sharma@campus.edu", savedUsers.get(1).getEmail());
        assertEquals("saniya.khan@campus.edu", savedUsers.get(2).getEmail());
        assertEquals("aarav.patel@campus.edu", savedUsers.get(3).getEmail());
        savedUsers.forEach(u -> assertTrue(u.getPasswordHash().startsWith("BCRYPT_HASH_")));

        // 3. Login identifiers saved: admin email, teacher email, teacher empId, student1 email, student1 ID, student2 email, student2 ID
        ArgumentCaptor<LoginIdentifier> loginIdCaptor = ArgumentCaptor.forClass(LoginIdentifier.class);
        verify(loginIdentifierRepository, times(7)).save(loginIdCaptor.capture());
        List<String> identifierValues = loginIdCaptor.getAllValues().stream()
                .map(LoginIdentifier::getIdentifierValue)
                .toList();
        assertTrue(identifierValues.contains("admin@campus.edu"));
        assertTrue(identifierValues.contains("teacher.sharma@campus.edu"));
        assertTrue(identifierValues.contains("TCH-2026-001"));
        assertTrue(identifierValues.contains("saniya.khan@campus.edu"));
        assertTrue(identifierValues.contains("STU-2026-001"));
        assertTrue(identifierValues.contains("aarav.patel@campus.edu"));
        assertTrue(identifierValues.contains("STU-2026-002"));

        // 4. Course Teacher assignment created
        verify(courseTeacherRepository, times(1)).save(any(CourseTeacher.class));

        // 5. Enrollments created for both students
        verify(enrollmentRepository, times(2)).save(any(Enrollment.class));

        // 6. Lecture session created for today
        ArgumentCaptor<LectureSession> sessionCaptor = ArgumentCaptor.forClass(LectureSession.class);
        verify(lectureSessionRepository, times(1)).save(sessionCaptor.capture());
        LectureSession session = sessionCaptor.getValue();
        assertEquals(LocalDate.now(), session.getSessionDate());
        assertEquals("CONDUCTED", session.getStatus());
    }

    @Test
    @DisplayName("SEED-02: Seeder is strictly idempotent and creates nothing when all records exist")
    void testSeedDemoData_IdempotentRerun_PreservesExistingData() {
        // Mock all entities existing
        Role adminRole = new Role();
        adminRole.setCode("ADMIN");
        Role teacherRole = new Role();
        teacherRole.setCode("TEACHER");
        Role studentRole = new Role();
        studentRole.setCode("STUDENT");

        when(roleRepository.findByCode("ADMIN")).thenReturn(Optional.of(adminRole));
        when(roleRepository.findByCode("TEACHER")).thenReturn(Optional.of(teacherRole));
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));

        User existingAdmin = new User();
        existingAdmin.setEmail("admin@campus.edu");
        existingAdmin.setPasswordHash("BCRYPT_HASH_DemoPass123!");
        existingAdmin.setIsActive(true);
        existingAdmin.setRole(adminRole);
        when(passwordEncoder.matches("DemoPass123!", "BCRYPT_HASH_DemoPass123!")).thenReturn(true);

        User existingTeacher = new User();
        User existingStudent1 = new User();
        User existingStudent2 = new User();

        when(userRepository.findByEmailIgnoreCase("admin@campus.edu")).thenReturn(Optional.of(existingAdmin));
        when(userRepository.findByEmailIgnoreCase("teacher.sharma@campus.edu")).thenReturn(Optional.of(existingTeacher));
        when(userRepository.findByEmailIgnoreCase("saniya.khan@campus.edu")).thenReturn(Optional.of(existingStudent1));
        when(userRepository.findByEmailIgnoreCase("aarav.patel@campus.edu")).thenReturn(Optional.of(existingStudent2));

        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(true);

        Department dept = new Department();
        when(departmentRepository.findByCodeIgnoreCase("CA")).thenReturn(Optional.of(dept));

        Program program = new Program();
        when(programRepository.findByCodeIgnoreCase("BCA")).thenReturn(Optional.of(program));

        AcademicYear academicYear = new AcademicYear();
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear));

        Semester semester = new Semester();
        when(semesterRepository.findBySemesterNumber(5)).thenReturn(Optional.of(semester));

        AcademicTerm term = new AcademicTerm();
        term.setId(201L);
        when(academicTermRepository.findByProgramAndAcademicYearAndSemester(program, academicYear, semester))
                .thenReturn(Optional.of(term));

        Course course = new Course();
        course.setId(101L);
        when(courseRepository.findByCodeIgnoreCase("BCA-501")).thenReturn(Optional.of(course));

        CourseOffering offering = new CourseOffering();
        offering.setId(301L);
        when(courseOfferingRepository.findByCourseIdAndAcademicTermId(course.getId(), term.getId()))
                .thenReturn(Optional.of(offering));

        TeacherProfile teacherProfile = new TeacherProfile();
        teacherProfile.setId(401L);
        when(teacherProfileRepository.findByEmployeeIdIgnoreCase("TCH-2026-001")).thenReturn(Optional.of(teacherProfile));

        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offering.getId(), teacherProfile.getId()))
                .thenReturn(true);

        StudentProfile sp1 = new StudentProfile();
        sp1.setId(501L);
        StudentProfile sp2 = new StudentProfile();
        sp2.setId(502L);
        when(studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-001")).thenReturn(Optional.of(sp1));
        when(studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-002")).thenReturn(Optional.of(sp2));

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(eq(sp1.getId()), eq(offering.getId()), eq("ACTIVE")))
                .thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(eq(sp2.getId()), eq(offering.getId()), eq("ACTIVE")))
                .thenReturn(true);

        LectureSession session = new LectureSession();
        when(lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(
                eq(offering.getId()), eq(teacherProfile.getId()), eq(LocalDate.now())
        )).thenReturn(List.of(session));

        // Execute seeder
        seeder.seedDemoData();

        // Must NOT save any new users or login identifiers
        verify(userRepository, never()).save(any());
        verify(loginIdentifierRepository, never()).save(any());
        verify(teacherProfileRepository, never()).save(any());
        verify(studentProfileRepository, never()).save(any());
        verify(courseTeacherRepository, never()).save(any());
        verify(enrollmentRepository, never()).save(any());
        verify(lectureSessionRepository, never()).save(any());
        verify(passwordEncoder, never()).encode(anyString());
    }

    @Test
    @DisplayName("SEED-03: Reconciles admin password, role, and active status when existing admin has differing credentials")
    void testSeedDemoData_ExistingAdminWithDifferentPassword_ReconcilesCredentials() {
        Role adminRole = new Role();
        adminRole.setCode("ADMIN");
        Role teacherRole = new Role();
        teacherRole.setCode("TEACHER");
        Role studentRole = new Role();
        studentRole.setCode("STUDENT");

        when(roleRepository.findByCode("ADMIN")).thenReturn(Optional.of(adminRole));
        when(roleRepository.findByCode("TEACHER")).thenReturn(Optional.of(teacherRole));
        when(roleRepository.findByCode("STUDENT")).thenReturn(Optional.of(studentRole));

        User existingAdmin = new User();
        existingAdmin.setEmail("admin@campus.edu");
        existingAdmin.setPasswordHash("OUTDATED_OR_MISMATCHED_HASH");
        existingAdmin.setIsActive(false);

        User existingTeacher = new User();
        existingTeacher.setPasswordHash("TEACHER_HASH");
        User existingStudent1 = new User();
        existingStudent1.setPasswordHash("STUDENT1_HASH");
        User existingStudent2 = new User();
        existingStudent2.setPasswordHash("STUDENT2_HASH");

        when(userRepository.findByEmailIgnoreCase("admin@campus.edu")).thenReturn(Optional.of(existingAdmin));
        when(userRepository.findByEmailIgnoreCase("teacher.sharma@campus.edu")).thenReturn(Optional.of(existingTeacher));
        when(userRepository.findByEmailIgnoreCase("saniya.khan@campus.edu")).thenReturn(Optional.of(existingStudent1));
        when(userRepository.findByEmailIgnoreCase("aarav.patel@campus.edu")).thenReturn(Optional.of(existingStudent2));

        when(passwordEncoder.matches("DemoPass123!", "OUTDATED_OR_MISMATCHED_HASH")).thenReturn(false);
        when(passwordEncoder.encode("DemoPass123!")).thenReturn("NEW_BCRYPT_HASH");
        when(userRepository.save(any(User.class))).thenAnswer(inv -> inv.getArgument(0));

        when(loginIdentifierRepository.existsByIdentifierValueIgnoreCase(anyString())).thenReturn(true);

        Department dept = new Department();
        when(departmentRepository.findByCodeIgnoreCase("CA")).thenReturn(Optional.of(dept));

        Program program = new Program();
        when(programRepository.findByCodeIgnoreCase("BCA")).thenReturn(Optional.of(program));

        AcademicYear academicYear = new AcademicYear();
        when(academicYearRepository.findByNameIgnoreCase("2026-2027")).thenReturn(Optional.of(academicYear));

        Semester semester = new Semester();
        when(semesterRepository.findBySemesterNumber(5)).thenReturn(Optional.of(semester));

        AcademicTerm term = new AcademicTerm();
        term.setId(201L);
        when(academicTermRepository.findByProgramAndAcademicYearAndSemester(program, academicYear, semester))
                .thenReturn(Optional.of(term));

        Course course = new Course();
        course.setId(101L);
        when(courseRepository.findByCodeIgnoreCase("BCA-501")).thenReturn(Optional.of(course));

        CourseOffering offering = new CourseOffering();
        offering.setId(301L);
        when(courseOfferingRepository.findByCourseIdAndAcademicTermId(course.getId(), term.getId()))
                .thenReturn(Optional.of(offering));

        TeacherProfile teacherProfile = new TeacherProfile();
        teacherProfile.setId(401L);
        when(teacherProfileRepository.findByEmployeeIdIgnoreCase("TCH-2026-001")).thenReturn(Optional.of(teacherProfile));

        when(courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offering.getId(), teacherProfile.getId()))
                .thenReturn(true);

        StudentProfile sp1 = new StudentProfile();
        sp1.setId(501L);
        StudentProfile sp2 = new StudentProfile();
        sp2.setId(502L);
        when(studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-001")).thenReturn(Optional.of(sp1));
        when(studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-002")).thenReturn(Optional.of(sp2));

        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(eq(sp1.getId()), eq(offering.getId()), eq("ACTIVE")))
                .thenReturn(true);
        when(enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(eq(sp2.getId()), eq(offering.getId()), eq("ACTIVE")))
                .thenReturn(true);

        LectureSession session = new LectureSession();
        when(lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(
                eq(offering.getId()), eq(teacherProfile.getId()), eq(LocalDate.now())
        )).thenReturn(List.of(session));

        // Execute seeder
        seeder.seedDemoData();

        // Admin must be updated with the new hash, active=true, role=ADMIN
        ArgumentCaptor<User> userCaptor = ArgumentCaptor.forClass(User.class);
        verify(userRepository, times(1)).save(userCaptor.capture());
        User savedAdmin = userCaptor.getValue();
        assertEquals("admin@campus.edu", savedAdmin.getEmail());
        assertEquals("NEW_BCRYPT_HASH", savedAdmin.getPasswordHash());
        assertTrue(savedAdmin.getIsActive());
        assertEquals(adminRole, savedAdmin.getRole());

        // Password encoder was called exactly once (for the admin reconciliation)
        verify(passwordEncoder, times(1)).encode("DemoPass123!");

        // Teacher and students must NOT have their passwords modified
        assertEquals("TEACHER_HASH", existingTeacher.getPasswordHash());
        assertEquals("STUDENT1_HASH", existingStudent1.getPasswordHash());
        assertEquals("STUDENT2_HASH", existingStudent2.getPasswordHash());
    }
}
