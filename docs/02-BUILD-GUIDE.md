# 02 - Build and run guide

The PHP app is interpreted; there is no compile step or npm build.

## Requirements

- PHP 8.0 or newer
- Apache (XAMPP is suitable)
- MySQL or MariaDB
- PHP PDO MySQL extension enabled

## Local setup with XAMPP

1. Start Apache and MySQL from the XAMPP Control Panel.
2. Copy the contents of
   `School_Management_Web_App_Task6/School_Management_Web_App` to
   `C:\xampp\htdocs\school_app`. Confirm `index.php` is directly in that folder.
3. Open phpMyAdmin and import
   `School_Management_Web_App_Task6/School_Management_Web_App/schema.sql`.
   The script creates the `School` database and a local `school_app` user with
   the placeholder password `CHANGE_THIS_PASSWORD`.
4. Confirm the connection constants in the app's `config.php` match the
   database host, name, username, and password. Do not commit real credentials.
5. Open `http://localhost/school_app/register.php`, create a demo account, then
   log in and test student create/edit/delete using synthetic records.

## Hosted setup

1. Upload the app files to a separate directory such as `public_html/school_app`.
2. Create a database and user in the hosting control panel, then import the
   table definitions from the app's `schema.sql`.
3. If the host rejects `CREATE DATABASE`, `CREATE USER`, `GRANT`, or
   `FLUSH PRIVILEGES`, remove those administrative statements from an import
   copy and manage the database/user through the hosting control panel.
4. Set the host-provided database connection values in `config.php` without
   committing production credentials.
5. Enable HTTPS and test registration, login, and student CRUD with fake data.

## Verification

Run PHP syntax checks with `php -l` for each PHP file. Then manually exercise
registration, login/logout, and student CRUD against the configured database.
