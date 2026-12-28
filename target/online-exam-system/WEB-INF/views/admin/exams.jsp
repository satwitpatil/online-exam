<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Manage Exams — Admin Console</title>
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
                    <h5 class="fw-bold mb-0">Manage Examinations</h5>
                    <div class="text-muted small">Create, configure, publish, or remove examinations</div>
                </div>
            </div>
            <a href="${pageContext.request.contextPath}/admin/exams?action=new" class="btn btn-primary btn-sm">
                <i class="bi bi-plus-lg me-1"></i> Create Exam
            </a>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <div class="panel-card overflow-hidden">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Exam Title &amp; Subject</th>
                                <th>Duration</th>
                                <th>Questions / Marks</th>
                                <th>Pass %</th>
                                <th>Submissions</th>
                                <th>Status</th>
                                <th class="text-end">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty exams}">
                                    <tr>
                                        <td colspan="8" class="text-center text-muted py-5">
                                            <i class="bi bi-journal-x fs-1 d-block mb-2 opacity-50"></i>
                                            No examinations created yet. Click <strong>Create Exam</strong> to get started.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="e" items="${exams}" varStatus="st">
                                        <tr>
                                            <td class="text-muted small">${st.index + 1}</td>
                                            <td>
                                                <div class="fw-semibold"><c:out value="${e.title}"/></div>
                                                <div class="text-muted small"><c:out value="${e.subject}"/></div>
                                            </td>
                                            <td class="small">${e.durationMinutes} min</td>
                                            <td class="small">
                                                <span class="fw-semibold">${e.questionCount}</span> Qs &bull;
                                                <span class="text-muted">${e.totalMarks} marks</span>
                                            </td>
                                            <td class="small"><fmt:formatNumber value="${e.passPercentage}" maxFractionDigits="1"/>%</td>
                                            <td class="small">${e.submissionCount}</td>
                                            <td>
                                                <span class="badge rounded-pill ${e.active ? 'badge-soft-success' : 'badge-soft-secondary'}">
                                                    ${e.active ? 'Active' : 'Inactive'}
                                                </span>
                                            </td>
                                            <td class="text-end">
                                                <div class="d-inline-flex flex-wrap justify-content-end gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/questions?examId=${e.examId}"
                                                       class="btn btn-sm btn-outline-primary" title="Manage Questions">
                                                        <i class="bi bi-list-check me-1"></i>Questions
                                                    </a>
                                                    <a href="${pageContext.request.contextPath}/admin/exams?action=edit&id=${e.examId}"
                                                       class="btn btn-sm btn-light border" title="Edit Exam">
                                                        <i class="bi bi-pencil"></i>
                                                    </a>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/exams" class="d-inline">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                        <input type="hidden" name="action" value="toggle">
                                                        <input type="hidden" name="id" value="${e.examId}">
                                                        <button type="submit" class="btn btn-sm btn-light border"
                                                                title="${e.active ? 'Deactivate Exam' : 'Activate Exam'}">
                                                            <i class="bi ${e.active ? 'bi-pause-circle text-warning' : 'bi-play-circle text-success'}"></i>
                                                        </button>
                                                    </form>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/exams" class="d-inline"
                                                          data-confirm="Delete this exam along with all its questions and student results? This action cannot be undone.">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                        <input type="hidden" name="action" value="delete">
                                                        <input type="hidden" name="id" value="${e.examId}">
                                                        <button type="submit" class="btn btn-sm btn-light border text-danger" title="Delete Exam">
                                                            <i class="bi bi-trash"></i>
                                                        </button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
