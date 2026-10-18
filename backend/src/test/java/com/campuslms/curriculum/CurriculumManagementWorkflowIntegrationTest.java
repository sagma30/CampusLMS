package com.campuslms.curriculum;

import com.campuslms.dto.admin.CourseOfferingResponse;
import com.campuslms.dto.curriculum.*;
import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.service.AdminAcademicStructureService;
import com.campuslms.service.CurriculumService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(properties = {"spring.autoconfigure.exclude="})
@ActiveProfiles("test")
@Transactional
class CurriculumManagementWorkflowIntegrationTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private CurriculumService curriculumService;

    @Autowired
    private AdminAcademicStructureService adminAcademicStructureService;

    @Autowired
    private CourseCurriculumRepository curriculumRepository;

    @Autowired
    private CurriculumUnitRepository unitRepository;

    @Autowired
    private CurriculumTopicRepository topicRepository;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private SemesterRepository semesterRepository;

    @Autowired
    private DepartmentRepository departmentRepository;

    @Autowired
    private ProgramRepository programRepository;

    @Autowired
    private AcademicYearRepository academicYearRepository;

    @Autowired
    private AcademicTermRepository academicTermRepository;

    @Autowired
    private CourseOfferingRepository courseOfferingRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private TeacherProfileRepository teacherProfileRepository;

    private User adminUser;
    private User caHeadUser;
    private User caRegularTeacherUser;
    private User mgmtHeadUser;

    private Authentication adminAuth;
    private Authentication caHeadAuth;
    private Authentication caRegularTeacherAuth;
    private Authentication mgmtHeadAuth;

    private Department caDepartment;
    private Department mgmtDepartment;
    private TeacherProfile caHeadProfile;
    private TeacherProfile caRegularTeacherProfile;
    private TeacherProfile mgmtHeadProfile;

    private Program bcaProgram;
    private Course javaCourse;
    private Course mgmtCourse;
    private Semester sem5;
    private Semester sem6;
    private AcademicTerm activeTermSem5;
    private CourseOffering offeringSem5;

    @BeforeEach
    void setupTestData() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            String catalog = connection.getCatalog();
            assertEquals("campuslms_test", catalog,
                    "CRITICAL SAFETY VIOLATION: Test connection is targeted at '" + catalog + "', expected 'campuslms_test'!");
        }

        Role adminRole = roleRepository.findByCode("ADMIN").orElseThrow();
        Role teacherRole = roleRepository.findByCode("TEACHER").orElseThrow();

        // 1. Setup Departments
        caDepartment = departmentRepository.findByCodeIgnoreCase("CA-DEPT-TEST")
                .orElseGet(() -> {
                    Department d = new Department();
                    d.setCode("CA-DEPT-TEST");
                    d.setName("Computer Applications Department");
                    return departmentRepository.save(d);
                });

        mgmtDepartment = departmentRepository.findByCodeIgnoreCase("MGMT-DEPT-TEST")
                .orElseGet(() -> {
                    Department d = new Department();
                    d.setCode("MGMT-DEPT-TEST");
                    d.setName("Management Department");
                    return departmentRepository.save(d);
                });

        // 2. Setup Users & Teacher Profiles
        adminUser = createTestUser("admin_test_" + System.nanoTime() + "@campus.edu", adminRole);
        caHeadUser = createTestUser("ca_head_" + System.nanoTime() + "@campus.edu", teacherRole);
        caRegularTeacherUser = createTestUser("ca_teacher_" + System.nanoTime() + "@campus.edu", teacherRole);
        mgmtHeadUser = createTestUser("mgmt_head_" + System.nanoTime() + "@campus.edu", teacherRole);

        caHeadProfile = createTeacherProfile(caHeadUser, "EMP-CA-01", "Dr. Amit", "Sharma", caDepartment);
        caRegularTeacherProfile = createTeacherProfile(caRegularTeacherUser, "EMP-CA-02", "Priya", "Nair", caDepartment);
        mgmtHeadProfile = createTeacherProfile(mgmtHeadUser, "EMP-MGMT-01", "Dr. Vikram", "Mehta", mgmtDepartment);

        // 3. Designate Department Heads
        caDepartment.setHeadTeacher(caHeadProfile);
        caDepartment = departmentRepository.save(caDepartment);

        mgmtDepartment.setHeadTeacher(mgmtHeadProfile);
        mgmtDepartment = departmentRepository.save(mgmtDepartment);

        // 4. Setup Authentication Tokens
        adminAuth = new UsernamePasswordAuthenticationToken(adminUser.getEmail(), null, List.of(new SimpleGrantedAuthority("ROLE_ADMIN")));
        caHeadAuth = new UsernamePasswordAuthenticationToken(caHeadUser.getEmail(), null, List.of(new SimpleGrantedAuthority("ROLE_TEACHER")));
        caRegularTeacherAuth = new UsernamePasswordAuthenticationToken(caRegularTeacherUser.getEmail(), null, List.of(new SimpleGrantedAuthority("ROLE_TEACHER")));
        mgmtHeadAuth = new UsernamePasswordAuthenticationToken(mgmtHeadUser.getEmail(), null, List.of(new SimpleGrantedAuthority("ROLE_TEACHER")));

        // 5. Setup Academic Structure
        bcaProgram = programRepository.findByCodeIgnoreCase("BCA-TEST")
                .orElseGet(() -> {
                    Program p = new Program();
                    p.setCode("BCA-TEST");
                    p.setName("Bachelor of Computer Applications");
                    p.setDegreeType("UNDERGRADUATE");
                    p.setTotalSemesters(6);
                    p.setDepartment(caDepartment);
                    return programRepository.save(p);
                });

        javaCourse = courseRepository.findByCodeIgnoreCase("BCA-501-TEST")
                .orElseGet(() -> {
                    Course c = new Course();
                    c.setCode("BCA-501-TEST");
                    c.setName("Java Programming Test");
                    c.setDepartment(caDepartment);
                    c.setProgram(bcaProgram);
                    c.setCredits(4);
                    c.setCourseType("THEORY");
                    return courseRepository.save(c);
                });

        mgmtCourse = courseRepository.findByCodeIgnoreCase("BBA-101-TEST")
                .orElseGet(() -> {
                    Course c = new Course();
                    c.setCode("BBA-101-TEST");
                    c.setName("Principles of Management");
                    c.setDepartment(mgmtDepartment);
                    c.setProgram(bcaProgram);
                    c.setCredits(3);
                    c.setCourseType("THEORY");
                    return courseRepository.save(c);
                });

        sem5 = semesterRepository.findBySemesterNumber(5)
                .orElseGet(() -> {
                    Semester s = new Semester();
                    s.setSemesterNumber(5);
                    s.setTermType("ODD");
                    return semesterRepository.save(s);
                });

        sem6 = semesterRepository.findBySemesterNumber(6)
                .orElseGet(() -> {
                    Semester s = new Semester();
                    s.setSemesterNumber(6);
                    s.setTermType("EVEN");
                    return semesterRepository.save(s);
                });

        AcademicYear year = academicYearRepository.findByNameIgnoreCase("2024-2025")
                .orElseGet(() -> {
                    AcademicYear y = new AcademicYear();
                    y.setName("2024-2025");
                    y.setStartDate(LocalDate.of(2024, 7, 1));
                    y.setEndDate(LocalDate.of(2025, 6, 30));
                    return academicYearRepository.save(y);
                });

        activeTermSem5 = academicTermRepository.findByProgramAndAcademicYearAndSemester(bcaProgram, year, sem5)
                .orElseGet(() -> {
                    AcademicTerm t = new AcademicTerm();
                    t.setProgram(bcaProgram);
                    t.setAcademicYear(year);
                    t.setSemester(sem5);
                    t.setStartDate(LocalDate.of(2024, 7, 15));
                    t.setEndDate(LocalDate.of(2024, 12, 15));
                    t.setIsActive(true);
                    return academicTermRepository.save(t);
                });

        offeringSem5 = courseOfferingRepository.findByCourseIdAndAcademicTermId(javaCourse.getId(), activeTermSem5.getId())
                .orElseGet(() -> {
                    CourseOffering co = new CourseOffering();
                    co.setCourse(javaCourse);
                    co.setAcademicTerm(activeTermSem5);
                    co.setCurriculum(null);
                    return courseOfferingRepository.save(co);
                });
    }

    private User createTestUser(String email, Role role) {
        User u = new User();
        u.setEmail(email);
        u.setPasswordHash("$2a$10$hashedPasswordPlaceholder");
        u.setRole(role);
        u.setIsActive(true);
        return userRepository.save(u);
    }

    private TeacherProfile createTeacherProfile(User user, String empId, String first, String last, Department dept) {
        TeacherProfile tp = new TeacherProfile();
        tp.setUser(user);
        tp.setEmployeeId(empId);
        tp.setFirstName(first);
        tp.setLastName(last);
        tp.setDepartment(dept);
        return teacherProfileRepository.save(tp);
    }

    // =========================================================================
    // 1. ROLE PERMISSIONS & DEPARTMENT BOUNDARIES TESTS
    // =========================================================================

    @Test
    @DisplayName("Role Boundaries: Admin and designated Department Head can create draft; Regular teacher is forbidden")
    void verifyDepartmentHeadAndTeacherBoundaries() {
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-V1");
        req.setTitle("BCA-501 Java Draft");
        req.setSyllabusOverview("Overview of Java");

        // 1. Regular teacher in same department cannot create draft -> 403 Forbidden
        assertThrows(AccessDeniedException.class, () ->
                curriculumService.createDraftCurriculum(req, caRegularTeacherAuth));

        // 2. Department head of another department cannot create draft -> 403 Forbidden
        assertThrows(AccessDeniedException.class, () ->
                curriculumService.createDraftCurriculum(req, mgmtHeadAuth));

        // 3. Designated department head CAN create draft for their department
        CurriculumDetailResponse headCreated = curriculumService.createDraftCurriculum(req, caHeadAuth);
        assertNotNull(headCreated.getId());
        assertEquals("DRAFT", headCreated.getStatus());

        // 4. Admin CAN manage curricula across all departments
        CreateCurriculumRequest mgmtReq = new CreateCurriculumRequest();
        mgmtReq.setCourseId(mgmtCourse.getId());
        mgmtReq.setSemesterId(sem5.getId());
        mgmtReq.setSchemeVersion("2024-MGMT");
        mgmtReq.setTitle("Principles of Mgmt Draft");
        mgmtReq.setSyllabusOverview("Overview of Management");

        CurriculumDetailResponse adminCreated = curriculumService.createDraftCurriculum(mgmtReq, adminAuth);
        assertNotNull(adminCreated.getId());
    }

    @Test
    @DisplayName("Read Boundaries: Regular teacher can inspect PUBLISHED curriculum, but cannot inspect DRAFT")
    void verifyReadBoundariesForRegularTeachers() {
        // Create draft as CA head
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-READ-TEST");
        req.setTitle("Java Read Test");
        req.setSyllabusOverview("Overview");

        CurriculumDetailResponse draft = curriculumService.createDraftCurriculum(req, caHeadAuth);

        // Regular teacher cannot inspect DRAFT -> 403 Forbidden
        assertThrows(AccessDeniedException.class, () ->
                curriculumService.getCurriculumDetails(draft.getId(), caRegularTeacherAuth));

        // Add unit & topic and publish
        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1");
        uReq.setPlannedLectures(8);
        CurriculumUnitResponse unit = curriculumService.addUnit(draft.getId(), uReq, caHeadAuth);

        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Topic 1");
        tReq.setSubtopics("Subtopics");
        curriculumService.addTopic(draft.getId(), unit.getId(), tReq, caHeadAuth);

        curriculumService.publishCurriculum(draft.getId(), caHeadAuth);

        // Once PUBLISHED, regular teacher CAN inspect curriculum details
        CurriculumDetailResponse publishedView = curriculumService.getCurriculumDetails(draft.getId(), caRegularTeacherAuth);
        assertEquals("PUBLISHED", publishedView.getStatus());
        assertEquals(1, publishedView.getUnits().size());
    }

    // =========================================================================
    // 2. DRAFT EDITING TESTS
    // =========================================================================

    @Test
    @DisplayName("Draft Editing: Add, update, delete units and topics in DRAFT curriculum")
    void verifyDraftEditingWorkflow() {
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-DRAFT-EDIT");
        req.setTitle("Draft Edit Test");
        req.setSyllabusOverview("Initial overview");

        CurriculumDetailResponse draft = curriculumService.createDraftCurriculum(req, caHeadAuth);
        Long curId = draft.getId();

        // 1. Update metadata
        UpdateCurriculumRequest updateReq = new UpdateCurriculumRequest();
        updateReq.setTitle("Draft Edit Test Updated");
        updateReq.setSyllabusOverview("Updated overview");
        CurriculumDetailResponse updatedCur = curriculumService.updateDraftCurriculum(curId, updateReq, caHeadAuth);
        assertEquals("Draft Edit Test Updated", updatedCur.getTitle());

        // 2. Add Unit
        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1 Title");
        uReq.setPlannedLectures(9);
        CurriculumUnitResponse unit = curriculumService.addUnit(curId, uReq, caHeadAuth);
        assertEquals(1, unit.getUnitNumber());

        // 3. Add Topic
        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Topic 1.1");
        tReq.setSubtopics("Subtopics 1.1");
        CurriculumTopicResponse topic = curriculumService.addTopic(curId, unit.getId(), tReq, caHeadAuth);
        assertEquals("1.1", topic.getTopicCode());

        // 4. Update Topic
        UpdateCurriculumTopicRequest utReq = new UpdateCurriculumTopicRequest();
        utReq.setTopicCode("1.1-UPDATED");
        utReq.setTitle("Topic 1.1 Updated");
        utReq.setSubtopics("Updated subtopics");
        CurriculumTopicResponse updatedTopic = curriculumService.updateTopic(curId, unit.getId(), topic.getId(), utReq, caHeadAuth);
        assertEquals("1.1-UPDATED", updatedTopic.getTopicCode());

        // 5. Duplicate DRAFT check
        assertThrows(IllegalStateException.class, () ->
                curriculumService.createDraftCurriculum(req, caHeadAuth));

        // 6. Delete Topic & Unit
        curriculumService.deleteTopic(curId, unit.getId(), topic.getId(), caHeadAuth);
        curriculumService.deleteUnit(curId, unit.getId(), caHeadAuth);

        CurriculumDetailResponse afterDelete = curriculumService.getCurriculumDetails(curId, caHeadAuth);
        assertTrue(afterDelete.getUnits().isEmpty());
    }

    // =========================================================================
    // 3. INCOMPLETE PUBLICATION WORKFLOW TESTS
    // =========================================================================

    @Test
    @DisplayName("Controlled Publication: Rejects incomplete curriculum and publishes valid curriculum")
    void verifyPublicationValidation() {
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-PUB-TEST");
        req.setTitle("Pub Validation Test");
        req.setSyllabusOverview("Overview");

        CurriculumDetailResponse draft = curriculumService.createDraftCurriculum(req, caHeadAuth);
        Long curId = draft.getId();

        // 1. Rejects publication when 0 units exist
        IllegalArgumentException ex1 = assertThrows(IllegalArgumentException.class, () ->
                curriculumService.publishCurriculum(curId, caHeadAuth));
        assertTrue(ex1.getMessage().contains("must contain at least one unit"));

        // 2. Add Unit without topics
        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1");
        uReq.setPlannedLectures(6);
        CurriculumUnitResponse unit = curriculumService.addUnit(curId, uReq, caHeadAuth);

        // 3. Rejects publication when unit has 0 topics
        IllegalArgumentException ex2 = assertThrows(IllegalArgumentException.class, () ->
                curriculumService.publishCurriculum(curId, caHeadAuth));
        assertTrue(ex2.getMessage().contains("must contain at least one topic"));

        // 4. Add valid Topic
        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Topic 1.1");
        tReq.setSubtopics("Topic subtopics content");
        curriculumService.addTopic(curId, unit.getId(), tReq, caHeadAuth);

        // 5. Publication succeeds once complete
        CurriculumDetailResponse published = curriculumService.publishCurriculum(curId, caHeadAuth);
        assertEquals("PUBLISHED", published.getStatus());
        assertNotNull(published.getPublishedAt());
        assertEquals(caHeadUser.getId(), published.getPublishedByUserId());
    }

    // =========================================================================
    // 4. PUBLISHED IMMUTABILITY TESTS
    // =========================================================================

    @Test
    @DisplayName("Published Immutability: Modifications and deletions on PUBLISHED curriculum are strictly rejected")
    void verifyPublishedImmutability() {
        // Setup published curriculum
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-IMMUTABLE-TEST");
        req.setTitle("Immutable Curriculum");
        req.setSyllabusOverview("Immutable Overview");

        CurriculumDetailResponse draft = curriculumService.createDraftCurriculum(req, caHeadAuth);
        Long curId = draft.getId();

        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1");
        uReq.setPlannedLectures(10);
        CurriculumUnitResponse unit = curriculumService.addUnit(curId, uReq, caHeadAuth);

        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Topic 1.1");
        tReq.setSubtopics("Subtopics");
        CurriculumTopicResponse topic = curriculumService.addTopic(curId, unit.getId(), tReq, caHeadAuth);

        curriculumService.publishCurriculum(curId, caHeadAuth);

        // 1. Modifying metadata on PUBLISHED curriculum is rejected
        UpdateCurriculumRequest upReq = new UpdateCurriculumRequest();
        upReq.setTitle("Hacked Title");
        upReq.setSyllabusOverview("Hacked Overview");
        assertThrows(IllegalStateException.class, () ->
                curriculumService.updateDraftCurriculum(curId, upReq, caHeadAuth));

        // 2. Adding unit to PUBLISHED curriculum is rejected
        CreateCurriculumUnitRequest newUnitReq = new CreateCurriculumUnitRequest();
        newUnitReq.setUnitNumber(2);
        newUnitReq.setTitle("Unit 2");
        assertThrows(IllegalStateException.class, () ->
                curriculumService.addUnit(curId, newUnitReq, caHeadAuth));

        // 3. Adding topic to PUBLISHED curriculum is rejected
        CreateCurriculumTopicRequest newTopicReq = new CreateCurriculumTopicRequest();
        newTopicReq.setTopicCode("1.2");
        newTopicReq.setTitle("Topic 1.2");
        newTopicReq.setSubtopics("Subtopics");
        assertThrows(IllegalStateException.class, () ->
                curriculumService.addTopic(curId, unit.getId(), newTopicReq, caHeadAuth));

        // 4. Deleting PUBLISHED curriculum is rejected
        assertThrows(IllegalStateException.class, () ->
                curriculumService.deleteCurriculum(curId, caHeadAuth));
    }

    // =========================================================================
    // 5. REVISION PRESERVATION TESTS
    // =========================================================================

    @Test
    @DisplayName("Revision Branching: Creating a new revision branches a DRAFT and preserves the published revision untouched")
    void verifyRevisionCreationAndPreservation() {
        // Setup published revision 1
        CreateCurriculumRequest req = new CreateCurriculumRequest();
        req.setCourseId(javaCourse.getId());
        req.setSemesterId(sem5.getId());
        req.setSchemeVersion("2024-REV-TEST");
        req.setTitle("Java Programming Rev 1");
        req.setSyllabusOverview("Original Overview");

        CurriculumDetailResponse rev1Draft = curriculumService.createDraftCurriculum(req, caHeadAuth);
        Long rev1Id = rev1Draft.getId();

        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1 - Basics");
        uReq.setPlannedLectures(9);
        CurriculumUnitResponse unit = curriculumService.addUnit(rev1Id, uReq, caHeadAuth);

        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Intro");
        tReq.setSubtopics("Intro subtopics");
        curriculumService.addTopic(rev1Id, unit.getId(), tReq, caHeadAuth);

        CurriculumDetailResponse rev1Published = curriculumService.publishCurriculum(rev1Id, caHeadAuth);
        assertEquals(1, rev1Published.getRevisionNumber());
        assertEquals("PUBLISHED", rev1Published.getStatus());

        // Create revision 2
        CurriculumDetailResponse rev2 = curriculumService.createRevision(rev1Id, caHeadAuth);
        assertNotNull(rev2.getId());
        assertNotEquals(rev1Id, rev2.getId());
        assertEquals(2, rev2.getRevisionNumber());
        assertEquals("DRAFT", rev2.getStatus());
        assertEquals(1, rev2.getUnits().size());
        assertEquals(1, rev2.getUnits().get(0).getTopics().size());

        // Verify source rev 1 is completely preserved
        CurriculumDetailResponse rev1Refetched = curriculumService.getCurriculumDetails(rev1Id, caHeadAuth);
        assertEquals("PUBLISHED", rev1Refetched.getStatus());
        assertEquals(1, rev1Refetched.getRevisionNumber());
        assertEquals("Java Programming Rev 1", rev1Refetched.getTitle());
    }

    // =========================================================================
    // 6. OFFERING COMPATIBILITY & BINDING TESTS
    // =========================================================================

    @Test
    @DisplayName("Offering Binding: Rejects DRAFT, course mismatch, semester mismatch; accepts compatible PUBLISHED curriculum")
    void verifyOfferingBindingRules() {
        // 1. Create a DRAFT curriculum
        CreateCurriculumRequest draftReq = new CreateCurriculumRequest();
        draftReq.setCourseId(javaCourse.getId());
        draftReq.setSemesterId(sem5.getId());
        draftReq.setSchemeVersion("2024-BIND-TEST");
        draftReq.setTitle("Java Draft for Binding");
        draftReq.setSyllabusOverview("Overview");

        CurriculumDetailResponse draft = curriculumService.createDraftCurriculum(draftReq, caHeadAuth);

        // Binding DRAFT is rejected
        IllegalArgumentException draftBindEx = assertThrows(IllegalArgumentException.class, () ->
                curriculumService.bindCurriculumToOffering(offeringSem5.getId(), draft.getId(), caHeadAuth));
        assertTrue(draftBindEx.getMessage().contains("Only PUBLISHED curricula can be bound"));

        // Add unit & topic to draft and publish
        CreateCurriculumUnitRequest uReq = new CreateCurriculumUnitRequest();
        uReq.setUnitNumber(1);
        uReq.setTitle("Unit 1");
        uReq.setPlannedLectures(8);
        CurriculumUnitResponse unit = curriculumService.addUnit(draft.getId(), uReq, caHeadAuth);

        CreateCurriculumTopicRequest tReq = new CreateCurriculumTopicRequest();
        tReq.setTopicCode("1.1");
        tReq.setTitle("Topic 1.1");
        tReq.setSubtopics("Subtopics");
        curriculumService.addTopic(draft.getId(), unit.getId(), tReq, caHeadAuth);

        CurriculumDetailResponse publishedJava = curriculumService.publishCurriculum(draft.getId(), caHeadAuth);

        // 2. Course Mismatch: Create published MGMT curriculum and attempt to bind to Java offering
        CreateCurriculumRequest mgmtReq = new CreateCurriculumRequest();
        mgmtReq.setCourseId(mgmtCourse.getId());
        mgmtReq.setSemesterId(sem5.getId());
        mgmtReq.setSchemeVersion("2024-MGMT-BIND");
        mgmtReq.setTitle("MGMT Curriculum");
        mgmtReq.setSyllabusOverview("Overview");

        CurriculumDetailResponse mgmtDraft = curriculumService.createDraftCurriculum(mgmtReq, mgmtHeadAuth);
        CurriculumUnitResponse mUnit = curriculumService.addUnit(mgmtDraft.getId(), uReq, mgmtHeadAuth);
        curriculumService.addTopic(mgmtDraft.getId(), mUnit.getId(), tReq, mgmtHeadAuth);
        CurriculumDetailResponse publishedMgmt = curriculumService.publishCurriculum(mgmtDraft.getId(), mgmtHeadAuth);

        IllegalArgumentException courseMismatchEx = assertThrows(IllegalArgumentException.class, () ->
                curriculumService.bindCurriculumToOffering(offeringSem5.getId(), publishedMgmt.getId(), adminAuth));
        assertTrue(courseMismatchEx.getMessage().contains("Course mismatch"));

        // 3. Semester Mismatch: Create published Java curriculum for Semester 6 and bind to Semester 5 offering
        CreateCurriculumRequest sem6Req = new CreateCurriculumRequest();
        sem6Req.setCourseId(javaCourse.getId());
        sem6Req.setSemesterId(sem6.getId());
        sem6Req.setSchemeVersion("2024-SEM6-BIND");
        sem6Req.setTitle("Java Sem 6 Curriculum");
        sem6Req.setSyllabusOverview("Overview");

        CurriculumDetailResponse sem6Draft = curriculumService.createDraftCurriculum(sem6Req, caHeadAuth);
        CurriculumUnitResponse s6Unit = curriculumService.addUnit(sem6Draft.getId(), uReq, caHeadAuth);
        curriculumService.addTopic(sem6Draft.getId(), s6Unit.getId(), tReq, caHeadAuth);
        CurriculumDetailResponse publishedSem6 = curriculumService.publishCurriculum(sem6Draft.getId(), caHeadAuth);

        IllegalArgumentException semMismatchEx = assertThrows(IllegalArgumentException.class, () ->
                curriculumService.bindCurriculumToOffering(offeringSem5.getId(), publishedSem6.getId(), caHeadAuth));
        assertTrue(semMismatchEx.getMessage().contains("Semester mismatch"));

        // 4. Compatible Binding succeeds
        CourseOfferingResponse boundOffering = curriculumService.bindCurriculumToOffering(offeringSem5.getId(), publishedJava.getId(), caHeadAuth);
        assertNotNull(boundOffering);

        CourseOffering refetchedOffering = courseOfferingRepository.findById(offeringSem5.getId()).orElseThrow();
        assertNotNull(refetchedOffering.getCurriculum());
        assertEquals(publishedJava.getId(), refetchedOffering.getCurriculum().getId());
    }
}
