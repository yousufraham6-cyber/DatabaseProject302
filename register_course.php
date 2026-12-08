<?php
require_once 'config.php';
require_role('student');
verify_csrf();
$student_id = (int)($_SESSION['student_id'] ?? 0);
$section_id = filter_input(INPUT_POST, 'section_id', FILTER_VALIDATE_INT);
if (!$student_id || !$section_id || $section_id < 1) {
    flash('Invalid student or section.', 'error');
    header('Location: offered_courses.php');
    exit;
}
try {
    $conn->begin_transaction();
    $stmt = $conn->prepare('CALL sp_register_student(?, ?)');
    $stmt->bind_param('ii', $student_id, $section_id);
    $stmt->execute();
    $stmt->close();
    while ($conn->more_results() && $conn->next_result()) {
        if ($extra = $conn->store_result()) $extra->free();
    }
    $conn->commit();
    flash('Course added successfully.');
} catch (Throwable $e) {
    $conn->rollback();
    $message = $e instanceof mysqli_sql_exception ? $e->getMessage() : $e->getMessage();
    if (stripos($message, 'already registered') !== false) $message = 'You are already registered in this section.';
    elseif (stripos($message, 'full') !== false) $message = 'Sorry, this section is full.';
    elseif (stripos($message, 'active semester') !== false) $message = 'This section is not available for registration.';
    else $message = 'Registration could not be completed. Please check the section and try again.';
    flash($message, 'error');
}
header('Location: offered_courses.php');
exit;
