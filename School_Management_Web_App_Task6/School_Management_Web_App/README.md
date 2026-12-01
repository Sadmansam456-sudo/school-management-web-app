# School Management Web App

This PHP/MariaDB app runs locally with XAMPP and provides separate login
destinations for administrators, teachers, and students.

## Screens

- **Administrator:** manage student records with search, add, edit, and delete.
- **Teacher:** take attendance for assigned classes and review attendance
  history.
- **Student:** view the signed-in student's own profile, recent attendance,
  results, and fee records.

## Database files

- `schema.sql` creates the full database structure for a fresh installation.
- `migrations/001_teacher_attendance.sql` safely extends the earlier two-table
  app database and seeds synthetic showcase records. Back up the database
  before running a migration on any non-demo installation.

The migration expects the original `School.App_User` and `School.Student`
tables to exist. It does not drop or replace them. The original
`school-1.sql` course dump is separate from the PHP app database.

## Setup

1. Start Apache and MySQL in XAMPP.
2. Copy this folder to `C:\xampp\htdocs\school_app`.
3. For a fresh install, import `schema.sql`. For an existing install, back up
   `School` and import `migrations/001_teacher_attendance.sql` as a database
   administrator.
4. Set the database connection values in `config.php`. Keep real credentials
   out of Git.
5. Register as Teacher or Student with an existing matching school ID, then
   sign in. Existing migrated accounts retain the administrator role.

The demo registration flow is not identity verification. Use synthetic data on
localhost; before public deployment, require administrator approval or another
trusted identity check.
