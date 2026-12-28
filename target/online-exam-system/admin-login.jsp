<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Admin Login — ExamPulse</title>
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card">
            <div class="auth-header-band auth-header-admin">
                <div class="brand-mark mx-auto mb-3"><i class="bi bi-shield-lock-fill"></i></div>
                <h4 class="fw-bold mb-1">Admin Console</h4>
                <p class="small text-light opacity-75 mb-0">Sign in to manage exams, questions &amp; results</p>
            </div>
            <div class="auth-body">
                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-exclamation-circle-fill"></i>
                        <span><c:out value="${requestScope.error}"/></span>
                    </div>
                </c:if>
                <c:if test="${param.error == 'auth'}">
                    <div class="alert alert-warning small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-lock-fill"></i>
                        <span>Please sign in as an administrator to continue.</span>
                    </div>
                </c:if>
                <c:if test="${param.loggedOut == '1'}">
                    <div class="alert alert-success small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-check-circle-fill"></i>
                        <span>You have been logged out securely.</span>
                    </div>
                </c:if>

                <form method="post" action="${pageContext.request.contextPath}/admin-login" class="needs-validation" novalidate>
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">

                    <div class="mb-3">
                        <label for="identifier" class="form-label fw-semibold small">Username or Email</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-person"></i></span>
                            <input type="text" class="form-control" id="identifier" name="identifier"
                                   value="<c:out value='${requestScope.identifier}'/>"
                                   placeholder="admin or admin@examportal.com" required autofocus>
                        </div>
                        <div class="invalid-feedback">Please enter your username or email.</div>
                    </div>

                    <div class="mb-4">
                        <label for="adminPassword" class="form-label fw-semibold small">Password</label>
                        <div class="input-group">
                            <span class="input-group-text"><i class="bi bi-key"></i></span>
                            <input type="password" class="form-control" id="adminPassword" name="password"
                                   placeholder="Enter your password" required>
                            <button type="button" class="btn btn-outline-secondary" data-toggle-password="adminPassword"
                                    aria-label="Show password">
                                <i class="bi bi-eye"></i>
                            </button>
                        </div>
                        <div class="invalid-feedback">Password is required.</div>
                    </div>

                    <button type="submit" class="btn btn-dark w-100 py-2 fw-semibold rounded-3">
                        <i class="bi bi-box-arrow-in-right me-1"></i> Sign In to Admin Panel
                    </button>
                </form>

                <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top small">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none text-secondary">
                        <i class="bi bi-arrow-left me-1"></i>Back Home
                    </a>
                    <a href="${pageContext.request.contextPath}/student-login.jsp" class="text-decoration-none text-primary-custom fw-semibold">
                        Student Login &rarr;
                    </a>
                </div>
            </div>
        </div>
    </div>
    <%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
