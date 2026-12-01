<?php
require_once __DIR__ . '/config.php';
if (!empty($_SESSION['user_id'])) { header('Location: index.php'); exit; }
$error = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    verify_csrf();
    $username = trim($_POST['username'] ?? '');
    $email = strtolower(trim($_POST['email'] ?? ''));
    $password = $_POST['password'] ?? '';
    $accountType = $_POST['account_type'] ?? '';
    $accountId = filter_var($_POST['account_id'] ?? null, FILTER_VALIDATE_INT);
    if (!preg_match('/^[A-Za-z0-9_.-]{3,50}$/', $username)) {
        $error = 'Username must be 3–50 characters (letters, numbers, dot, underscore or hyphen).';
    } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL) || strlen($email) > 100) {
        $error = 'Enter a valid email address.';
    } elseif (strlen($password) < 8) {
        $error = 'Password must contain at least 8 characters.';
    } elseif (!in_array($accountType, ['teacher', 'student'], true) || !$accountId || $accountId < 1) {
        $error = 'Choose a teacher or student account and enter the matching ID.';
    } else {
        try {
            $pdo = db();
            if ($accountType === 'teacher') {
                $profile = $pdo->prepare('SELECT Teacher_ID FROM Teacher WHERE Teacher_ID = ?');
                $profile->execute([$accountId]);
                if (!$profile->fetch()) {
                    throw new DomainException('No teacher record matches that ID. Ask the school administrator to add the teacher first.');
                }
                $stmt = $pdo->prepare("INSERT INTO App_User (Username, Email, Password_Hash, Role, Teacher_ID) VALUES (?, ?, ?, 'teacher', ?)");
            } else {
                $profile = $pdo->prepare("SELECT Student_ID FROM Student WHERE Student_ID = ? AND Status = 'Active'");
                $profile->execute([$accountId]);
                if (!$profile->fetch()) {
                    throw new DomainException('No active student record matches that ID. Check the ID or ask the school administrator.');
                }
                $stmt = $pdo->prepare("INSERT INTO App_User (Username, Email, Password_Hash, Role, Student_ID) VALUES (?, ?, ?, 'student', ?)");
            }
            $stmt->execute([$username, $email, password_hash($password, PASSWORD_DEFAULT), $accountId]);
            flash('Account created. You can now log in to your ' . $accountType . ' screen.');
            header('Location: login.php'); exit;
        } catch (DomainException $ex) {
            $error = $ex->getMessage();
        } catch (PDOException $ex) {
            if ($ex->getCode() === '23000') {
                $error = 'That username, email or school ID is already linked to an account.';
            } else {
                throw $ex;
            }
        }
    }
}
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>Create account</title><link rel="stylesheet" href="style.css"></head>
<body class="auth"><main class="auth-card"><div class="brand">SMS<span>.</span></div><h1>Create account</h1><p class="muted">Use your school ID to open the right workspace.</p>
<?php if ($error): ?><div class="alert error"><?=e($error)?></div><?php endif; ?>
<form method="post"><input type="hidden" name="csrf" value="<?=e(csrf_token())?>">
<label>Username</label><input name="username" required minlength="3" maxlength="50" autocomplete="username" value="<?=e($_POST['username'] ?? '')?>">
<label>Email</label><input type="email" name="email" required maxlength="100" autocomplete="email" value="<?=e($_POST['email'] ?? '')?>">
<label>Account type</label><select name="account_type" required><option value="">Choose account type</option><option value="teacher" <?=($_POST['account_type'] ?? '')==='teacher'?'selected':''?>>Teacher</option><option value="student" <?=($_POST['account_type'] ?? '')==='student'?'selected':''?>>Student</option></select>
<label>Teacher or student ID</label><input type="number" name="account_id" min="1" required value="<?=e($_POST['account_id'] ?? '')?>">
<label>Password</label><input type="password" name="password" required minlength="8" autocomplete="new-password">
<button class="btn full">Create account</button></form><p class="foot">Already registered? <a href="login.php">Log in</a></p></main></body></html>
