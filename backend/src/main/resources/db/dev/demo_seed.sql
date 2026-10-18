-- =============================================================================
-- CampusLMS Development-Only Demo Seed Script
-- Safe to rerun (uses ON CONFLICT DO NOTHING).
-- NOT part of Flyway migrations (placed in db/dev, not db/migration).
--
-- Password hash below is BCrypt hash for: 'DemoPass123!'
-- Hash: $2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe
-- =============================================================================

-- 1. Ensure Roles
INSERT INTO roles (code, name, description)
VALUES 
    ('ADMIN', 'Administrator', 'Institutional administrator'),
    ('TEACHER', 'Teacher', 'Faculty member and course instructor'),
    ('STUDENT', 'Student', 'Enrolled college student')
ON CONFLICT (code) DO NOTHING;

-- 2. Create Users (Default BCrypt hash for 'DemoPass123!')
-- Admin
INSERT INTO users (email, password_hash, role_id, is_active)
SELECT 'admin@campus.edu', '$2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe', r.id, true
FROM roles r WHERE r.code = 'ADMIN'
ON CONFLICT (email) DO NOTHING;

-- Teacher
INSERT INTO users (email, password_hash, role_id, is_active)
SELECT 'teacher.sharma@campus.edu', '$2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe', r.id, true
FROM roles r WHERE r.code = 'TEACHER'
ON CONFLICT (email) DO NOTHING;

-- Student 1
INSERT INTO users (email, password_hash, role_id, is_active)
SELECT 'saniya.khan@campus.edu', '$2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe', r.id, true
FROM roles r WHERE r.code = 'STUDENT'
ON CONFLICT (email) DO NOTHING;

-- Student 2
INSERT INTO users (email, password_hash, role_id, is_active)
SELECT 'aarav.patel@campus.edu', '$2a$10$w850c9hGcqM61eH.0Hek1u35s077Q4uS9N2rUaG4qV1L.mZk8mBxe', r.id, true
FROM roles r WHERE r.code = 'STUDENT'
ON CONFLICT (email) DO NOTHING;

-- 3. Login Identifiers
INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'admin@campus.edu', 'COLLEGE_EMAIL'
FROM users u WHERE u.email = 'admin@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'teacher.sharma@campus.edu', 'COLLEGE_EMAIL'
FROM users u WHERE u.email = 'teacher.sharma@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'TCH-2026-001', 'EMPLOYEE_ID'
FROM users u WHERE u.email = 'teacher.sharma@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'saniya.khan@campus.edu', 'COLLEGE_EMAIL'
FROM users u WHERE u.email = 'saniya.khan@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'STU-2026-001', 'STUDENT_ID'
FROM users u WHERE u.email = 'saniya.khan@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'aarav.patel@campus.edu', 'COLLEGE_EMAIL'
FROM users u WHERE u.email = 'aarav.patel@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
SELECT u.id, 'STU-2026-002', 'STUDENT_ID'
FROM users u WHERE u.email = 'aarav.patel@campus.edu'
ON CONFLICT (identifier_value) DO NOTHING;

-- 4. Academic Structure (Department, Program, Year, Semester, Term)
INSERT INTO departments (code, name)
VALUES ('CA', 'Computer Applications')
ON CONFLICT (code) DO NOTHING;

INSERT INTO programs (department_id, code, name, degree_type, total_semesters)
SELECT d.id, 'BCA', 'Bachelor of Computer Applications', 'UNDERGRADUATE', 6
FROM departments d WHERE d.code = 'CA'
ON CONFLICT (code) DO NOTHING;

INSERT INTO academic_years (name, start_date, end_date, is_current)
VALUES ('2026-2027', '2026-07-01', '2027-06-30', true)
ON CONFLICT (name) DO NOTHING;

INSERT INTO semesters (semester_number, term_type)
VALUES (5, 'ODD')
ON CONFLICT (semester_number) DO NOTHING;

INSERT INTO academic_terms (program_id, academic_year_id, semester_id, start_date, end_date, is_active)
SELECT p.id, y.id, s.id, '2026-07-01', '2026-12-31', true
FROM programs p, academic_years y, semesters s
WHERE p.code = 'BCA' AND y.name = '2026-2027' AND s.semester_number = 5
ON CONFLICT (program_id, academic_year_id, semester_id) DO NOTHING;

-- 5. Course & Course Offering
INSERT INTO courses (department_id, program_id, code, name, course_type, credits)
SELECT d.id, p.id, 'BCA-501', 'Java Programming', 'THEORY', 4
FROM departments d, programs p
WHERE d.code = 'CA' AND p.code = 'BCA'
ON CONFLICT (code) DO NOTHING;

INSERT INTO course_offerings (course_id, academic_term_id)
SELECT c.id, t.id
FROM courses c, academic_terms t, programs p, academic_years y, semesters s
WHERE c.code = 'BCA-501'
  AND t.program_id = p.id AND p.code = 'BCA'
  AND t.academic_year_id = y.id AND y.name = '2026-2027'
  AND t.semester_id = s.id AND s.semester_number = 5
ON CONFLICT (course_id, academic_term_id) DO NOTHING;

-- 6. Teacher Profile & Course Teacher Assignment
INSERT INTO teacher_profiles (user_id, employee_id, first_name, last_name, department_id, qualification)
SELECT u.id, 'TCH-2026-001', 'Rajesh', 'Sharma', d.id, 'M.Tech, Ph.D in Computer Science'
FROM users u, departments d
WHERE u.email = 'teacher.sharma@campus.edu' AND d.code = 'CA'
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO course_teachers (course_offering_id, teacher_profile_id, is_primary)
SELECT co.id, tp.id, true
FROM course_offerings co, courses c, teacher_profiles tp
WHERE co.course_id = c.id AND c.code = 'BCA-501'
  AND tp.employee_id = 'TCH-2026-001'
ON CONFLICT (course_offering_id, teacher_profile_id) DO NOTHING;

-- 7. Student Profiles
INSERT INTO student_profiles (user_id, student_id, first_name, last_name, program_id, current_term_id, division)
SELECT u.id, 'STU-2026-001', 'Saniya', 'Khan', p.id, t.id, 'A'
FROM users u, programs p, academic_terms t, academic_years y, semesters s
WHERE u.email = 'saniya.khan@campus.edu'
  AND p.code = 'BCA'
  AND t.program_id = p.id AND t.academic_year_id = y.id AND y.name = '2026-2027' AND t.semester_id = s.id AND s.semester_number = 5
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO student_profiles (user_id, student_id, first_name, last_name, program_id, current_term_id, division)
SELECT u.id, 'STU-2026-002', 'Aarav', 'Patel', p.id, t.id, 'A'
FROM users u, programs p, academic_terms t, academic_years y, semesters s
WHERE u.email = 'aarav.patel@campus.edu'
  AND p.code = 'BCA'
  AND t.program_id = p.id AND t.academic_year_id = y.id AND y.name = '2026-2027' AND t.semester_id = s.id AND s.semester_number = 5
ON CONFLICT (user_id) DO NOTHING;

-- 8. Student Enrollments
INSERT INTO enrollments (student_profile_id, course_offering_id, status)
SELECT sp.id, co.id, 'ACTIVE'
FROM student_profiles sp, course_offerings co, courses c
WHERE sp.student_id = 'STU-2026-001'
  AND co.course_id = c.id AND c.code = 'BCA-501'
ON CONFLICT (student_profile_id, course_offering_id) DO NOTHING;

INSERT INTO enrollments (student_profile_id, course_offering_id, status)
SELECT sp.id, co.id, 'ACTIVE'
FROM student_profiles sp, course_offerings co, courses c
WHERE sp.student_id = 'STU-2026-002'
  AND co.course_id = c.id AND c.code = 'BCA-501'
ON CONFLICT (student_profile_id, course_offering_id) DO NOTHING;

-- 9. Lecture Session (Today)
INSERT INTO lecture_sessions (course_offering_id, teacher_profile_id, session_date, start_time, end_time, status)
SELECT co.id, tp.id, CURRENT_DATE, '10:00:00', '11:00:00', 'CONDUCTED'
FROM course_offerings co, courses c, teacher_profiles tp
WHERE co.course_id = c.id AND c.code = 'BCA-501'
  AND tp.employee_id = 'TCH-2026-001'
  AND NOT EXISTS (
      SELECT 1 FROM lecture_sessions ls
      WHERE ls.course_offering_id = co.id
        AND ls.teacher_profile_id = tp.id
        AND ls.session_date = CURRENT_DATE
  );
