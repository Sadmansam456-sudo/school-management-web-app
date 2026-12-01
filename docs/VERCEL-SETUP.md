# Vercel showcase: live and ready to tour

## Open the site

**[Visit the Schoolhouse showcase](https://school-management-web-app-blue.vercel.app/)**

The production deployment is ready. Sign in with one of the demo accounts
below; the sign-in page also displays these credentials.

| Role | Username | Password | What to look at |
| --- | --- | --- | --- |
| Administrator | `demo_admin` | `AdminDemo!2026` | Search and manage the five sample student records. |
| Teacher | `demo_teacher` | `TeacherDemo!2026` | Take attendance for assigned classes 6A and 7A and review attendance history. |
| Student | `demo_student` | `StudentDemo!2026` | View the linked student's profile, attendance, exam results, and fee history. |

Sign out between roles. The administrator's student forms and the teacher's
attendance form can save changes. Anyone with the displayed demo credentials
can change the shared database, so browse without saving or deleting records.

## What is running

- **GitHub:** [Sadmansam456-sudo/school-management-web-app](https://github.com/Sadmansam456-sudo/school-management-web-app),
  connected to Vercel's `main` production branch.
- **Vercel project:** `school-management-web-app`, using the Next.js framework,
  Node.js 24, and `vercel-app` as its root directory.
- **Database:** Neon Postgres on the explicitly selected `free_v3` plan, in
  Vercel's `iad1` region. No paid plan was selected.
- **Environment:** Neon supplies `DATABASE_URL`; a random `SESSION_SECRET` is
  stored as a Vercel secret for production, preview, and development. Neither
  value is committed to Git.
- **Sample data:** five classes, five students, six teachers, five attendance
  records, and three demo users. All records are synthetic.
- **Graphify:** the connected repository graph reports 248 nodes, 419 edges,
  and 17 communities at commit `64619cb`.

The original PHP/MariaDB application remains available for local XAMPP use.
Its database and this Neon database are separate; the PostgreSQL files are
[`../vercel-app/database/schema.sql`](../vercel-app/database/schema.sql) and
[`../vercel-app/database/seed.sql`](../vercel-app/database/seed.sql).

## Build and live checks

The Vercel production deployment reached **READY**. The sign-in page, each of
the three role-specific dashboards, and their seeded database views were
checked in a browser. A student session was also denied access to the
administrator student-management page.

The Next.js project passed `npm run lint`, `npm run typecheck`, and
`npm run build` before deployment. The live checks confirmed that the
administrator sees the student directory, the teacher sees assigned classes
and attendance, and the student sees only their own sample school record.

## Public-demo safety

The showcase and future preview deployments are public; Vercel's project-wide
SSO protection was disabled with the user's approval. The demo credentials
are intentionally visible and are not suitable for real accounts. Keep real
student, guardian, payment, and login data out of this project. If the system
is ever used by a real school, create a separately protected deployment and
complete identity verification, privacy, access-control, backup, and
operational reviews first. The admin and teacher actions are write-enabled;
treat the synthetic database as shared and disposable.

## A simple tour

1. Open the public link and sign in as `demo_admin`. Browse the student list,
   then sign out without changing records.
2. Sign in as `demo_teacher`. Review the assigned classes and attendance
   history; avoid saving changes on the shared live database.
3. Sign in as `demo_student` to see the student-only profile and sample
   academic and fee history.
4. For a code walkthrough, open the GitHub repository and ask Graphify about
   the sign-in flow, role checks, attendance routes, or database relationships.

Future pushes to `main` are connected to Vercel's Git deployment workflow.
The source SQL files are versioned with the app, while the Neon database is a
separate hosted resource.
