<?php
require_once __DIR__ . '/config.php';
require_login();
if (($_SESSION['role'] ?? '') === 'teacher') {
    header('Location: teacher_attendance.php'); exit;
}
if (($_SESSION['role'] ?? '') === 'student') {
    header('Location: student_portal.php'); exit;
}
if (($_SESSION['role'] ?? '') === 'admin') {
    header('Location: students.php'); exit;
}
http_response_code(403);
exit('This account does not have an active role.');
