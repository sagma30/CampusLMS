package com.campuslms.curriculum;

import com.campuslms.entity.*;
import com.campuslms.repository.*;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.orm.jpa.JpaSystemException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(properties = {"spring.autoconfigure.exclude="})
@ActiveProfiles("test")
@Transactional
class CurriculumDomainRepositoryTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private EntityManager entityManager;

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
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private AcademicYearRepository academicYearRepository;

    @Autowired
    private AcademicTermRepository academicTermRepository;

    @Autowired
    private CourseOfferingRepository courseOfferingRepository;

    private Course course;
    private Semester semester;
    private User adminUser;

    @BeforeEach
    void verifyDatabaseSafetyTarget() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            String catalog = connection.getCatalog();
            assertEquals("campuslms_test", catalog,
                    "CRITICAL SAFETY VIOLATION: Test connection is targeted at '" + catalog + "', expected 'campuslms_test'!");
        }

        Department dept = new Department();
        dept.setCode("TEST-DEPT-" + System.nanoTime());
        dept.setName("Test Department");
        dept = departmentRepository.save(dept);

        Program prog = new Program();
        prog.setDepartment(dept);
        prog.setCode("TEST-PROG-" + System.nanoTime());
        prog.setName("Test Program");
        prog.setDegreeType("UNDERGRADUATE");
        prog.setTotalSemesters(6);
        prog = programRepository.save(prog);

        course = new Course();
        course.setCode("TEST-CRS-" + System.nanoTime());
        course.setName("Test Course");
        course.setDepartment(dept);
        course.setProgram(prog);
        course.setCourseType("THEORY");
        course.setCredits(4);
        course = courseRepository.save(course);

        semester = semesterRepository.findBySemesterNumber(5)
                .orElseGet(() -> {
                    Semester sem = new Semester();
                    sem.setSemesterNumber(5);
                    sem.setTermType("ODD");
                    return semesterRepository.save(sem);
                });

        Role adminRole = roleRepository.findByCode("ADMIN")
                .orElseGet(() -> {
                    Role r = new Role();
                    r.setCode("ADMIN");
                    r.setName("Admin");
                    return roleRepository.save(r);
                });

        adminUser = new User();
        adminUser.setEmail("admin-" + System.nanoTime() + "@campus.edu");
        adminUser.setPasswordHash("$2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe");
        adminUser.setRole(adminRole);
        adminUser.setIsActive(true);
        adminUser = userRepository.save(adminUser);
    }

    @Test
    @DisplayName("CURR-01: Create, persist, and fetch course curriculum with nullable planned lectures (Unit 5 rule)")
    void createAndPersistCurriculumAggregate() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Java Programming Official Syllabus");
        curriculum.setSyllabusOverview("Comprehensive core Java syllabus covering OOP and JVM internals.");
        curriculum.setStatus("DRAFT");

        // Unit 1: with planned lectures
        CurriculumUnit unit1 = new CurriculumUnit();
        unit1.setUnitNumber(1);
        unit1.setTitle("Unit 1: Introduction to Java");
        unit1.setDescription("Overview of Java syntax, OOP concepts, JVM and tools.");
        unit1.setPlannedLectures(9);
        unit1.setSequenceOrder(1);

        CurriculumTopic topic11 = new CurriculumTopic();
        topic11.setTopicCode("1.1");
        topic11.setTitle("Introduction to Java");
        topic11.setSubtopics("Why Java, OOP Paradigms, Java vs C++, Features");
        topic11.setSequenceOrder(1);
        unit1.addTopic(topic11);

        // Unit 5: Planned lectures is NULL (official syllabus does not specify them)
        CurriculumUnit unit5 = new CurriculumUnit();
        unit5.setUnitNumber(5);
        unit5.setTitle("Unit 5: Advanced Java Concepts");
        unit5.setDescription("Multithreading and networking");
        unit5.setPlannedLectures(null); // Explicitly NULL per specification
        unit5.setSequenceOrder(5);

        CurriculumTopic topic51 = new CurriculumTopic();
        topic51.setTopicCode("5.1");
        topic51.setTitle("Multithreading");
        topic51.setSubtopics("Thread lifecycle, synchronization, inter-thread communication");
        topic51.setSequenceOrder(1);
        unit5.addTopic(topic51);

        curriculum.addUnit(unit1);
        curriculum.addUnit(unit5);

        // Persist draft with units and topics
        CourseCurriculum saved = curriculumRepository.saveAndFlush(curriculum);
        assertNotNull(saved.getId(), "Curriculum ID must be generated");

        // Transition from DRAFT to PUBLISHED
        saved.setStatus("PUBLISHED");
        saved.setPublishedAt(Instant.now());
        saved.setPublishedBy(adminUser);
        saved = curriculumRepository.saveAndFlush(saved);

        Optional<CourseCurriculum> fetched = curriculumRepository.findWithUnitsById(saved.getId());
        assertTrue(fetched.isPresent(), "Curriculum must be fetchable with units");
        assertEquals(2, fetched.get().getUnits().size());

        CurriculumUnit fetchedUnit1 = fetched.get().getUnits().stream()
                .filter(u -> u.getUnitNumber() == 1).findFirst().orElseThrow();
        assertEquals(9, fetchedUnit1.getPlannedLectures());
        assertEquals(1, fetchedUnit1.getTopics().size());
        assertEquals("1.1", fetchedUnit1.getTopics().get(0).getTopicCode());

        CurriculumUnit fetchedUnit5 = fetched.get().getUnits().stream()
                .filter(u -> u.getUnitNumber() == 5).findFirst().orElseThrow();
        assertNull(fetchedUnit5.getPlannedLectures(), "Unit 5 planned lectures must remain null");
        assertEquals(1, fetchedUnit5.getTopics().size());
        assertEquals("5.1", fetchedUnit5.getTopics().get(0).getTopicCode());
    }

    @Test
    @DisplayName("CURR-02: Versioning and publication queries work correctly")
    void versioningAndStatusQueries() {
        CourseCurriculum draftV1 = new CourseCurriculum();
        draftV1.setCourse(course);
        draftV1.setSemester(semester);
        draftV1.setSchemeVersion("2024 Scheme");
        draftV1.setRevisionNumber(1);
        draftV1.setTitle("Syllabus v1 (Published)");
        draftV1.setSyllabusOverview("Overview 1");
        draftV1.setStatus("PUBLISHED");
        draftV1.setPublishedAt(Instant.now());
        curriculumRepository.saveAndFlush(draftV1);

        CourseCurriculum draftV2 = new CourseCurriculum();
        draftV2.setCourse(course);
        draftV2.setSemester(semester);
        draftV2.setSchemeVersion("2024 Scheme");
        draftV2.setRevisionNumber(2);
        draftV2.setTitle("Syllabus v2 (Draft)");
        draftV2.setSyllabusOverview("Overview 2");
        draftV2.setStatus("DRAFT");
        curriculumRepository.saveAndFlush(draftV2);

        List<CourseCurriculum> revisions = curriculumRepository.findByCourseIdAndSemesterIdOrderByRevisionNumberDesc(
                course.getId(), semester.getId()
        );
        assertEquals(2, revisions.size());
        assertEquals(2, revisions.get(0).getRevisionNumber(), "Latest revision must be first");
        assertEquals(1, revisions.get(1).getRevisionNumber());

        Optional<CourseCurriculum> published = curriculumRepository.findFirstByCourseIdAndSemesterIdAndStatusOrderByRevisionNumberDesc(
                course.getId(), semester.getId(), "PUBLISHED"
        );
        assertTrue(published.isPresent());
        assertEquals(1, published.get().getRevisionNumber());
    }

    @Test
    @DisplayName("CURR-03: Course offering can reference curriculum, protecting historical records")
    void courseOfferingCurriculumReference() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Official Curriculum");
        curriculum.setSyllabusOverview("Overview");
        curriculum.setStatus("PUBLISHED");
        curriculum = curriculumRepository.saveAndFlush(curriculum);

        AcademicYear year = new AcademicYear();
        year.setName("TEST-AY-" + System.nanoTime());
        year.setStartDate(LocalDate.of(2026, 7, 1));
        year.setEndDate(LocalDate.of(2027, 6, 30));
        year.setIsCurrent(true);
        year = academicYearRepository.save(year);

        AcademicTerm term = new AcademicTerm();
        term.setProgram(course.getProgram());
        term.setAcademicYear(year);
        term.setSemester(semester);
        term.setStartDate(LocalDate.of(2026, 7, 1));
        term.setEndDate(LocalDate.of(2026, 12, 31));
        term.setIsActive(true);
        term = academicTermRepository.save(term);

        CourseOffering offering = new CourseOffering();
        offering.setCourse(course);
        offering.setAcademicTerm(term);
        offering.setCurriculum(curriculum);
        offering = courseOfferingRepository.saveAndFlush(offering);

        assertNotNull(offering.getId());
        assertTrue(courseOfferingRepository.existsByCurriculumId(curriculum.getId()));
        List<CourseOffering> offerings = courseOfferingRepository.findByCurriculumId(curriculum.getId());
        assertEquals(1, offerings.size());
        assertEquals(offering.getId(), offerings.get(0).getId());
    }

    @Test
    @DisplayName("CURR-04: Cannot delete published curriculum (PostgreSQL trigger enforcement)")
    void cannotDeletePublishedCurriculum() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Published Curriculum");
        curriculum.setSyllabusOverview("Overview");
        curriculum.setStatus("PUBLISHED");
        curriculum.setPublishedAt(Instant.now());
        curriculum = curriculumRepository.saveAndFlush(curriculum);

        Long curriculumId = curriculum.getId();
        assertThrows(JpaSystemException.class, () -> {
            curriculumRepository.deleteById(curriculumId);
            curriculumRepository.flush();
        });
    }

    @Test
    @DisplayName("CURR-05: Cannot modify content of published curriculum in-place (PostgreSQL trigger enforcement)")
    void cannotModifyContentOfPublishedCurriculum() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Original Title");
        curriculum.setSyllabusOverview("Original Overview");
        curriculum.setStatus("PUBLISHED");
        curriculum.setPublishedAt(Instant.now());
        CourseCurriculum savedCurriculum = curriculumRepository.saveAndFlush(curriculum);

        savedCurriculum.setTitle("Altered Title");
        assertThrows(JpaSystemException.class, () -> {
            curriculumRepository.saveAndFlush(savedCurriculum);
        });
    }

    @Test
    @DisplayName("CURR-06: Cannot delete units under published curriculum (PostgreSQL trigger enforcement)")
    void cannotDeleteUnitsUnderPublishedCurriculum() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Published Curriculum With Units");
        curriculum.setSyllabusOverview("Overview");
        curriculum.setStatus("DRAFT");

        CurriculumUnit unit = new CurriculumUnit();
        unit.setUnitNumber(1);
        unit.setTitle("Unit 1");
        unit.setPlannedLectures(10);
        curriculum.addUnit(unit);

        curriculum = curriculumRepository.saveAndFlush(curriculum);

        curriculum.setStatus("PUBLISHED");
        curriculum.setPublishedAt(Instant.now());
        curriculum = curriculumRepository.saveAndFlush(curriculum);

        Long unitId = curriculum.getUnits().get(0).getId();

        entityManager.flush();
        entityManager.clear();

        assertThrows(JpaSystemException.class, () -> {
            unitRepository.deleteById(unitId);
            unitRepository.flush();
        });
    }

    @Test
    @DisplayName("CURR-07: Cannot delete topics under published curriculum (PostgreSQL trigger enforcement)")
    void cannotDeleteTopicsUnderPublishedCurriculum() {
        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion("2024 Scheme");
        curriculum.setRevisionNumber(1);
        curriculum.setTitle("Published Curriculum With Topic");
        curriculum.setSyllabusOverview("Overview");
        curriculum.setStatus("DRAFT");

        CurriculumUnit unit = new CurriculumUnit();
        unit.setUnitNumber(1);
        unit.setTitle("Unit 1");
        unit.setPlannedLectures(10);

        CurriculumTopic topic = new CurriculumTopic();
        topic.setTopicCode("1.1");
        topic.setTitle("Topic 1.1");
        topic.setSubtopics("Subtopics");
        unit.addTopic(topic);

        curriculum.addUnit(unit);
        curriculum = curriculumRepository.saveAndFlush(curriculum);

        curriculum.setStatus("PUBLISHED");
        curriculum.setPublishedAt(Instant.now());
        curriculum = curriculumRepository.saveAndFlush(curriculum);

        Long topicId = curriculum.getUnits().get(0).getTopics().get(0).getId();

        entityManager.flush();
        entityManager.clear();

        assertThrows(JpaSystemException.class, () -> {
            topicRepository.deleteById(topicId);
            topicRepository.flush();
        });
    }

    @Test
    @DisplayName("CURR-08: Revision lifecycle preserves offering curriculum binding when new revisions are published")
    void revisionLifecyclePreservesHistoricalOfferings() {
        // Revision 1
        CourseCurriculum rev1 = new CourseCurriculum();
        rev1.setCourse(course);
        rev1.setSemester(semester);
        rev1.setSchemeVersion("2024 Scheme");
        rev1.setRevisionNumber(1);
        rev1.setTitle("Java Curriculum Rev 1");
        rev1.setSyllabusOverview("Overview Rev 1");
        rev1.setStatus("PUBLISHED");
        rev1.setPublishedAt(Instant.now());
        rev1 = curriculumRepository.saveAndFlush(rev1);

        // Term 1 (2026-2027)
        AcademicYear year1 = new AcademicYear();
        year1.setName("AY-2026-2027-" + System.nanoTime());
        year1.setStartDate(LocalDate.of(2026, 7, 1));
        year1.setEndDate(LocalDate.of(2027, 6, 30));
        year1.setIsCurrent(true);
        year1 = academicYearRepository.save(year1);

        AcademicTerm term1 = new AcademicTerm();
        term1.setProgram(course.getProgram());
        term1.setAcademicYear(year1);
        term1.setSemester(semester);
        term1.setStartDate(LocalDate.of(2026, 7, 1));
        term1.setEndDate(LocalDate.of(2026, 12, 31));
        term1.setIsActive(true);
        term1 = academicTermRepository.save(term1);

        CourseOffering offering1 = new CourseOffering();
        offering1.setCourse(course);
        offering1.setAcademicTerm(term1);
        offering1.setCurriculum(rev1);
        offering1 = courseOfferingRepository.saveAndFlush(offering1);

        // Later: Revision 2 is created and published for the same course + semester + scheme
        CourseCurriculum rev2 = new CourseCurriculum();
        rev2.setCourse(course);
        rev2.setSemester(semester);
        rev2.setSchemeVersion("2024 Scheme");
        rev2.setRevisionNumber(2);
        rev2.setTitle("Java Curriculum Rev 2 (Updated Frameworks)");
        rev2.setSyllabusOverview("Overview Rev 2 with modern frameworks");
        rev2.setStatus("PUBLISHED");
        rev2.setPublishedAt(Instant.now());
        rev2 = curriculumRepository.saveAndFlush(rev2);

        // Term 2 (2027-2028)
        AcademicYear year2 = new AcademicYear();
        year2.setName("AY-2027-2028-" + System.nanoTime());
        year2.setStartDate(LocalDate.of(2027, 7, 1));
        year2.setEndDate(LocalDate.of(2028, 6, 30));
        year2.setIsCurrent(false);
        year2 = academicYearRepository.save(year2);

        AcademicTerm term2 = new AcademicTerm();
        term2.setProgram(course.getProgram());
        term2.setAcademicYear(year2);
        term2.setSemester(semester);
        term2.setStartDate(LocalDate.of(2027, 7, 1));
        term2.setEndDate(LocalDate.of(2027, 12, 31));
        term2.setIsActive(false);
        term2 = academicTermRepository.save(term2);

        CourseOffering offering2 = new CourseOffering();
        offering2.setCourse(course);
        offering2.setAcademicTerm(term2);
        offering2.setCurriculum(rev2);
        offering2 = courseOfferingRepository.saveAndFlush(offering2);

        // Verify historical preservation
        CourseOffering fetchedOffering1 = courseOfferingRepository.findById(offering1.getId()).orElseThrow();
        assertEquals(rev1.getId(), fetchedOffering1.getCurriculum().getId(), "Offering 1 must retain Revision 1");
        assertEquals(1, fetchedOffering1.getCurriculum().getRevisionNumber());
        assertEquals("Java Curriculum Rev 1", fetchedOffering1.getCurriculum().getTitle());

        CourseOffering fetchedOffering2 = courseOfferingRepository.findById(offering2.getId()).orElseThrow();
        assertEquals(rev2.getId(), fetchedOffering2.getCurriculum().getId(), "Offering 2 must point to Revision 2");
        assertEquals(2, fetchedOffering2.getCurriculum().getRevisionNumber());

        // Verifying FK / Trigger delete restriction: cannot delete rev1
        Long rev1Id = rev1.getId();
        assertThrows(JpaSystemException.class, () -> {
            curriculumRepository.deleteById(rev1Id);
            curriculumRepository.flush();
        });
    }

    @Test
    @DisplayName("CURR-09: Draft curriculum and units can be edited and cascade-deleted cleanly")
    void draftCurriculumAllowsModificationsAndCascadeDelete() {
        CourseCurriculum draft = new CourseCurriculum();
        draft.setCourse(course);
        draft.setSemester(semester);
        draft.setSchemeVersion("2025 Experimental");
        draft.setRevisionNumber(1);
        draft.setTitle("Draft Syllabus");
        draft.setSyllabusOverview("Draft Overview");
        draft.setStatus("DRAFT");

        CurriculumUnit unit = new CurriculumUnit();
        unit.setUnitNumber(1);
        unit.setTitle("Draft Unit 1");
        unit.setPlannedLectures(8);

        CurriculumTopic topic = new CurriculumTopic();
        topic.setTopicCode("1.1");
        topic.setTitle("Draft Topic");
        topic.setSubtopics("Draft subtopics");
        unit.addTopic(topic);

        draft.addUnit(unit);
        draft = curriculumRepository.saveAndFlush(draft);

        Long draftId = draft.getId();
        Long unitId = draft.getUnits().get(0).getId();
        Long topicId = draft.getUnits().get(0).getTopics().get(0).getId();

        // In draft, deletion of aggregate cascades cleanly
        curriculumRepository.deleteById(draftId);
        curriculumRepository.flush();

        assertFalse(curriculumRepository.existsById(draftId));
        assertFalse(unitRepository.existsById(unitId));
        assertFalse(topicRepository.existsById(topicId));
    }

    @Test
    @DisplayName("CURR-10: Entity-level guards prevent mutating unit and topic collections on published curricula")
    void entityGuardsPreventCollectionMutationOnPublishedCurriculum() {
        CourseCurriculum published = new CourseCurriculum();
        published.setStatus("PUBLISHED");

        CurriculumUnit unit = new CurriculumUnit();
        unit.setUnitNumber(1);
        unit.setTitle("Unit 1");

        // addUnit should throw IllegalStateException
        assertThrows(IllegalStateException.class, () -> published.addUnit(unit));

        // removeUnit should throw IllegalStateException
        assertThrows(IllegalStateException.class, () -> published.removeUnit(unit));

        // topic manipulation on unit of published curriculum should throw IllegalStateException
        unit.setCurriculum(published);
        unit.setId(100L);
        CurriculumTopic topic = new CurriculumTopic();
        assertThrows(IllegalStateException.class, () -> unit.addTopic(topic));
        assertThrows(IllegalStateException.class, () -> unit.removeTopic(topic));
    }
}
