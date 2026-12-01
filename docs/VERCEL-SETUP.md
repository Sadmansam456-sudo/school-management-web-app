# Vercel setup status

## Agent tools

- Vercel CLI `68.0.0` is installed globally.
- Browser-based Vercel OAuth completed; `vercel whoami` confirms the account
  sign-in. No access token was requested or added to Git.
- The Vercel plugin was registered for VS Code in user scope. Restart the
  VS Code agent tools to load its commands.
- Vercel MCP is configured at the official endpoint
  `https://mcp.vercel.com`. The existing global Graphify MCP entry was
  preserved. Restart the MCP client before expecting its tools to appear.

## Project deployment

No Vercel project has been linked or deployed. The current running site is a
PHP/MySQL app on local XAMPP, not a Next.js application. The user selected a
Next.js migration and a Marketplace database, but the database provider still
needs to be chosen.

Vercel's Marketplace provisions a real database and injects its connection
values as environment variables. A `.sql` file in Git is useful for source
review and synthetic seeding; it is not a running database. The local XAMPP
database is not reachable by a public Vercel deployment.

## Planned next steps

1. Choose a Marketplace database provider and confirm whether its database
   should be for the showcase only or for real school data.
2. Link this repository to a Vercel project after confirming the target GitHub
   repository.
3. Migrate the current role-based screens and SQL schema to Next.js and the
   selected database's driver/schema.
4. Provision the database only after the provider and plan are confirmed.
5. Add credentials through Vercel's private environment-variable settings,
   import only approved synthetic data, then deploy and test each role.

The current MySQL scripts must not be blindly imported into a different
database engine. `ENUM`, identity columns, indexes, and seed statements may
need provider-specific changes.
