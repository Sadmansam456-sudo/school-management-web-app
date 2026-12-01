<?php
require_once __DIR__ . '/config.php';
require_role('teacher', 'admin');
$pdo = db();
$classes = accessible_classes();
$classIds = array_map(static fn(array $class): int => (int)$class['Class_ID'], $classes);
$today = date('Y-m-d');
$rawClass = $_POST['class_id'] ?? $_GET['class_id'] ?? ($classIds[0] ?? null);
$selectedClass = filter_var(is_string($rawClass) || is_int($rawClass) ? $rawClass : null, FILTER_VALIDATE_INT);
$rawDate = $_POST['attendance_date'] ?? $_GET['date'] ?? $today;
$date = is_string($rawDate) ? $rawDate : '';
$error = '';

function valid_attendance_date(string $value): bool {
    $parsed = DateTime::createFromFormat('!Y-m-d', $value);
    return $parsed !== false && $parsed->format('Y-m-d') === $value;
}

if (!valid_attendance_date($date)) {
    $error = 'Choose a valid attendance date.';
    if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
        $date = $today;
    }
}
if ($selectedClass && !in_array((int)$selectedClass, $classIds, true)) {
    http_response_code(403);
    exit('You do not have access to that class.');
}

if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_POST['action'] ?? '') === 'save') {
    verify_csrf();
    $statuses = $_POST['status'] ?? [];
    if (!is_array($statuses)) {
        $statuses = [];
    }
    if (!$selectedClass || !valid_attendance_date($date)) {
        $error = 'Choose a class and a valid date.';
    } else {
        $rosterStmt = $pdo->prepare("SELECT Student_ID FROM Student WHERE Class_ID = ? AND Status = 'Active' ORDER BY Student_ID");
        $rosterStmt->execute([(int)$selectedClass]);
        $rosterIds = array_map('intval', $rosterStmt->fetchAll(PDO::FETCH_COLUMN));
        $submittedIds = array_map('intval', array_keys($statuses));
        sort($rosterIds);
        sort($submittedIds);
        $validStatuses = ['Present', 'Absent', 'Late', 'Leave'];
        $validSubmission = $rosterIds === $submittedIds;
        foreach ($statuses as $status) {
            if (!in_array($status, $validStatuses, true)) {
                $validSubmission = false;
                break;
            }
        }
        if (!$validSubmission || !$rosterIds) {
            $error = 'Attendance was not saved. Refresh the roster and submit a status for every active student.';
        } else {
            $pdo->beginTransaction();
            try {
                $saveStmt = $pdo->prepare(
                    'INSERT INTO Attendance_Record (Student_ID, Class_ID, Attendance_Date, Attendance_Status)
                     VALUES (?, ?, ?, ?)
                     ON DUPLICATE KEY UPDATE Class_ID = VALUES(Class_ID), Attendance_Status = VALUES(Attendance_Status)'
                );
                foreach ($statuses as $studentId => $status) {
                    $saveStmt->execute([(int)$studentId, (int)$selectedClass, $date, $status]);
                }
                $pdo->commit();
                flash('Attendance saved for ' . count($rosterIds) . ' students.');
                header('Location: teacher_attendance.php?class_id=' . (int)$selectedClass . '&date=' . rawurlencode($date));
                exit;
            } catch (Throwable $ex) {
                $pdo->rollBack();
                throw $ex;
            }
        }
    }
}

$students = [];
if ($selectedClass) {
    $stmt = $pdo->prepare(
        "SELECT s.Student_ID, s.Full_Name, ar.Attendance_Status
         FROM Student s
         LEFT JOIN Attendance_Record ar
           ON ar.Student_ID = s.Student_ID AND ar.Attendance_Date = ?
         WHERE s.Class_ID = ? AND s.Status = 'Active'
         ORDER BY s.Student_ID"
    );
    $stmt->execute([$date, (int)$selectedClass]);
    $students = $stmt->fetchAll();
}
$classLabels = [];
foreach ($classes as $class) {
    $classLabels[(int)$class['Class_ID']] = $class['Class_Name'] . ' · ' . $class['Section'] . ' (' . $class['Academic_Year'] . ')';
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Take attendance</title><link rel="stylesheet" href="style.css"><link rel="stylesheet" href="role-styles.css"></head>
<body><header class="topbar"><a class="brand" href="index.php">SMS<span>.</span></a><div class="user">Signed in as <strong><?=e($_SESSION['username'] ?? '')?></strong> · <a href="teacher_attendance_history.php">Attendance history</a> · <?php if(($_SESSION['role'] ?? '') === 'admin'): ?><a href="students.php">Students</a> · <?php endif; ?><a href="logout.php">Log out</a></div></header>
<main class="container"><div class="heading"><div><p class="eyebrow">TEACHER WORKSPACE</p><h1>Take attendance</h1><p class="muted">Mark each active student for a class and date.</p></div><div class="count"><?=count($students)?> <small>students in roster</small></div></div>
<?php show_flash(); ?><?php if($error): ?><div class="alert error"><?=e($error)?></div><?php endif; ?>
<?php if(!$classes): ?><section class="panel"><h2>No classes assigned</h2><p class="muted">Ask an administrator to assign a class to your teacher profile.</p></section>
<?php else: ?>
<section class="panel"><form method="get" class="search"><div><label>Class</label><select name="class_id" required><?php foreach($classes as $class): ?><option value="<?=(int)$class['Class_ID']?>" <?=(int)$selectedClass===(int)$class['Class_ID']?'selected':''?>><?=e($classLabels[(int)$class['Class_ID']])?></option><?php endforeach; ?></select></div><div><label>Attendance date</label><input type="date" name="date" required value="<?=e($date)?>"></div><button class="btn secondary">Load roster</button></form></section>
<section class="panel"><div class="table-head"><h2><?=e($classLabels[(int)$selectedClass] ?? '')?> · <?=e($date)?></h2><a href="teacher_attendance_history.php?class_id=<?=(int)$selectedClass?>">Review history</a></div>
<form method="post"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>"><input type="hidden" name="action" value="save"><input type="hidden" name="class_id" value="<?=(int)$selectedClass?>"><input type="hidden" name="attendance_date" value="<?=e($date)?>">
<div class="table-wrap"><table><thead><tr><th>Student ID</th><th>Student name</th><th>Attendance</th></tr></thead><tbody>
<?php foreach($students as $student): ?><tr><td><?=e((string)$student['Student_ID'])?></td><td><strong><?=e($student['Full_Name'])?></strong></td><td><select name="status[<?=(int)$student['Student_ID']?>]" required><?php foreach(['Present','Absent','Late','Leave'] as $status): ?><option value="<?=e($status)?>" <?=(($student['Attendance_Status'] ?? 'Present')===$status)?'selected':''?>><?=e($status)?></option><?php endforeach; ?></select></td></tr><?php endforeach; ?>
<?php if(!$students): ?><tr><td colspan="3" class="empty">No active students are assigned to this class.</td></tr><?php endif; ?>
</tbody></table></div><?php if($students): ?><button class="btn" style="margin-top:16px">Save attendance</button><?php endif; ?></form></section>
<?php endif; ?></main></body></html>
