# School Management System

A PHP and MariaDB school-management showcase, running locally with XAMPP. The
app now has separate workspaces for administrators, teachers, and students.

## What works today

- **Administrator:** manage student records through the existing student list.
- **Teacher:** take class attendance and review class-day attendance history.
- **Student:** sign in to a read-only view of their own profile, attendance,
  results, and fee records.
- **Registration:** create a teacher or student login by choosing the account
  type and entering a matching school ID. The login opens the appropriate
  workspace.
- **Database:** the expanded schema includes classes, students, guardians,
  teachers, subjects, attendance, examinations, results, fee payments,
  assignments, and an exam log.

## Run the local showcase

The XAMPP copy is served at [http://localhost/school_app/](http://localhost/school_app/).
The safe migration for an existing database is
[`001_teacher_attendance.sql`](School_Management_Web_App_Task6/School_Management_Web_App/migrations/001_teacher_attendance.sql).
See the [build report](docs/BUILD-REPORT.md) for what was installed and tested,
the [XAMPP guide](docs/02-BUILD-GUIDE.md) for setup details, and the
[Vercel setup status](docs/VERCEL-SETUP.md) for the planned cloud migration.
Coding agents can find repository context in [`AGENTS.md`](AGENTS.md) and
[Graphify notes](docs/GRAPHIFY.md).

Use synthetic records only in demos. Registration currently treats a matching
school ID as sufficient proof of identity; do not expose this showcase login
flow to the public internet without adding administrator approval or another
identity check.

## Project files

- [`School_Management_Web_App_Task6/School_Management_Web_App`](School_Management_Web_App_Task6/School_Management_Web_App/README.md):
  PHP application, fresh-install schema, and migration.
- [`school-1.sql`](school-1.sql): original course SQL dump.
- [`docs/`](docs/README.md): build report, user journeys, setup instructions,
  and questions for the next project phase.
