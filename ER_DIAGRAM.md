# ER/EER Model — EWU Advising Management System

The following Mermaid ER diagram can be rendered in GitHub or Mermaid Live Editor. It represents the implemented relational schema.

```mermaid
erDiagram
    USERS ||--o| STUDENTS : "has student profile"
    STUDENTS ||--o{ REGISTRATIONS : makes
    SECTIONS ||--o{ REGISTRATIONS : receives
    COURSES ||--o{ SECTIONS : offered_as
    INSTRUCTORS ||--o{ SECTIONS : teaches
    SEMESTERS ||--o{ SECTIONS : contains

    USERS {
      int user_id PK
      varchar full_name
      varchar email UK
      varchar password_hash
      enum role
    }
    STUDENTS {
      int student_id PK
      int user_id FK,UK
      varchar student_no UK
      varchar department
      smallint batch_year
    }
    INSTRUCTORS {
      int instructor_id PK
      varchar instructor_name
      varchar email UK
      varchar department
    }
    COURSES {
      int course_id PK
      varchar course_code UK
      varchar course_title
      decimal credit
      varchar department
    }
    SEMESTERS {
      int semester_id PK
      varchar semester_name UK
      date start_date
      date end_date
      boolean is_active
    }
    SECTIONS {
      int section_id PK
      int course_id FK
      int instructor_id FK
      int semester_id FK
      varchar section_no
      varchar day_time
      varchar room
      smallint seat_capacity
      smallint enrolled
    }
    REGISTRATIONS {
      int registration_id PK
      int student_id FK
      int section_id FK
      timestamp registered_at
    }
```

## Relationship and participation notes
- One user may have zero or one student profile; each student profile belongs to exactly one user. Admin users do not have student profiles.
- One student can make many registrations; each registration belongs to exactly one student.
- One section can receive many registrations; each registration refers to exactly one section.
- `STUDENTS` and `SECTIONS` therefore have an M:N relationship resolved by associative entity `REGISTRATIONS`. `registered_at` is an attribute of that relationship.
- One course, instructor, and semester can each be associated with many sections; each section refers to exactly one of each.
- All child-side foreign keys are mandatory. The optional user-to-student participation supports admin accounts.

## EER feature applicability
- **Associative entity / M:N:** `REGISTRATIONS` resolves student-to-section enrollment and stores `registered_at`.
- **Weak entity:** No weak entity is required. Every entity has an independent primary key; registrations also have a surrogate primary key plus a unique student-section pair.
- **Recursive relationship:** Not applicable because the advising workflow has no natural parent-child relationship within the same entity type.
- **Specialization/generalization:** Roles are represented by the `users.role` discriminator (`admin` or `student`). A student profile is separated into `students`; a separate admin subtype table is unnecessary because the administrator has no additional domain attributes. This is a considered simplification, not an omission.
