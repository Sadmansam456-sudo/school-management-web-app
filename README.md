# School Management System

CSE303 database course project containing the original school database dump and a
PHP/MySQL web app for account registration, login, and student record management.

## Web app

The app is in [`School_Management_Web_App_Task6/School_Management_Web_App`](School_Management_Web_App_Task6/School_Management_Web_App/README.md).
It supports registration, login/logout, and student create/read/update/delete.
It does not currently implement teacher, attendance, examination, or fee pages.

For local XAMPP setup, start Apache and MySQL, place the app files under
`htdocs/school_app`, import the app's `schema.sql`, and open
`http://localhost/school_app/register.php`.

## Project files

- [`school-1.sql`](school-1.sql): original course database schema and synthetic demo rows.
- [`database-erd.md`](docs/database-erd.md): ER diagram for `school-1.sql`.
- [`docs/`](docs/README.md): project scope, build instructions, and showcase checklist.

Use synthetic records only in demos. Do not commit real student information or
production database credentials.
