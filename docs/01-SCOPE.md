# Who can use the showcase

The application uses a single sign-in page. A new user chooses Teacher or
Student during registration and supplies the matching ID already stored in the
school database. On sign-in, the linked role sends them to the right workspace.
Existing accounts were retained as administrators during the migration.

## Administrator

The current administrator workspace keeps the original student-record
management screen: search, add, edit, and delete student records. Administrators
can also review the attendance tools across all seeded classes. The current app
does not yet have screens for managing teacher accounts, class assignments, or
user roles; those are configured in the database for the showcase.

## Teacher

The teacher workspace is limited to classes linked to the teacher's profile.

1. **Take attendance:** choose a class and date, mark every active student
   Present, Absent, Late, or Leave, and save the day's register.
2. **Attendance history:** filter class-day summaries by class and date range,
   then open a day's student-by-student record.

Attendance for a student and date is unique; saving the same class-day again
updates the existing marks instead of creating duplicates.

## Student

The student workspace is read-only and always loads the profile linked to the
signed-in account. It displays the student's class, profile details, recent
attendance, exam results, and fee-payment records. A student cannot supply a
different student ID in the page URL to view another record.

## Database and sample records

The original PHP app's `App_User` and `Student` data are retained. The
additive migration adds the wider school-management tables and class/role
links. It also seeds five synthetic students (`2510006`–`2510010`), five
classes, example subjects/results/fees, and teacher ID `4567`. These student
IDs follow the agreed `YY + intake + sequence` format.

The database has a `Teacher_Class` link table in addition to the coursework
schema. It is used to scope attendance access to the teacher's assigned classes.

## Not included yet

- Guardian and finance logins
- Exam setup or teacher result-entry screens
- Class, teacher, subject, and account administration screens
- Password recovery, email verification, or administrator approval
- Production hosting and public registration safeguards
