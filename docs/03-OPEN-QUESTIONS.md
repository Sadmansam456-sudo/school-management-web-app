# 03 - Demo and deployment checklist

- [ ] Start Apache and MySQL (for a local XAMPP demo).
- [ ] Import the correct schema: the web app uses its own `schema.sql`; the
      separate `school-1.sql` is the broader course database dump.
- [ ] Create a demo account and use synthetic student data only.
- [ ] Demonstrate registration, login/logout, and student create/edit/delete.
- [ ] Check that no production database credentials are present in the repository.
- [ ] If hosted publicly, enable HTTPS and confirm the configured database user
      has only the required application privileges.
- [ ] Keep the ER diagram and SQL dump together when explaining the course schema.
