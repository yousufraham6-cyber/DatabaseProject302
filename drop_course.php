<?php
require_once 'config.php';
require_role('student');
verify_csrf();
$student_id = (int)($_SESSION['student_id'] ?? 0);
$registration_id = filter_input(INPUT_POST, 'registration_id', FILTER_VALIDATE_INT);
if (!$student_id || !$registration_id || $registration_id < 1) {
    flash('Invalid registration.', 'error');
    header('Location: my_courses.php');
    exit;
}
try {
    $conn->begin_transaction();
    $stmt = $conn->prepare('DELETE FROM registrations WHERE registration_id=? AND student_id=?');
    $stmt->bind_param('ii', $registration_id, $student_id);
    $stmt->execute();
    if ($stmt->affected_rows !== 1) throw new Exception('Registration not found.');
    $conn->commit();
    // trg_registration_after_delete automatically decreases the section counter.
    flash('Course dropped successfully.');
} catch (Throwable $e) {
    $conn->rollback();
    flash('The course could not be dropped. Please refresh and try again.', 'error');
}
header('Location: my_courses.php');
exit;
