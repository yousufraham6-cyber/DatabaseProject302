# Project Description

## Project title
**EWU Course Advising and Registration Management System**

## Overview
The EWU Course Advising and Registration Management System is a web-based academic project that models a university course-offering and registration process. It allows students to view courses offered in the active semester, inspect section details and seat availability, register for available sections, view their registered courses, and drop a registration. Administrators maintain the academic records and review registration information.

## Problem statement
Manual or disconnected course-advising workflows can make it difficult to keep course offerings, instructor assignments, section capacity, and student registrations consistent. The system centralizes these records in a relational database and provides a browser-based interface for the main student and administrator tasks.

## Objectives
- Maintain student, course, instructor, semester, section, and registration records.
- Allow students to browse active-semester offerings and manage their own registrations.
- Allow administrators to maintain academic records and inspect registrations.
- Prevent duplicate registrations and registrations in inactive or full sections.
- Keep section enrollment counts synchronized with registration records.
- Demonstrate relational database concepts through keys, constraints, relationships, SQL queries, a stored procedure, and triggers.

## Users
- **Student:** views offered sections, registers for a section, views their schedule, and drops their own registration.
- **Administrator:** manages student, course, instructor, and section records and views registration reports.

## Main modules
1. Authentication and role-based access.
2. Student dashboard and active-semester course browsing.
3. Course registration and course dropping.
4. Student schedule display.
5. Administrator dashboard and academic-record management.
6. Registration reporting and SQL validation.

## Technology stack
- PHP 8 with `mysqli` for server-side application logic.
- MySQL 8.0+ or MariaDB 10.11+ for relational data storage.
- HTML, CSS, and JavaScript for the browser interface.
- XAMPP for local development and testing.

## Database scope
The database contains seven main tables: `users`, `students`, `instructors`, `courses`, `semesters`, `sections`, and `registrations`. The `registrations` table resolves the many-to-many relationship between students and sections. Primary keys, unique constraints, and foreign keys enforce identity and referential integrity. A stored procedure and triggers support registration rules and enrollment-counter maintenance.

## Project limitations
This academic prototype does not currently implement timetable clash detection, prerequisite checking, advisor approval, waitlists, tuition payment, email notifications, or password reset through the web interface.
