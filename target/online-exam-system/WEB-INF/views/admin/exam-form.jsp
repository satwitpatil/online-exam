<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>${mode == 'edit' ? 'Edit' : 'Create'} Exam — Admin Console</title>
</head>
<body>
<c:set var="activeMenu" value="exams"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">${mode == 'edit' ? 'Edit Examination' : 'Create New Examination'}</h5>
                    <div class="text-muted small">Configure exam title, duration, passing criteria, and visibility</div>
                </div>
            </div>
            <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Back to Exams
            </a>
        </header>

        <main class="content-body">
            <div class="row justify-content-center">
                <div class="col-lg-8">
                    <div class="panel-card p-4">
                        <c:if test="${not empty requestScope.error}">
                            <div class="alert alert-danger small d-flex align-items-center gap-2 py-2">
                                <i class="bi bi-exclamation-circle-fill"></i>
                                <span><c:out value="${requestScope.error}"/></span>
                            </div>
                        </c:if>

                        <form method="post" action="${pageContext.request.contextPath}/admin/exams" class="needs-validation" novalidate>
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="save">
                            <c:if test="${mode == 'edit'}">
                                <input type="hidden" name="examId" value="${exam.examId}">
                            </c:if>

                            <div class="mb-3">
                                <label for="title" class="form-label fw-semibold small">Exam Title <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="title" name="title"
                                       value="<c:out value='${exam.title}'/>" maxlength="150"
                                       placeholder="e.g. Data Structures & Algorithms Quiz" required>
                                <div class="invalid-feedback">Please enter an exam title.</div>
                            </div>

                            <div class="mb-3">
                                <label for="subject" class="form-label fw-semibold small">Subject <span class="text-danger">*</span></label>
                                <input type="text" class="form-control" id="subject" name="subject"
                                       value="<c:out value='${exam.subject}'/>" maxlength="100"
                                       placeholder="e.g. Computer Engineering" required>
                                <div class="invalid-feedback">Please enter a subject name.</div>
                            </div>

                            <div class="mb-3">
                                <label for="description" class="form-label fw-semibold small">Description / Instructions</label>
                                <textarea class="form-control" id="description" name="description" rows="3" maxlength="1000"
                                          placeholder="Briefly describe the syllabus or rules for students..."><c:out value="${exam.description}"/></textarea>
                            </div>

                            <div class="row g-3 mb-4">
                                <div class="col-md-4">
                                    <label for="durationMinutes" class="form-label fw-semibold small">Duration (minutes) <span class="text-danger">*</span></label>
                                    <input type="number" class="form-control" id="durationMinutes" name="durationMinutes"
                                           value="${exam.durationMinutes > 0 ? exam.durationMinutes : 15}"
                                           min="1" max="360" required>
                                    <div class="invalid-feedback">Enter 1–360 minutes.</div>
                                </div>
                                <div class="col-md-4">
                                    <label for="passPercentage" class="form-label fw-semibold small">Pass Percentage (%) <span class="text-danger">*</span></label>
                                    <input type="number" class="form-control" id="passPercentage" name="passPercentage"
                                           value="${exam.passPercentage}" step="0.5" min="0" max="100" required>
                                    <div class="invalid-feedback">Enter 0–100.</div>
                                </div>
                                <div class="col-md-4 d-flex align-items-end">
                                    <div class="form-check form-switch mb-2">
                                        <input class="form-check-input" type="checkbox" role="switch" id="isActive"
                                               name="isActive" value="1" ${exam.active ? 'checked' : ''}>
                                        <label class="form-check-label fw-semibold small" for="isActive">Active (visible to students)</label>
                                    </div>
                                </div>
                            </div>

                            <div class="d-flex justify-content-end gap-2 pt-3 border-top">
                                <a href="${pageContext.request.contextPath}/admin/exams" class="btn btn-light border px-4">Cancel</a>
                                <button type="submit" class="btn btn-primary px-4">
                                    <i class="bi bi-check2-circle me-1"></i>
                                    ${mode == 'edit' ? 'Update Exam' : 'Create Exam'}
                                </button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
