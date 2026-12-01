# Graphify context for coding agents

Graphify indexes the public repository
[`Sadmansam456-sudo/school-management-web-app`](https://github.com/Sadmansam456-sudo/school-management-web-app).
The GitHub source is the durable reference; a push to the connected repository
triggers Graphify to refresh its graph.

## Connect an agent

The Graphify MCP endpoint is:

```text
https://api.graphify.com/mcp
```

In this VS Code user profile, Graphify is configured alongside the Vercel MCP
server in the global MCP settings. After adding or refreshing MCP servers,
restart the agent tools and complete the provider's browser authorization if
requested. Do not copy access tokens into this repository.

When an agent can access Graphify, useful questions include:

- “Trace how login assigns the signed-in user's role and destination.”
- “Which pages read or write attendance, and which tables do they use?”
- “Show the relationships between students, teachers, classes, and results.”

Graphify is a separate code-relationship index; there is no Graphify runtime
dependency in the application. A deployment or Vercel-hosted app does not
automatically receive access to this MCP graph. An AI coding client needs its
own supported MCP connection and authorization.

## SQL source files

- `School_Management_Web_App_Task6/School_Management_Web_App/schema.sql`:
  complete fresh-install schema.
- `School_Management_Web_App_Task6/School_Management_Web_App/migrations/001_teacher_attendance.sql`:
  additive upgrade and synthetic showcase records.
- `vercel-app/database/schema.sql` and `vercel-app/database/seed.sql`:
  fresh Neon/PostgreSQL schema and synthetic showcase records for the Next.js
  build.
- `school-1.sql`: original coursework database dump.

These are source and demo-data files for an agent to inspect. They do not
provide a live database to Vercel; a deployed application must connect to a
separately provisioned database.
