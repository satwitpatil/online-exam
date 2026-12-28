<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>ExamPulse — Online Examination System</title>
</head>
<body>
    <nav class="navbar navbar-expand-lg navbar-landing sticky-top py-3">
        <div class="container">
            <a class="navbar-brand d-flex align-items-center gap-2 fw-bold text-dark" href="${pageContext.request.contextPath}/index.jsp">
                <span class="brand-mark"><i class="bi bi-mortarboard-fill"></i></span>
                <span>ExamPulse</span>
            </a>
            <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
                <span class="navbar-toggler-icon"></span>
            </button>
            <div class="collapse navbar-collapse" id="mainNav">
                <ul class="navbar-nav ms-auto align-items-lg-center gap-2 mt-3 mt-lg-0">
                    <li class="nav-item">
                        <a class="nav-link fw-medium text-secondary" href="#features">Features</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link fw-medium text-secondary" href="#portals">Portals</a>
                    </li>
                    <li class="nav-item">
                        <a class="btn btn-outline-primary btn-sm px-3" href="${pageContext.request.contextPath}/admin-login.jsp">
                            <i class="bi bi-shield-lock me-1"></i> Admin Login
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="btn btn-primary btn-sm px-3" href="${pageContext.request.contextPath}/student-login.jsp">
                            <i class="bi bi-person-circle me-1"></i> Student Login
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <section class="hero-section">
        <div class="container">
            <div class="row align-items-center g-5">
                <div class="col-lg-6">
                    <div class="hero-badge mb-3">
                        <i class="bi bi-lightning-charge-fill"></i>
                        <span>Advanced Java &bull; JSP &bull; Servlets &bull; MySQL</span>
                    </div>
                    <h1 class="hero-title mb-3">
                        Modern, Secure <span class="text-primary-custom">Online Examination</span> Platform
                    </h1>
                    <p class="lead text-secondary mb-4">
                        Conduct timed multiple-choice exams with automatic grading, instant detailed results, role-based access control, and full MySQL-backed administration.
                    </p>
                    <div class="d-flex flex-wrap gap-3">
                        <a href="${pageContext.request.contextPath}/student-register.jsp" class="btn btn-primary btn-lg px-4">
                            <i class="bi bi-person-plus me-2"></i>Register as Student
                        </a>
                        <a href="${pageContext.request.contextPath}/student-login.jsp" class="btn btn-outline-primary btn-lg px-4">
                            <i class="bi bi-box-arrow-in-right me-2"></i>Sign In
                        </a>
                    </div>
                    <div class="d-flex flex-wrap gap-4 mt-4 pt-2 text-muted small fw-medium">
                        <span><i class="bi bi-check-circle-fill text-success me-1"></i>Server-synced Countdown Timer</span>
                        <span><i class="bi bi-check-circle-fill text-success me-1"></i>PBKDF2 Password Hashing</span>
                        <span><i class="bi bi-check-circle-fill text-success me-1"></i>Single-Attempt Enforcement</span>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="hero-preview-card">
                        <div class="d-flex align-items-center justify-content-between mb-3 pb-3 border-bottom">
                            <div>
                                <div class="small text-muted fw-semibold">Live Assessment Flow</div>
                                <div class="fw-bold">Core Java Programming</div>
                            </div>
                            <span class="badge bg-dark rounded-pill px-3 py-2">
                                <i class="bi bi-clock me-1"></i>14:32
                            </span>
                        </div>
                        <p class="fw-semibold mb-3">
                            Which JDBC interface prevents SQL injection via parameterized queries?
                        </p>
                        <div class="review-option"><span class="fw-semibold text-muted me-2">A.</span> Statement</div>
                        <div class="review-option is-correct">
                            <span><strong class="me-2">B.</strong> PreparedStatement</span>
                            <i class="bi bi-check-circle-fill text-success"></i>
                        </div>
                        <div class="review-option"><span class="fw-semibold text-muted me-2">C.</span> ResultSet</div>
                        <div class="review-option"><span class="fw-semibold text-muted me-2">D.</span> DriverManager</div>
                        <div class="mt-3 pt-2 d-flex justify-content-between align-items-center text-muted small">
                            <span><i class="bi bi-shield-check text-primary-custom me-1"></i>Correct answers revealed only after submission</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <section id="features" class="py-5 my-3">
        <div class="container">
            <div class="text-center mb-5">
                <h2 class="fw-bold">Engineered for Academic Reliability</h2>
                <p class="text-secondary mb-0">Built with clean MVC architecture, Jakarta Servlets, PreparedStatements, and responsive Bootstrap 5 UI.</p>
            </div>
            <div class="row g-4">
                <div class="col-md-6 col-lg-3">
                    <div class="feature-card">
                        <div class="feature-icon bg-primary-soft"><i class="bi bi-stopwatch"></i></div>
                        <h5 class="fw-bold">Smart Exam Timer</h5>
                        <p class="text-secondary small mb-0">Countdown stays synced with the server and auto-submits when time runs out—even if a page is refreshed.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="feature-card">
                        <div class="feature-icon" style="background: var(--success-soft); color: var(--success);"><i class="bi bi-calculator"></i></div>
                        <h5 class="fw-bold">Instant Auto-Grading</h5>
                        <p class="text-secondary small mb-0">Transactional server-side evaluation computes marks, percentage, pass/fail status, and answer review immediately.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="feature-card">
                        <div class="feature-icon" style="background: var(--warning-soft); color: var(--warning);"><i class="bi bi-shield-lock"></i></div>
                        <h5 class="fw-bold">Hardened Security</h5>
                        <p class="text-secondary small mb-0">Salted PBKDF2 hashing, CSRF tokens, role-based filters, session rotation, XSS escaping, and parameterized SQL.</p>
                    </div>
                </div>
                <div class="col-md-6 col-lg-3">
                    <div class="feature-card">
                        <div class="feature-icon" style="background: #e0f2fe; color: #0284c7;"><i class="bi bi-kanban"></i></div>
                        <h5 class="fw-bold">Complete Admin Suite</h5>
                        <p class="text-secondary small mb-0">Create exams, manage MCQ banks, track registered students, and inspect detailed result breakdowns in real time.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <section id="portals" class="py-5 bg-white border-top">
        <div class="container">
            <div class="row g-4">
                <div class="col-md-6">
                    <div class="portal-card">
                        <div class="d-flex align-items-center gap-3 mb-3">
                            <div class="stat-icon bg-primary-soft"><i class="bi bi-person-workspace"></i></div>
                            <div>
                                <h4 class="fw-bold mb-0">Student Portal</h4>
                                <div class="text-muted small">Take exams &amp; review your scores</div>
                            </div>
                        </div>
                        <p class="text-secondary small mb-4">
                            Register with your roll number, browse active exams, navigate MCQs with a live question palette, and view full historical scorecards.
                        </p>
                        <div class="d-flex flex-wrap gap-2">
                            <a href="${pageContext.request.contextPath}/student-login.jsp" class="btn btn-primary">Student Login</a>
                            <a href="${pageContext.request.contextPath}/student-register.jsp" class="btn btn-outline-primary">Create Account</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-6">
                    <div class="portal-card">
                        <div class="d-flex align-items-center gap-3 mb-3">
                            <div class="stat-icon" style="background: #0f172a; color: #fff;"><i class="bi bi-shield-check"></i></div>
                            <div>
                                <h4 class="fw-bold mb-0">Admin Console</h4>
                                <div class="text-muted small">Manage exams, questions &amp; results</div>
                            </div>
                        </div>
                        <p class="text-secondary small mb-4">
                            Monitor live statistics across students, exams, and submissions. Add, update, or delete questions and inspect every student's exam performance.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin-login.jsp" class="btn btn-dark px-4">
                            <i class="bi bi-box-arrow-in-right me-1"></i> Open Admin Console
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <footer class="py-4 border-top bg-light">
        <div class="container d-flex flex-column flex-sm-row justify-content-between align-items-center gap-2 small text-muted">
            <span>&copy; 2026 ExamPulse &mdash; Online Examination System</span>
            <span>Advanced Java Web Development Mini Project (Tomcat 10.1 &bull; MySQL 8)</span>
        </div>
    </footer>

    <%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
