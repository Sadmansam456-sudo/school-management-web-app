# Project documentation

This repository contains two related but separate database assets:

- [`school-1.sql`](../school-1.sql) is the original course database dump, including
  its synthetic sample records. Its relationships are shown in
  [`database-erd.md`](database-erd.md).
- [`schema.sql`](../School_Management_Web_App_Task6/School_Management_Web_App/schema.sql)
  creates the `School` database tables used by the PHP web app (`App_User` and
  `Student`).

The web app is PHP 8+ with PDO MySQL and is intended to run locally with XAMPP or
on compatible PHP/MySQL hosting. It provides registration, login/logout, and
student CRUD; it does not yet implement the other tables from `school-1.sql`.

## Guides

- [`01-SCOPE.md`](01-SCOPE.md): current app capabilities and boundaries
- [`02-BUILD-GUIDE.md`](02-BUILD-GUIDE.md): local XAMPP and hosted setup
- [`03-OPEN-QUESTIONS.md`](03-OPEN-QUESTIONS.md): demo and deployment checklist
