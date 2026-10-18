package com.campuslms.dev;

import com.campuslms.entity.*;
import com.campuslms.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

/**
 * Explicit development-only seeder for local demonstration accounts.
 *
 * Activated ONLY when 'app.seed-demo.enabled=true' is explicitly passed.
 * Safe to rerun: strictly creates missing records and preserves existing data.
 */
@Component
@ConditionalOnProperty(name = "app.seed-demo.enabled", havingValue = "true")
public class DevDemoDataSeeder implements CommandLineRunner {

    private static final Logger log = LoggerFactory.getLogger(DevDemoDataSeeder.class);

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final LoginIdentifierRepository loginIdentifierRepository;
    private final DepartmentRepository departmentRepository;
    private final ProgramRepository programRepository;
    private final AcademicYearRepository academicYearRepository;
    private final SemesterRepository semesterRepository;
    private final AcademicTermRepository academicTermRepository;
    private final CourseRepository courseRepository;
    private final CourseOfferingRepository courseOfferingRepository;
    private final CourseTeacherRepository courseTeacherRepository;
    private final TeacherProfileRepository teacherProfileRepository;
    private final StudentProfileRepository studentProfileRepository;
    private final EnrollmentRepository enrollmentRepository;
    private final LectureSessionRepository lectureSessionRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.seed-demo.password:DemoPass123!}")
    private String defaultPassword;

    public DevDemoDataSeeder(
            UserRepository userRepository,
            RoleRepository roleRepository,
            LoginIdentifierRepository loginIdentifierRepository,
            DepartmentRepository departmentRepository,
            ProgramRepository programRepository,
            AcademicYearRepository academicYearRepository,
            SemesterRepository semesterRepository,
            AcademicTermRepository academicTermRepository,
            CourseRepository courseRepository,
            CourseOfferingRepository courseOfferingRepository,
            CourseTeacherRepository courseTeacherRepository,
            TeacherProfileRepository teacherProfileRepository,
            StudentProfileRepository studentProfileRepository,
            EnrollmentRepository enrollmentRepository,
            LectureSessionRepository lectureSessionRepository,
            PasswordEncoder passwordEncoder
    ) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.loginIdentifierRepository = loginIdentifierRepository;
        this.departmentRepository = departmentRepository;
        this.programRepository = programRepository;
        this.academicYearRepository = academicYearRepository;
        this.semesterRepository = semesterRepository;
        this.academicTermRepository = academicTermRepository;
        this.courseRepository = courseRepository;
        this.courseOfferingRepository = courseOfferingRepository;
        this.courseTeacherRepository = courseTeacherRepository;
        this.teacherProfileRepository = teacherProfileRepository;
        this.studentProfileRepository = studentProfileRepository;
        this.enrollmentRepository = enrollmentRepository;
        this.lectureSessionRepository = lectureSessionRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {
        log.info("[DevDemoDataSeeder] Explicit demo seeder invoked.");
        seedDemoData();
    }

    @Transactional
    public void seedDemoData() {
        String envPassword = System.getenv("APP_DEMO_PASSWORD");
        String passwordToUse = (envPassword != null && !envPassword.trim().isEmpty())
                ? envPassword.trim()
                : defaultPassword;

        // 1. Roles
        Role adminRole = roleRepository.findByCode("ADMIN")
                .orElseGet(() -> {
                    Role r = new Role();
                    r.setCode("ADMIN");
                    r.setName("Administrator");
                    r.setDescription("Institutional administrator");
                    return roleRepository.save(r);
                });

        Role teacherRole = roleRepository.findByCode("TEACHER")
                .orElseGet(() -> {
                    Role r = new Role();
                    r.setCode("TEACHER");
                    r.setName("Teacher");
                    r.setDescription("Faculty member and course instructor");
                    return roleRepository.save(r);
                });

        Role studentRole = roleRepository.findByCode("STUDENT")
                .orElseGet(() -> {
                    Role r = new Role();
                    r.setCode("STUDENT");
                    r.setName("Student");
                    r.setDescription("Enrolled college student");
                    return roleRepository.save(r);
                });

        // 2. Admin User (reconcile credentials if admin exists, or create if missing)
        User adminUser = userRepository.findByEmailIgnoreCase("admin@campus.edu")
                .map(existingAdmin -> {
                    boolean needsUpdate = false;
                    if (existingAdmin.getPasswordHash() == null
                            || !passwordEncoder.matches(passwordToUse, existingAdmin.getPasswordHash())) {
                        existingAdmin.setPasswordHash(passwordEncoder.encode(passwordToUse));
                        needsUpdate = true;
                    }
                    if (existingAdmin.getIsActive() == null || !existingAdmin.getIsActive()) {
                        existingAdmin.setIsActive(true);
                        needsUpdate = true;
                    }
                    if (existingAdmin.getRole() == null || !"ADMIN".equalsIgnoreCase(existingAdmin.getRole().getCode())) {
                        existingAdmin.setRole(adminRole);
                        needsUpdate = true;
                    }
                    return needsUpdate ? userRepository.save(existingAdmin) : existingAdmin;
                })
                .orElseGet(() -> {
                    User u = new User();
                    u.setEmail("admin@campus.edu");
                    u.setRole(adminRole);
                    u.setPasswordHash(passwordEncoder.encode(passwordToUse));
                    u.setIsActive(true);
                    return userRepository.save(u);
                });

        ensureLoginIdentifier(adminUser, "admin@campus.edu", "COLLEGE_EMAIL");

        // 3. Department & Program
        Department dept = departmentRepository.findByCodeIgnoreCase("CA")
                .orElseGet(() -> {
                    Department d = new Department();
                    d.setCode("CA");
                    d.setName("Computer Applications");
                    return departmentRepository.save(d);
                });

        Program program = programRepository.findByCodeIgnoreCase("BCA")
                .orElseGet(() -> {
                    Program p = new Program();
                    p.setCode("BCA");
                    p.setName("Bachelor of Computer Applications");
                    p.setDegreeType("UNDERGRADUATE");
                    p.setTotalSemesters(6);
                    p.setDepartment(dept);
                    return programRepository.save(p);
                });

        // 4. Academic Year, Semester & Term
        AcademicYear academicYear = academicYearRepository.findByNameIgnoreCase("2026-2027")
                .orElseGet(() -> {
                    AcademicYear y = new AcademicYear();
                    y.setName("2026-2027");
                    y.setStartDate(LocalDate.of(2026, 7, 1));
                    y.setEndDate(LocalDate.of(2027, 6, 30));
                    y.setIsCurrent(true);
                    return academicYearRepository.save(y);
                });

        Semester semester = semesterRepository.findBySemesterNumber(5)
                .orElseGet(() -> {
                    Semester s = new Semester();
                    s.setSemesterNumber(5);
                    s.setTermType("ODD");
                    return semesterRepository.save(s);
                });

        AcademicTerm term = academicTermRepository.findByProgramAndAcademicYearAndSemester(program, academicYear, semester)
                .orElseGet(() -> {
                    AcademicTerm t = new AcademicTerm();
                    t.setProgram(program);
                    t.setAcademicYear(academicYear);
                    t.setSemester(semester);
                    t.setStartDate(LocalDate.of(2026, 7, 1));
                    t.setEndDate(LocalDate.of(2026, 12, 31));
                    t.setIsActive(true);
                    return academicTermRepository.save(t);
                });

        // 5. Course & Course Offering
        Course course = courseRepository.findByCodeIgnoreCase("BCA-501")
                .orElseGet(() -> {
                    Course c = new Course();
                    c.setCode("BCA-501");
                    c.setName("Java Programming");
                    c.setDepartment(dept);
                    c.setProgram(program);
                    c.setCourseType("THEORY");
                    c.setCredits(4);
                    return courseRepository.save(c);
                });

        CourseOffering offering = courseOfferingRepository.findByCourseIdAndAcademicTermId(course.getId(), term.getId())
                .orElseGet(() -> {
                    CourseOffering co = new CourseOffering();
                    co.setCourse(course);
                    co.setAcademicTerm(term);
                    return courseOfferingRepository.save(co);
                });

        // 6. Teacher User & Profile
        User teacherUser = userRepository.findByEmailIgnoreCase("teacher.sharma@campus.edu")
                .orElseGet(() -> {
                    User u = new User();
                    u.setEmail("teacher.sharma@campus.edu");
                    u.setRole(teacherRole);
                    u.setPasswordHash(passwordEncoder.encode(passwordToUse));
                    u.setIsActive(true);
                    return userRepository.save(u);
                });

        ensureLoginIdentifier(teacherUser, "teacher.sharma@campus.edu", "COLLEGE_EMAIL");
        ensureLoginIdentifier(teacherUser, "TCH-2026-001", "EMPLOYEE_ID");

        TeacherProfile teacherProfile = teacherProfileRepository.findByEmployeeIdIgnoreCase("TCH-2026-001")
                .orElseGet(() -> {
                    TeacherProfile tp = new TeacherProfile();
                    tp.setUser(teacherUser);
                    tp.setEmployeeId("TCH-2026-001");
                    tp.setFirstName("Rajesh");
                    tp.setLastName("Sharma");
                    tp.setDepartment(dept);
                    tp.setQualification("M.Tech, Ph.D in Computer Science");
                    return teacherProfileRepository.save(tp);
                });

        // 7. Course Teacher Assignment
        if (!courseTeacherRepository.existsByCourseOfferingIdAndTeacherProfileId(offering.getId(), teacherProfile.getId())) {
            CourseTeacher ct = new CourseTeacher();
            ct.setCourseOffering(offering);
            ct.setTeacherProfile(teacherProfile);
            ct.setIsPrimary(true);
            courseTeacherRepository.save(ct);
        }

        // 8. Student 1: Saniya Khan (STU-2026-001)
        User studentUser1 = userRepository.findByEmailIgnoreCase("saniya.khan@campus.edu")
                .orElseGet(() -> {
                    User u = new User();
                    u.setEmail("saniya.khan@campus.edu");
                    u.setRole(studentRole);
                    u.setPasswordHash(passwordEncoder.encode(passwordToUse));
                    u.setIsActive(true);
                    return userRepository.save(u);
                });

        ensureLoginIdentifier(studentUser1, "saniya.khan@campus.edu", "COLLEGE_EMAIL");
        ensureLoginIdentifier(studentUser1, "STU-2026-001", "STUDENT_ID");

        StudentProfile studentProfile1 = studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-001")
                .orElseGet(() -> {
                    StudentProfile sp = new StudentProfile();
                    sp.setUser(studentUser1);
                    sp.setStudentId("STU-2026-001");
                    sp.setFirstName("Saniya");
                    sp.setLastName("Khan");
                    sp.setProgram(program);
                    sp.setCurrentTerm(term);
                    sp.setDivision("A");
                    return studentProfileRepository.save(sp);
                });

        // 9. Student 2: Aarav Patel (STU-2026-002)
        User studentUser2 = userRepository.findByEmailIgnoreCase("aarav.patel@campus.edu")
                .orElseGet(() -> {
                    User u = new User();
                    u.setEmail("aarav.patel@campus.edu");
                    u.setRole(studentRole);
                    u.setPasswordHash(passwordEncoder.encode(passwordToUse));
                    u.setIsActive(true);
                    return userRepository.save(u);
                });

        ensureLoginIdentifier(studentUser2, "aarav.patel@campus.edu", "COLLEGE_EMAIL");
        ensureLoginIdentifier(studentUser2, "STU-2026-002", "STUDENT_ID");

        StudentProfile studentProfile2 = studentProfileRepository.findByStudentIdIgnoreCase("STU-2026-002")
                .orElseGet(() -> {
                    StudentProfile sp = new StudentProfile();
                    sp.setUser(studentUser2);
                    sp.setStudentId("STU-2026-002");
                    sp.setFirstName("Aarav");
                    sp.setLastName("Patel");
                    sp.setProgram(program);
                    sp.setCurrentTerm(term);
                    sp.setDivision("A");
                    return studentProfileRepository.save(sp);
                });

        // 10. Enrollments
        if (!enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile1.getId(), offering.getId(), "ACTIVE")) {
            Enrollment e1 = new Enrollment();
            e1.setStudentProfile(studentProfile1);
            e1.setCourseOffering(offering);
            e1.setStatus("ACTIVE");
            enrollmentRepository.save(e1);
        }

        if (!enrollmentRepository.existsByStudentProfileIdAndCourseOfferingIdAndStatus(studentProfile2.getId(), offering.getId(), "ACTIVE")) {
            Enrollment e2 = new Enrollment();
            e2.setStudentProfile(studentProfile2);
            e2.setCourseOffering(offering);
            e2.setStatus("ACTIVE");
            enrollmentRepository.save(e2);
        }

        // 11. Lecture Session for Today
        LocalDate today = LocalDate.now();
        List<LectureSession> existingSessions = lectureSessionRepository.findByCourseOfferingIdAndTeacherProfileIdAndSessionDate(
                offering.getId(),
                teacherProfile.getId(),
                today
        );

        if (existingSessions.isEmpty()) {
            LectureSession session = new LectureSession();
            session.setCourseOffering(offering);
            session.setTeacherProfile(teacherProfile);
            session.setSessionDate(today);
            session.setStartTime(LocalTime.of(10, 0));
            session.setEndTime(LocalTime.of(11, 0));
            session.setStatus("CONDUCTED");
            lectureSessionRepository.save(session);
        }

        log.info("[DevDemoDataSeeder] Safe demo setup complete: 1 Admin, 1 Teacher, 2 Students, 1 Course Offering, 2 Enrollments, 1 Lecture Session ready.");
    }

    private void ensureLoginIdentifier(User user, String identifierValue, String identifierType) {
        if (!loginIdentifierRepository.existsByIdentifierValueIgnoreCase(identifierValue)) {
            LoginIdentifier li = new LoginIdentifier();
            li.setUser(user);
            li.setIdentifierValue(identifierValue);
            li.setIdentifierType(identifierType);
            loginIdentifierRepository.save(li);
        }
    }
}
