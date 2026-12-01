# School Management System — local build report

**Status: working local showcase**  
**Environment:** XAMPP, Apache, PHP 8.2, MariaDB 10.4  
**Local address:** [http://localhost/school_app/](http://localhost/school_app/)

## What is ready to demonstrate

- The existing administrator sign-in opens the student-record management
  screen.
- A teacher account linked to a Teacher ID opens class attendance entry and
  attendance history.
- A student account linked to a Student ID opens that student's own profile,
  attendance, exam results, and fee records.
- New Teacher and Student accounts use the same registration page; the selected
  account type and matching school ID determine the role and destination.

The showcase has 4 local accounts: the 2 original administrator accounts, one
demo teacher, and one demo student. Passwords are intentionally kept out of the
repository and this report.

## Database update

The migration expanded the existing `School` database in place. It kept the
original 13 student records and 2 administrator accounts, then added 5
synthetic students and sample records for classes, guardians, teachers,
subjects, attendance, examinations, results, fees, subject assignments, and
exam history.

The demo teacher profile uses Teacher ID `4567`; the five added student IDs are
`2510006` through `2510010`. Those IDs follow the agreed year/intake/sequence
format. A `Teacher_Class` table links teachers to the classes they can access.

The migration is
[`001_teacher_attendance.sql`](../School_Management_Web_App_Task6/School_Management_Web_App/migrations/001_teacher_attendance.sql).
It was applied to the existing XAMPP database and run a second time to confirm
that seeded rows were not duplicated. The original user and student counts
remained intact.

## Verification completed

- All 9 PHP files passed `php -l`.
- The local registration page returned HTTP 200.
- Playwright verified teacher registration/sign-in routing, attendance entry,
  history, and denial of the administrator-only student-management page.
- Playwright verified student registration/sign-in routing, the linked
  student's profile, denial of teacher pages, and rejection of an unknown
  Teacher ID.
- A temporary attendance row used for the browser test was removed afterward.
- The database currently contains 18 students and 4 logins (2 administrators,
  1 teacher, and 1 student).

## Important before using real school data

This is a local demonstration, not a production-ready student information
system. A school ID alone does not prove a user's identity. Keep it on localhost
until registration is verified or administrator-approved. The finance and
result views currently show seeded sample data; payment processing and teacher
result entry are not implemented.

## Suggested next milestone

Decide whether the next screen should be an Administrator/Registrar workspace,
a Guardian portal, or Finance tools. The open questions and example tasks are
listed in [`03-OPEN-QUESTIONS.md`](03-OPEN-QUESTIONS.md).

## Live Vercel showcase

**Status: deployed and working.** Open the public
[Schoolhouse showcase](https://school-management-web-app-blue.vercel.app/).
The PHP/XAMPP version above remains available as a separate local build.

The Next.js app is connected to the public GitHub repository and deploys from
`main`. Vercel uses `vercel-app` as the Next.js root; the production deployment
is **READY**. Its Neon Postgres database is on the Free plan and contains
synthetic records only: five classes, five students, six teachers, five
attendance records, and three demo accounts.

The sign-in page and all three seeded journeys were checked live:

- The administrator account opened the student directory and showed five
  students.
- The teacher account opened attendance entry with its two assigned classes.
- The student account showed its own profile, attendance, results, and fees.
- A student session received a 404 when opening the administrator-only
  student-management page.

The deployed app has a private `SESSION_SECRET`; Neon provides the database
connection through Vercel's environment. Neither secret is in Git. The
project's production and preview deployments are publicly accessible, so use
only the displayed demo accounts and never enter real school information.
Administrator student changes and teacher attendance saves are enabled, so
anyone with those public demo credentials can modify the shared sample data.

The Next.js app passed `npm run lint`, `npm run typecheck`, and `npm run build`
before deployment. The PostgreSQL schema and repeatable synthetic seed are in
[`../vercel-app/database/schema.sql`](../vercel-app/database/schema.sql) and
[`../vercel-app/database/seed.sql`](../vercel-app/database/seed.sql). See
[`VERCEL-SETUP.md`](VERCEL-SETUP.md) for demo credentials and a step-by-step
tour.

## Code graph

Graphify's promoted graph contains 248 nodes, 419 edges, and 17 communities at
commit `64619cb`. A graph query found the role-specific routes, signed-session
helpers, and PostgreSQL schema in the Next.js app.
