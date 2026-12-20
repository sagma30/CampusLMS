package com.campuslms.migration;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(properties = {"spring.autoconfigure.exclude="})
@ActiveProfiles("test")
class FlywayMigrationVerificationTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private static final List<String> EXPECTED_TABLES = List.of(
            "roles",
            "users",
            "login_identifiers",
            "password_reset_otps",
            "departments",
            "programs",
            "academic_years",
            "semesters",
            "academic_terms",
            "student_profiles",
            "teacher_profiles",
            "courses",
            "course_offerings",
            "course_teachers",
            "enrollments",
            "timetable_entries",
            "lecture_sessions",
            "attendance_records",
            "attendance_audit_logs",
            "assignments",
            "assignment_submissions",
            "assignment_submission_history",
            "announcements",
            "campus_events",
            "course_curricula",
            "curriculum_units",
            "curriculum_topics",
            "attendance_deadline_extensions"
    );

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
    @DisplayName("MIGR-01: Exactly 28 application tables exist in the public schema")
    void verifyAll28TablesCreated() {
        String sql = """
                SELECT table_name
                FROM information_schema.tables
                WHERE table_schema = 'public'
                  AND table_type = 'BASE TABLE'
                  AND table_name <> 'flyway_schema_history'
                ORDER BY table_name;
                """;

        List<String> actualTables = jdbcTemplate.queryForList(sql, String.class);

        assertEquals(28, actualTables.size(), "Expected exactly 28 application tables, but found: " + actualTables.size());
        assertTrue(actualTables.containsAll(EXPECTED_TABLES), "Missing tables: " + EXPECTED_TABLES.stream()
                .filter(t -> !actualTables.contains(t)).toList());
    }

    @Test
    @DisplayName("MIGR-02: All 28 tables use BIGINT IDENTITY as their primary key named 'id'")
    void verifyPrimaryKeysAndDataTypes() {
        String sql = """
                SELECT c.table_name, c.column_name, c.data_type, c.is_identity
                FROM information_schema.columns c
                JOIN information_schema.table_constraints tc
                     ON tc.table_name = c.table_name AND tc.constraint_type = 'PRIMARY KEY'
                JOIN information_schema.key_column_usage kcu
                     ON kcu.constraint_name = tc.constraint_name AND kcu.column_name = c.column_name
                WHERE c.table_schema = 'public'
                  AND c.table_name <> 'flyway_schema_history';
                """;

        List<Map<String, Object>> pkColumns = jdbcTemplate.queryForList(sql);

        assertEquals(28, pkColumns.size(), "Each of the 28 tables must have exactly one primary key column");

        for (Map<String, Object> pk : pkColumns) {
            String tableName = (String) pk.get("table_name");
            String colName = (String) pk.get("column_name");
            String dataType = (String) pk.get("data_type");
            String isIdentity = (String) pk.get("is_identity");

            assertEquals("id", colName, "Primary key for " + tableName + " must be named 'id'");
            assertEquals("bigint", dataType, "Primary key for " + tableName + " must be 'bigint'");
            assertEquals("YES", isIdentity, "Primary key for " + tableName + " must be GENERATED ALWAYS AS IDENTITY");
        }
    }

    @Test
    @DisplayName("MIGR-03: Relational foreign key constraints exist across all domain relationships")
    void verifyForeignKeyConstraints() {
        String sql = """
                SELECT tc.table_name, tc.constraint_name, kcu.column_name, ccu.table_name AS foreign_table_name
                FROM information_schema.table_constraints tc
                JOIN information_schema.key_column_usage kcu
                     ON tc.constraint_name = kcu.constraint_name
                JOIN information_schema.constraint_column_usage ccu
                     ON ccu.constraint_name = tc.constraint_name
                WHERE tc.constraint_type = 'FOREIGN KEY'
                  AND tc.table_schema = 'public';
                """;

        List<Map<String, Object>> foreignKeys = jdbcTemplate.queryForList(sql);

        assertTrue(foreignKeys.size() >= 30, "Expected at least 30 foreign key constraints, found: " + foreignKeys.size());

        // Verify specific critical FK references
        assertForeignKeyExists(foreignKeys, "users", "role_id", "roles");
        assertForeignKeyExists(foreignKeys, "login_identifiers", "user_id", "users");
        assertForeignKeyExists(foreignKeys, "student_profiles", "user_id", "users");
        assertForeignKeyExists(foreignKeys, "teacher_profiles", "user_id", "users");
        assertForeignKeyExists(foreignKeys, "academic_terms", "program_id", "programs");
        assertForeignKeyExists(foreignKeys, "course_offerings", "academic_term_id", "academic_terms");
        assertForeignKeyExists(foreignKeys, "attendance_records", "lecture_session_id", "lecture_sessions");
        assertForeignKeyExists(foreignKeys, "attendance_audit_logs", "attendance_record_id", "attendance_records");
        assertForeignKeyExists(foreignKeys, "assignment_submissions", "assignment_id", "assignments");
        assertForeignKeyExists(foreignKeys, "assignment_submission_history", "assignment_submission_id", "assignment_submissions");
        assertForeignKeyExists(foreignKeys, "course_curricula", "course_id", "courses");
        assertForeignKeyExists(foreignKeys, "course_curricula", "semester_id", "semesters");
        assertForeignKeyExists(foreignKeys, "curriculum_units", "curriculum_id", "course_curricula");
        assertForeignKeyExists(foreignKeys, "curriculum_topics", "unit_id", "curriculum_units");
        assertForeignKeyExists(foreignKeys, "course_offerings", "curriculum_id", "course_curricula");
        assertForeignKeyExists(foreignKeys, "departments", "head_teacher_id", "teacher_profiles");
        assertForeignKeyExists(foreignKeys, "attendance_deadline_extensions", "lecture_session_id", "lecture_sessions");
        assertForeignKeyExists(foreignKeys, "attendance_deadline_extensions", "granted_by_user_id", "users");
    }

    @Test
    @DisplayName("MIGR-04: Critical unique constraints and case-insensitive indexes exist")
    void verifyUniqueIndexes() {
        String sql = """
                SELECT indexname, indexdef
                FROM pg_indexes
                WHERE schemaname = 'public';
                """;

        List<Map<String, Object>> indexes = jdbcTemplate.queryForList(sql);

        assertIndexDefinitionExists(indexes, "uq_users_email_ci", "lower((email)::text)");
        assertIndexDefinitionExists(indexes, "uq_login_identifiers_value_ci", "lower((identifier_value)::text)");
        assertIndexDefinitionExists(indexes, "uq_login_identifiers_user_email", "user_id");
    }

    @Test
    @DisplayName("MIGR-05: Timetable GiST exclusion constraints are active on room and teacher")
    void verifyTimetableExclusionConstraints() {
        String sql = """
                SELECT conname, contype
                FROM pg_constraint
                WHERE conrelid = 'timetable_entries'::regclass
                  AND contype = 'x';
                """;

        List<Map<String, Object>> exclusionConstraints = jdbcTemplate.queryForList(sql);

        assertEquals(2, exclusionConstraints.size(), "Expected 2 GiST exclusion constraints on timetable_entries");
        List<String> constraintNames = exclusionConstraints.stream()
                .map(c -> (String) c.get("conname"))
                .toList();

        assertTrue(constraintNames.contains("ex_timetable_room_no_overlap"), "Missing ex_timetable_room_no_overlap");
        assertTrue(constraintNames.contains("ex_timetable_teacher_no_overlap"), "Missing ex_timetable_teacher_no_overlap");
    }

    @Test
    @DisplayName("MIGR-06: Database triggers are active for email-sync, enrollment integrity, teacher auth, and attendance")
    void verifyDatabaseTriggers() {
        String sql = """
                SELECT trigger_name, event_object_table
                FROM information_schema.triggers
                WHERE trigger_schema = 'public';
                """;

        List<Map<String, Object>> triggers = jdbcTemplate.queryForList(sql);

        assertTriggerExists(triggers, "trg_sync_user_email_to_login_identifiers", "users");
        assertTriggerExists(triggers, "trg_validate_enrollment_integrity", "enrollments");
        assertTriggerExists(triggers, "trg_validate_lecture_session_teacher", "lecture_sessions");
        assertTriggerExists(triggers, "trg_enforce_attendance_correction_window", "attendance_records");
    }

    private void assertForeignKeyExists(List<Map<String, Object>> fks, String fromTable, String fromCol, String toTable) {
        boolean match = fks.stream().anyMatch(fk ->
                fromTable.equalsIgnoreCase((String) fk.get("table_name")) &&
                fromCol.equalsIgnoreCase((String) fk.get("column_name")) &&
                toTable.equalsIgnoreCase((String) fk.get("foreign_table_name"))
        );
        assertTrue(match, "Expected FK from " + fromTable + "(" + fromCol + ") to " + toTable);
    }

    private void assertIndexDefinitionExists(List<Map<String, Object>> indexes, String indexName, String expectedSnippet) {
        boolean match = indexes.stream().anyMatch(idx -> {
            String name = (String) idx.get("indexname");
            String def = (String) idx.get("indexdef");
            return indexName.equalsIgnoreCase(name) && def.toLowerCase().contains(expectedSnippet.toLowerCase());
        });
        assertTrue(match, "Expected index '" + indexName + "' containing snippet '" + expectedSnippet + "'");
    }

    private void assertTriggerExists(List<Map<String, Object>> triggers, String triggerName, String tableName) {
        boolean match = triggers.stream().anyMatch(t ->
                triggerName.equalsIgnoreCase((String) t.get("trigger_name")) &&
                tableName.equalsIgnoreCase((String) t.get("event_object_table"))
        );
        assertTrue(match, "Expected trigger '" + triggerName + "' on table '" + tableName + "'");
    }
}
