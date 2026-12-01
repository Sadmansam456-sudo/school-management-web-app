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

## Vercel showcase migration

The project now also includes a Next.js app in [`../vercel-app/README.md`](../vercel-app/README.md).
It carries the three role-based journeys into a Vercel-ready structure and
converts the expanded schema to PostgreSQL for the selected Neon provider.
Its seed file contains synthetic records and shared demo accounts only.

The PHP/XAMPP build above remains the locally verified version. The Next.js
app's lint, TypeScript check, and production build all pass. A local production
server returned the sign-in page successfully; browser checks confirmed that
unauthenticated requests to the dashboard and student portal return to sign-in,
and that the sign-in layout adapts to a phone-sized viewport.

The role dashboards and sign-in against real records still need a configured
Neon database. Neon provisioning, environment setup, Vercel project linking,
and a live deployment still require completion in the user's account. See
[`VERCEL-SETUP.md`](VERCEL-SETUP.md) for the handover.

## Code graph

Graphify re-indexed the public repository after the Next.js push at commit
`75643c2`. The promoted graph contains 247 nodes, 418 edges, and 17
communities. A graph query found the role-specific routes, signed-session
helpers, and the PostgreSQL schema in the new app.
