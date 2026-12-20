package com.campuslms.attendance;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(properties = {"spring.autoconfigure.exclude="})
@ActiveProfiles("test")
class AttendanceDatabaseTriggerTest {

    @Autowired
    private DataSource dataSource;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private Long testLectureSessionId;
    private Long testStudentProfileId;
    private Long testTeacherProfileId;
    private Long testAdminUserId;

    @BeforeEach
    void setUp() throws SQLException {
        try (Connection connection = dataSource.getConnection()) {
            String catalog = connection.getCatalog();
            assertEquals("campuslms_test", catalog,
                    "CRITICAL SAFETY VIOLATION: Test connection must target 'campuslms_test'!");
        }

        tearDown();

        // 1. Roles
        Long adminRoleId = jdbcTemplate.queryForObject("SELECT id FROM roles WHERE code = 'ADMIN'", Long.class);
        Long teacherRoleId = jdbcTemplate.queryForObject("SELECT id FROM roles WHERE code = 'TEACHER'", Long.class);
        Long studentRoleId = jdbcTemplate.queryForObject("SELECT id FROM roles WHERE code = 'STUDENT'", Long.class);

        // 2. Users
        testAdminUserId = jdbcTemplate.queryForObject(
                "INSERT INTO users (email, password_hash, role_id) VALUES ('trig_admin@test.edu', 'hash', ?) RETURNING id",
                Long.class, adminRoleId
        );
        Long teacherUserId = jdbcTemplate.queryForObject(
                "INSERT INTO users (email, password_hash, role_id) VALUES ('trig_teacher@test.edu', 'hash', ?) RETURNING id",
                Long.class, teacherRoleId
        );
        Long studentUserId = jdbcTemplate.queryForObject(
                "INSERT INTO users (email, password_hash, role_id) VALUES ('trig_student@test.edu', 'hash', ?) RETURNING id",
                Long.class, studentRoleId
        );

        // 3. Department, Program, Academic Year, Semester, Term
        Long deptId = jdbcTemplate.queryForObject(
                "INSERT INTO departments (code, name) VALUES ('TRIG_DEPT', 'Trigger Department') RETURNING id",
                Long.class
        );
        Long progId = jdbcTemplate.queryForObject(
                "INSERT INTO programs (department_id, code, name, degree_type, total_semesters) VALUES (?, 'TRIG_PROG', 'Trigger Program', 'UNDERGRADUATE', 6) RETURNING id",
                Long.class, deptId
        );
        Long yearId = jdbcTemplate.queryForObject(
                "INSERT INTO academic_years (name, start_date, end_date) VALUES ('TRIG_2026', '2026-01-01', '2026-12-31') RETURNING id",
                Long.class
        );
        List<Long> existingSem = jdbcTemplate.queryForList("SELECT id FROM semesters ORDER BY id LIMIT 1", Long.class);
        Long semId = existingSem.isEmpty()
                ? jdbcTemplate.queryForObject("INSERT INTO semesters (semester_number, term_type) VALUES (1, 'ODD') RETURNING id", Long.class)
                : existingSem.get(0);
        Long termId = jdbcTemplate.queryForObject(
                "INSERT INTO academic_terms (program_id, academic_year_id, semester_id, start_date, end_date) VALUES (?, ?, ?, '2026-01-01', '2026-12-31') RETURNING id",
                Long.class, progId, yearId, semId
        );

        // 4. Course & Offering
        Long courseId = jdbcTemplate.queryForObject(
                "INSERT INTO courses (department_id, program_id, code, name, course_type, credits) VALUES (?, ?, 'TRIG-101', 'Trigger Test Course', 'THEORY', 4) RETURNING id",
                Long.class, deptId, progId
        );
        Long offeringId = jdbcTemplate.queryForObject(
                "INSERT INTO course_offerings (course_id, academic_term_id) VALUES (?, ?) RETURNING id",
                Long.class, courseId, termId
        );

        // 5. Profiles
        testTeacherProfileId = jdbcTemplate.queryForObject(
                "INSERT INTO teacher_profiles (user_id, department_id, employee_id, first_name, last_name) VALUES (?, ?, 'TRIG_EMP', 'Rajesh', 'Sharma') RETURNING id",
                Long.class, teacherUserId, deptId
        );
        testStudentProfileId = jdbcTemplate.queryForObject(
                "INSERT INTO student_profiles (user_id, program_id, current_term_id, student_id, first_name, last_name) VALUES (?, ?, ?, 'TRIG_STU', 'Saniya', 'Khan') RETURNING id",
                Long.class, studentUserId, progId, termId
        );

        // 6. Course Teacher & Enrollment
        jdbcTemplate.update(
                "INSERT INTO course_teachers (course_offering_id, teacher_profile_id, is_primary) VALUES (?, ?, TRUE)",
                offeringId, testTeacherProfileId
        );
        jdbcTemplate.update(
                "INSERT INTO enrollments (course_offering_id, student_profile_id, status) VALUES (?, ?, 'ACTIVE')",
                offeringId, testStudentProfileId
        );

        // 7. Base Lecture Session (15 days ago -> expired standard window)
        testLectureSessionId = jdbcTemplate.queryForObject(
                """
                INSERT INTO lecture_sessions (course_offering_id, teacher_profile_id, session_date, start_time, end_time, status)
                VALUES (?, ?, CURRENT_DATE - INTERVAL '15 days', '09:00:00', '10:00:00', 'CONDUCTED')
                RETURNING id;
                """,
                Long.class, offeringId, testTeacherProfileId
        );
    }

    @AfterEach
    void tearDown() {
        jdbcTemplate.update("DELETE FROM attendance_deadline_extensions WHERE reason LIKE 'TEST-TRIGGER%' OR reason LIKE 'Permanent%'");
        jdbcTemplate.update("DELETE FROM attendance_audit_logs WHERE reason LIKE 'TEST-TRIGGER%'");
        jdbcTemplate.update("DELETE FROM attendance_records WHERE marked_by_teacher_id IN (SELECT id FROM teacher_profiles WHERE employee_id = 'TRIG_EMP')");
        jdbcTemplate.update("DELETE FROM attendance_deadline_extensions WHERE lecture_session_id IN (SELECT id FROM lecture_sessions WHERE teacher_profile_id IN (SELECT id FROM teacher_profiles WHERE employee_id = 'TRIG_EMP'))");
        jdbcTemplate.update("DELETE FROM lecture_sessions WHERE teacher_profile_id IN (SELECT id FROM teacher_profiles WHERE employee_id = 'TRIG_EMP')");
        jdbcTemplate.update("DELETE FROM enrollments WHERE student_profile_id IN (SELECT id FROM student_profiles WHERE student_id = 'TRIG_STU')");
        jdbcTemplate.update("DELETE FROM course_teachers WHERE teacher_profile_id IN (SELECT id FROM teacher_profiles WHERE employee_id = 'TRIG_EMP')");
        jdbcTemplate.update("DELETE FROM student_profiles WHERE student_id = 'TRIG_STU'");
        jdbcTemplate.update("DELETE FROM teacher_profiles WHERE employee_id = 'TRIG_EMP'");
        jdbcTemplate.update("DELETE FROM course_offerings WHERE course_id IN (SELECT id FROM courses WHERE code = 'TRIG-101')");
        jdbcTemplate.update("DELETE FROM courses WHERE code = 'TRIG-101'");
        jdbcTemplate.update("DELETE FROM academic_terms WHERE academic_year_id IN (SELECT id FROM academic_years WHERE name = 'TRIG_2026')");
        jdbcTemplate.update("DELETE FROM academic_years WHERE name = 'TRIG_2026'");
        jdbcTemplate.update("DELETE FROM programs WHERE code = 'TRIG_PROG'");
        jdbcTemplate.update("DELETE FROM departments WHERE code = 'TRIG_DEPT'");
        jdbcTemplate.update("DELETE FROM users WHERE email IN ('trig_admin@test.edu', 'trig_teacher@test.edu', 'trig_student@test.edu')");
    }

    @Test
    @DisplayName("TRIG-01: Database trigger rejects raw INSERT on expired lecture when no extension exists")
    void triggerRejectsInsertOnExpiredLectureWithoutExtension() {
        // Raw INSERT without extension must fail with check_violation (SQLSTATE 23514)
        assertThrows(DataIntegrityViolationException.class, () -> {
            jdbcTemplate.update(
                    """
                    INSERT INTO attendance_records (lecture_session_id, student_profile_id, status, marked_by_teacher_id, marked_at, updated_at, correction_reason)
                    VALUES (?, ?, 'PRESENT', ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'TEST-TRIGGER-FAIL')
                    """,
                    testLectureSessionId, testStudentProfileId, testTeacherProfileId
            );
        });
    }

    @Test
    @DisplayName("TRIG-02: Database trigger allows raw INSERT and UPDATE on expired lecture when valid extension exists")
    void triggerAllowsInsertAndUpdateWithActiveExtension() {
        // Grant administrative extension in DB
        jdbcTemplate.update(
                """
                INSERT INTO attendance_deadline_extensions (lecture_session_id, granted_by_user_id, original_deadline, extended_deadline, reason)
                VALUES (?, ?, CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP + INTERVAL '2 days', 'TEST-TRIGGER-EXT')
                """,
                testLectureSessionId, testAdminUserId
        );

        // 1. Raw INSERT with active extension must succeed
        int inserted = jdbcTemplate.update(
                """
                INSERT INTO attendance_records (lecture_session_id, student_profile_id, status, marked_by_teacher_id, marked_at, updated_at, correction_reason)
                VALUES (?, ?, 'PRESENT', ?, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, 'TEST-TRIGGER-OK')
                """,
                testLectureSessionId, testStudentProfileId, testTeacherProfileId
        );
        assertEquals(1, inserted);

        // 2. Raw UPDATE with active extension must succeed
        int updated = jdbcTemplate.update(
                """
                UPDATE attendance_records
                SET status = 'ABSENT'
                WHERE lecture_session_id = ? AND student_profile_id = ?
                """,
                testLectureSessionId, testStudentProfileId
        );
        assertEquals(1, updated);

        // 3. Expire the extension in DB
        jdbcTemplate.update(
                """
                UPDATE attendance_deadline_extensions
                SET extended_deadline = CURRENT_TIMESTAMP - INTERVAL '1 hour'
                WHERE lecture_session_id = ?
                """,
                testLectureSessionId
        );

        // 4. Raw UPDATE after extension expiry must be rejected by trigger
        assertThrows(DataIntegrityViolationException.class, () -> {
            jdbcTemplate.update(
                    """
                    UPDATE attendance_records
                    SET status = 'PRESENT'
                    WHERE lecture_session_id = ? AND student_profile_id = ?
                    """,
                    testLectureSessionId, testStudentProfileId
            );
        });
    }

    @Test
    @DisplayName("TRIG-03: Foreign key ON DELETE RESTRICT prevents deleting lecture session when extension history exists")
    void foreignKeyProtectsExtensionHistory() {
        jdbcTemplate.update(
                """
                INSERT INTO attendance_deadline_extensions (lecture_session_id, granted_by_user_id, original_deadline, extended_deadline, reason)
                VALUES (?, ?, CURRENT_TIMESTAMP - INTERVAL '8 days', CURRENT_TIMESTAMP + INTERVAL '2 days', 'TEST-TRIGGER-PERM')
                """,
                testLectureSessionId, testAdminUserId
        );

        // Attempting to delete lecture session must fail because ON DELETE RESTRICT protects the extension audit trail
        assertThrows(DataIntegrityViolationException.class, () -> {
            jdbcTemplate.update("DELETE FROM lecture_sessions WHERE id = ?", testLectureSessionId);
        });
    }
}
