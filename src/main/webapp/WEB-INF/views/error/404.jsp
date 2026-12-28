<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>404 Not Found — ExamPulse</title>
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card text-center p-5">
            <div class="display-3 fw-bold text-primary-custom mb-2">404</div>
            <h4 class="fw-bold mb-2">Page Not Found</h4>
            <p class="text-secondary small mb-4">
                The page you are looking for does not exist or may have been moved.
            </p>
            <a href="${pageContext.request.contextPath}/index.jsp" class="btn btn-primary px-4">
                <i class="bi bi-house me-1"></i> Return Home
            </a>
        </div>
    </div>
</body>
</html>
