-- ==============================================================================
-- Campus LMS - V4 Assignment Management Extensions Migration
-- Domain: assignments (curriculum unit, reference files),
--         assignment_submissions (student note, review tracking, grading),
--         assignment_submission_history (student note)
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. EXTEND ASSIGNMENTS TABLE
-- ------------------------------------------------------------------------------
ALTER TABLE assignments
    ADD COLUMN curriculum_unit_id BIGINT NULL REFERENCES curriculum_units(id) ON DELETE SET NULL,
    ADD COLUMN reference_file_path VARCHAR(500) NULL,
    ADD COLUMN reference_file_name VARCHAR(255) NULL,
    ADD COLUMN reference_file_size_bytes BIGINT NULL CHECK (reference_file_size_bytes IS NULL OR (reference_file_size_bytes > 0 AND reference_file_size_bytes <= 20971520)),
    ADD COLUMN reference_mime_type VARCHAR(100) NULL;

CREATE INDEX idx_assignments_offering ON assignments(course_offering_id);
CREATE INDEX idx_assignments_teacher ON assignments(created_by_teacher_id);
CREATE INDEX idx_assignments_curriculum_unit ON assignments(curriculum_unit_id);

-- ------------------------------------------------------------------------------
-- 2. EXTEND ASSIGNMENT SUBMISSIONS TABLE
-- ------------------------------------------------------------------------------
ALTER TABLE assignment_submissions
    ADD COLUMN student_note TEXT NULL,
    ADD COLUMN reviewed_at TIMESTAMPTZ NULL,
    ADD COLUMN reviewed_by_teacher_id BIGINT NULL REFERENCES teacher_profiles(id) ON DELETE SET NULL,
    ADD COLUMN score NUMERIC(5,2) NULL,
    ADD COLUMN feedback TEXT NULL;

CREATE INDEX idx_assignment_submissions_assignment ON assignment_submissions(assignment_id);
CREATE INDEX idx_assignment_submissions_student ON assignment_submissions(student_profile_id);
CREATE INDEX idx_assignment_submissions_reviewed ON assignment_submissions(reviewed_at);

-- ------------------------------------------------------------------------------
-- 3. EXTEND ASSIGNMENT SUBMISSION HISTORY TABLE
-- ------------------------------------------------------------------------------
ALTER TABLE assignment_submission_history
    ADD COLUMN student_note TEXT NULL;
