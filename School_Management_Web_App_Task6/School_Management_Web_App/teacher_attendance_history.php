<?php
require_once __DIR__ . '/config.php';
require_role('teacher', 'admin');
$pdo = db();
$classes = accessible_classes();
$classIds = array_map(static fn(array $class): int => (int)$class['Class_ID'], $classes);
$rawClass = $_GET['class_id'] ?? null;
$selectedClass = filter_var(is_string($rawClass) || is_int($rawClass) ? $rawClass : null, FILTER_VALIDATE_INT);
$rawFrom = $_GET['from'] ?? '';
$rawTo = $_GET['to'] ?? '';
$from = is_string($rawFrom) ? $rawFrom : '';
$to = is_string($rawTo) ? $rawTo : '';
$rawDetailDate = $_GET['detail_date'] ?? '';
$detailDate = is_string($rawDetailDate) ? $rawDetailDate : '';
$error = '';

function valid_history_date(string $value): bool {
    if ($value === '') return true;
    $parsed = DateTime::createFromFormat('!Y-m-d', $value);
    return $parsed !== false && $parsed->format('Y-m-d') === $value;
}

if ($selectedClass && !in_array((int)$selectedClass, $classIds, true)) {
    http_response_code(403);
    exit('You do not have access to that class.');
}
if (!valid_history_date($from) || !valid_history_date($to) || ($from !== '' && $to !== '' && $from > $to)) {
    $error = 'Choose a valid date range.';
    $from = '';
    $to = '';
}

$summary = [];
$details = [];
if ($classes) {
    $visibleIds = $selectedClass ? [(int)$selectedClass] : $classIds;
    if ($visibleIds) {
        $placeholders = implode(',', array_fill(0, count($visibleIds), '?'));
        $where = "ar.Class_ID IN ($placeholders)";
        $params = $visibleIds;
        if ($from !== '') {
            $where .= ' AND ar.Attendance_Date >= ?';
            $params[] = $from;
        }
        if ($to !== '') {
            $where .= ' AND ar.Attendance_Date <= ?';
            $params[] = $to;
        }
        $stmt = $pdo->prepare(
            "SELECT ar.Class_ID, c.Class_Name, c.Section, ar.Attendance_Date,
                    COUNT(*) AS students_marked,
                    SUM(ar.Attendance_Status = 'Present') AS present_count,
                    SUM(ar.Attendance_Status = 'Absent') AS absent_count,
                    SUM(ar.Attendance_Status = 'Late') AS late_count,
                    SUM(ar.Attendance_Status = 'Leave') AS leave_count
             FROM Attendance_Record ar
             JOIN `Class` c ON c.Class_ID = ar.Class_ID
             WHERE $where
             GROUP BY ar.Class_ID, c.Class_Name, c.Section, ar.Attendance_Date
             ORDER BY ar.Attendance_Date DESC, c.Class_Name, c.Section"
        );
        $stmt->execute($params);
        $summary = $stmt->fetchAll();

        if ($detailDate !== '' && valid_history_date($detailDate)) {
            $rawDetailClass = $_GET['detail_class'] ?? null;
            $detailClass = filter_var(is_string($rawDetailClass) || is_int($rawDetailClass) ? $rawDetailClass : null, FILTER_VALIDATE_INT);
            if ($detailClass && in_array((int)$detailClass, $visibleIds, true)) {
                $stmt = $pdo->prepare(
                    'SELECT s.Student_ID, s.Full_Name, ar.Attendance_Status
                     FROM Attendance_Record ar
                     JOIN Student s ON s.Student_ID = ar.Student_ID
                     WHERE ar.Class_ID = ? AND ar.Attendance_Date = ?
                     ORDER BY s.Student_ID'
                );
                $stmt->execute([(int)$detailClass, $detailDate]);
                $details = $stmt->fetchAll();
            }
        }
    }
}
$classLabels = [];
foreach ($classes as $class) {
    $classLabels[(int)$class['Class_ID']] = $class['Class_Name'] . ' · ' . $class['Section'] . ' (' . $class['Academic_Year'] . ')';
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Attendance history</title><link rel="stylesheet" href="style.css"><link rel="stylesheet" href="role-styles.css"></head>
<body><header class="topbar"><a class="brand" href="index.php">SMS<span>.</span></a><div class="user">Signed in as <strong><?=e($_SESSION['username'] ?? '')?></strong> · <a href="teacher_attendance.php">Take attendance</a> · <?php if(($_SESSION['role'] ?? '') === 'admin'): ?><a href="students.php">Students</a> · <?php endif; ?><a href="logout.php">Log out</a></div></header>
<main class="container"><div class="heading"><div><p class="eyebrow">TEACHER WORKSPACE</p><h1>Attendance history</h1><p class="muted">Review class attendance totals and individual marks.</p></div><div class="count"><?=count($summary)?> <small>class-days</small></div></div>
<?php if($error): ?><div class="alert error"><?=e($error)?></div><?php endif; ?>
<?php if(!$classes): ?><section class="panel"><h2>No classes assigned</h2><p class="muted">Ask an administrator to assign a class to your teacher profile.</p></section>
<?php else: ?>
<section class="panel"><form method="get" class="search"><div><label>Class</label><select name="class_id"><option value="">All my classes</option><?php foreach($classes as $class): ?><option value="<?=(int)$class['Class_ID']?>" <?=(int)$selectedClass===(int)$class['Class_ID']?'selected':''?>><?=e($classLabels[(int)$class['Class_ID']])?></option><?php endforeach; ?></select></div><div><label>From</label><input type="date" name="from" value="<?=e($from)?>"></div><div><label>To</label><input type="date" name="to" value="<?=e($to)?>"></div><button class="btn secondary">Filter</button></form></section>
<section class="panel"><h2>Class-day summaries</h2><div class="table-wrap"><table><thead><tr><th>Date</th><th>Class</th><th>Marked</th><th>Present</th><th>Absent</th><th>Late</th><th>Leave</th><th>Details</th></tr></thead><tbody>
<?php foreach($summary as $row): ?><tr><td><?=e($row['Attendance_Date'])?></td><td><?=e($row['Class_Name'] . ' · ' . $row['Section'])?></td><td><?=e((string)$row['students_marked'])?></td><td><?=e((string)$row['present_count'])?></td><td><?=e((string)$row['absent_count'])?></td><td><?=e((string)$row['late_count'])?></td><td><?=e((string)$row['leave_count'])?></td><td><a href="teacher_attendance_history.php?detail_class=<?=(int)$row['Class_ID']?>&detail_date=<?=e($row['Attendance_Date'])?><?= $selectedClass ? '&class_id='.(int)$selectedClass : '' ?>">View</a></td></tr><?php endforeach; ?>
<?php if(!$summary): ?><tr><td colspan="8" class="empty">No attendance records match this filter.</td></tr><?php endif; ?>
</tbody></table></div></section>
<?php if($detailDate !== ''): ?><section class="panel"><h2>Student details · <?=e($detailDate)?></h2><div class="table-wrap"><table><thead><tr><th>Student ID</th><th>Name</th><th>Status</th></tr></thead><tbody><?php foreach($details as $row): ?><tr><td><?=e((string)$row['Student_ID'])?></td><td><?=e($row['Full_Name'])?></td><td><?=e($row['Attendance_Status'])?></td></tr><?php endforeach; ?><?php if(!$details): ?><tr><td colspan="3" class="empty">No student details for this class-day.</td></tr><?php endif; ?></tbody></table></div></section><?php endif; ?>
<?php endif; ?></main></body></html>
