-- ==============================================================================
-- Campus LMS - V3 Department Head Designation Migration
-- Domain: departments.head_teacher_id
-- ==============================================================================

ALTER TABLE departments
    ADD COLUMN head_teacher_id BIGINT NULL REFERENCES teacher_profiles(id) ON DELETE SET NULL;

CREATE INDEX idx_departments_head_teacher ON departments(head_teacher_id);
