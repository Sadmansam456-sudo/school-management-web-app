# 01 - Project scope

## Goal

Provide a working school database course demo with a PHP/MySQL web app for
student record management.

## Current web app

- User registration and login/logout
- Authenticated student records page
- Student create, read, update, and delete
- Persistent storage through MySQL/MariaDB and PDO
- Input validation, prepared statements, output escaping, CSRF tokens, and
  password hashing

The web app uses the `App_User` and `Student` tables in its own `schema.sql`.
The separate `school-1.sql` course dump contains additional tables such as
classes, attendance, examinations, results, fees, subjects, and teachers. Those
tables are not currently exposed through web-app screens.

## Architecture

```text
Browser -> PHP pages -> PDO -> MySQL/MariaDB
           login.php
           register.php
           students.php
```

## Out of scope for the current app

- Teacher, attendance, examination, result, and fee management pages
- Role-based access beyond registered app users
- Email verification and password reset
- Production hosting configuration and automated browser tests

## Database concepts for a course demo

Use `school-1.sql` and its ER diagram for the broader course schema. Use the
PHP app to demonstrate account storage, prepared queries, validation, and
student CRUD against the separate app schema.
