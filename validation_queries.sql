-- CSE302 validation/report queries. Run after database.sql.
USE advising_management_db;

-- Q1. JOIN: show students and the courses/sections they registered for.
SELECT st.student_no, u.full_name, c.course_code, c.course_title, sec.section_no
FROM registrations r
JOIN students st ON st.student_id=r.student_id
JOIN users u ON u.user_id=st.user_id
JOIN sections sec ON sec.section_id=r.section_id
JOIN courses c ON c.course_id=sec.course_id
ORDER BY st.student_no, c.course_code;

-- Q2. JOIN + aggregation: registration count and remaining seats by section.
SELECT c.course_code, sec.section_no, sec.seat_capacity, COUNT(r.registration_id) registered,
       sec.seat_capacity-COUNT(r.registration_id) seats_remaining
FROM sections sec JOIN courses c ON c.course_id=sec.course_id
LEFT JOIN registrations r ON r.section_id=sec.section_id
GROUP BY sec.section_id,c.course_code,sec.section_no,sec.seat_capacity
ORDER BY c.course_code,sec.section_no;

-- Q3. Aggregation: average and total course credits by department.
SELECT department, COUNT(*) course_count, ROUND(AVG(credit),2) average_credit, SUM(credit) total_credit
FROM courses GROUP BY department;

-- Q4. Subquery: courses whose credit value is above the overall average.
SELECT course_code, course_title, credit
FROM courses
WHERE credit > (SELECT AVG(credit) FROM courses)
ORDER BY credit DESC;

-- Q5. CTE: students with at least two registrations in the active semester.
WITH active_student_load AS (
 SELECT r.student_id, COUNT(*) AS registered_sections
 FROM registrations r JOIN sections sec ON sec.section_id=r.section_id
 JOIN semesters sem ON sem.semester_id=sec.semester_id
 WHERE sem.is_active=1
 GROUP BY r.student_id
)
SELECT st.student_no, u.full_name, asl.registered_sections
FROM active_student_load asl JOIN students st ON st.student_id=asl.student_id
JOIN users u ON u.user_id=st.user_id
WHERE asl.registered_sections >= 2
ORDER BY asl.registered_sections DESC, st.student_no;

-- Q6. Window function: rank students by active-semester registration count.
WITH active_load AS (
 SELECT st.student_id, st.student_no, u.full_name,
        SUM(CASE WHEN sem.is_active=1 THEN 1 ELSE 0 END) AS registered_sections
 FROM students st JOIN users u ON u.user_id=st.user_id
 LEFT JOIN registrations r ON r.student_id=st.student_id
 LEFT JOIN sections sec ON sec.section_id=r.section_id
 LEFT JOIN semesters sem ON sem.semester_id=sec.semester_id
 GROUP BY st.student_id,st.student_no,u.full_name
)
SELECT student_no, full_name, registered_sections,
       DENSE_RANK() OVER(ORDER BY registered_sections DESC) AS registration_rank
FROM active_load
ORDER BY registration_rank,student_no;

-- Q7. Subquery + JOIN: instructors assigned to more than one section.
SELECT i.instructor_name, i.department
FROM instructors i
WHERE i.instructor_id IN (
 SELECT instructor_id FROM sections GROUP BY instructor_id HAVING COUNT(*) > 1
);

-- Q8. Operational validation: section counter must equal actual registrations.
SELECT sec.section_id,c.course_code,sec.section_no,sec.enrolled,
       COUNT(r.registration_id) AS actual_registrations,
       CASE WHEN sec.enrolled=COUNT(r.registration_id) THEN 'OK' ELSE 'MISMATCH' END AS counter_status
FROM sections sec JOIN courses c ON c.course_id=sec.course_id
LEFT JOIN registrations r ON r.section_id=sec.section_id
GROUP BY sec.section_id,c.course_code,sec.section_no,sec.enrolled
ORDER BY sec.section_id;
