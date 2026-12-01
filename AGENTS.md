# Agent handover

Start with `README.md` and `docs/BUILD-REPORT.md` for the project status.
The existing application is PHP/MySQL in
`School_Management_Web_App_Task6/School_Management_Web_App`; its fresh schema
and additive migration are `schema.sql` and `migrations/001_teacher_attendance.sql`.
The Vercel-targeted Next.js app is in `vercel-app/`; read its README and
`database/schema.sql` before changing the Postgres data model. The original
course database dump is `school-1.sql`.

## Graphify

The GitHub repository `Sadmansam456-sudo/school-management-web-app` is connected
to Graphify. When the Graphify MCP tools are available, use them to explore
relationships and implementation context before relying on a text search.
The Graphify MCP endpoint is `https://api.graphify.com/mcp`; the graph is a
separate, automatically refreshed index of the GitHub repository, not a PHP
library or a database embedded in this application. See `docs/GRAPHIFY.md`.

## Vercel

The user selected a migration from PHP to Next.js, Neon Postgres, and synthetic
showcase data. The Next.js app and its Postgres schema/seed have been added.
Do not provision a paid database, link a Vercel project, or deploy without
the user's approval.

Keep all connection secrets in private environment variables. Never add
database credentials or real student records to Git. The Vercel app's demo
account passwords are intentionally public and must never be reused outside
the synthetic showcase. The committed SQL data is synthetic.
