-- ==============================================================================
-- Campus LMS - V5 Assignment Submission History Grading Snapshot Migration
-- Domain: assignment_submission_history (reviewed_at, reviewed_by_teacher_id, score, feedback)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. EXTEND ASSIGNMENT SUBMISSION HISTORY WITH HISTORICAL GRADING SNAPSHOT COLUMNS
-- ------------------------------------------------------------------------------
ALTER TABLE assignment_submission_history
    ADD COLUMN reviewed_at TIMESTAMPTZ NULL,
    ADD COLUMN reviewed_by_teacher_id BIGINT NULL REFERENCES teacher_profiles(id) ON DELETE SET NULL,
    ADD COLUMN score NUMERIC(5,2) NULL,
    ADD COLUMN feedback TEXT NULL;

CREATE INDEX idx_assignment_submission_history_teacher ON assignment_submission_history(reviewed_by_teacher_id);
