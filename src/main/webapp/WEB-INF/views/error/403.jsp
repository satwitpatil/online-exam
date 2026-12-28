<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>403 Forbidden — ExamPulse</title>
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card text-center p-5">
            <div class="display-3 fw-bold text-danger mb-2">403</div>
            <h4 class="fw-bold mb-2">Access Denied</h4>
            <p class="text-secondary small mb-4">
                You do not have permission to access this resource or your session security token expired. Please return and try again.
            </p>
            <a href="${pageContext.request.contextPath}/index.jsp" class="btn btn-primary px-4">
                <i class="bi bi-house me-1"></i> Return Home
            </a>
        </div>
    </div>
</body>
</html>
