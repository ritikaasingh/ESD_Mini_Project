-- =====================================================================
-- create_academic_erp.sql
-- Creates the database and every table used by Module 2.5 (Course TimeTable).
-- Only primary keys, unique keys and CHECK constraints are defined here.
-- Foreign keys are added separately in alter_academic_erp.sql.
--
-- Run order:  create_academic_erp.sql  ->  alter_academic_erp.sql  ->  insert_academic_erp.sql
-- =====================================================================

CREATE DATABASE IF NOT EXISTS academic_erp;
USE academic_erp;

-- A programme a student is admitted to, e.g. "M.Tech CSE", "iM.Tech ECE"
CREATE TABLE domains (
    domain_id      BIGINT        NOT NULL AUTO_INCREMENT,
    name           VARCHAR(50)   NOT NULL,
    capacity       INT           NOT NULL,
    qualification  VARCHAR(100),
    CONSTRAINT pk_domains          PRIMARY KEY (domain_id),
    CONSTRAINT uq_domains_name     UNIQUE (name),
    CONSTRAINT ck_domains_capacity CHECK (capacity > 0)
);

-- A professor who teaches courses
CREATE TABLE faculty (
    faculty_id   BIGINT        NOT NULL AUTO_INCREMENT,
    first_name   VARCHAR(50)   NOT NULL,
    last_name    VARCHAR(50),
    email        VARCHAR(100)  NOT NULL,
    designation  VARCHAR(50),
    CONSTRAINT pk_faculty       PRIMARY KEY (faculty_id),
    CONSTRAINT uq_faculty_email UNIQUE (email)
);

-- A course, taught by one faculty member
CREATE TABLE courses (
    course_id    BIGINT        NOT NULL AUTO_INCREMENT,
    course_code  VARCHAR(10)   NOT NULL,
    name         VARCHAR(100)  NOT NULL,
    credits      INT           NOT NULL,
    capacity     INT           NOT NULL,
    faculty_id   BIGINT,
    CONSTRAINT pk_courses          PRIMARY KEY (course_id),
    CONSTRAINT uq_courses_code     UNIQUE (course_code),
    CONSTRAINT ck_courses_credits  CHECK (credits > 0),
    CONSTRAINT ck_courses_capacity CHECK (capacity > 0)
);

-- One weekly class slot of a course (a course usually has 2-3 slots per week)
CREATE TABLE course_schedule (
    schedule_id  BIGINT       NOT NULL AUTO_INCREMENT,
    course_id    BIGINT       NOT NULL,
    day_of_week  VARCHAR(10)  NOT NULL,
    start_time   TIME         NOT NULL,
    end_time     TIME         NOT NULL,
    room         VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_course_schedule PRIMARY KEY (schedule_id),
    CONSTRAINT ck_schedule_day    CHECK (day_of_week IN
        ('MONDAY','TUESDAY','WEDNESDAY','THURSDAY','FRIDAY','SATURDAY','SUNDAY')),
    CONSTRAINT ck_schedule_time   CHECK (end_time > start_time)
);

-- Which courses are offered to which domain (many-to-many)
CREATE TABLE domain_courses (
    domain_id  BIGINT NOT NULL,
    course_id  BIGINT NOT NULL,
    CONSTRAINT pk_domain_courses PRIMARY KEY (domain_id, course_id)
);

-- A student, who belongs to exactly one domain
CREATE TABLE students (
    student_id   BIGINT        NOT NULL AUTO_INCREMENT,
    roll_number  VARCHAR(20)   NOT NULL,
    first_name   VARCHAR(50)   NOT NULL,
    last_name    VARCHAR(50),
    email        VARCHAR(100)  NOT NULL,
    domain_id    BIGINT        NOT NULL,
    CONSTRAINT pk_students       PRIMARY KEY (student_id),
    CONSTRAINT uq_students_roll  UNIQUE (roll_number),
    CONSTRAINT uq_students_email UNIQUE (email)
);

-- Which students are enrolled in which courses (many-to-many)
CREATE TABLE student_courses (
    student_id  BIGINT NOT NULL,
    course_id   BIGINT NOT NULL,
    CONSTRAINT pk_student_courses PRIMARY KEY (student_id, course_id)
);

-- People allowed to log in with Google, and their role (RBAC)
CREATE TABLE app_users (
    user_id    BIGINT        NOT NULL AUTO_INCREMENT,
    email      VARCHAR(100)  NOT NULL,
    full_name  VARCHAR(100)  NOT NULL,
    role       VARCHAR(10)   NOT NULL,
    CONSTRAINT pk_app_users       PRIMARY KEY (user_id),
    CONSTRAINT uq_app_users_email UNIQUE (email),
    CONSTRAINT ck_app_users_role  CHECK (role IN ('ADMIN', 'USER'))
);
