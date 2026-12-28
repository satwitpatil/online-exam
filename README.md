# ExamPulse — Online Examination System

A complete, responsive, database-driven **Online Examination System** built with **Advanced Java (JDK 17, Jakarta Servlets 6.0, JSP, JSTL 3.0, JDBC)**, **MySQL 8**, **Bootstrap 5**, and **Apache Tomcat 10.1** following strict **MVC architecture**.

---

## Key Features

### Admin Module
- Secure Admin Login & Logout (session fixation protection + CSRF-protected POST logout).
- Dashboard with live MySQL KPI statistics: **Total Students**, **Total Questions**, **Total Exams**, **Total Submissions**, active exams count, average percentage, and recent submissions.
- Full **Exam Management**: create, edit, activate/deactivate, and delete exams (duration, pass %, description).
- Full **Question Bank Management**: filter by exam, search keywords, add new MCQs (4 options + correct answer + marks), edit existing questions, and delete questions.
- **Registered Students** directory with search, roll number, department, attempt count, and average score.
- **Student Examination Results** with filtering, search, and detailed answer-by-answer printable scorecards.

### Student Module
- Student Registration with roll number, email, department, optional phone, and server-side + client-side validation.
- Secure Student Login & Logout.
- Personal Dashboard with pending/completed counts, average score, best score, available exams, and recent attempts.
- **Available Exams** catalog with question count, total marks, duration, pass mark, and live attempt status.
- **Live Examination Interface**:
  - Distraction-free sticky dark header with live **countdown timer** synced with the server start time (refreshing the page will NOT reset the timer).
  - Timer shifts to amber under 5 minutes and pulsing red under 1 minute.
  - **Automatic submission** when the timer reaches `00:00` (backed by server-side elapsed-time check).
  - Question Navigator palette (Answered / Marked for Review / Unanswered / Current), Previous/Next navigation, Clear Choice, and Mark for Review.
  - Progress bar and submit confirmation modal.
  - In-progress answers preserved in `sessionStorage` on accidental refresh and cleared on submit.
  - **Single-attempt enforcement**: checked before starting, enforced in an ACID database transaction (`SELECT ... FOR UPDATE`), and backed by a `UNIQUE KEY (student_id, exam_id)` constraint.
- **Result Calculation & History**:
  - Automatic server-side evaluation against MySQL `questions`.
  - Shows total questions, attempted, unanswered, correct answers, incorrect answers, final marks, percentage, and `PASS`/`FAIL` status.
  - **Correct answers are NEVER sent or shown until after submission** (the attempt SQL query explicitly omits `correct_option`).
  - View previous exam results anytime with print-friendly detailed review.

### Security Highlights
- **Password Hashing**: Salted `PBKDF2WithHmacSHA256` (65,536 iterations, 16-byte random salt, constant-time `MessageDigest.isEqual` verification).
- **SQL Injection Prevention**: `PreparedStatement` with parameterized queries across every DAO.
- **Role-Based Access Control**: `AuthFilter` protects `/admin/*` and `/student/*`, sends `403` for cross-role access, and disables browser caching (`no-store`) so Back-button cannot leak private pages after logout.
- **CSRF Protection**: `CsrfFilter` validates a per-session synchronizer token (`_csrf`) on every `POST` request.
- **XSS Prevention**: All dynamic values escaped with JSTL `<c:out>`.
- **Session Fixation Mitigation**: Session ID rotated upon every login; password hashes removed from session objects.
- **Error Handling**: Custom `403`, `404`, and `500` error pages prevent leaking stack traces.

---

## Project Structure (MVC)

```text
online exam/
├── pom.xml                                        # Maven WAR build (JDK 17, Tomcat 10.1)
├── database/
│   └── online_exam_system.sql                     # Full MySQL 8 schema (6 tables) + starter seed data
└── src/main/
    ├── java/com/exam/
    │   ├── util/                                  # DBConnection, PasswordUtil, ValidationUtil, AppConstants
    │   ├── model/                                 # Admin, Student, Exam, Question, ExamResult, StudentAnswer, DashboardStats
    │   ├── dao/                                   # AdminDAO, StudentDAO, ExamDAO, QuestionDAO, ExamResultDAO, StudentAnswerDAO
    │   ├── filter/                                # EncodingFilter, CsrfFilter, AuthFilter
    │   └── controller/
    │       ├── common/                            # LogoutServlet
    │       ├── admin/                             # AdminLogin, AdminDashboard, AdminExam, AdminQuestion, AdminStudent, AdminResult
    │       └── student/                           # StudentRegister, StudentLogin, StudentDashboard, StudentExams, StartExam, SubmitExam, StudentResults, ResultDetail
    ├── resources/
    │   └── db.properties                          # MySQL JDBC configuration
    └── webapp/
        ├── index.jsp                              # Public landing page
        ├── admin-login.jsp                        # Admin login page
        ├── student-login.jsp                      # Student login page
        ├── student-register.jsp                   # Student registration page
        ├── META-INF/context.xml                   # Context path (/online-exam-system)
        ├── assets/
        │   ├── css/style.css                      # Unified responsive design system + print styles
        │   └── js/
        │       ├── app.js                         # Sidebar toggle, password toggles, form validation, confirm dialogs
        │       └── exam.js                        # Timer, palette, mark-for-review, auto-submit
        └── WEB-INF/
            ├── web.xml                            # Jakarta EE 6.0 descriptor, session & error pages
            ├── includes/                          # head.jspf, scripts.jspf, flash.jspf, sidebars
            └── views/
                ├── admin/                         # dashboard, exams, exam-form, questions, question-form, students, results, result-detail
                ├── student/                       # dashboard, exams, take-exam, results, result-detail
                └── error/                         # 403.jsp, 404.jsp, 500.jsp
```

---

## Database Schema (`online_exam_system`)

The SQL script creates 6 normalized InnoDB tables with primary keys, foreign keys, `CHECK` constraints, unique constraints, and indexes:

1. `admins` — Administrator accounts (`admin_id` PK, unique `username` & `email`).
2. `students` — Student accounts (`student_id` PK, unique `email` & `roll_number`).
3. `exams` — Examinations (`exam_id` PK, `created_by` FK → `admins.admin_id`).
4. `questions` — Multiple-choice questions (`question_id` PK, `exam_id` FK → `exams.exam_id` ON DELETE CASCADE).
5. `exam_results` — Submission summaries (`result_id` PK, FKs → `students` & `exams`, `UNIQUE(student_id, exam_id)` prevents duplicate attempts).
6. `student_answers` — Per-question answers for post-submission review (`answer_id` PK, FKs → `exam_results` & `questions`).

---

## Prerequisites

Your machine already has **JDK 17** (`C:\Program Files\Java\jdk-17`) and **MySQL Server 8.0 / Workbench** installed. You will also need:

1. **Apache Maven 3.9+** — https://maven.apache.org/download.cgi  
   *(Optional if using Eclipse's built-in Maven / m2e.)*
2. **Apache Tomcat 10.1.x** (important: choose **10.1**, NOT 9, because this project uses `jakarta.servlet.*`) — https://tomcat.apache.org/download-10.cgi  
   Download the **64-bit Windows zip** and extract it to e.g. `C:\apache-tomcat-10.1`.

---

## Step 1: Set Up MySQL Database

1. Open **MySQL Workbench** (or MySQL Command Line Client) and connect to your local MySQL 8.0 server.
2. Open and execute the entire script:
   ```text
   database/online_exam_system.sql
   ```
3. Verify the database and all 6 tables exist:
   ```sql
   USE online_exam_system;
   SHOW TABLES;
   ```
   You should see: `admins`, `exam_results`, `exams`, `questions`, `student_answers`, `students`.

### Default Admin Credentials (Starter Seed)
- **Username**: `admin` *(or email: `admin@examportal.com`)*
- **Password**: `Admin@123`

> **Tip:** To generate a new PBKDF2 password hash for any admin password:
> ```bash
> java -cp target/classes com.exam.util.PasswordUtil "YourStrongPassword"
> ```
> Then update `admins.password_hash` in MySQL.

The script also seeds 3 starter exams (*Core Java Programming Fundamentals*, *DBMS & SQL Essentials*, and *Advanced Java: Servlets & JSP*) with 20 real MCQs so you can test the entire exam flow immediately. All application data is read live from MySQL.

---

## Step 2: Configure Database Credentials

Edit `src/main/resources/db.properties` to match your local MySQL username and password:

```properties
db.url=jdbc:mysql://localhost:3306/online_exam_system?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8
db.username=root
db.password=YOUR_MYSQL_PASSWORD
db.driver=com.mysql.cj.jdbc.Driver
```

Alternatively, you can leave `db.properties` untouched and set environment variables before starting Tomcat:
- `EXAM_DB_URL`
- `EXAM_DB_USER`
- `EXAM_DB_PASSWORD`

---

## Step 3: Build & Deploy on Apache Tomcat 10.1

### Option A: Maven CLI + Tomcat 10.1 (Fastest)

1. From the project root (`c:\Users\navee\Downloads\online exam`), build the WAR:
   ```powershell
   mvn clean package
   ```
   This generates `target\online-exam-system.war` (with `mysql-connector-j` and `JSTL 3.0` automatically bundled inside `WEB-INF\lib`).

2. Copy the WAR into Tomcat's `webapps` folder:
   ```powershell
   Copy-Item "target\online-exam-system.war" "C:\apache-tomcat-10.1\webapps\"
   ```

3. Start Apache Tomcat:
   ```powershell
   C:\apache-tomcat-10.1\bin\startup.bat
   ```
   *(Make sure `JAVA_HOME` points to `C:\Program Files\Java\jdk-17`.)*

4. Open your browser:
   ```text
   http://localhost:8080/online-exam-system/
   ```

5. To stop Tomcat later:
   ```powershell
   C:\apache-tomcat-10.1\bin\shutdown.bat
   ```

### Option B: Eclipse IDE for Enterprise Java

1. Open **Eclipse** → **File → Import → Maven → Existing Maven Projects**.
2. Browse to `c:\Users\navee\Downloads\online exam` and click **Finish**.
3. Wait for Maven to download dependencies.
4. Open the **Servers** tab → click **No servers are available...** → select **Apache → Tomcat v10.1 Server** → point to `C:\apache-tomcat-10.1`.
5. Right-click the project → **Run As → Run on Server** → select Tomcat v10.1.
6. Eclipse launches the app at `http://localhost:8080/online-exam-system/`.

### Option C: VS Code

1. Install extensions:
   - **Extension Pack for Java** (Microsoft)
   - **Maven for Java** (Microsoft)
   - **Community Server Connectors** (Red Hat)
2. Open the folder `c:\Users\navee\Downloads\online exam` in VS Code.
3. Build via Maven sidebar (`package` lifecycle) or terminal (`mvn clean package`).
4. In the **Servers** panel (from Community Server Connectors), add **Apache Tomcat 10.1** pointing to `C:\apache-tomcat-10.1`.
5. Start the server, right-click it → **Add Deployment → File** → choose `target/online-exam-system.war`.
6. Open `http://localhost:8080/online-exam-system/`.

---

## Step 4: Manual Testing Checklist

1. **Admin Flow**
   - Log in at `/admin-login.jsp` with `Admin` / `Admin@123`.
   - Verify Dashboard shows live counts (`0` students, `20` questions, `3` exams, `0` submissions initially).
   - Create a new exam, edit it, toggle active/inactive, and delete a test exam.
   - Add a new MCQ question, filter by exam, edit it, and delete it.
2. **Student Flow**
   - Register a new student at `/student-register.jsp`.
   - Try registering again with the same email or roll number → verify validation error.
   - Log in at `/student-login.jsp` and verify Student Dashboard loads.
   - Open **Available Exams** and click **Start Examination**.
3. **Examination & Security Flow**
   - Inspect page source of `take-exam.jsp` → confirm `correctOption` is NOT present anywhere.
   - Select answers, click **Mark for Review**, use **Next / Previous / Question Palette**, and refresh page → verify timer does NOT reset.
   - Try visiting `/admin/dashboard` while logged in as a student → verify `403 Forbidden`.
   - Submit the exam (and also test waiting for timer auto-submit on a 1-minute exam).
   - Verify scorecard shows total questions, attempted, correct, incorrect, marks, percentage, `PASS`/`FAIL`, and full answer review.
   - Try revisiting `/student/exam/start?examId=<id>` → verify it redirects to your saved result instead of allowing a re-attempt.
   - Log out and press Browser Back → verify protected pages do not reload from cache.
4. **Admin Review Flow**
   - Log back in as Admin → confirm **Total Students** and **Total Submissions** incremented.
   - Check **Registered Students** and **Exam Results → Details** to inspect the student's scorecard.

---

## Troubleshooting

| Issue | Solution |
| --- | --- |
| `404` or startup errors with `javax.servlet` | Make sure you are running **Apache Tomcat 10.1.x** (not Tomcat 9). |
| `Access denied for user 'root'@'localhost'` | Update `db.password` in `src/main/resources/db.properties` and rebuild. |
| `Unknown database 'online_exam_system'` | Run `database/online_exam_system.sql` in MySQL Workbench. |
| `Port 8080 already in use` | Stop other services on 8080 or change the `<Connector port="8080">` in `Tomcat/conf/server.xml`. |
| `403 Invalid or expired security token` | Refresh the page so a fresh CSRF token is issued before submitting the form. |
| `JAVA_HOME is not defined` | Set `JAVA_HOME` to `C:\Program Files\Java\jdk-17` in Windows Environment Variables. |

---

## License

Developed as an Advanced Java Web Development academic mini-project.
