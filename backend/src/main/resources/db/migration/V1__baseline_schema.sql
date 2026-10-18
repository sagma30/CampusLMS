-- ==============================================================================
-- Campus LMS - V1 Baseline Schema Migration
-- Authoritative Academic & Attendance Core (24 Tables)
-- ==============================================================================

-- Enable btree_gist extension for timetable exclusion constraints
CREATE EXTENSION IF NOT EXISTS btree_gist;

-- ------------------------------------------------------------------------------
-- 1. ROLES
-- ------------------------------------------------------------------------------
CREATE TABLE roles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(30) UNIQUE NOT NULL,
    name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Seed core system roles
INSERT INTO roles (code, name, description) VALUES
    ('STUDENT', 'Student', 'Enrolled college student'),
    ('TEACHER', 'Teacher', 'Faculty member and course instructor'),
    ('ADMIN', 'Administrator', 'Institutional administrator');

-- ------------------------------------------------------------------------------
-- 2. USERS
-- ------------------------------------------------------------------------------
CREATE TABLE users (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role_id BIGINT NOT NULL REFERENCES roles(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE UNIQUE INDEX uq_users_email_ci ON users (LOWER(email));

-- ------------------------------------------------------------------------------
-- 3. LOGIN IDENTIFIERS
-- ------------------------------------------------------------------------------
CREATE TABLE login_identifiers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    identifier_value VARCHAR(100) NOT NULL,
    identifier_type VARCHAR(30) NOT NULL CHECK (identifier_type IN ('STUDENT_ID', 'EMPLOYEE_ID', 'COLLEGE_EMAIL')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Single global namespace across all identifier types (case-insensitive)
CREATE UNIQUE INDEX uq_login_identifiers_value_ci ON login_identifiers (LOWER(identifier_value));

-- Exactly one COLLEGE_EMAIL identifier allowed per user
CREATE UNIQUE INDEX uq_login_identifiers_user_email ON login_identifiers (user_id) WHERE identifier_type = 'COLLEGE_EMAIL';

-- ------------------------------------------------------------------------------
-- 4. PASSWORD RESET OTPS
-- ------------------------------------------------------------------------------
CREATE TABLE password_reset_otps (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    otp_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMPTZ NOT NULL,
    is_used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_password_reset_otps_user ON password_reset_otps(user_id);

-- ------------------------------------------------------------------------------
-- 5. DEPARTMENTS
-- ------------------------------------------------------------------------------
CREATE TABLE departments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 6. PROGRAMS
-- ------------------------------------------------------------------------------
CREATE TABLE programs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    department_id BIGINT NOT NULL REFERENCES departments(id),
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    degree_type VARCHAR(50) NOT NULL,
    total_semesters INT NOT NULL CHECK (total_semesters > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 7. ACADEMIC YEARS
-- ------------------------------------------------------------------------------
CREATE TABLE academic_years (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) UNIQUE NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_date < end_date)
);

-- ------------------------------------------------------------------------------
-- 8. SEMESTERS
-- ------------------------------------------------------------------------------
CREATE TABLE semesters (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    semester_number INT UNIQUE NOT NULL CHECK (semester_number >= 1 AND semester_number <= 12),
    term_type VARCHAR(10) NOT NULL CHECK (term_type IN ('ODD', 'EVEN')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 9. ACADEMIC TERMS
-- ------------------------------------------------------------------------------
CREATE TABLE academic_terms (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    program_id BIGINT NOT NULL REFERENCES programs(id),
    academic_year_id BIGINT NOT NULL REFERENCES academic_years(id),
    semester_id BIGINT NOT NULL REFERENCES semesters(id),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_date < end_date),
    UNIQUE (program_id, academic_year_id, semester_id)
);

-- ------------------------------------------------------------------------------
-- 10. STUDENT PROFILES
-- ------------------------------------------------------------------------------
CREATE TABLE student_profiles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    student_id VARCHAR(50) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    program_id BIGINT NOT NULL REFERENCES programs(id),
    current_term_id BIGINT NOT NULL REFERENCES academic_terms(id),
    division VARCHAR(10) NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 11. TEACHER PROFILES
-- ------------------------------------------------------------------------------
CREATE TABLE teacher_profiles (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id BIGINT UNIQUE NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    employee_id VARCHAR(50) UNIQUE NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    department_id BIGINT NOT NULL REFERENCES departments(id),
    qualification VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 12. COURSES
-- ------------------------------------------------------------------------------
CREATE TABLE courses (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(150) NOT NULL,
    department_id BIGINT NOT NULL REFERENCES departments(id),
    program_id BIGINT NOT NULL REFERENCES programs(id),
    course_type VARCHAR(20) NOT NULL CHECK (course_type IN ('THEORY', 'PRACTICAL')),
    credits INT NOT NULL CHECK (credits >= 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 13. COURSE OFFERINGS
-- ------------------------------------------------------------------------------
CREATE TABLE course_offerings (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id),
    academic_term_id BIGINT NOT NULL REFERENCES academic_terms(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (course_id, academic_term_id)
);

-- ------------------------------------------------------------------------------
-- 14. COURSE TEACHERS
-- ------------------------------------------------------------------------------
CREATE TABLE course_teachers (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_offering_id BIGINT NOT NULL REFERENCES course_offerings(id) ON DELETE CASCADE,
    teacher_profile_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    assigned_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (course_offering_id, teacher_profile_id)
);

-- ------------------------------------------------------------------------------
-- 15. ENROLLMENTS
-- ------------------------------------------------------------------------------
CREATE TABLE enrollments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    student_profile_id BIGINT NOT NULL REFERENCES student_profiles(id) ON DELETE CASCADE,
    course_offering_id BIGINT NOT NULL REFERENCES course_offerings(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'DROPPED')),
    enrolled_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (student_profile_id, course_offering_id)
);

-- ------------------------------------------------------------------------------
-- 16. TIMETABLE ENTRIES
-- ------------------------------------------------------------------------------
CREATE TABLE timetable_entries (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_offering_id BIGINT NOT NULL REFERENCES course_offerings(id),
    teacher_profile_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    day_of_week VARCHAR(15) NOT NULL CHECK (day_of_week IN ('MONDAY', 'TUESDAY', 'WEDNESDAY', 'THURSDAY', 'FRIDAY', 'SATURDAY', 'SUNDAY')),
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    room VARCHAR(50) NOT NULL,
    start_minute INT GENERATED ALWAYS AS (EXTRACT(HOUR FROM start_time)::int * 60 + EXTRACT(MINUTE FROM start_time)::int) STORED,
    end_minute INT GENERATED ALWAYS AS (EXTRACT(HOUR FROM end_time)::int * 60 + EXTRACT(MINUTE FROM end_time)::int) STORED,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_time < end_time)
);

-- GiST exclusion constraints preventing physical room and faculty double-booking
ALTER TABLE timetable_entries
ADD CONSTRAINT ex_timetable_room_no_overlap
EXCLUDE USING gist (
    room WITH =,
    day_of_week WITH =,
    int4range(start_minute, end_minute) WITH &&
);

ALTER TABLE timetable_entries
ADD CONSTRAINT ex_timetable_teacher_no_overlap
EXCLUDE USING gist (
    teacher_profile_id WITH =,
    day_of_week WITH =,
    int4range(start_minute, end_minute) WITH &&
);

-- ------------------------------------------------------------------------------
-- 17. LECTURE SESSIONS
-- ------------------------------------------------------------------------------
CREATE TABLE lecture_sessions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    timetable_entry_id BIGINT NULL REFERENCES timetable_entries(id),
    course_offering_id BIGINT NOT NULL REFERENCES course_offerings(id),
    teacher_profile_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    session_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'CONDUCTED' CHECK (status IN ('CONDUCTED', 'CANCELLED')),
    conducted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_time < end_time)
);

-- ------------------------------------------------------------------------------
-- 18. ATTENDANCE RECORDS
-- ------------------------------------------------------------------------------
CREATE TABLE attendance_records (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lecture_session_id BIGINT NOT NULL REFERENCES lecture_sessions(id) ON DELETE CASCADE,
    student_profile_id BIGINT NOT NULL REFERENCES student_profiles(id),
    status VARCHAR(20) NOT NULL CHECK (status IN ('PRESENT', 'ABSENT')),
    marked_by_teacher_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    marked_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    correction_reason VARCHAR(255),
    version BIGINT NOT NULL DEFAULT 0,
    UNIQUE (lecture_session_id, student_profile_id)
);

-- ------------------------------------------------------------------------------
-- 19. ATTENDANCE AUDIT LOGS
-- ------------------------------------------------------------------------------
CREATE TABLE attendance_audit_logs (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    attendance_record_id BIGINT NOT NULL REFERENCES attendance_records(id) ON DELETE CASCADE,
    actor_teacher_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    previous_status VARCHAR(20) NOT NULL,
    new_status VARCHAR(20) NOT NULL,
    reason VARCHAR(255) NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 20. ASSIGNMENTS
-- ------------------------------------------------------------------------------
CREATE TABLE assignments (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_offering_id BIGINT NOT NULL REFERENCES course_offerings(id),
    created_by_teacher_id BIGINT NOT NULL REFERENCES teacher_profiles(id),
    title VARCHAR(200) NOT NULL,
    description TEXT,
    deadline TIMESTAMPTZ NOT NULL,
    max_score NUMERIC(5,2) NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 21. ASSIGNMENT SUBMISSIONS
-- ------------------------------------------------------------------------------
CREATE TABLE assignment_submissions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assignment_id BIGINT NOT NULL REFERENCES assignments(id) ON DELETE CASCADE,
    student_profile_id BIGINT NOT NULL REFERENCES student_profiles(id),
    file_path VARCHAR(500) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 20971520),
    mime_type VARCHAR(100) NOT NULL,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version BIGINT NOT NULL DEFAULT 0,
    UNIQUE (assignment_id, student_profile_id)
);

-- ------------------------------------------------------------------------------
-- 22. ASSIGNMENT SUBMISSION HISTORY
-- ------------------------------------------------------------------------------
CREATE TABLE assignment_submission_history (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assignment_submission_id BIGINT NOT NULL REFERENCES assignment_submissions(id) ON DELETE CASCADE,
    assignment_id BIGINT NOT NULL REFERENCES assignments(id),
    student_profile_id BIGINT NOT NULL REFERENCES student_profiles(id),
    file_path VARCHAR(500) NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0 AND file_size_bytes <= 20971520),
    mime_type VARCHAR(100) NOT NULL,
    submitted_at TIMESTAMPTZ NOT NULL,
    replaced_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 23. ANNOUNCEMENTS
-- ------------------------------------------------------------------------------
CREATE TABLE announcements (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    author_id BIGINT NOT NULL REFERENCES users(id),
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    target_audience VARCHAR(50) NOT NULL DEFAULT 'ALL',
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ------------------------------------------------------------------------------
-- 24. CAMPUS EVENTS
-- ------------------------------------------------------------------------------
CREATE TABLE campus_events (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    event_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    location VARCHAR(150) NOT NULL,
    organizer VARCHAR(150) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK (start_time < end_time)
);

-- ==============================================================================
-- DATABASE TRIGGERS & PROCEDURES
-- ==============================================================================

-- 1. EMAIL SYNCHRONIZATION WITH SELF-REPAIR TRIGGER
CREATE OR REPLACE FUNCTION fn_sync_user_email_to_login_identifiers()
RETURNS TRIGGER AS $$
DECLARE
    v_count INT;
    v_primary_id BIGINT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
        VALUES (NEW.id, NEW.email, 'COLLEGE_EMAIL');
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        IF OLD.email IS DISTINCT FROM NEW.email THEN
            SELECT count(*), min(id)
            INTO v_count, v_primary_id
            FROM login_identifiers
            WHERE user_id = NEW.id AND identifier_type = 'COLLEGE_EMAIL';

            IF v_count = 0 THEN
                INSERT INTO login_identifiers (user_id, identifier_value, identifier_type)
                VALUES (NEW.id, NEW.email, 'COLLEGE_EMAIL');
            ELSIF v_count = 1 THEN
                UPDATE login_identifiers
                SET identifier_value = NEW.email,
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = v_primary_id;
            ELSE
                DELETE FROM login_identifiers
                WHERE user_id = NEW.id 
                  AND identifier_type = 'COLLEGE_EMAIL' 
                  AND id <> v_primary_id;

                UPDATE login_identifiers
                SET identifier_value = NEW.email,
                    updated_at = CURRENT_TIMESTAMP
                WHERE id = v_primary_id;
            END IF;
        END IF;
        RETURN NEW;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_sync_user_email_to_login_identifiers
AFTER INSERT OR UPDATE OF email ON users
FOR EACH ROW EXECUTE FUNCTION fn_sync_user_email_to_login_identifiers();

-- 2. ENROLLMENT INTEGRITY TRIGGER (TERM & PROGRAM CONSISTENCY)
CREATE OR REPLACE FUNCTION fn_validate_enrollment_integrity()
RETURNS TRIGGER AS $$
DECLARE
    v_student_program_id BIGINT;
    v_student_term_id BIGINT;
    v_course_program_id BIGINT;
    v_offering_term_id BIGINT;
    v_term_is_active BOOLEAN;
BEGIN
    SELECT program_id, current_term_id 
    INTO v_student_program_id, v_student_term_id
    FROM student_profiles WHERE id = NEW.student_profile_id;

    SELECT co.academic_term_id, c.program_id, at.is_active
    INTO v_offering_term_id, v_course_program_id, v_term_is_active
    FROM course_offerings co
    JOIN courses c ON c.id = co.course_id
    JOIN academic_terms at ON at.id = co.academic_term_id
    WHERE co.id = NEW.course_offering_id;

    IF v_student_term_id IS DISTINCT FROM v_offering_term_id THEN
        RAISE EXCEPTION 'Enrollment rejected: Student term (%) does not match course offering term (%)',
            v_student_term_id, v_offering_term_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF v_student_program_id IS DISTINCT FROM v_course_program_id THEN
        RAISE EXCEPTION 'Enrollment rejected: Student program (%) does not match course program (%)',
            v_student_program_id, v_course_program_id
            USING ERRCODE = 'check_violation';
    END IF;

    IF v_term_is_active IS NOT TRUE THEN
        RAISE EXCEPTION 'Enrollment rejected: Academic term (%) is inactive', v_offering_term_id
            USING ERRCODE = 'check_violation';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_enrollment_integrity
BEFORE INSERT OR UPDATE ON enrollments
FOR EACH ROW EXECUTE FUNCTION fn_validate_enrollment_integrity();

-- 3. LECTURE SESSION TEACHER AUTHORIZATION TRIGGER
CREATE OR REPLACE FUNCTION fn_validate_lecture_session_teacher()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM course_teachers ct 
        WHERE ct.course_offering_id = NEW.course_offering_id 
          AND ct.teacher_profile_id = NEW.teacher_profile_id
    ) THEN
        RAISE EXCEPTION 'Lecture session rejected: Teacher (%) is not assigned to course offering (%)',
            NEW.teacher_profile_id, NEW.course_offering_id
            USING ERRCODE = 'integrity_constraint_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_validate_lecture_session_teacher
BEFORE INSERT OR UPDATE OF teacher_profile_id, course_offering_id ON lecture_sessions
FOR EACH ROW EXECUTE FUNCTION fn_validate_lecture_session_teacher();

-- 4. ATTENDANCE CORRECTION 7-DAY LIMIT TRIGGER
CREATE OR REPLACE FUNCTION fn_enforce_attendance_correction_window()
RETURNS TRIGGER AS $$
DECLARE
    v_session_date DATE;
    v_start_time TIME;
    v_start_instant TIMESTAMPTZ;
BEGIN
    SELECT session_date, start_time
    INTO v_session_date, v_start_time
    FROM lecture_sessions
    WHERE id = NEW.lecture_session_id;

    -- Compute lecture start instant in Asia/Kolkata
    v_start_instant := (v_session_date + v_start_time) AT TIME ZONE 'Asia/Kolkata';

    -- Rejects updates after 7 days (168 hours) from scheduled start instant
    IF CURRENT_TIMESTAMP > (v_start_instant + INTERVAL '7 days') THEN
        RAISE EXCEPTION 'Attendance correction rejected: 7-day correction window has expired.'
            USING ERRCODE = 'check_violation';
    END IF;

    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_attendance_correction_window
BEFORE UPDATE ON attendance_records
FOR EACH ROW EXECUTE FUNCTION fn_enforce_attendance_correction_window();
