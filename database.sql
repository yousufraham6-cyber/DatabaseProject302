-- EWU Advising Management System
-- Rebuilt from the supplied advising_management_db.sql export.
-- Compatible with MariaDB 10.11+ and MySQL 8.0+.
-- WARNING: This setup script DROPS and recreates the project tables. Back up any existing data first.

CREATE DATABASE IF NOT EXISTS advising_management_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE advising_management_db;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS=0;
DROP TRIGGER IF EXISTS trg_registration_before_insert;
DROP TRIGGER IF EXISTS trg_registration_after_insert;
DROP TRIGGER IF EXISTS trg_registration_after_delete;
DROP PROCEDURE IF EXISTS sp_register_student;
DROP TABLE IF EXISTS registrations;
DROP TABLE IF EXISTS sections;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS semesters;
SET FOREIGN_KEY_CHECKS=1;

CREATE TABLE `users` (

  `user_id` int(11) NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','student') NOT NULL DEFAULT 'student',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`user_id`), UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `courses` (

  `course_id` int(11) NOT NULL AUTO_INCREMENT,
  `course_code` varchar(20) NOT NULL,
  `course_title` varchar(150) NOT NULL,
  `credit` decimal(3,1) NOT NULL,
  `department` varchar(80) NOT NULL DEFAULT 'CSE',
  PRIMARY KEY (`course_id`), UNIQUE KEY `course_code` (`course_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `instructors` (

  `instructor_id` int(11) NOT NULL AUTO_INCREMENT,
  `instructor_name` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `department` varchar(80) NOT NULL DEFAULT 'CSE',
  PRIMARY KEY (`instructor_id`), UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `semesters` (

  `semester_id` int(11) NOT NULL AUTO_INCREMENT,
  `semester_name` varchar(50) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`semester_id`), UNIQUE KEY `semester_name` (`semester_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `students` (

  `student_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `student_no` varchar(30) NOT NULL,
  `department` varchar(80) NOT NULL DEFAULT 'CSE',
  `batch_year` smallint(6) DEFAULT NULL,
  PRIMARY KEY (`student_id`), UNIQUE KEY `user_id` (`user_id`), UNIQUE KEY `student_no` (`student_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `sections` (

  `section_id` int(11) NOT NULL AUTO_INCREMENT,
  `course_id` int(11) NOT NULL,
  `instructor_id` int(11) NOT NULL,
  `semester_id` int(11) NOT NULL,
  `section_no` varchar(10) NOT NULL,
  `day_time` varchar(100) NOT NULL,
  `room` varchar(50) NOT NULL,
  `seat_capacity` smallint(5) UNSIGNED NOT NULL,
  `enrolled` smallint(5) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`section_id`), UNIQUE KEY `uq_section` (`course_id`,`semester_id`,`section_no`), KEY `fk_sections_instructor` (`instructor_id`), KEY `fk_sections_semester` (`semester_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `registrations` (

  `registration_id` int(11) NOT NULL AUTO_INCREMENT,
  `student_id` int(11) NOT NULL,
  `section_id` int(11) NOT NULL,
  `registered_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`registration_id`), UNIQUE KEY `uq_student_section` (`student_id`,`section_id`), KEY `fk_reg_section` (`section_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


INSERT INTO `users` (`user_id`, `full_name`, `email`, `password_hash`, `role`, `created_at`) VALUES
(1, 'System Administrator', 'admin@ewubd.edu', '$2y$12$i8LQnMFNdue.hZl/Lcu03./ezpwNoIcZsvVJ.Bb4daSIwE3ZlHPSW', 'admin', '2026-12-07 09:12:27'),
(7, 'Abdullah Bin Yousuf', 'abdullahbin@ewubd.edu', '$2y$12$gNs/7kbC3Agpy.BAodwqs.hknLxvGISp1SHNqN0C9dLekMFNl2uei', 'student', '2026-12-08 14:50:05'),
(8, 'Shahrid Khan Aditto', 'adittokhan@ewubd.edu', '$2y$12$5Y0/ptOLb/XGLvIUei/gUu0irizB2iFhWcgI9Yjm9FbLL2lDwDiR.', 'student', '2026-12-08 14:50:56'),
(9, 'Nafis Haider Ibne Nazim', 'nafishaider@ewubd.edu', '$2y$12$35wDpUjQYo9IR1cY1zTVlOk/uzvEOpeTOSRgzcxNMdMqC565PTiV6', 'student', '2026-12-08 14:51:38'),
(10, 'Sayham Islam', 'sayhamislam@ewubd.edu', '$2y$12$.dxLR8rwHqlYmEW1GfDRle.4Ob39pgd0Rgy5CO6AQXd54szc9VrdO', 'student', '2026-12-08 15:17:43'),
(11, 'Ibtehaz Karim Khan Ahon', 'ibtehazkhan@ewubd.edu', '$2y$12$WBIGgJ9TXqCDL7FYwo9wE.inbJb.a2LdTA/jXOaNRgmOlp80KTwIi', 'student', '2026-12-08 15:18:32'),
(12, 'Ibrahim Bin Bari', 'irabari@ewubd.edu', '$2y$12$6zXyCZxw./SCdZzjB4N5He1ROGEgKGFOFpiPbjjZ9uphSuTOTgIvW', 'student', '2026-12-08 15:19:28');


INSERT INTO `courses` (`course_id`, `course_code`, `course_title`, `credit`, `department`) VALUES
(1, 'CSE302', 'Database Systems', 4.5, 'CSE'),
(3, 'CSE246', 'Algorithms', 4.5, 'CSE'),
(4, 'CSE325', 'Operating Systems', 4.0, 'CSE'),
(5, 'CSE350', 'Computer Networks', 4.0, 'CSE'),
(6, 'EEE101', 'Electrical Circuits', 4.0, 'EEE'),
(7, 'EEE102', 'Electronics & Semi-Conductors', 4.0, 'EEE'),
(8, 'GEN7226', 'Emergence of Bangladesh', 3.0, 'PPHS'),
(9, 'ENG7101', 'Basic English', 3.0, 'English'),
(10, 'ENG7102', 'Composition English', 3.0, 'English');


INSERT INTO `instructors` (`instructor_id`, `instructor_name`, `email`, `department`) VALUES
(6, 'Antu Chowdhury', 'antuchowdhury@ewubd.edu', 'CSE'),
(7, 'Sarwar Jahan', 'sarwarjahan@ewubd.edu', 'EEE'),
(8, 'Dr. Anup Kumar Paul', 'danuppaul@ewubd.edu', 'CSE'),
(9, 'Jarin Tasnim Raisa', 'jtraisa@ewubd.edu', 'English'),
(10, 'Tahsan Islam', 'tahsanislam@ewubd.edu', 'PPHS'),
(11, 'Syed Jamiul Alam', 'sjaimul@ewubd.edu', 'EEE'),
(12, 'Zahid Hossain', 'zhossain@ewubd.edu', 'CSE');


INSERT INTO `semesters` (`semester_id`, `semester_name`, `start_date`, `end_date`, `is_active`) VALUES
(1, 'Spring 2025', '2025-01-01', '2025-04-30', 0),
(2, 'Summer 2025', '2025-05-01', '2025-08-31', 0),
(3, 'Fall 2025', '2025-09-01', '2025-12-31', 0),
(4, 'Spring 2026', '2026-01-01', '2026-04-30', 0),
(5, 'Fall 2026', '2026-09-01', '2026-12-31', 1);


INSERT INTO `students` (`student_id`, `user_id`, `student_no`, `department`, `batch_year`) VALUES
(6, 7, '01', 'CSE', 2025),
(7, 8, '02', 'CSE', 2024),
(8, 9, '03', 'CSE', 2024),
(9, 10, '04', 'CSE', 2025),
(10, 11, '05', 'CSE', 2025),
(11, 12, '06', 'CSE', 2024);


INSERT INTO `sections` (`section_id`, `course_id`, `instructor_id`, `semester_id`, `section_no`, `day_time`, `room`, `seat_capacity`, `enrolled`) VALUES
(12, 1, 6, 5, '01', 'Sun/Tue 8.30-10.00 AM', '102', 30, 2),
(13, 3, 8, 5, '01', 'Sun/Thur  10.00-11.30 AM', '224', 30, 4),
(14, 4, 12, 5, '01', 'Mon/Wed 1.30-3.00PM', '425', 30, 0),
(15, 5, 6, 5, '01', 'Tue/Thur 11.40-1.20 PM', 'FUB-301', 30, 2),
(16, 6, 7, 5, '01', 'Sun/Tue 3.00-4.30 PM', '217', 30, 1),
(17, 7, 11, 5, '01', 'Mon/Wed 1.30-3.00PM', '510', 30, 1),
(18, 9, 9, 5, '01', 'Sun/Thur  4.50-6.20 PM', 'FUB-701', 30, 2),
(19, 10, 9, 5, '01', 'Mon/Wed 10.00-11.30 AM', '412', 30, 1),
(20, 8, 10, 5, '01', 'Mon/Wed 8.30-10.00 AM', '334', 30, 3);


INSERT INTO `registrations` (`registration_id`, `student_id`, `section_id`, `registered_at`) VALUES
(11, 10, 13, '2026-12-08 15:35:38'),
(12, 10, 12, '2026-12-08 15:35:42'),
(13, 10, 15, '2026-12-08 15:35:43'),
(14, 10, 18, '2026-12-08 15:35:47'),
(15, 11, 13, '2026-12-08 15:38:41'),
(16, 11, 12, '2026-12-08 15:38:42'),
(17, 11, 20, '2026-12-08 15:38:45'),
(18, 11, 17, '2026-12-08 15:38:50'),
(23, 6, 19, '2026-12-08 18:17:13'),
(24, 6, 16, '2026-12-08 18:17:15'),
(25, 6, 13, '2026-12-08 18:17:19'),
(26, 6, 20, '2026-12-08 18:17:27');


ALTER TABLE students
  ADD CONSTRAINT fk_students_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE sections
  ADD CONSTRAINT fk_sections_course FOREIGN KEY (course_id) REFERENCES courses(course_id) ON UPDATE CASCADE,
  ADD CONSTRAINT fk_sections_instructor FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id) ON UPDATE CASCADE,
  ADD CONSTRAINT fk_sections_semester FOREIGN KEY (semester_id) REFERENCES semesters(semester_id) ON UPDATE CASCADE;

ALTER TABLE registrations
  ADD CONSTRAINT fk_reg_section FOREIGN KEY (section_id) REFERENCES sections(section_id) ON UPDATE CASCADE,
  ADD CONSTRAINT fk_reg_student FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE ON UPDATE CASCADE;


-- Stored procedure and triggers from the supplied database export.
DELIMITER $$
CREATE PROCEDURE `sp_register_student` (IN `p_student_id` INT, IN `p_section_id` INT)   BEGIN
 DECLARE v_section INT DEFAULT NULL;
 DECLARE v_active INT DEFAULT 0;
 SELECT sec.section_id, sem.is_active INTO v_section, v_active
 FROM sections sec JOIN semesters sem ON sem.semester_id=sec.semester_id
 WHERE sec.section_id=p_section_id FOR UPDATE;
 IF v_section IS NULL THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Section does not exist';
 END IF;
 IF v_active <> 1 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Section is not in the active semester';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM students WHERE student_id=p_student_id) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student does not exist';
 END IF;
 IF EXISTS(SELECT 1 FROM registrations WHERE student_id=p_student_id AND section_id=p_section_id) THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Student is already registered in this section';
 END IF;
 INSERT INTO registrations(student_id,section_id) VALUES(p_student_id,p_section_id);
END$$
CREATE TRIGGER `trg_registration_before_insert` BEFORE INSERT ON `registrations` FOR EACH ROW BEGIN
 DECLARE v_capacity INT;
 DECLARE v_enrolled INT;
 DECLARE v_active INT;
 SELECT sec.seat_capacity, sec.enrolled, sem.is_active
 INTO v_capacity, v_enrolled, v_active
 FROM sections sec JOIN semesters sem ON sem.semester_id=sec.semester_id
 WHERE sec.section_id=NEW.section_id FOR UPDATE;
 IF v_active <> 1 THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Registration is allowed only in the active semester';
 END IF;
 IF v_enrolled >= v_capacity THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Section is full; registration rejected';
 END IF;
END
$$
CREATE TRIGGER `trg_registration_after_insert` AFTER INSERT ON `registrations` FOR EACH ROW BEGIN
 UPDATE sections SET enrolled=enrolled+1 WHERE section_id=NEW.section_id;
END
$$
CREATE TRIGGER `trg_registration_after_delete` AFTER DELETE ON `registrations` FOR EACH ROW BEGIN
 UPDATE sections SET enrolled=GREATEST(enrolled-1,0) WHERE section_id=OLD.section_id;
END
$$
DELIMITER ;


-- End of database setup. The supplied records, IDs, and password hashes are retained.
