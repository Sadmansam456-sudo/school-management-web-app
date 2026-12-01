# Agent handover

Start with `README.md` and `docs/BUILD-REPORT.md` for the working local build.
The existing application is PHP/MySQL in
`School_Management_Web_App_Task6/School_Management_Web_App`; its fresh schema
and additive migration are `schema.sql` and `migrations/001_teacher_attendance.sql`.
The original course database dump is `school-1.sql`.

## Graphify

The GitHub repository `Sadmansam456-sudo/school-management-web-app` is connected
to Graphify. When the Graphify MCP tools are available, use them to explore
relationships and implementation context before relying on a text search.
The Graphify MCP endpoint is `https://api.graphify.com/mcp`; the graph is a
separate, automatically refreshed index of the GitHub repository, not a PHP
library or a database embedded in this application. See `docs/GRAPHIFY.md`.

## Vercel

The user selected a migration from PHP to Next.js and a Marketplace-managed
database, but has not selected a specific database provider. Do not start a
database migration or install a paid resource until the provider is confirmed.
Do not deploy the current PHP/MySQL app as if it were already a Next.js site.

Keep all connection secrets in private environment variables. Never add
database credentials, real student records, or account passwords to Git or
documentation. The committed SQL data is synthetic showcase data.
