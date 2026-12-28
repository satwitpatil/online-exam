<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Student Login — ExamPulse</title>
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card">
            <div class="auth-header-band bg-white border-bottom">
                <div class="brand-mark mx-auto mb-3"><i class="bi bi-mortarboard-fill"></i></div>
                <h4 class="fw-bold mb-1">Student Sign In</h4>
                <p class="small text-secondary mb-0">Access your available exams and score reports</p>
            </div>
            <div class="auth-body">
                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-exclamation-circle-fill"></i>
                        <span><c:out value="${requestScope.error}"/></span>
                    </div>
                </c:if>
                <c:if test="${param.registered == '1'}">
                    <div class="alert alert-success small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-check-circle-fill"></i>
                        <span>Account created! Sign in with your registered email and password.</span>
                    </div>
                </c:if>
                <c:if test="${param.error == 'auth'}">
                    <div class="alert alert-warning small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-lock-fill"></i>
                        <span>Please sign in to access your student dashboard.</span>
                    </div>
                </c:if>
                <c:if test="${param.loggedOut == '1'}">
                    <div class="alert alert-success small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-check-circle-fill"></i>
                        <span>You have been logged out securely.</span>
                    </div>
                </c:if>

                <form method="post" action="${pageContext.request.contextPath}/student-login" class="needs-validation" novalidate>
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">

                    <div class="mb-3">
                        <label for="email" class="form-label fw-semibold small">Email Address</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                            <input type="email" class="form-control" id="email" name="email"
                                   value="<c:out value='${requestScope.email}'/>"
                                   placeholder="you@college.edu" required autofocus>
                        </div>
                        <div class="invalid-feedback">Please enter a valid email address.</div>
                    </div>

                    <div class="mb-4">
                        <label for="studentPassword" class="form-label fw-semibold small">Password</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-key"></i></span>
                            <input type="password" class="form-control" id="studentPassword" name="password"
                                   placeholder="Enter your password" required>
                            <button type="button" class="btn btn-outline-secondary" data-toggle-password="studentPassword"
                                    aria-label="Show password">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                        <div class="invalid-feedback">Password is required.</div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Login to Dashboard
                    </button>
                </form>

                <div class="text-center small text-secondary mt-3">
                    New student?
                    <a href="${pageContext.request.contextPath}/student-register.jsp" class="text-primary-custom fw-semibold text-decoration-none">
                        Register here
                    </a>
                </div>

                <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top small">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none text-secondary">
                        <i class="bi bi-arrow-left me-1"></i>Back Home
                    </a>
                    <a href="${pageContext.request.contextPath}/admin-login.jsp" class="text-decoration-none text-secondary fw-medium">
                        Admin Login &rarr;
                    </a>
                </div>
            </div>
        </div>
    </div>
    <%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
