# Vercel handover

## What is connected

- Vercel CLI `68.0.0` is installed and browser-based OAuth sign-in succeeded.
  The available Vercel team is `SadmanSam456` on the Hobby plan. No access
  token was requested or added to Git.
- The Vercel VS Code plugin was registered in user scope. Restart the VS Code
  agent tools to load it.
- The official Vercel MCP endpoint (`https://mcp.vercel.com`) is configured
  alongside Graphify. Refresh the MCP client before expecting its tools in the
  agent session.
- The public source repository is
  [Sadmansam456-sudo/school-management-web-app](https://github.com/Sadmansam456-sudo/school-management-web-app).
  Graphify indexes that repository; its graph is separate from the deployed
  application. After the Next.js source push, Graphify reported 247 nodes,
  418 edges, and 17 communities, including the new app.

## Migration status

The user selected **Next.js**, **Neon Postgres**, and **synthetic showcase
data only**. The PHP/MariaDB version remains available for local XAMPP use.
The Next.js implementation and converted PostgreSQL files are in
[`../vercel-app/README.md`](../vercel-app/README.md):

- Role-specific administrator, teacher, and student screens.
- Server-side Neon queries, signed HTTP-only sessions, and role-checked
  server actions.
- `vercel-app/database/schema.sql`: fresh PostgreSQL schema.
- `vercel-app/database/seed.sql`: synthetic records and three demo accounts.
- No open registration and no real student data.
- `npm run lint`, `npm run typecheck`, and `npm run build` pass from
  `vercel-app`. Browser checks also verified the public sign-in page and
  redirect behavior for protected pages.

**Not done:** no Neon database has been provisioned; no Vercel project has
been linked; no connection secret has been set; no Vercel deployment exists.
Provisioning and deployment should be completed in the user's Vercel account,
with any plan or billing prompt reviewed before approval.

## Next steps

1. In Vercel, import the public GitHub repository and set its Root Directory
   to `vercel-app`. Vercel can then build the Next.js project.
2. Add the Neon integration through Vercel Marketplace. Confirm the selected
   plan and any billing terms in the user's account.
3. Generate a unique `SESSION_SECRET` locally and add it as a private Vercel
   environment variable. Neon should provide `DATABASE_URL`; keep both values
   out of Git and chat.
4. Open Neon SQL Editor and run `vercel-app/database/schema.sql`, followed by
   `vercel-app/database/seed.sql`. These files are PostgreSQL-specific and are
   separate from the MariaDB XAMPP scripts.
5. Redeploy after setting environment variables, then verify the admin,
   teacher, and student demo accounts and their role access.
6. Keep the public database synthetic-only. These demo credentials are
   intentionally visible and must not be used for a real school.

The original MySQL dump is not a live Vercel database. A GitHub SQL file is
source material; the Marketplace database is a separate resource that must be
created and seeded.
