<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Student Registration — ExamPulse</title>
</head>
<body>
    <div class="auth-wrapper">
        <div class="auth-card auth-card-wide">
            <div class="auth-header-band bg-white border-bottom">
                <div class="brand-mark mx-auto mb-3"><i class="bi bi-person-plus-fill"></i></div>
                <h4 class="fw-bold mb-1">Create Student Account</h4>
                <p class="small text-secondary mb-0">Register once to take examinations and track your progress</p>
            </div>
            <div class="auth-body">
                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger small d-flex align-items-center gap-2 py-2" role="alert">
                        <i class="bi bi-exclamation-circle-fill"></i>
                        <span><c:out value="${requestScope.error}"/></span>
                    </div>
                </c:if>

                <form method="post" action="${pageContext.request.contextPath}/student-register" class="needs-validation" novalidate>
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label for="fullName" class="form-label fw-semibold small">Full Name <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="fullName" name="fullName"
                                   value="<c:out value='${requestScope.fullName}'/>"
                                   minlength="2" maxlength="100" placeholder="e.g. Aarav Sharma" required>
                            <div class="invalid-feedback">Enter your full name (2–100 chars).</div>
                        </div>

                        <div class="col-md-6">
                            <label for="rollNumber" class="form-label fw-semibold small">Roll Number <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="rollNumber" name="rollNumber"
                                   value="<c:out value='${requestScope.rollNumber}'/>"
                                   pattern="[A-Za-z0-9\-_/]{2,30}" placeholder="e.g. CE2026-042" required>
                            <div class="invalid-feedback">Use 2–30 letters, digits, -, _, or /.</div>
                        </div>

                        <div class="col-md-6">
                            <label for="email" class="form-label fw-semibold small">Email Address <span class="text-danger">*</span></label>
                            <input type="email" class="form-control" id="email" name="email"
                                   value="<c:out value='${requestScope.email}'/>"
                                   maxlength="120" placeholder="you@college.edu" required>
                            <div class="invalid-feedback">Enter a valid email address.</div>
                        </div>

                        <div class="col-md-6">
                            <label for="phone" class="form-label fw-semibold small">Phone Number</label>
                            <input type="tel" class="form-control" id="phone" name="phone"
                                   value="<c:out value='${requestScope.phone}'/>"
                                   pattern="[0-9+\-\s]{7,20}" placeholder="Optional">
                            <div class="invalid-feedback">Enter a valid phone number (7–20 digits).</div>
                        </div>

                        <div class="col-12">
                            <label for="department" class="form-label fw-semibold small">Department <span class="text-danger">*</span></label>
                            <select class="form-select" id="department" name="department" required>
                                <option value="">Select your department</option>
                                <option value="Computer Engineering" ${requestScope.department == 'Computer Engineering' ? 'selected' : ''}>Computer Engineering</option>
                                <option value="Information Technology" ${requestScope.department == 'Information Technology' ? 'selected' : ''}>Information Technology</option>
                                <option value="Artificial Intelligence & Data Science" ${requestScope.department == 'Artificial Intelligence & Data Science' ? 'selected' : ''}>Artificial Intelligence &amp; Data Science</option>
                                <option value="Electronics & Telecommunication" ${requestScope.department == 'Electronics & Telecommunication' ? 'selected' : ''}>Electronics &amp; Telecommunication</option>
                                <option value="Mechanical Engineering" ${requestScope.department == 'Mechanical Engineering' ? 'selected' : ''}>Mechanical Engineering</option>
                                <option value="Civil Engineering" ${requestScope.department == 'Civil Engineering' ? 'selected' : ''}>Civil Engineering</option>
                                <option value="Other" ${requestScope.department == 'Other' ? 'selected' : ''}>Other</option>
                            </select>
                            <div class="invalid-feedback">Please select your department.</div>
                        </div>

                        <div class="col-md-6">
                            <label for="regPassword" class="form-label fw-semibold small">Password <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <input type="password" class="form-control" id="regPassword" name="password"
                                       minlength="8" maxlength="100" placeholder="Min 8 characters" required>
                                <button type="button" class="btn btn-outline-secondary" data-toggle-password="regPassword">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <div class="invalid-feedback">Minimum 8 characters required.</div>
                        </div>

                        <div class="col-md-6">
                            <label for="confirmPassword" class="form-label fw-semibold small">Confirm Password <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                                       minlength="8" maxlength="100" placeholder="Re-enter password" required>
                                <button type="button" class="btn btn-outline-secondary" data-toggle-password="confirmPassword">
                                    <i class="bi bi-eye"></i>
                                </button>
                            </div>
                            <div class="invalid-feedback">Passwords must match.</div>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold mt-4">
                        <i class="bi bi-check2-circle me-1"></i> Register Account
                    </button>
                </form>

                <div class="d-flex justify-content-between align-items-center mt-4 pt-3 border-top small">
                    <a href="${pageContext.request.contextPath}/index.jsp" class="text-decoration-none text-secondary">
                        <i class="bi bi-arrow-left me-1"></i>Back Home
                    </a>
                    <span class="text-secondary">
                        Already registered?
                        <a href="${pageContext.request.contextPath}/student-login.jsp" class="text-primary-custom fw-semibold text-decoration-none">Sign In</a>
                    </span>
                </div>
            </div>
        </div>
    </div>
    <%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
