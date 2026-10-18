-- ==============================================================================
-- Campus LMS - V2 Curriculum & Syllabus Management Migration
-- Domain: course_curricula, curriculum_units, curriculum_topics, course_offerings.curriculum_id
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. COURSE CURRICULA
-- ------------------------------------------------------------------------------
CREATE TABLE course_curricula (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id BIGINT NOT NULL REFERENCES courses(id) ON DELETE RESTRICT,
    semester_id BIGINT NOT NULL REFERENCES semesters(id) ON DELETE RESTRICT,
    scheme_version VARCHAR(50) NOT NULL,
    revision_number INT NOT NULL DEFAULT 1 CHECK (revision_number > 0),
    title VARCHAR(200) NOT NULL,
    syllabus_overview TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT' CHECK (status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    published_at TIMESTAMPTZ NULL,
    published_by_user_id BIGINT NULL REFERENCES users(id) ON DELETE RESTRICT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_course_curricula_version UNIQUE (course_id, semester_id, scheme_version, revision_number)
);

CREATE INDEX idx_course_curricula_course_sem ON course_curricula(course_id, semester_id);
CREATE INDEX idx_course_curricula_status ON course_curricula(status);

-- ------------------------------------------------------------------------------
-- 2. CURRICULUM UNITS
-- ------------------------------------------------------------------------------
CREATE TABLE curriculum_units (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    curriculum_id BIGINT NOT NULL REFERENCES course_curricula(id) ON DELETE CASCADE,
    unit_number INT NOT NULL CHECK (unit_number > 0),
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    planned_lectures INT NULL CHECK (planned_lectures IS NULL OR planned_lectures > 0),
    sequence_order INT NOT NULL DEFAULT 1 CHECK (sequence_order > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_curriculum_units_number UNIQUE (curriculum_id, unit_number)
);

CREATE INDEX idx_curriculum_units_curriculum ON curriculum_units(curriculum_id);

-- ------------------------------------------------------------------------------
-- 3. CURRICULUM TOPICS
-- ------------------------------------------------------------------------------
CREATE TABLE curriculum_topics (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    unit_id BIGINT NOT NULL REFERENCES curriculum_units(id) ON DELETE CASCADE,
    topic_code VARCHAR(30) NOT NULL,
    title VARCHAR(200) NOT NULL,
    subtopics TEXT NOT NULL,
    sequence_order INT NOT NULL DEFAULT 1 CHECK (sequence_order > 0),
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_curriculum_topics_code UNIQUE (unit_id, topic_code)
);

CREATE INDEX idx_curriculum_topics_unit ON curriculum_topics(unit_id);

-- ------------------------------------------------------------------------------
-- 4. COURSE OFFERINGS (CURRICULUM REFERENCE)
-- ------------------------------------------------------------------------------
ALTER TABLE course_offerings
    ADD COLUMN curriculum_id BIGINT NULL REFERENCES course_curricula(id) ON DELETE RESTRICT;

CREATE INDEX idx_course_offerings_curriculum ON course_offerings(curriculum_id);

-- ------------------------------------------------------------------------------
-- 5. IMMUTABILITY & HISTORICAL PRESERVATION TRIGGERS
-- ------------------------------------------------------------------------------

-- Trigger 1: Prevent deletion or content modification of published/archived curricula
CREATE OR REPLACE FUNCTION fn_enforce_course_curriculum_immutability()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        IF OLD.status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_DELETE_PUBLISHED_CURRICULUM: Curriculum % with status % cannot be deleted. Historical academic syllabus records must be preserved.', OLD.id, OLD.status;
        END IF;
        RETURN OLD;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.status = 'PUBLISHED' THEN
            -- Transition to ARCHIVED is permitted only if content fields are untouched
            IF NEW.status = 'ARCHIVED' THEN
                IF OLD.course_id <> NEW.course_id OR OLD.semester_id <> NEW.semester_id
                   OR OLD.scheme_version <> NEW.scheme_version OR OLD.revision_number <> NEW.revision_number
                   OR OLD.title <> NEW.title OR OLD.syllabus_overview <> NEW.syllabus_overview
                   OR (OLD.published_by_user_id IS NOT NULL AND NEW.published_by_user_id IS DISTINCT FROM OLD.published_by_user_id)
                   OR (OLD.published_at IS NOT NULL AND NEW.published_at IS DISTINCT FROM OLD.published_at) THEN
                    RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_CURRICULUM: Content of published curriculum % cannot be altered during status change.', OLD.id;
                END IF;
                RETURN NEW;
            END IF;

            -- Any update while remaining PUBLISHED or attempting to revert to DRAFT is rejected if content changed
            IF OLD.course_id <> NEW.course_id OR OLD.semester_id <> NEW.semester_id
               OR OLD.scheme_version <> NEW.scheme_version OR OLD.revision_number <> NEW.revision_number
               OR OLD.title <> NEW.title OR OLD.syllabus_overview <> NEW.syllabus_overview
               OR (OLD.published_by_user_id IS NOT NULL AND NEW.published_by_user_id IS DISTINCT FROM OLD.published_by_user_id)
               OR (OLD.published_at IS NOT NULL AND NEW.published_at IS DISTINCT FROM OLD.published_at)
               OR NEW.status <> 'PUBLISHED' THEN
                RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_CURRICULUM: Published curriculum % is immutable. Create a new revision instead of modifying in-place.', OLD.id;
            END IF;
        ELSIF OLD.status = 'ARCHIVED' THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_ARCHIVED_CURRICULUM: Archived curriculum % cannot be modified or unarchived.', OLD.id;
        END IF;

        RETURN NEW;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_course_curriculum_immutability
BEFORE UPDATE OR DELETE ON course_curricula
FOR EACH ROW
EXECUTE FUNCTION fn_enforce_course_curriculum_immutability();

-- Trigger 2: Prevent inserting, modifying, or deleting units under a published/archived curriculum
CREATE OR REPLACE FUNCTION fn_enforce_curriculum_unit_immutability()
RETURNS TRIGGER AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    IF TG_OP = 'DELETE' THEN
        SELECT status INTO v_status FROM course_curricula WHERE id = OLD.curriculum_id;
        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_UNIT: Units belonging to a % curriculum (ID: %) cannot be deleted. Historical academic records must be preserved.', v_status, OLD.curriculum_id;
        END IF;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        SELECT status INTO v_status FROM course_curricula WHERE id = OLD.curriculum_id;
        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_UNIT: Units belonging to a % curriculum (ID: %) cannot be updated. Create a new curriculum revision.', v_status, OLD.curriculum_id;
        END IF;
        IF NEW.curriculum_id <> OLD.curriculum_id THEN
            SELECT status INTO v_status FROM course_curricula WHERE id = NEW.curriculum_id;
            IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
                RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_UNIT: Cannot move units into a % curriculum (ID: %).', v_status, NEW.curriculum_id;
            END IF;
        END IF;
        RETURN NEW;
    ELSE -- INSERT
        SELECT status INTO v_status FROM course_curricula WHERE id = NEW.curriculum_id;
        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_UNIT: Units cannot be inserted into a % curriculum (ID: %). Create a new curriculum revision.', v_status, NEW.curriculum_id;
        END IF;
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_curriculum_unit_immutability
BEFORE INSERT OR UPDATE OR DELETE ON curriculum_units
FOR EACH ROW
EXECUTE FUNCTION fn_enforce_curriculum_unit_immutability();

-- Trigger 3: Prevent inserting, modifying, or deleting topics under a published/archived curriculum
CREATE OR REPLACE FUNCTION fn_enforce_curriculum_topic_immutability()
RETURNS TRIGGER AS $$
DECLARE
    v_status VARCHAR(20);
BEGIN
    IF TG_OP = 'DELETE' THEN
        SELECT c.status INTO v_status
        FROM curriculum_units u
        JOIN course_curricula c ON u.curriculum_id = c.id
        WHERE u.id = OLD.unit_id;

        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_TOPIC: Topics belonging to a % curriculum cannot be deleted. Historical academic records must be preserved.', v_status;
        END IF;
        RETURN OLD;
    ELSIF TG_OP = 'UPDATE' THEN
        SELECT c.status INTO v_status
        FROM curriculum_units u
        JOIN course_curricula c ON u.curriculum_id = c.id
        WHERE u.id = OLD.unit_id;

        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_TOPIC: Topics belonging to a % curriculum cannot be updated. Create a new curriculum revision.', v_status;
        END IF;

        IF NEW.unit_id <> OLD.unit_id THEN
            SELECT c.status INTO v_status
            FROM curriculum_units u
            JOIN course_curricula c ON u.curriculum_id = c.id
            WHERE u.id = NEW.unit_id;

            IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
                RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_TOPIC: Cannot move topics into a % curriculum.', v_status;
            END IF;
        END IF;
        RETURN NEW;
    ELSE -- INSERT
        SELECT c.status INTO v_status
        FROM curriculum_units u
        JOIN course_curricula c ON u.curriculum_id = c.id
        WHERE u.id = NEW.unit_id;

        IF v_status IN ('PUBLISHED', 'ARCHIVED') THEN
            RAISE EXCEPTION 'CANNOT_MODIFY_PUBLISHED_TOPIC: Topics cannot be inserted into a % curriculum. Create a new curriculum revision.', v_status;
        END IF;
        RETURN NEW;
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_enforce_curriculum_topic_immutability
BEFORE INSERT OR UPDATE OR DELETE ON curriculum_topics
FOR EACH ROW
EXECUTE FUNCTION fn_enforce_curriculum_topic_immutability();
