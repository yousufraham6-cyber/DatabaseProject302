# EWU Course Advising and Registration Management System (CSE302)

A PHP and MySQL/MariaDB web application for an East West University-style course advising and registration workflow. It provides separate student and administrator interfaces for course offerings, section management, registration, course dropping, and registration reporting.

## Features
- Student and administrator login with role-based access.
- Browse active-semester courses, sections, instructors, schedules, rooms, and available seats.
- Register for and drop sections; view a student's own active-semester schedule.
- Admin management of students, courses, instructors, and sections.
- Admin registration report.
- Relational constraints, foreign keys, unique keys, a stored procedure, and triggers to enforce registration rules and maintain section enrollment counts.
- Prepared statements, password hashing, session ID regeneration, output escaping, CSRF protection, and server-side validation.

## Requirements
- XAMPP with Apache and PHP 8.0+ (the `mysqli` extension and `mysqlnd` enabled).
- MariaDB 10.11+ (the supplied SQL export was generated with MariaDB 10.11), or MySQL 8.0+.
- A modern web browser.

## Quick setup
1. Extract the ZIP into `C:\xampp\htdocs\CSE302_PROJECT`.
2. Start **Apache** and **MySQL** in XAMPP Control Panel.
3. Open `http://localhost/phpmyadmin`.
4. Select **Import**, choose `database.sql` from this project folder, and click **Import**. The script creates/selects `advising_management_db`, recreates its project tables, and loads the supplied records, constraints, procedure, and triggers.
5. Open `config.php`. The default settings are host `localhost`, user `root`, blank password, and database `advising_management_db`. Change them if your local MySQL/MariaDB credentials differ.
6. Visit `http://localhost/CSE302_PROJECT/`.

For the detailed setup steps and troubleshooting, read `SETUP_INSTRUCTIONS.md`.

## Database files
- `database.sql` — complete database setup using the newly supplied `advising_management_db.sql` data and schema.
- `validation_queries.sql` — eight example validation/report queries (joins, aggregation, subqueries, CTE, window function, and enrollment-counter check).
- `ER_DIAGRAM.md` — ER diagram source and relationship explanations.

## Project description and documentation
- `PROJECT_DESCRIPTION.md` — concise project purpose, objectives, users, scope, and main modules.
- `PROJECT_DOCUMENTATION.md` — technical report draft, relational schema, functional dependencies, normalization, business rules, security, and test plan.
- `SETUP_INSTRUCTIONS.md` — installation and run instructions.

## Account and password note
The replacement SQL retains the account records and password hashes from the database export exactly. The export does **not** include the original plaintext passwords, so this package does not claim that a particular demo password will work. Use credentials already known for those accounts, or reset/create an account through a trusted local database administration process before testing the login. Do not publish real student information or password hashes in a public repository.

## Important notes
- `database.sql` drops and recreates the project's tables when imported. Back up any existing database data first.
- The SQL export contains sample/student records. Treat them as private and replace or anonymize them before public sharing.
- The test plan describes expected behavior; execute the tests yourself and attach actual screenshots/results before submission.
- Complete the official course report template, team details/contribution percentages, presentation slides, instructor approval, and GitHub repository URL as required by your course.
