-- =====================================================================
-- Online Examination System - MySQL Database Schema & Starter Seed Data
-- Database Name: online_exam_system
-- Compatible with: MySQL 8.0+
-- =====================================================================

-- Drop and recreate the database cleanly so re-running never throws
-- "Table already exists" errors.
DROP DATABASE IF EXISTS online_exam_system;

CREATE DATABASE online_exam_system
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE online_exam_system;

-- ---------------------------------------------------------------------
-- 1. admins
-- ---------------------------------------------------------------------
CREATE TABLE admins (
    admin_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    username       VARCHAR(50)  NOT NULL,
    email          VARCHAR(120) NOT NULL,
    password_hash  VARCHAR(255) NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_admins_username UNIQUE (username),
    CONSTRAINT uk_admins_email UNIQUE (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 2. students
-- ---------------------------------------------------------------------
CREATE TABLE students (
    student_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    email          VARCHAR(120) NOT NULL,
    roll_number    VARCHAR(30)  NOT NULL,
    department     VARCHAR(80)  NOT NULL,
    phone          VARCHAR(20)  NULL,
    password_hash  VARCHAR(255) NOT NULL,
    created_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_students_email UNIQUE (email),
    CONSTRAINT uk_students_roll UNIQUE (roll_number)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 3. exams
-- ---------------------------------------------------------------------
CREATE TABLE exams (
    exam_id           INT UNSIGNED  AUTO_INCREMENT PRIMARY KEY,
    title             VARCHAR(150)  NOT NULL,
    subject           VARCHAR(100)  NOT NULL,
    description       TEXT          NULL,
    duration_minutes  INT UNSIGNED  NOT NULL,
    pass_percentage   DECIMAL(5,2)  NOT NULL DEFAULT 40.00,
    is_active         TINYINT(1)    NOT NULL DEFAULT 1,
    created_by        INT UNSIGNED  NULL,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_exam_duration CHECK (duration_minutes >= 1 AND duration_minutes <= 360),
    CONSTRAINT chk_exam_pass_pct CHECK (pass_percentage >= 0.00 AND pass_percentage <= 100.00),
    CONSTRAINT fk_exams_admin FOREIGN KEY (created_by)
        REFERENCES admins(admin_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 4. questions
-- ---------------------------------------------------------------------
CREATE TABLE questions (
    question_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    exam_id         INT UNSIGNED NOT NULL,
    question_text   TEXT         NOT NULL,
    option_a        VARCHAR(500) NOT NULL,
    option_b        VARCHAR(500) NOT NULL,
    option_c        VARCHAR(500) NOT NULL,
    option_d        VARCHAR(500) NOT NULL,
    correct_option  CHAR(1)      NOT NULL,
    marks           INT UNSIGNED NOT NULL DEFAULT 1,
    created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_question_option CHECK (correct_option IN ('A', 'B', 'C', 'D')),
    CONSTRAINT chk_question_marks CHECK (marks >= 1 AND marks <= 100),
    CONSTRAINT fk_questions_exam FOREIGN KEY (exam_id)
        REFERENCES exams(exam_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    INDEX idx_questions_exam (exam_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 5. exam_results
-- Unique constraint uk_student_exam guarantees a student cannot submit
-- the same exam more than once even under concurrent requests.
-- ---------------------------------------------------------------------
CREATE TABLE exam_results (
    result_id            INT UNSIGNED    AUTO_INCREMENT PRIMARY KEY,
    student_id           INT UNSIGNED    NOT NULL,
    exam_id              INT UNSIGNED    NOT NULL,
    total_questions      INT UNSIGNED    NOT NULL,
    attempted_questions  INT UNSIGNED    NOT NULL,
    correct_answers      INT UNSIGNED    NOT NULL,
    incorrect_answers    INT UNSIGNED    NOT NULL,
    total_marks          INT UNSIGNED    NOT NULL,
    obtained_marks       INT UNSIGNED    NOT NULL,
    percentage           DECIMAL(5,2)    NOT NULL,
    status               ENUM('PASS', 'FAIL') NOT NULL,
    submitted_at         TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_student_exam UNIQUE (student_id, exam_id),
    CONSTRAINT fk_results_student FOREIGN KEY (student_id)
        REFERENCES students(student_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_results_exam FOREIGN KEY (exam_id)
        REFERENCES exams(exam_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    INDEX idx_results_submitted_at (submitted_at DESC),
    INDEX idx_results_exam (exam_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- 6. student_answers
-- Stores each student's answer per question for post-submission review.
-- ---------------------------------------------------------------------
CREATE TABLE student_answers (
    answer_id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    result_id        INT UNSIGNED NOT NULL,
    question_id      INT UNSIGNED NOT NULL,
    selected_option  CHAR(1)      NULL,
    is_correct       TINYINT(1)   NOT NULL DEFAULT 0,
    marks_awarded    INT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT chk_selected_option CHECK (selected_option IS NULL OR selected_option IN ('A', 'B', 'C', 'D')),
    CONSTRAINT uk_result_question UNIQUE (result_id, question_id),
    CONSTRAINT fk_answers_result FOREIGN KEY (result_id)
        REFERENCES exam_results(result_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_answers_question FOREIGN KEY (question_id)
        REFERENCES questions(question_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    INDEX idx_answers_result (result_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- Starter Seed Data
-- Default Admin Login:
--   Username: admin   (or Email: admin@examportal.com)
--   Password: Admin@123
-- Hash generated using com.exam.util.PasswordUtil (PBKDF2WithHmacSHA256)
-- Change this password before deploying to a shared/production server.
-- =====================================================================
INSERT INTO admins (full_name, username, email, password_hash)
VALUES (
    'System Administrator',
    'admin',
    'admin@examportal.com',
    '65536:6rC6Ksqt4f7ptghzAatOGw==:WPjZmUFUA8Nxp9iKr7hnhp7s0R/3M08Fg+e2QJUZ7/M='
);

-- Starter Exams
INSERT INTO exams (title, subject, description, duration_minutes, pass_percentage, is_active, created_by)
VALUES
(
    'Core Java Programming Fundamentals',
    'Java Programming',
    'Tests OOP concepts, exception handling, collections, multithreading, and JVM basics.',
    15,
    40.00,
    1,
    1
),
(
    'DBMS & SQL Essentials',
    'Database Management Systems',
    'Covers relational modeling, normalization, SQL joins, keys, and ACID transactions.',
    10,
    40.00,
    1,
    1
),
(
    'Advanced Java: Servlets & JSP',
    'Web Technologies',
    'Evaluates knowledge of Servlet lifecycle, HTTP sessions, JSP implicit objects, MVC, and JDBC.',
    10,
    40.00,
    1,
    1
);

-- Starter Questions for Exam 1: Core Java Programming Fundamentals (8 questions)
INSERT INTO questions (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks)
VALUES
(1, 'Which keyword is used to prevent a class from being inherited in Java?', 'static', 'final', 'abstract', 'private', 'B', 2),
(1, 'Which collection class does NOT allow duplicate elements and maintains insertion order?', 'HashSet', 'TreeSet', 'LinkedHashSet', 'ArrayList', 'C', 2),
(1, 'What is the size of an int variable in Java regardless of the underlying platform?', '16 bits', '32 bits', '64 bits', 'Depends on OS', 'B', 2),
(1, 'Which method of the Thread class is called to begin execution of a new thread?', 'run()', 'execute()', 'start()', 'init()', 'C', 2),
(1, 'Which exception is an unchecked exception in Java?', 'IOException', 'SQLException', 'ClassNotFoundException', 'NullPointerException', 'D', 2),
(1, 'Which OOP principle allows a subclass to provide a specific implementation of a superclass method?', 'Encapsulation', 'Method Overriding', 'Abstraction', 'Constructor Chaining', 'B', 2),
(1, 'Which memory area stores objects created using the new keyword?', 'Stack Memory', 'Heap Memory', 'Program Counter Register', 'Native Method Stack', 'B', 2),
(1, 'What is the return type of the hashCode() method defined in java.lang.Object?', 'long', 'String', 'int', 'boolean', 'C', 2);

-- Starter Questions for Exam 2: DBMS & SQL Essentials (6 questions)
INSERT INTO questions (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks)
VALUES
(2, 'Which normal form eliminates transitive functional dependency?', '1NF', '2NF', '3NF', 'Unnormalized Form', 'C', 2),
(2, 'Which SQL clause is used to filter aggregated group results?', 'WHERE', 'HAVING', 'ORDER BY', 'DISTINCT', 'B', 2),
(2, 'Which constraint ensures every foreign key value matches an existing primary key value or is NULL?', 'Domain Integrity', 'Entity Integrity', 'Referential Integrity', 'Check Integrity', 'C', 2),
(2, 'What does the I stand for in ACID transaction properties?', 'Indexing', 'Integrity', 'Isolation', 'Immutability', 'C', 2),
(2, 'Which SQL JOIN returns all rows from the left table and matched rows from the right table?', 'INNER JOIN', 'LEFT JOIN', 'RIGHT JOIN', 'CROSS JOIN', 'B', 2),
(2, 'Which command removes all rows from a table quickly while keeping its structure intact?', 'DROP TABLE', 'TRUNCATE TABLE', 'REMOVE TABLE', 'ALTER TABLE', 'B', 2);

-- Starter Questions for Exam 3: Advanced Java: Servlets & JSP (6 questions)
INSERT INTO questions (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks)
VALUES
(3, 'Which method in the Servlet lifecycle is invoked only once when the servlet is initialized?', 'service()', 'doGet()', 'init()', 'destroy()', 'C', 2),
(3, 'Which JDBC interface helps prevent SQL injection by using parameterized queries?', 'Statement', 'PreparedStatement', 'ResultSet', 'DriverManager', 'B', 2),
(3, 'In MVC architecture for Java web apps, which component primarily handles business logic and routing?', 'JSP View', 'Servlet Controller', 'CSS Stylesheet', 'SQL Table', 'B', 2),
(3, 'Which method retrieves an existing HttpSession without creating a new one if absent?', 'request.getSession()', 'request.getSession(true)', 'request.getSession(false)', 'request.createSession()', 'C', 2),
(3, 'Which scope in JSP/Servlet lasts for the entire web application until the server stops or reloads?', 'page', 'request', 'session', 'application', 'D', 2),
(3, 'What HTTP status code indicates that access to a resource is forbidden due to insufficient role permissions?', '401', '403', '404', '500', 'B', 2);
