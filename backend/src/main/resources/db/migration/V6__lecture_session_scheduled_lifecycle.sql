-- ------------------------------------------------------------------------------
-- V6: EXPAND LECTURE SESSIONS STATUS CHECK FOR SCHEDULED LIFECYCLE
-- ------------------------------------------------------------------------------
-- Drops the binary ('CONDUCTED', 'CANCELLED') status check constraint and adds
-- support for 'SCHEDULED', allowing sessions to be planned/created without
-- immediately diluting student attendance percentages before attendance is marked.
-- ------------------------------------------------------------------------------

ALTER TABLE lecture_sessions 
    DROP CONSTRAINT IF EXISTS lecture_sessions_status_check;

ALTER TABLE lecture_sessions 
    ADD CONSTRAINT lecture_sessions_status_check 
    CHECK (status IN ('SCHEDULED', 'CONDUCTED', 'CANCELLED'));

ALTER TABLE lecture_sessions 
    ALTER COLUMN status SET DEFAULT 'SCHEDULED';

ALTER TABLE lecture_sessions 
    ALTER COLUMN conducted_at DROP NOT NULL,
    ALTER COLUMN conducted_at DROP DEFAULT;
