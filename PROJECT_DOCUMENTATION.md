# Project Technical Documentation
## EWU Course Advising and Registration Management System

### 1. Problem description and analysis
The system supports a university course-advising workflow. Students need to inspect courses offered in a semester, compare sections, instructors, meeting times, rooms, and available seats, register for a section, and drop a registration. Administrators maintain the student directory, course catalog, instructor records, semesters, and sections, and review registrations.

The main stakeholders are students and administrators. Students need accurate availability and access only to their own registration actions. Administrators need catalog-management privileges and a consolidated view of registrations. The database must prevent duplicate registration, registration into inactive/full sections, invalid references, and seat-counter inconsistency.

### 2. Tools and justification
| Tool | Use | Justification |
|---|---|---|
| MariaDB 10.11+ or MariaDB 10.11+ or MariaDB 10.11+ or MariaDB 10.11+ or MySQL 8.0+ | Relational DBMS | Supports constraints, transactions, triggers, procedures, CTEs and window functions. |
| PHP 8 with mysqli | Server-side application | Integrates with MySQL and supports prepared statements and password hashing. |
| HTML/CSS/JavaScript | GUI | Provides browser-based role-specific pages and form validation. |
| XAMPP | Local development | Bundles Apache, PHP and MySQL for a simple local setup. |
| Mermaid | ER diagram | Diagram source is text-based and can be version-controlled with the project. |
| GitHub | Version control and sharing | Stores source, SQL scripts, documentation and setup instructions. |

### 3. ER/EER design and alternatives
See `ER_DIAGRAM.md`. Seven entities are implemented: users, students, instructors, courses, semesters, sections and registrations. The M:N relationship between students and sections is resolved by registrations, which includes the relationship attribute `registered_at`.

Alternative considered: storing course registrations as columns inside a student row was rejected because it would create repeating groups and violate 1NF. A separate `registrations` relation supports multiple registrations per student and referential integrity. A separate student subtype table is used instead of putting student number and batch data into `users`, because those attributes apply only to student accounts. The `role` discriminator is sufficient for the admin role, which has no extra profile attributes.

### 4. Business rules and enforcement
| ID | Business rule | Source | Enforcement |
|---|---|---|---|
| BR1 | A user email must be unique. | Stated | UNIQUE constraint on users.email |
| BR2 | A student number must be unique and each student profile belongs to one user. | Stated | UNIQUE constraints and FK/NOT NULL on students |
| BR3 | A student may register only once in the same section. | Stated | UNIQUE(student_id, section_id), procedure check |
| BR4 | Registration is allowed only for an active-semester section. | Self-identified | Stored procedure and BEFORE INSERT trigger |
| BR5 | A section cannot exceed its seat capacity. | Self-identified | Stored procedure and BEFORE INSERT trigger check the current capacity before inserting |
| BR6 | The enrolled counter must match the number of registration rows. | Self-identified | AFTER INSERT and AFTER DELETE triggers |
| BR7 | Course credits must be greater than zero and no more than six. | Stated | PHP server-side validation in `manage_courses.php` |
| BR8 | A section must reference an existing course, instructor and semester. | Stated | Foreign keys and NOT NULL |

### 5. Relational schema, functional dependencies and normalization
Notation: `PK` = primary key, `FK` = foreign key, `UK` = unique key.

- USERS(user_id PK, full_name, email UK, password_hash, role, created_at)
- STUDENTS(student_id PK, user_id FK/UK, student_no UK, department, batch_year)
- INSTRUCTORS(instructor_id PK, instructor_name, email UK, department)
- COURSES(course_id PK, course_code UK, course_title, credit, department)
- SEMESTERS(semester_id PK, semester_name UK, start_date, end_date, is_active)
- SECTIONS(section_id PK, course_id FK, instructor_id FK, semester_id FK, section_no, day_time, room, seat_capacity, enrolled; UK(course_id, semester_id, section_no))
- REGISTRATIONS(registration_id PK, student_id FK, section_id FK, registered_at; UK(student_id, section_id))

Candidate keys by relation:
- USERS: `{user_id}`, `{email}`.
- STUDENTS: `{student_id}`, `{user_id}`, `{student_no}`.
- INSTRUCTORS: `{instructor_id}`, `{email}`.
- COURSES: `{course_id}`, `{course_code}`.
- SEMESTERS: `{semester_id}`, `{semester_name}`.
- SECTIONS: `{section_id}`, `{course_id, semester_id, section_no}`.
- REGISTRATIONS: `{registration_id}`, `{student_id, section_id}`.

Principal functional dependencies:
- user_id → full_name, email, password_hash, role, created_at; email → user_id, full_name, password_hash, role, created_at.
- student_id → user_id, student_no, department, batch_year; user_id → student_id, student_no, department, batch_year; student_no → student_id, user_id, department, batch_year.
- instructor_id → instructor_name, email, department; email → instructor_id, instructor_name, department.
- course_id → course_code, course_title, credit, department; course_code → course_id, course_title, credit, department.
- semester_id → semester_name, start_date, end_date, is_active; semester_name → semester_id, start_date, end_date, is_active.
- section_id → course_id, instructor_id, semester_id, section_no, day_time, room, seat_capacity, enrolled; (course_id, semester_id, section_no) → section_id and the remaining section attributes.
- registration_id → student_id, section_id, registered_at; (student_id, section_id) → registration_id, registered_at.

Normalization explanation:
1. **1NF:** All attributes are atomic; repeating registrations are represented as separate rows in REGISTRATIONS.
2. **2NF:** Every non-key attribute depends on a whole candidate key. In REGISTRATIONS, registered_at depends on the student-section pair, not only one part. Other relations use single-column primary keys, with their unique alternate keys also determining the row.
3. **3NF:** Descriptive attributes are kept in their own entity relations. For example, instructor names are stored in INSTRUCTORS, not repeated in SECTIONS; course titles are stored in COURSES; user credentials are stored in USERS. Non-key attributes do not depend transitively on another non-key attribute in their relation.

`sections.enrolled` is a deliberate denormalized counter to display available seats efficiently. Triggers maintain it after registration insertion/deletion. Query Q8 in `validation_queries.sql` checks it against the actual registration count.

### 6. Implementation and automation
The complete database build and supplied data are in `database.sql`. The script creates seven tables, primary/unique/foreign-key constraints, three triggers, one stored procedure, and the records from the supplied `advising_management_db.sql` export. The `sp_register_student` procedure checks section/student existence, active semester, and duplicate registration before inserting. The BEFORE INSERT trigger rejects inactive/full sections. AFTER INSERT and AFTER DELETE triggers maintain the enrolled counter.

### 7. Validation queries
Run `validation_queries.sql` after importing the database. Q1 demonstrates multi-table joins; Q2 and Q3 demonstrate aggregation; Q4 and Q7 use subqueries; Q5 uses a CTE; Q6 uses a window function; Q8 validates the denormalized enrolled counter. Include screenshots/results from your own MySQL run in the final report.

### 8. GUI, CRUD and roles
- **Student:** login, view active-semester offered sections, register, view own registered courses, and drop own registrations.
- **Admin:** login, create/read/update/delete students, courses, instructors and sections; review all registrations.
- The server checks roles on protected pages. Student operations use the authenticated student's session ID, not a user-supplied student ID.

### 9. Security
Passwords are stored using PHP `password_hash()` and verified with `password_verify()`. Login regenerates the session ID. Database input is passed through mysqli prepared statements. Output is escaped using `htmlspecialchars`. Mutating forms use CSRF tokens verified with `hash_equals`. Role checks restrict admin and student pages. Server-side validation complements HTML validation. Never deploy with the demo passwords or default database credentials.

### 10. Test plan
| Test | Action | Expected result | Evidence to capture |
|---|---|---|---|
| T1 | Login with valid admin credentials | Admin dashboard appears | Screenshot |
| T2 | Login with valid student credentials | Student dashboard appears | Screenshot |
| T3 | Open admin page as student | HTTP 403 / Access denied | Screenshot |
| T4 | Register in an available active section | Registration saved and seats decrease by one | Before/after query and GUI |
| T5 | Register same student in same section again | Rejected as duplicate | Error message and database row count |
| T6 | Register in a full section | Trigger rejects insert | SQL error evidence |
| T7 | Delete a registration | Enrolled counter decreases automatically | Before/after Q8 |
| T8 | Submit invalid course credit or duplicate email | PHP validation rejects invalid credit; UNIQUE rejects duplicate email | SQL error evidence |
| T9 | Submit altered form without valid CSRF token | Request rejected | HTTP 400 evidence |
| T10 | Enter SQL injection text in login email | Treated as data; login fails | Screenshot / server log |

**Important:** These are test procedures, not fabricated test results. Execute them on your own MySQL/PHP environment and fill in Pass/Fail, date, tester and screenshot references in the report.

### 11. Conflicts and integration issues
| Conflict | Resolution |
|---|---|
| Fast seat lookup versus normalized registration data | Keep `sections.enrolled` as a controlled counter; triggers synchronize it. |
| Concurrent registration requests versus seat capacity | Lock the target section in the stored procedure and reject over-capacity inserts in the trigger. |
| Admin maintenance versus student data privacy | Separate roles and enforce authorization on each protected page. |
| User convenience versus SQL injection risk | Use prepared statements and server-side validation. |

### 12. Limitations and future improvements
The current project is an academic prototype. It does not yet implement timetable clash detection, prerequisite checking, advisor approval, waitlists, tuition payment, email notifications, or a password-reset workflow. These can be added after instructor approval and requirements analysis. The sample semester dates and demo identities are illustrative and should be replaced with approved project data.

### 13. Team contribution statement
Complete this table with the actual team members and honest contribution percentages. The total must equal 100%.

| Member name and ID | Role / contribution | Percentage |
|---|---|---:|
| Member 1 | Database design and SQL implementation | ___% |
| Member 2 | PHP GUI and authentication | ___% |
| Member 3 | Testing, documentation and presentation | ___% |
| Member 4 (if applicable) | Integration and validation | ___% |
| **Total** | | **100%** |

### 14. Submission checklist
- [ ] Obtain instructor approval for the topic before development/submission.
- [ ] Render and verify the ER/EER diagram; include it in the report.
- [ ] Run `database.sql` from start to finish on an empty database.
- [ ] Run all queries in `validation_queries.sql` and capture results.
- [ ] Execute at least five tests; include actual pass/fail evidence.
- [ ] Add GUI screenshots for both roles.
- [ ] Complete team names, IDs and contribution percentages.
- [ ] Create a public GitHub repository containing all source, SQL, README, project description and setup instructions.
- [ ] Put the real GitHub URL on the report cover page.
- [ ] Transfer this content into the official CSE302 report template and ensure the final report is at least 10 pages.
- [ ] Prepare presentation slides and ensure every member can explain the design and code.

### References
- CSE302 Database Systems, Final Project Description, East West University, Sections 1–9 (provided by the course).
- MySQL 8.0 Reference Manual: CREATE TABLE, CHECK Constraints, CREATE TRIGGER, CREATE PROCEDURE, Transactions, CTEs and Window Functions.
- PHP Manual: mysqli prepared statements, password_hash(), password_verify(), sessions and filter_input().
