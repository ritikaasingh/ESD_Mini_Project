-- =====================================================================
-- insert_academic_erp.sql
-- Sample data for the demo (run after alter_academic_erp.sql).
--
-- IMPORTANT: put your two real Google accounts in app_users at the bottom,
-- one as ADMIN and one as USER, before you try to log in.
-- =====================================================================

USE academic_erp;

INSERT INTO domains (domain_id, name, capacity, qualification) VALUES
(1, 'M.Tech CSE',  60,  'B.Tech / B.E. in CSE or IT'),
(2, 'M.Tech ECE',  40,  'B.Tech / B.E. in ECE or EEE'),
(3, 'iM.Tech CSE', 120, 'Class 12 with Physics, Chemistry, Maths'),
(4, 'iM.Tech ECE', 60,  'Class 12 with Physics, Chemistry, Maths');

INSERT INTO faculty (faculty_id, first_name, last_name, email, designation) VALUES
(1, 'Anita',  'Rao',      'anita.rao@example.edu',      'Professor'),
(2, 'Vikram', 'Menon',    'vikram.menon@example.edu',   'Associate Professor'),
(3, 'Sunita', 'Iyer',     'sunita.iyer@example.edu',    'Assistant Professor'),
(4, 'Arjun',  'Nair',     'arjun.nair@example.edu',     'Professor'),
(5, 'Meera',  'Kulkarni', 'meera.kulkarni@example.edu', 'Associate Professor');

INSERT INTO courses (course_id, course_code, name, credits, capacity, faculty_id) VALUES
(1, 'CS501', 'Algorithms',                       4, 60, 1),
(2, 'CS502', 'Database Systems',                 4, 60, 2),
(3, 'CS503', 'Enterprise Software Development',  4, 50, 2),
(4, 'CS504', 'Machine Learning',                 4, 60, 3),
(5, 'CS505', 'Computer Networks',                4, 70, 4),
(6, 'EC501', 'VLSI Design',                      4, 40, 5),
(7, 'EC502', 'Digital Signal Processing',        4, 40, 4),
(8, 'EC503', 'Embedded Systems',                 4, 40, 5);

INSERT INTO domain_courses (domain_id, course_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),   -- M.Tech CSE
(2, 5), (2, 6), (2, 7), (2, 8),           -- M.Tech ECE
(3, 1), (3, 2), (3, 4), (3, 5),           -- iM.Tech CSE
(4, 5), (4, 6), (4, 7), (4, 8);           -- iM.Tech ECE

INSERT INTO course_schedule (course_id, day_of_week, start_time, end_time, room) VALUES
(1, 'MONDAY',    '09:00', '10:30', 'R101'),
(1, 'WEDNESDAY', '09:00', '10:30', 'R101'),
(2, 'MONDAY',    '11:00', '12:30', 'R102'),
(2, 'THURSDAY',  '11:00', '12:30', 'R102'),
(3, 'TUESDAY',   '14:00', '15:30', 'R103'),
(3, 'FRIDAY',    '14:00', '15:30', 'R103'),
(4, 'TUESDAY',   '09:00', '10:30', 'R201'),
(4, 'THURSDAY',  '09:00', '10:30', 'R201'),
(5, 'WEDNESDAY', '11:00', '12:30', 'R202'),
(5, 'FRIDAY',    '09:00', '10:30', 'R202'),
(6, 'MONDAY',    '14:00', '15:30', 'R301'),
(6, 'WEDNESDAY', '14:00', '15:30', 'R301'),
(7, 'TUESDAY',   '11:00', '12:30', 'R302'),
(7, 'THURSDAY',  '14:00', '15:30', 'R302'),
(8, 'MONDAY',    '09:00', '10:30', 'R303'),
(8, 'FRIDAY',    '11:00', '12:30', 'R303');

INSERT INTO students (student_id, roll_number, first_name, last_name, email, domain_id) VALUES
(1, 'MT2024001',  'Aarav',  'Sharma', 'aarav.sharma@students.example.edu', 1),
(2, 'MT2024002',  'Diya',   'Patel',  'diya.patel@students.example.edu',   1),
(3, 'MT2024003',  'Kabir',  'Singh',  'kabir.singh@students.example.edu',  1),
(4, 'MT2024004',  'Ananya', 'Reddy',  'ananya.reddy@students.example.edu', 2),
(5, 'MT2024005',  'Rohan',  'Gupta',  'rohan.gupta@students.example.edu',  2),
(6, 'IMT2024001', 'Ishita', 'Verma',  'ishita.verma@students.example.edu', 3),
(7, 'IMT2024002', 'Arjun',  'Das',    'arjun.das@students.example.edu',    3),
(8, 'IMT2024003', 'Sneha',  'Joshi',  'sneha.joshi@students.example.edu',  4);

INSERT INTO student_courses (student_id, course_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 4),
(2, 1), (2, 2), (2, 3), (2, 5),
(3, 2), (3, 3), (3, 4), (3, 5),
(4, 5), (4, 6), (4, 7), (4, 8),
(5, 5), (5, 6), (5, 7), (5, 8),
(6, 1), (6, 2), (6, 4), (6, 5),
(7, 1), (7, 2), (7, 4), (7, 5),
(8, 5), (8, 6), (8, 7), (8, 8);

-- >>> Replace these two emails with your real Google accounts <<<
INSERT INTO app_users (email, full_name, role) VALUES
('replace-with-admin@gmail.com', 'Admin User',  'ADMIN'),
('replace-with-user@gmail.com',  'Normal User', 'USER');
