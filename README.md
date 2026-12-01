# School Management System

A school-management showcase with a working PHP/MariaDB version for local
XAMPP use and a separate Next.js/Neon version prepared for Vercel.

## Existing XAMPP build

- **Administrator:** manage student records.
- **Teacher:** take class attendance and review class-day attendance history.
- **Student:** sign in to a read-only view of their own profile, attendance,
  results, and fee records.
- **Database:** classes, students, guardians, teachers, subjects, attendance,
  examinations, results, fee payments, assignments, and an exam log.

The verified local site is [http://localhost/school_app/](http://localhost/school_app/).
See the [XAMPP guide](docs/02-BUILD-GUIDE.md).

The additive MariaDB migration for an existing XAMPP database is
[`001_teacher_attendance.sql`](School_Management_Web_App_Task6/School_Management_Web_App/migrations/001_teacher_attendance.sql).

## Vercel build

The Next.js app is in [`vercel-app/`](vercel-app/README.md). It has separate
administrator, teacher, and student screens and a PostgreSQL schema/seed for
Neon. The schema and seed contain synthetic records only.

The Next.js showcase is deployed at
[school-management-web-app-blue.vercel.app](https://school-management-web-app-blue.vercel.app/).
It uses a free Neon Postgres database with synthetic demo data. The production
and preview deployments are public, and the demo administrator and teacher can
write to the shared sample database; do not enter real school information.
See [`docs/VERCEL-SETUP.md`](docs/VERCEL-SETUP.md) for demo accounts and a
step-by-step tour.

Use synthetic records only in demos. The local PHP registration flow treats a
matching school ID as identity proof; the Vercel version has no public
registration and uses only pre-seeded demo accounts.

## Project files

- [`School_Management_Web_App_Task6/School_Management_Web_App`](School_Management_Web_App_Task6/School_Management_Web_App/README.md):
  PHP/XAMPP application, MariaDB schema, and migration.
- [`vercel-app/`](vercel-app/README.md): Next.js application and Neon/Postgres
  setup.
- [`school-1.sql`](school-1.sql): original course SQL dump.
- [`docs/`](docs/README.md): build report, user journeys, Vercel status, and
  future screen questions.
