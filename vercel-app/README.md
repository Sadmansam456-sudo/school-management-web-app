# Schoolhouse Next.js showcase

This is the Vercel-ready Next.js version of the school-management showcase.
The existing PHP/MariaDB app remains available in the repository for local
XAMPP use.

## What this version includes

- Separate administrator, teacher, and student sign-ins.
- Administrator student-record search, create, update, and delete.
- Teacher attendance entry for assigned classes and filtered attendance history.
- A read-only student portal for the signed-in student's profile, attendance,
  results, and fee history.
- Neon/PostgreSQL schema and synthetic demo records in `database/`.
- Signed, HTTP-only session cookies; role checks are repeated in server actions.
- No open registration: only accounts seeded by an administrator can log in.

## Run locally

Use Node.js 20.9 or later.

1. Install dependencies:

   ```powershell
   npm ci
   ```

2. Create a Neon Postgres database and copy `.env.example` to `.env.local`.
   Set `DATABASE_URL` to the private connection string from Neon. Generate a
   session key with:

   ```powershell
   node -e "console.log(require('node:crypto').randomBytes(32).toString('base64url'))"
   ```

   Put the result in `SESSION_SECRET`. Keep `.env.local` private; it is ignored
   by Git.

3. In the Neon SQL Editor, run `database/schema.sql`, then
   `database/seed.sql`. These files are PostgreSQL-specific; do not run the
   MariaDB scripts against Neon.

4. Start the app:

   ```powershell
   npm run dev
   ```

   Open `http://localhost:3000`.

## Showcase accounts

These are shared synthetic demo accounts, not production credentials:

| Workspace | Username | Password |
| --- | --- | --- |
| Administrator | `demo_admin` | `AdminDemo!2026` |
| Teacher | `demo_teacher` | `TeacherDemo!2026` |
| Student | `demo_student` | `StudentDemo!2026` |

The teacher is linked to Teacher ID `4567` and assigned Classes 6A and 7A.
The student is ID `2510006`. All seeded phone numbers, addresses, names, and
school records are for demonstration only. Never place real student or
guardian data in this public showcase.

## Checks

```powershell
npm run lint
npm run typecheck
npm run build
```

The production build can be checked without a database connection. Sign-in and
the role dashboards require `DATABASE_URL`, the schema, and seed records.

## Vercel

The live production showcase is
[school-management-web-app-blue.vercel.app](https://school-management-web-app-blue.vercel.app/).
The GitHub repository is connected to Vercel's `main` branch, with this
directory configured as the project root. Neon supplies `DATABASE_URL`, and a
private `SESSION_SECRET` is configured in Vercel. The database has been
initialized with `database/schema.sql` and the synthetic records in
`database/seed.sql`.

This is a public demonstration, not a production school system. The demo
accounts and records are shared, and the administrator and teacher screens can
save changes. Do not enter real student information or modify the live data
during a tour. See the repository's
[`docs/VERCEL-SETUP.md`](../docs/VERCEL-SETUP.md) for role credentials and
step-by-step showcase guidance.
