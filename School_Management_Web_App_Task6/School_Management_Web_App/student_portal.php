<?php
require_once __DIR__ . '/config.php';
require_role('student');
if (empty($_SESSION['student_id'])) {
    http_response_code(403);
    exit('This student account is not linked to a student record.');
}
$pdo = db();
$stmt = $pdo->prepare(
    'SELECT s.Student_ID, s.Full_Name, s.DOB, s.Gender, s.Address, s.Admission_Date, s.Status,
            c.Class_Name, c.Section, c.Academic_Year
     FROM Student s
     LEFT JOIN `Class` c ON c.Class_ID = s.Class_ID
     WHERE s.Student_ID = ?'
);
$stmt->execute([(int)$_SESSION['student_id']]);
$student = $stmt->fetch();
if (!$student) {
    http_response_code(404);
    exit('The linked student record could not be found.');
}
$stmt = $pdo->prepare(
    'SELECT Attendance_Date, Attendance_Status
     FROM Attendance_Record WHERE Student_ID = ?
     ORDER BY Attendance_Date DESC LIMIT 20'
);
$stmt->execute([(int)$student['Student_ID']]);
$attendance = $stmt->fetchAll();
$stmt = $pdo->prepare(
    'SELECT e.Exam_Name, e.Exam_Date, e.Academic_Term, sub.Subject_Name,
            r.Marks_Obtained, r.Grade, r.GPA, r.Remarks
     FROM Result r
     JOIN Examination e ON e.Exam_ID = r.Exam_ID
     JOIN Subject sub ON sub.Subject_ID = r.Subject_ID
     WHERE r.Student_ID = ?
     ORDER BY e.Exam_Date DESC'
);
$stmt->execute([(int)$student['Student_ID']]);
$results = $stmt->fetchAll();
$stmt = $pdo->prepare(
    'SELECT Fee_Type, Amount, Payment_Date, Payment_Status
     FROM Fee_Payment WHERE Student_ID = ?
     ORDER BY Payment_Date DESC'
);
$stmt->execute([(int)$student['Student_ID']]);
$fees = $stmt->fetchAll();
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>My school profile</title><link rel="stylesheet" href="style.css"><link rel="stylesheet" href="role-styles.css"></head>
<body><header class="topbar"><a class="brand" href="index.php">SMS<span>.</span></a><div class="user">Signed in as <strong><?=e($_SESSION['username'] ?? '')?></strong> · <a href="logout.php">Log out</a></div></header>
<main class="container"><div class="heading"><div><p class="eyebrow">STUDENT PORTAL</p><h1>My school profile</h1><p class="muted">Your profile, attendance, results and fee records.</p></div><div class="count"><?=e((string)$student['Student_ID'])?><small>student ID</small></div></div>
<section class="panel"><div class="table-head"><h2><?=e($student['Full_Name'])?></h2><span class="status"><?=e($student['Status'])?></span></div><div class="profile-grid">
<div><label>Class</label><p><?=e($student['Class_Name'] ? $student['Class_Name'] . ' · ' . $student['Section'] . ' (' . $student['Academic_Year'] . ')' : 'Not assigned')?></p></div>
<div><label>Date of birth</label><p><?=e($student['DOB'])?></p></div><div><label>Gender</label><p><?=e($student['Gender'])?></p></div>
<div><label>Admission date</label><p><?=e($student['Admission_Date'])?></p></div><div class="wide"><label>Address</label><p><?=e($student['Address'])?></p></div></div></section>
<section class="panel"><h2>Recent attendance</h2><div class="table-wrap"><table><thead><tr><th>Date</th><th>Status</th></tr></thead><tbody><?php foreach($attendance as $row): ?><tr><td><?=e($row['Attendance_Date'])?></td><td><?=e($row['Attendance_Status'])?></td></tr><?php endforeach; ?><?php if(!$attendance): ?><tr><td colspan="2" class="empty">No attendance records yet.</td></tr><?php endif; ?></tbody></table></div></section>
<section class="panel"><h2>Exam results</h2><div class="table-wrap"><table><thead><tr><th>Exam</th><th>Term</th><th>Subject</th><th>Marks</th><th>Grade</th><th>GPA</th><th>Remarks</th></tr></thead><tbody><?php foreach($results as $row): ?><tr><td><?=e($row['Exam_Name'])?><small><?=e($row['Exam_Date'])?></small></td><td><?=e($row['Academic_Term'])?></td><td><?=e($row['Subject_Name'])?></td><td><?=e((string)$row['Marks_Obtained'])?></td><td><?=e($row['Grade'])?></td><td><?=e((string)$row['GPA'])?></td><td><?=e($row['Remarks'])?></td></tr><?php endforeach; ?><?php if(!$results): ?><tr><td colspan="7" class="empty">No results have been published.</td></tr><?php endif; ?></tbody></table></div></section>
<section class="panel"><h2>Fee records</h2><div class="table-wrap"><table><thead><tr><th>Fee type</th><th>Amount</th><th>Date</th><th>Status</th></tr></thead><tbody><?php foreach($fees as $row): ?><tr><td><?=e($row['Fee_Type'])?></td><td><?=e((string)$row['Amount'])?></td><td><?=e($row['Payment_Date'])?></td><td><?=e($row['Payment_Status'])?></td></tr><?php endforeach; ?><?php if(!$fees): ?><tr><td colspan="4" class="empty">No fee records found.</td></tr><?php endif; ?></tbody></table></div></section>
</main></body></html>
