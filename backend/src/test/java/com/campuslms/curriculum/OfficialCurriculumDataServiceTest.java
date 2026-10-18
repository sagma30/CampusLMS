package com.campuslms.curriculum;

import com.campuslms.entity.*;
import com.campuslms.repository.*;
import com.campuslms.service.OfficialCurriculumDataService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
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
class OfficialCurriculumDataServiceTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private OfficialCurriculumDataService officialCurriculumDataService;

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
    private CourseCurriculumRepository curriculumRepository;

    @Autowired
    private CurriculumUnitRepository unitRepository;

    @Autowired
    private CurriculumTopicRepository topicRepository;

    private Course bca501Course;
    private Semester sem5;
    private CourseOffering offering1;

    @BeforeEach
    void setupTestData() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            String catalog = connection.getCatalog();
            assertEquals("campuslms_test", catalog,
                    "CRITICAL SAFETY VIOLATION: Test connection is targeted at '" + catalog + "', expected 'campuslms_test'!");
        }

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
                    p.setDepartment(dept);
                    p.setCode("BCA");
                    p.setName("Bachelor of Computer Applications");
                    p.setDegreeType("UNDERGRADUATE");
                    p.setTotalSemesters(6);
                    return programRepository.save(p);
                });

        bca501Course = courseRepository.findByCodeIgnoreCase("BCA-501")
                .orElseGet(() -> {
                    Course c = new Course();
                    c.setCode("BCA-501");
                    c.setName("Java Programming");
                    c.setDepartment(dept);
                    c.setProgram(program);
                    c.setCredits(4);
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

        AcademicYear year = academicYearRepository.findByNameIgnoreCase("2024-2025")
                .orElseGet(() -> {
                    AcademicYear y = new AcademicYear();
                    y.setName("2024-2025");
                    y.setStartDate(LocalDate.of(2024, 7, 1));
                    y.setEndDate(LocalDate.of(2025, 6, 30));
                    return academicYearRepository.save(y);
                });

        AcademicTerm term = academicTermRepository.findByProgramAndAcademicYearAndSemester(
                program, year, sem5
        ).orElseGet(() -> {
            AcademicTerm t = new AcademicTerm();
            t.setProgram(program);
            t.setSemester(sem5);
            t.setAcademicYear(year);
            t.setStartDate(LocalDate.of(2024, 7, 15));
            t.setEndDate(LocalDate.of(2024, 12, 15));
            t.setIsActive(true);
            return academicTermRepository.save(t);
        });

        offering1 = courseOfferingRepository.findByCourseIdAndAcademicTermId(bca501Course.getId(), term.getId())
                .orElseGet(() -> {
                    CourseOffering co = new CourseOffering();
                    co.setCourse(bca501Course);
                    co.setAcademicTerm(term);
                    co.setCurriculum(null);
                    return courseOfferingRepository.save(co);
                });
    }

    @Test
    @DisplayName("Should create official BCA-501 syllabus as DRAFT with exact lecture hours, units and topics")
    void shouldCreateOfficialBca501SyllabusDraft() {
        CourseCurriculum draft = officialCurriculumDataService.seedOfficialBca501CurriculumDraft();

        assertNotNull(draft.getId(), "Draft curriculum must have a persisted ID");
        assertEquals("BCA-501 Java Programming", draft.getTitle());
        assertEquals("DRAFT", draft.getStatus(), "Curriculum must be saved in DRAFT status");
        assertNull(draft.getPublishedAt(), "Draft curriculum must not have a published timestamp");
        assertNull(draft.getPublishedBy(), "Draft curriculum must not have a publishedBy user");
        assertEquals("2024 Scheme", draft.getSchemeVersion());
        assertEquals(1, draft.getRevisionNumber());
        assertEquals(bca501Course.getId(), draft.getCourse().getId());
        assertEquals(sem5.getId(), draft.getSemester().getId());

        List<CurriculumUnit> units = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(draft.getId());
        assertEquals(5, units.size(), "Curriculum must have exactly 5 units");

        // Unit 1
        CurriculumUnit u1 = units.get(0);
        assertEquals(1, u1.getUnitNumber());
        assertEquals("Introduction to Java and Basics", u1.getTitle());
        assertEquals(9, u1.getPlannedLectures(), "Unit 1 must have 9 lecture hours");
        List<CurriculumTopic> u1Topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u1.getId());
        assertEquals(4, u1Topics.size(), "Unit 1 must have 4 topics");
        assertEquals("1.1", u1Topics.get(0).getTopicCode());
        assertEquals("Introduction to Java", u1Topics.get(0).getTitle());
        assertEquals("Why Java; Programming Paradigms; Java vs C/C++; Features of Java.", u1Topics.get(0).getSubtopics());
        assertEquals("1.2", u1Topics.get(1).getTopicCode());
        assertEquals("Basics of Java", u1Topics.get(1).getTitle());
        assertEquals("1.3", u1Topics.get(2).getTopicCode());
        assertEquals("Arrays and Strings", u1Topics.get(2).getTitle());
        assertEquals("1.4", u1Topics.get(3).getTopicCode());
        assertEquals("Packages and Wrapper Classes", u1Topics.get(3).getTitle());

        // Unit 2
        CurriculumUnit u2 = units.get(1);
        assertEquals(2, u2.getUnitNumber());
        assertEquals("Classes, Objects & Inheritance", u2.getTitle());
        assertEquals(9, u2.getPlannedLectures(), "Unit 2 must have 9 lecture hours");
        List<CurriculumTopic> u2Topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u2.getId());
        assertEquals(5, u2Topics.size(), "Unit 2 must have 5 topics");
        assertEquals("2.1", u2Topics.get(0).getTopicCode());
        assertEquals("Classes and Objects", u2Topics.get(0).getTitle());
        assertEquals("2.2", u2Topics.get(1).getTopicCode());
        assertEquals("Java Keywords", u2Topics.get(1).getTitle());
        assertEquals("2.3", u2Topics.get(2).getTopicCode());
        assertEquals("Inheritance and Polymorphism", u2Topics.get(2).getTitle());
        assertEquals("2.4", u2Topics.get(3).getTopicCode());
        assertEquals("Abstraction and Encapsulation", u2Topics.get(3).getTitle());
        assertEquals("2.5", u2Topics.get(4).getTopicCode());
        assertEquals("Garbage Collector", u2Topics.get(4).getTitle());

        // Unit 3
        CurriculumUnit u3 = units.get(2);
        assertEquals(3, u3.getUnitNumber());
        assertEquals("Packages, Exception Handling & Multithreading", u3.getTitle());
        assertEquals(8, u3.getPlannedLectures(), "Unit 3 must have 8 lecture hours");
        List<CurriculumTopic> u3Topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u3.getId());
        assertEquals(3, u3Topics.size(), "Unit 3 must have 3 topics");
        assertEquals("3.1", u3Topics.get(0).getTopicCode());
        assertEquals("Packages", u3Topics.get(0).getTitle());
        assertEquals("3.2", u3Topics.get(1).getTopicCode());
        assertEquals("Exception Handling", u3Topics.get(1).getTitle());
        assertEquals("3.3", u3Topics.get(2).getTopicCode());
        assertEquals("Multithreading", u3Topics.get(2).getTitle());

        // Unit 4
        CurriculumUnit u4 = units.get(3);
        assertEquals(4, u4.getUnitNumber());
        assertEquals("Collection Framework", u4.getTitle());
        assertEquals(9, u4.getPlannedLectures(), "Unit 4 must have 9 lecture hours");
        List<CurriculumTopic> u4Topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u4.getId());
        assertEquals(1, u4Topics.size(), "Unit 4 must have 1 topic");
        assertEquals("4.1", u4Topics.get(0).getTopicCode());
        assertEquals("Collection Framework", u4Topics.get(0).getTitle());
        assertEquals("Introduction; Collection, List, Set, Map; Enumeration, Iterator, ListIterator; ArrayList, LinkedList, Vector; HashSet, LinkedHashSet, TreeSet; HashMap, LinkedHashMap, TreeMap.", u4Topics.get(0).getSubtopics());

        // Unit 5
        CurriculumUnit u5 = units.get(4);
        assertEquals(5, u5.getUnitNumber());
        assertEquals("Swing (JFC) & JDBC", u5.getTitle());
        assertNull(u5.getPlannedLectures(), "Unit 5 lecture hours MUST remain NULL as supplied in official syllabus");
        List<CurriculumTopic> u5Topics = topicRepository.findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(u5.getId());
        assertEquals(2, u5Topics.size(), "Unit 5 must have 2 topics");
        assertEquals("5.1", u5Topics.get(0).getTopicCode());
        assertEquals("Swing (JFC)", u5Topics.get(0).getTitle());
        assertEquals("5.2", u5Topics.get(1).getTopicCode());
        assertEquals("JDBC (Java Database Connectivity)", u5Topics.get(1).getTitle());

        // Assert CourseOffering #1 remains unbound
        CourseOffering refetchedOffering = courseOfferingRepository.findById(offering1.getId()).orElseThrow();
        assertNull(refetchedOffering.getCurriculum(), "CourseOffering #1 curriculum reference must remain NULL in Batch 2");
    }

    @Test
    @DisplayName("Should be strictly idempotent on repeated executions and create no duplicates")
    void shouldBeIdempotentOnRerun() {
        CourseCurriculum firstRun = officialCurriculumDataService.seedOfficialBca501CurriculumDraft();
        Long firstId = firstRun.getId();
        assertNotNull(firstId);

        // Execute a second time
        CourseCurriculum secondRun = officialCurriculumDataService.seedOfficialBca501CurriculumDraft();
        assertEquals(firstId, secondRun.getId(), "Second run must return identical curriculum ID without duplicate creation");

        // Verify total curriculum count for course
        List<CourseCurriculum> curricula = curriculumRepository.findByCourseIdOrderByRevisionNumberDesc(bca501Course.getId());
        assertEquals(1, curricula.size(), "Must only have exactly 1 curriculum record for BCA-501");

        // Verify total unit count for curriculum
        List<CurriculumUnit> units = unitRepository.findByCurriculumIdOrderBySequenceOrderAscUnitNumberAsc(firstId);
        assertEquals(5, units.size(), "Unit count must remain exactly 5");

        // Verify total topic count across all units (Unit 1: 4, Unit 2: 5, Unit 3: 3, Unit 4: 1, Unit 5: 2 = 15 topics)
        long totalTopics = units.stream().mapToLong(u -> topicRepository.countByUnitId(u.getId())).sum();
        assertEquals(15, totalTopics, "Total topic count must remain exactly 15");

        // CourseOffering remains unbound
        CourseOffering refetchedOffering = courseOfferingRepository.findById(offering1.getId()).orElseThrow();
        assertNull(refetchedOffering.getCurriculum(), "CourseOffering curriculum reference must remain NULL on rerun");
    }
}
