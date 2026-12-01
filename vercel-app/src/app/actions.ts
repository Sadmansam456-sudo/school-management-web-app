"use server";

import bcrypt from "bcryptjs";
import { revalidatePath } from "next/cache";
import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { createSession, requireRole, type UserRole } from "@/lib/auth";
import { isValidDate } from "@/lib/dates";
import { getSql, query } from "@/lib/db";

type UserRow = {
  user_id: number;
  username: string;
  password_hash: string;
  role: string;
  teacher_id: number | null;
  student_id: number | null;
};

const attendanceStatuses = ["Present", "Absent", "Late", "Leave"] as const;

function isUserRole(role: string): role is UserRole {
  return role === "admin" || role === "teacher" || role === "student";
}

function isAttendanceStatus(value: FormDataEntryValue | null): value is (typeof attendanceStatuses)[number] {
  return typeof value === "string" && attendanceStatuses.some((status) => status === value);
}

function field(formData: FormData, name: string): string {
  const value = formData.get(name);
  return typeof value === "string" ? value.trim() : "";
}

function validRoleId(value: string): number | null {
  if (!/^[1-9]\d{0,8}$/.test(value)) return null;
  const parsed = Number(value);
  return Number.isSafeInteger(parsed) ? parsed : null;
}

export async function signIn(formData: FormData): Promise<void> {
  const identity = field(formData, "identity").toLowerCase();
  const password = String(formData.get("password") ?? "");
  if (!identity || identity.length > 200 || !password || password.length > 200) {
    redirect("/login?error=invalid");
  }

  const users = await query<UserRow>(
    `SELECT user_id, username, password_hash, role, teacher_id, student_id
     FROM app_user
     WHERE lower(username) = $1 OR lower(email) = $1
     LIMIT 1`,
    [identity],
  );
  const user = users[0];
  const matches = user ? await bcrypt.compare(password, user.password_hash) : false;
  if (!user || !matches || !isUserRole(user.role)) {
    redirect("/login?error=invalid");
  }

  await createSession({
    userId: String(user.user_id),
    username: user.username,
    role: user.role,
    teacherId: user.teacher_id,
    studentId: user.student_id,
  });
  redirect("/dashboard");
}

export async function signOut(): Promise<void> {
  (await cookies()).delete("school_session");
  redirect("/login");
}

export async function saveAttendance(formData: FormData): Promise<void> {
  const session = await requireRole("admin", "teacher");
  const classId = validRoleId(field(formData, "class_id"));
  const date = field(formData, "attendance_date");
  if (!classId || !isValidDate(date)) {
    redirect("/dashboard/teacher/attendance?error=invalid");
  }

  if (session.role === "teacher") {
    if (!session.teacherId) redirect("/dashboard/teacher/attendance?error=unassigned");
    const assigned = await query<{ class_id: number }>(
      `SELECT class_id FROM teacher_class
       WHERE teacher_id = $1 AND class_id = $2`,
      [session.teacherId, classId],
    );
    if (!assigned.length) redirect("/dashboard/teacher/attendance?error=unassigned");
  } else {
    const found = await query<{ class_id: number }>(
      "SELECT class_id FROM school_class WHERE class_id = $1",
      [classId],
    );
    if (!found.length) redirect("/dashboard/teacher/attendance?error=invalid");
  }

  const roster = await query<{ student_id: number }>(
    `SELECT student_id FROM student
     WHERE class_id = $1 AND status = 'Active'
     ORDER BY student_id`,
    [classId],
  );
  if (!roster.length) redirect("/dashboard/teacher/attendance?error=empty");

  const values: unknown[] = [];
  const rows = roster.map(({ student_id }, index) => {
    const entries = formData.getAll(`status_${student_id}`);
    const status = entries.length === 1 ? entries[0] : null;
    if (!isAttendanceStatus(status)) {
      redirect("/dashboard/teacher/attendance?error=invalid");
    }
    values.push(student_id, classId, date, status);
    const offset = index * 4;
    return `($${offset + 1}, $${offset + 2}, $${offset + 3}::date, $${offset + 4})`;
  });
  const sql = getSql();
  await sql.query(
    `INSERT INTO attendance_record (student_id, class_id, attendance_date, attendance_status)
     VALUES ${rows.join(", ")}
     ON CONFLICT (student_id, attendance_date)
     DO UPDATE SET class_id = EXCLUDED.class_id,
                   attendance_status = EXCLUDED.attendance_status`,
    values,
  );

  revalidatePath("/dashboard/teacher/attendance");
  revalidatePath("/dashboard/teacher/history");
  revalidatePath("/dashboard/student");
  redirect(`/dashboard/teacher/attendance?class_id=${classId}&date=${date}&saved=1`);
}

export async function saveStudent(formData: FormData): Promise<void> {
  await requireRole("admin");
  const mode = field(formData, "mode");
  const studentId = validRoleId(field(formData, "student_id"));
  const name = field(formData, "full_name");
  const dob = field(formData, "dob");
  const gender = field(formData, "gender");
  const address = field(formData, "address");
  const guardianName = field(formData, "guardian_name");
  const guardianPhone = field(formData, "guardian_phone");
  const admissionDate = field(formData, "admission_date");
  const status = field(formData, "status");
  const classIdText = field(formData, "class_id");
  const classId = classIdText ? validRoleId(classIdText) : null;

  if (
    !studentId ||
    !name ||
    name.length > 100 ||
    !isValidDate(dob) ||
    !["Male", "Female", "Other"].includes(gender) ||
    !address ||
    address.length > 250 ||
    !guardianName ||
    guardianName.length > 100 ||
    !guardianPhone ||
    guardianPhone.length > 20 ||
    !isValidDate(admissionDate) ||
    !["Active", "Inactive", "Graduated"].includes(status) ||
    (classIdText && !classId) ||
    (mode !== "create" && mode !== "edit")
  ) {
    redirect("/dashboard/admin/students?error=invalid");
  }

  const existing = await query<{ student_id: number }>(
    "SELECT student_id FROM student WHERE student_id = $1",
    [studentId],
  );
  if (mode === "create" && existing.length) redirect("/dashboard/admin/students?error=exists");
  if (mode === "edit" && !existing.length) redirect("/dashboard/admin/students?error=notfound");

  const sql = getSql();
  if (mode === "create") {
    await sql.transaction([
      sql`INSERT INTO student
          (student_id, full_name, dob, gender, address, admission_date, status, class_id)
          VALUES (${studentId}, ${name}, ${dob}, ${gender}, ${address}, ${admissionDate}, ${status}, ${classId})`,
      sql`INSERT INTO guardian (student_id, guardian_name, guardian_phone)
          VALUES (${studentId}, ${guardianName}, ${guardianPhone})`,
    ]);
  } else {
    await sql.transaction([
      sql`UPDATE student SET full_name = ${name}, dob = ${dob}, gender = ${gender},
          address = ${address}, admission_date = ${admissionDate}, status = ${status},
          class_id = ${classId}, updated_at = CURRENT_TIMESTAMP
          WHERE student_id = ${studentId}`,
      sql`DELETE FROM guardian WHERE student_id = ${studentId}`,
      sql`INSERT INTO guardian (student_id, guardian_name, guardian_phone)
          VALUES (${studentId}, ${guardianName}, ${guardianPhone})`,
    ]);
  }
  revalidatePath("/dashboard/admin/students");
  redirect("/dashboard/admin/students?saved=1");
}

export async function deleteStudent(formData: FormData): Promise<void> {
  await requireRole("admin");
  const studentId = validRoleId(field(formData, "student_id"));
  if (!studentId) redirect("/dashboard/admin/students?error=invalid");
  const deleted = await query<{ student_id: number }>(
    "DELETE FROM student WHERE student_id = $1 RETURNING student_id",
    [studentId],
  );
  if (!deleted.length) redirect("/dashboard/admin/students?error=notfound");
  revalidatePath("/dashboard/admin/students");
  redirect("/dashboard/admin/students?deleted=1");
}
