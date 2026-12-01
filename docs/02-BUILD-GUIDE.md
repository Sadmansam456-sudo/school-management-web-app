# Run and maintain the XAMPP build

The app runs directly under Apache/PHP; there is no compile or npm build step.
The project has been tested with XAMPP's PHP 8.2 and MariaDB 10.4.

## Current local install

- App: `C:\xampp\htdocs\school_app`
- URL: [http://localhost/school_app/](http://localhost/school_app/)
- Database: `School`
- The prior 13 student rows and 2 administrator logins were kept.
- Five new synthetic students and the related sample school records were added.

Apache and MariaDB need to be running in XAMPP for the app to load.

## Fresh installation

1. Start Apache and MySQL from the XAMPP Control Panel.
2. Copy the contents of
   `School_Management_Web_App_Task6\School_Management_Web_App` into
   `C:\xampp\htdocs\school_app`. Keep the `migrations` folder.
3. Import `schema.sql` into MariaDB using phpMyAdmin or the command line.
   Change the placeholder database-user password in `schema.sql` and set the
   same value in `config.php` before using the app.
4. Import
   `migrations\001_teacher_attendance.sql` as a database administrator. It
   inserts synthetic demo classes, teachers, students, attendance, results,
   and fee records.
5. Open `/school_app/register.php` and register a Teacher or Student against a
   school ID that exists in the database.

## Updating an existing install

Back up the `School` database first. Do **not** run the original pasted script
with `CREATE DATABASE School`; it defines a different `Student` table and some
sample inserts do not match their table columns.

1. Copy the updated application files to `C:\xampp\htdocs\school_app`.
2. Run `migrations\001_teacher_attendance.sql` against the existing `School`
   database as a database administrator. It uses `CREATE TABLE IF NOT EXISTS`,
   conditional column/constraint additions, and `INSERT IGNORE`; it does not
   drop or replace the existing student and account tables.
3. Sign out and sign back in so the role in the new session is loaded.
4. Confirm the original student rows are still present and that the seeded
   sample rows, classes, and attendance appear.

The migration has been run twice locally to check that it does not duplicate
the seeded records. Keep a database backup before repeating it on any other
installation.

## Local checks

Run PHP syntax checks with XAMPP's PHP executable:

```powershell
Get-ChildItem .\School_Management_Web_App_Task6\School_Management_Web_App -Filter *.php -Recurse |
  ForEach-Object { & C:\xampp\php\php.exe -l $_.FullName }
```

For a real deployment, use HTTPS, private database credentials, least-privilege
database grants, and administrator-approved or otherwise verified registration.
The demo's ID-based registration is for local synthetic data only.
