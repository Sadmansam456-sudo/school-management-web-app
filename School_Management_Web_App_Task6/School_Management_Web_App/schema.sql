CREATE DATABASE IF NOT EXISTS School
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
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

CREATE TABLE IF NOT EXISTS Student (
    Student_ID INT PRIMARY KEY,
    Full_Name VARCHAR(100) NOT NULL,
    DOB DATE NOT NULL,
    Gender ENUM('Male','Female','Other') NOT NULL,
    Address VARCHAR(250) NOT NULL,
    Guardian_Name VARCHAR(100) NOT NULL,
    Guardian_Phone VARCHAR(20) NOT NULL,
    Admission_Date DATE NOT NULL,
    Status ENUM('Active','Inactive','Graduated') NOT NULL DEFAULT 'Active',
    Class_ID INT NULL,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Updated_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_student_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Guardian (
    Guardian_Name VARCHAR(100) NOT NULL,
    Guardian_Phone VARCHAR(20) NOT NULL,
    Student_ID INT NOT NULL,
    PRIMARY KEY (Student_ID, Guardian_Name),
    CONSTRAINT fk_guardian_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Teacher_Class (
    Teacher_ID INT NOT NULL,
    Class_ID INT NOT NULL,
    PRIMARY KEY (Teacher_ID, Class_ID),
    CONSTRAINT fk_teacher_class_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_teacher_class_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Attendance_Record (
    Attendance_ID INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Class_ID INT NOT NULL,
    Attendance_Date DATE NOT NULL,
    Attendance_Status ENUM('Present','Absent','Late','Leave') NOT NULL,
    UNIQUE KEY uq_attendance_student_date (Student_ID, Attendance_Date),
    KEY ix_attendance_class_date (Class_ID, Attendance_Date),
    CONSTRAINT fk_attendance_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_attendance_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Examination (
    Exam_ID INT PRIMARY KEY,
    Exam_Name VARCHAR(30) NOT NULL,
    Exam_Date DATE NOT NULL,
    Total_Marks INT NOT NULL CHECK (Total_Marks > 0),
    Academic_Term VARCHAR(30) NOT NULL,
    Class_ID INT NOT NULL,
    CONSTRAINT fk_examination_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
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
    CONSTRAINT fk_result_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_result_exam FOREIGN KEY (Exam_ID) REFERENCES Examination (Exam_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_result_subject FOREIGN KEY (Subject_ID) REFERENCES Subject (Subject_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Fee_Payment (
    Payment_ID INT PRIMARY KEY,
    Student_ID INT NOT NULL,
    Fee_Type VARCHAR(100) NOT NULL,
    Amount DECIMAL(10,2) NOT NULL CHECK (Amount >= 0),
    Payment_Date DATE NOT NULL,
    Payment_Status VARCHAR(100) NOT NULL,
    CONSTRAINT fk_fee_payment_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Subject_Assignment (
    Assignment_ID INT PRIMARY KEY,
    Class_ID INT NOT NULL,
    Subject_ID INT NOT NULL,
    Teacher_ID INT NOT NULL,
    UNIQUE KEY uq_subject_assignment (Class_ID, Subject_ID, Teacher_ID),
    CONSTRAINT fk_subject_assignment_class FOREIGN KEY (Class_ID) REFERENCES `Class` (Class_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_subject_assignment_subject FOREIGN KEY (Subject_ID) REFERENCES Subject (Subject_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_subject_assignment_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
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

CREATE TABLE IF NOT EXISTS App_User (
    User_ID INT AUTO_INCREMENT PRIMARY KEY,
    Username VARCHAR(50) NOT NULL UNIQUE,
    Email VARCHAR(100) NOT NULL UNIQUE,
    Password_Hash VARCHAR(255) NOT NULL,
    Role ENUM('admin','teacher','student','pending') NOT NULL DEFAULT 'pending',
    Teacher_ID INT NULL UNIQUE,
    Student_ID INT NULL UNIQUE,
    Created_At TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_app_user_teacher FOREIGN KEY (Teacher_ID) REFERENCES Teacher (Teacher_ID)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_app_user_student FOREIGN KEY (Student_ID) REFERENCES Student (Student_ID)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB;

-- Create a dedicated least-privilege application account.
-- Change the password before running this statement.
CREATE USER IF NOT EXISTS 'school_app'@'localhost' IDENTIFIED BY 'CHANGE_THIS_PASSWORD';
GRANT SELECT, INSERT, UPDATE, DELETE ON School.* TO 'school_app'@'localhost';
FLUSH PRIVILEGES;
