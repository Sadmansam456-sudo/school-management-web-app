USE School;

CREATE TABLE IF NOT EXISTS `Class` (
    Class_ID INT PRIMARY KEY,
    Class_Name VARCHAR(50) NOT NULL,
    Section VARCHAR(20),
    Academic_Year VARCHAR(20) NOT NULL,
    Room_Number VARCHAR(20)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Teacher (
    Teacher_ID INT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    Qualification VARCHAR(100),
    Specialization VARCHAR(100),
    Phone_Number VARCHAR(15),
    Email VARCHAR(100) UNIQUE,
    Joining_Date DATE NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Subject (
    Subject_ID INT PRIMARY KEY,
    Subject_Name VARCHAR(100) NOT NULL,
    Subject_Code VARCHAR(100) UNIQUE,
    Credit_Hours DECIMAL(3,1) CHECK (Credit_Hours > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Teacher_Class (
    Teacher_ID INT NOT NULL,
    Class_ID INT NOT NULL,
    PRIMARY KEY (Teacher_ID, Class_ID),
    CONSTRAINT fk_teacher_class_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_teacher_class_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Guardian (
    Guardian_Name VARCHAR(100) NOT NULL,
    Guardian_Phone VARCHAR(20) NOT NULL,
    Student_ID INT NOT NULL,
    PRIMARY KEY (Student_ID, Guardian_Name),
    CONSTRAINT fk_guardian_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Attendance_Record (
    Attendance_ID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Class_ID INT NOT NULL,
    Attendance_Date DATE NOT NULL,
    Attendance_Status ENUM('Present', 'Absent', 'Late', 'Leave') NOT NULL,
    UNIQUE KEY uq_attendance_student_date (Student_ID, Attendance_Date),
    KEY ix_attendance_class_date (Class_ID, Attendance_Date),
    CONSTRAINT fk_attendance_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_attendance_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Examination (
    Exam_ID INT PRIMARY KEY,
    Exam_Name VARCHAR(30) NOT NULL,
    Exam_Date DATE NOT NULL,
    Total_Marks INT NOT NULL CHECK (Total_Marks > 0),
    Academic_Term VARCHAR(30) NOT NULL,
    Class_ID INT NOT NULL,
    CONSTRAINT fk_examination_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Result (
    Result_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Exam_ID INT NOT NULL,
    Subject_ID INT NOT NULL,
    Marks_Obtained DECIMAL(6,2) NOT NULL CHECK (Marks_Obtained >= 0),
    Grade VARCHAR(100),
    GPA DECIMAL(3,2) CHECK (GPA BETWEEN 0 AND 5),
    Remarks VARCHAR(100),
    UNIQUE KEY uq_result_student_exam_subject (Student_ID, Exam_ID, Subject_ID),
    CONSTRAINT fk_result_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_result_exam FOREIGN KEY (Exam_ID) REFERENCES Examination (Exam_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_result_subject FOREIGN KEY (Subject_ID) REFERENCES Subject (Subject_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Fee_Payment (
    Payment_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Fee_Type VARCHAR(100) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    Payment_Date DATE NOT NULL,
    Payment_Status VARCHAR(100) NOT NULL,
    CONSTRAINT fk_fee_payment_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Subject_Assignment (
    Assignment_ID INT PRIMARY KEY,
    Class_ID INT NOT NULL,
    Subject_ID INT NOT NULL,
    Teacher_ID INT NOT NULL,
    UNIQUE KEY uq_subject_assignment (Class_ID, Subject_ID, Teacher_ID),
    CONSTRAINT fk_subject_assignment_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_subject_assignment_subject FOREIGN KEY (Subject_ID) REFERENCES Subject (Subject_ID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_subject_assignment_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Exam_Log (
    Log_ID INT AUTO_INCREMENT PRIMARY KEY,
    Exam_ID INT NOT NULL,
    Exam_Name VARCHAR(30) NOT NULL,
    Exam_Date DATE,
    Total_Marks INT CHECK (Total_Marks > 0),
    Academic_Term VARCHAR(30),
    Class_ID INT,
    Deletion_DateTime DATETIME NOT NULL
) ENGINE=InnoDB;

ALTER TABLE Student ADD COLUMN IF NOT EXISTS Class_ID INT NULL AFTER Status;
ALTER TABLE App_User ADD COLUMN IF NOT EXISTS Role ENUM('admin', 'teacher', 'student', 'pending') NOT NULL DEFAULT 'admin' AFTER Password_Hash;
ALTER TABLE App_User MODIFY COLUMN Role ENUM('admin', 'teacher', 'student', 'pending') NOT NULL DEFAULT 'pending';
ALTER TABLE App_User ADD COLUMN IF NOT EXISTS Teacher_ID INT NULL AFTER Role;
ALTER TABLE App_User ADD COLUMN IF NOT EXISTS Student_ID INT NULL AFTER Teacher_ID;

SET @ddl = IF(
    (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'Student' AND CONSTRAINT_NAME = 'fk_student_class') = 0,
    'ALTER TABLE Student ADD CONSTRAINT fk_student_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID) ON UPDATE CASCADE ON DELETE SET NULL',
    'SELECT 1'
);
PREPARE migration_stmt FROM @ddl;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @ddl = IF(
    (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'App_User' AND CONSTRAINT_NAME = 'fk_app_user_teacher') = 0,
    'ALTER TABLE App_User ADD CONSTRAINT fk_app_user_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID) ON UPDATE CASCADE ON DELETE SET NULL',
    'SELECT 1'
);
PREPARE migration_stmt FROM @ddl;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @ddl = IF(
    (SELECT COUNT(*) FROM information_schema.REFERENTIAL_CONSTRAINTS WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'App_User' AND CONSTRAINT_NAME = 'fk_app_user_student') = 0,
    'ALTER TABLE App_User ADD CONSTRAINT fk_app_user_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID) ON UPDATE CASCADE ON DELETE SET NULL',
    'SELECT 1'
);
PREPARE migration_stmt FROM @ddl;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @ddl = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'App_User' AND INDEX_NAME = 'uq_app_user_teacher') = 0,
    'ALTER TABLE App_User ADD UNIQUE KEY uq_app_user_teacher (Teacher_ID)',
    'SELECT 1'
);
PREPARE migration_stmt FROM @ddl;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @ddl = IF(
    (SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'App_User' AND INDEX_NAME = 'uq_app_user_student') = 0,
    'ALTER TABLE App_User ADD UNIQUE KEY uq_app_user_student (Student_ID)',
    'SELECT 1'
);
PREPARE migration_stmt FROM @ddl;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

INSERT IGNORE INTO `Class` (Class_ID, Class_Name, Section, Academic_Year, Room_Number)
VALUES (1, 'Class 6', 'A', '2026', 'Demo Room 1'),
       (2, 'Class 7', 'A', '2026', 'Demo Room 2'),
       (3, 'Class 8', 'B', '2026', 'Demo Room 3'),
       (4, 'Class 9', 'A', '2026', 'Demo Room 4'),
       (5, 'Class 10', 'B', '2026', 'Demo Room 5');

INSERT IGNORE INTO Teacher (Teacher_ID, Full_Name, Qualification, Specialization, Phone_Number, Email, Joining_Date)
VALUES (201, 'Demo Teacher 201', 'MSc', 'Mathematics', '0000000000', 'teacher201@example.test', '2020-01-10'),
       (202, 'Demo Teacher 202', 'MSc', 'English', '0000000000', 'teacher202@example.test', '2019-03-15'),
       (203, 'Demo Teacher 203', 'BSc', 'Physics', '0000000000', 'teacher203@example.test', '2021-06-20'),
       (204, 'Demo Teacher 204', 'MSc', 'Chemistry', '0000000000', 'teacher204@example.test', '2018-08-12'),
       (205, 'Demo Teacher 205', 'BSc', 'Biology', '0000000000', 'teacher205@example.test', '2022-02-05'),
       (4567, 'Showcase Teacher', 'Demo Qualification', 'General', '0000000000', 'teacher4567@example.test', '2025-01-01');

INSERT IGNORE INTO Teacher_Class (Teacher_ID, Class_ID)
VALUES (4567, 1), (4567, 2), (4567, 3), (4567, 4), (4567, 5),
       (201, 1), (202, 2), (203, 3), (204, 4), (205, 5);

INSERT IGNORE INTO Student
    (Student_ID, Full_Name, DOB, Gender, Address, Guardian_Name, Guardian_Phone, Admission_Date, Status, Class_ID)
VALUES (2510006, 'Demo Student 01', '2013-05-12', 'Male', 'Demo Address 01', 'Demo Guardian 01', '0000000001', '2025-01-10', 'Active', 1),
       (2510007, 'Demo Student 02', '2012-08-20', 'Female', 'Demo Address 02', 'Demo Guardian 02', '0000000002', '2025-01-12', 'Active', 2),
       (2510008, 'Demo Student 03', '2011-03-15', 'Male', 'Demo Address 03', 'Demo Guardian 03', '0000000003', '2025-01-15', 'Active', 3),
       (2510009, 'Demo Student 04', '2010-11-25', 'Female', 'Demo Address 04', 'Demo Guardian 04', '0000000004', '2025-01-20', 'Active', 4),
       (2510010, 'Demo Student 05', '2009-07-08', 'Male', 'Demo Address 05', 'Demo Guardian 05', '0000000005', '2025-01-25', 'Active', 5);

INSERT IGNORE INTO Guardian (Guardian_Name, Guardian_Phone, Student_ID)
VALUES ('Demo Guardian 01', '0000000001', 2510006),
       ('Demo Guardian 02', '0000000002', 2510007),
       ('Demo Guardian 03', '0000000003', 2510008),
       ('Demo Guardian 04', '0000000004', 2510009),
       ('Demo Guardian 05', '0000000005', 2510010);

INSERT IGNORE INTO Subject (Subject_ID, Subject_Name, Subject_Code, Credit_Hours)
VALUES (301, 'Mathematics', 'MATH101', 4.0),
       (302, 'English', 'ENG101', 3.0),
       (303, 'Physics', 'PHY101', 4.0),
       (304, 'Chemistry', 'CHEM101', 3.0),
       (305, 'Biology', 'BIO101', 3.0);

INSERT IGNORE INTO Attendance_Record (Student_ID, Class_ID, Attendance_Date, Attendance_Status)
VALUES (2510006, 1, '2026-01-05', 'Present'),
       (2510007, 2, '2026-01-05', 'Absent'),
       (2510008, 3, '2026-01-06', 'Present'),
       (2510009, 4, '2026-01-06', 'Late'),
       (2510010, 5, '2026-01-07', 'Present');

INSERT IGNORE INTO Examination (Exam_ID, Exam_Name, Exam_Date, Total_Marks, Academic_Term, Class_ID)
VALUES (501, 'First Term Exam', '2026-03-10', 100, 'First Term', 1),
       (502, 'First Term Exam', '2026-03-12', 100, 'First Term', 2),
       (503, 'Mid Term Exam', '2026-06-15', 100, 'Second Term', 3),
       (504, 'Final Exam', '2026-11-10', 100, 'Final Term', 4),
       (505, 'Final Exam', '2026-11-15', 100, 'Final Term', 5);

INSERT IGNORE INTO Result (Result_ID, Student_ID, Exam_ID, Subject_ID, Marks_Obtained, Grade, GPA, Remarks)
VALUES (601, 2510006, 501, 301, 85.00, 'A', 4.00, 'Excellent'),
       (602, 2510007, 502, 302, 78.00, 'A-', 3.70, 'Very Good'),
       (603, 2510008, 503, 303, 72.00, 'A-', 3.70, 'Very Good'),
       (604, 2510009, 504, 304, 90.00, 'A+', 5.00, 'Outstanding'),
       (605, 2510010, 505, 305, 65.00, 'B', 3.00, 'Good');

INSERT IGNORE INTO Fee_Payment (Payment_ID, Student_ID, Fee_Type, Amount, Payment_Date, Payment_Status)
VALUES (701, 2510006, 'Tuition Fee', 5000.00, '2026-01-05', 'Paid'),
       (702, 2510007, 'Admission Fee', 3000.00, '2026-01-06', 'Paid'),
       (703, 2510008, 'Tuition Fee', 5000.00, '2026-02-05', 'Pending'),
       (704, 2510009, 'Exam Fee', 1500.00, '2026-03-01', 'Paid'),
       (705, 2510010, 'Tuition Fee', 5000.00, '2026-04-05', 'Unpaid');

INSERT IGNORE INTO Subject_Assignment (Assignment_ID, Class_ID, Subject_ID, Teacher_ID)
VALUES (801, 1, 301, 201), (802, 2, 302, 202), (803, 3, 303, 203), (804, 4, 304, 204), (805, 5, 305, 205);

INSERT IGNORE INTO Exam_Log (Log_ID, Exam_ID, Exam_Name, Exam_Date, Total_Marks, Academic_Term, Class_ID, Deletion_DateTime)
VALUES (1, 501, 'First Term Exam', '2026-03-10', 100, 'First Term', 1, '2026-03-15 10:30:00'),
       (2, 502, 'First Term Exam', '2026-03-12', 100, 'First Term', 2, '2026-03-16 11:00:00'),
       (3, 503, 'Mid Term Exam', '2026-06-15', 100, 'Second Term', 3, '2026-06-20 12:15:00'),
       (4, 504, 'Final Exam', '2026-11-10', 100, 'Final Term', 4, '2026-11-20 09:30:00'),
       (5, 505, 'Final Exam', '2026-11-15', 100, 'Final Term', 5, '2026-11-21 14:00:00');
