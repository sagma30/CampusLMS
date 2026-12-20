package com.campuslms.schema;

import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.metamodel.EntityType;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Set;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(properties = {
        "spring.autoconfigure.exclude=",
        "spring.jpa.hibernate.ddl-auto=validate"
})
@ActiveProfiles("test")
class HibernateSchemaValidationTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private EntityManagerFactory entityManagerFactory;

    @BeforeEach
    void verifyDatabaseSafetyTarget() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            String catalog = connection.getCatalog();
            // Strict assertion: test suite must ONLY execute against campuslms_test
            assertEquals("campuslms_test", catalog,
                    "CRITICAL SAFETY VIOLATION: Test connection is targeted at '" + catalog + "', expected 'campuslms_test'!");
        }
    }

    @Test
    @DisplayName("SCHM-01: Hibernate ddl-auto: validate bootstraps successfully with all 28 JPA entities mapped to PostgreSQL test schema")
    void hibernateValidateAgainstFlywaySchema() {
        assertNotNull(entityManagerFactory, "EntityManagerFactory must be successfully initialized");
        assertTrue(entityManagerFactory.isOpen(), "EntityManagerFactory must be open");

        Set<EntityType<?>> entities = entityManagerFactory.getMetamodel().getEntities();
        assertEquals(28, entities.size(), "Expected exactly 28 JPA entities registered in metamodel, but found: " + entities.size());

        Set<String> entityNames = entities.stream()
                .map(EntityType::getName)
                .collect(Collectors.toSet());

        Set<String> expectedEntityNames = Set.of(
                "Role", "User", "LoginIdentifier", "PasswordResetOtp",
                "Department", "Program", "AcademicYear", "Semester", "AcademicTerm",
                "StudentProfile", "TeacherProfile",
                "Course", "CourseOffering", "CourseTeacher", "Enrollment",
                "TimetableEntry", "LectureSession",
                "AttendanceRecord", "AttendanceAuditLog", "AttendanceDeadlineExtension",
                "Assignment", "AssignmentSubmission", "AssignmentSubmissionHistory",
                "Announcement", "CampusEvent",
                "CourseCurriculum", "CurriculumUnit", "CurriculumTopic"
        );

        assertTrue(entityNames.containsAll(expectedEntityNames),
                "Missing JPA entities in metamodel: " + expectedEntityNames.stream()
                        .filter(e -> !entityNames.contains(e)).toList());
    }
}
