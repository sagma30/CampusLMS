package com.campuslms.service;

import com.campuslms.entity.Course;
import com.campuslms.entity.CourseCurriculum;
import com.campuslms.entity.CourseOffering;
import com.campuslms.entity.CurriculumTopic;
import com.campuslms.entity.CurriculumUnit;
import com.campuslms.entity.Semester;
import com.campuslms.repository.CourseCurriculumRepository;
import com.campuslms.repository.CourseOfferingRepository;
import com.campuslms.repository.CourseRepository;
import com.campuslms.repository.SemesterRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

/**
 * Service for seeding and managing official institutional curriculum data.
 * Adheres strictly to idempotent, non-destructive persistence rules.
 */
@Service
@org.springframework.context.annotation.Lazy
public class OfficialCurriculumDataService {

    private static final Logger log = LoggerFactory.getLogger(OfficialCurriculumDataService.class);

    public static final String OFFICIAL_SCHEME_VERSION = "2024 Scheme";
    public static final int OFFICIAL_REVISION_NUMBER = 1;

    private final CourseRepository courseRepository;
    private final SemesterRepository semesterRepository;
    private final CourseCurriculumRepository curriculumRepository;
    private final CourseOfferingRepository courseOfferingRepository;

    public OfficialCurriculumDataService(
            CourseRepository courseRepository,
            SemesterRepository semesterRepository,
            CourseCurriculumRepository curriculumRepository,
            CourseOfferingRepository courseOfferingRepository) {
        this.courseRepository = courseRepository;
        this.semesterRepository = semesterRepository;
        this.curriculumRepository = curriculumRepository;
        this.courseOfferingRepository = courseOfferingRepository;
    }

    /**
     * Seeds the official BCA-501 Java Programming syllabus as a DRAFT curriculum.
     *
     * Invariants & Safeguards:
     * 1. Verifies that course BCA-501 and Semester 5 exist before associating.
     * 2. Verifies that CourseOffering #1 exists, and does NOT bind or modify it.
     * 3. Idempotent: If the curriculum already exists for (BCA-501, Sem 5, 2024 Scheme, Rev 1),
     *    returns the existing entity without creating duplicates or modifying content.
     * 4. Retains status as DRAFT (publishedAt = null, publishedBy = null).
     * 5. Unit lecture hours: Unit 1 = 9, Unit 2 = 9, Unit 3 = 8, Unit 4 = 9, Unit 5 = null.
     *
     * @return The persisted or existing CourseCurriculum in DRAFT status.
     */
    @Transactional
    public CourseCurriculum seedOfficialBca501CurriculumDraft() {
        Course course = courseRepository.findByCodeIgnoreCase("BCA-501")
                .orElseThrow(() -> new IllegalStateException("Course 'BCA-501' must exist before associating official curriculum."));

        Semester semester = semesterRepository.findBySemesterNumber(5)
                .orElseThrow(() -> new IllegalStateException("Semester '5' must exist before associating official curriculum."));

        // Verify existing course offerings for safety assertions
        Optional<CourseOffering> offeringOpt = courseOfferingRepository.findById(1L);
        if (offeringOpt.isPresent()) {
            CourseOffering offering = offeringOpt.get();
            log.info("Verified existing CourseOffering #1 (Course: {}, AcademicTerm: {}, Curriculum: {}). Offering remains unbound.",
                    offering.getCourse().getCode(), offering.getAcademicTerm().getId(),
                    offering.getCurriculum() != null ? offering.getCurriculum().getId() : "UNBOUND");
        } else {
            log.warn("CourseOffering #1 not found during curriculum verification.");
        }

        // Idempotency check: look up existing curriculum by unique business key
        Optional<CourseCurriculum> existingOpt = curriculumRepository
                .findByCourseIdAndSemesterIdAndSchemeVersionAndRevisionNumber(
                        course.getId(), semester.getId(), OFFICIAL_SCHEME_VERSION, OFFICIAL_REVISION_NUMBER
                );

        if (existingOpt.isPresent()) {
            CourseCurriculum existing = existingOpt.get();
            log.info("Idempotency match: CourseCurriculum for {} Sem {} [{}] Rev {} already exists with ID {}. Returning existing record without modification.",
                    course.getCode(), semester.getSemesterNumber(), OFFICIAL_SCHEME_VERSION, OFFICIAL_REVISION_NUMBER, existing.getId());
            return existing;
        }

        log.info("Creating new official DRAFT curriculum for {} Sem {} [{}] Rev {}...",
                course.getCode(), semester.getSemesterNumber(), OFFICIAL_SCHEME_VERSION, OFFICIAL_REVISION_NUMBER);

        CourseCurriculum curriculum = new CourseCurriculum();
        curriculum.setCourse(course);
        curriculum.setSemester(semester);
        curriculum.setSchemeVersion(OFFICIAL_SCHEME_VERSION);
        curriculum.setRevisionNumber(OFFICIAL_REVISION_NUMBER);
        curriculum.setTitle("BCA-501 Java Programming");
        curriculum.setSyllabusOverview("Official university syllabus for BCA-501 Java Programming covering Core Java, OOP, Exception Handling, Multithreading, Collections Framework, Swing GUI, and JDBC.");
        curriculum.setStatus("DRAFT");
        curriculum.setPublishedAt(null);
        curriculum.setPublishedBy(null);

        // Unit 1 - 9 lecture hours
        CurriculumUnit unit1 = createUnit(1, "Introduction to Java and Basics", null, 9, 1);
        unit1.addTopic(createTopic("1.1", "Introduction to Java", "Why Java; Programming Paradigms; Java vs C/C++; Features of Java.", 1));
        unit1.addTopic(createTopic("1.2", "Basics of Java", "Structure of Java Program; Tokens, Statements, Data Types; Variables, Constants, Operators, Type Casting; Execution Process, JVM & JDK Tools; Command Line Arguments.", 2));
        unit1.addTopic(createTopic("1.3", "Arrays and Strings", "Single & Multidimensional Arrays; String, StringBuffer & StringTokenizer.", 3));
        unit1.addTopic(createTopic("1.4", "Packages and Wrapper Classes", "java.lang and java.util Packages; Wrapper Classes (Integer, Float, Double, Character, Boolean, etc.).", 4));
        curriculum.addUnit(unit1);

        // Unit 2 - 9 lecture hours
        CurriculumUnit unit2 = createUnit(2, "Classes, Objects & Inheritance", null, 9, 2);
        unit2.addTopic(createTopic("2.1", "Classes and Objects", "Classes, Objects, and Constructors; Methods and Recursion; Method/Constructor Overloading.", 1));
        unit2.addTopic(createTopic("2.2", "Java Keywords", "new, this, static.", 2));
        unit2.addTopic(createTopic("2.3", "Inheritance and Polymorphism", "Inheritance and Types; Method Overriding; Dynamic Method Dispatch; super Keyword.", 3));
        unit2.addTopic(createTopic("2.4", "Abstraction and Encapsulation", "Abstraction; Encapsulation; Abstract Classes; Interfaces.", 4));
        unit2.addTopic(createTopic("2.5", "Garbage Collector", "Garbage Collector.", 5));
        curriculum.addUnit(unit2);

        // Unit 3 - 8 lecture hours
        CurriculumUnit unit3 = createUnit(3, "Packages, Exception Handling & Multithreading", null, 8, 3);
        unit3.addTopic(createTopic("3.1", "Packages", "Built-in and User-Defined Packages; Import Statements; Access Modifiers.", 1));
        unit3.addTopic(createTopic("3.2", "Exception Handling", "Exception and Error; Built-in Exceptions; try, catch, throw, throws and finally; User Defined Exceptions.", 2));
        unit3.addTopic(createTopic("3.3", "Multithreading", "Introduction to Multithreading; Thread Life Cycle and Methods; Synchronization; wait(), notify(), notifyAll() Methods.", 3));
        curriculum.addUnit(unit3);

        // Unit 4 - 9 lecture hours
        CurriculumUnit unit4 = createUnit(4, "Collection Framework", null, 9, 4);
        unit4.addTopic(createTopic("4.1", "Collection Framework", "Introduction; Collection, List, Set, Map; Enumeration, Iterator, ListIterator; ArrayList, LinkedList, Vector; HashSet, LinkedHashSet, TreeSet; HashMap, LinkedHashMap, TreeMap.", 1));
        curriculum.addUnit(unit4);

        // Unit 5 - NULL lecture hours
        CurriculumUnit unit5 = createUnit(5, "Swing (JFC) & JDBC", null, null, 5);
        unit5.addTopic(createTopic("5.1", "Swing (JFC)", "Introduction to Swing; Event Handling, Listeners & Adapter Classes; JFrame, JLabel, JTextField, JTextArea, JButton, JCheckBox, JRadioButton, JComboBox, JTable, JScrollPane, JTabbedPane.", 1));
        unit5.addTopic(createTopic("5.2", "JDBC (Java Database Connectivity)", "Introduction, Architecture & Drivers; JDBC Interfaces & Database Connectivity; CRUD Operations using JDBC.", 2));
        curriculum.addUnit(unit5);

        CourseCurriculum saved = curriculumRepository.save(curriculum);
        log.info("Successfully persisted official BCA-501 Java Programming curriculum (DRAFT) with ID: {} and {} units.",
                saved.getId(), saved.getUnits().size());

        return saved;
    }

    private CurriculumUnit createUnit(int unitNumber, String title, String description, Integer plannedLectures, int sequenceOrder) {
        CurriculumUnit unit = new CurriculumUnit();
        unit.setUnitNumber(unitNumber);
        unit.setTitle(title);
        unit.setDescription(description);
        unit.setPlannedLectures(plannedLectures);
        unit.setSequenceOrder(sequenceOrder);
        return unit;
    }

    private CurriculumTopic createTopic(String topicCode, String title, String subtopics, int sequenceOrder) {
        CurriculumTopic topic = new CurriculumTopic();
        topic.setTopicCode(topicCode);
        topic.setTitle(title);
        topic.setSubtopics(subtopics);
        topic.setSequenceOrder(sequenceOrder);
        return topic;
    }
}
