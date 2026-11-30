-- =====================================================================
-- alter_academic_erp.sql
-- Adds all FOREIGN KEY constraints (run after create_academic_erp.sql).
-- =====================================================================

USE academic_erp;

-- If a faculty member is deleted, their courses stay but become "Not assigned"
ALTER TABLE courses
    ADD CONSTRAINT fk_courses_faculty FOREIGN KEY (faculty_id)
        REFERENCES faculty (faculty_id) ON DELETE SET NULL;

-- Deleting a course removes its class slots
ALTER TABLE course_schedule
    ADD CONSTRAINT fk_schedule_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE;

ALTER TABLE domain_courses
    ADD CONSTRAINT fk_domain_courses_domain FOREIGN KEY (domain_id)
        REFERENCES domains (domain_id) ON DELETE CASCADE;

ALTER TABLE domain_courses
    ADD CONSTRAINT fk_domain_courses_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE;

-- A domain cannot be deleted while students still belong to it (default = RESTRICT)
ALTER TABLE students
    ADD CONSTRAINT fk_students_domain FOREIGN KEY (domain_id)
        REFERENCES domains (domain_id);

ALTER TABLE student_courses
    ADD CONSTRAINT fk_student_courses_student FOREIGN KEY (student_id)
        REFERENCES students (student_id) ON DELETE CASCADE;

ALTER TABLE student_courses
    ADD CONSTRAINT fk_student_courses_course FOREIGN KEY (course_id)
        REFERENCES courses (course_id) ON DELETE CASCADE;

-- Speeds up the "is this room already booked?" check
CREATE INDEX idx_schedule_room_day ON course_schedule (room, day_of_week);
