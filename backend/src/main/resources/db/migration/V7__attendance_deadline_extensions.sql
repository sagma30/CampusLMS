-- ==============================================================================
-- Campus LMS - V7 Attendance Deadline Extensions Migration
-- Domain: attendance_deadline_extensions,
--         trg_enforce_attendance_correction_window (INSERT & UPDATE enforcement)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. CREATE ATTENDANCE DEADLINE EXTENSIONS TABLE
-- ------------------------------------------------------------------------------
CREATE TABLE attendance_deadline_extensions (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    lecture_session_id BIGINT NOT NULL REFERENCES lecture_sessions(id) ON DELETE RESTRICT,
    granted_by_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    original_deadline TIMESTAMPTZ NOT NULL,
    extended_deadline TIMESTAMPTZ NOT NULL,
    reason TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_extension_reason_length CHECK (length(trim(reason)) >= 10),
    CONSTRAINT chk_extension_extended_after_original CHECK (extended_deadline > original_deadline)
);

CREATE INDEX idx_att_ext_session ON attendance_deadline_extensions(lecture_session_id);
CREATE INDEX idx_att_ext_granted_by ON attendance_deadline_extensions(granted_by_user_id);
CREATE INDEX idx_att_ext_active ON attendance_deadline_extensions(lecture_session_id, extended_deadline);

-- ------------------------------------------------------------------------------
-- 2. UPDATE FUNCTION TO ENFORCE DEADLINES ACROSS BOTH INSERT AND UPDATE
-- ------------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_enforce_attendance_correction_window()
RETURNS TRIGGER AS $$
DECLARE
    v_session_date DATE;
    v_start_time TIME;
    v_start_instant TIMESTAMPTZ;
    v_standard_deadline TIMESTAMPTZ;
    v_max_extended_deadline TIMESTAMPTZ;
BEGIN
    SELECT session_date, start_time
    INTO v_session_date, v_start_time
    FROM lecture_sessions
    WHERE id = NEW.lecture_session_id;

    IF v_session_date IS NULL THEN
        RAISE EXCEPTION 'Attendance rejected: lecture session (%) not found', NEW.lecture_session_id
            USING ERRCODE = 'foreign_key_violation';
    END IF;

    -- Compute lecture start instant in Asia/Kolkata
    v_start_instant := (v_session_date + v_start_time) AT TIME ZONE 'Asia/Kolkata';
    v_standard_deadline := v_start_instant + INTERVAL '7 days';

    -- Check if past 7 days (168 hours) from scheduled start instant
    IF CURRENT_TIMESTAMP > v_standard_deadline THEN
        -- Check if any valid administrative extension covers CURRENT_TIMESTAMP
        SELECT MAX(extended_deadline)
        INTO v_max_extended_deadline
        FROM attendance_deadline_extensions
        WHERE lecture_session_id = NEW.lecture_session_id;

        IF v_max_extended_deadline IS NULL OR CURRENT_TIMESTAMP > v_max_extended_deadline THEN
            RAISE EXCEPTION 'Attendance rejected: 7-day correction window has expired and no active extension exists.'
                USING ERRCODE = 'check_violation';
        END IF;
    END IF;

    NEW.updated_at := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ------------------------------------------------------------------------------
-- 3. RECREATE TRIGGER FOR BOTH INSERT AND UPDATE
-- ------------------------------------------------------------------------------
DROP TRIGGER IF EXISTS trg_enforce_attendance_correction_window ON attendance_records;

CREATE TRIGGER trg_enforce_attendance_correction_window
BEFORE INSERT OR UPDATE ON attendance_records
FOR EACH ROW EXECUTE FUNCTION fn_enforce_attendance_correction_window();

