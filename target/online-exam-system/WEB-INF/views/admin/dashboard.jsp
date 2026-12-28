<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Admin Dashboard — ExamPulse</title>
</head>
<body>
<c:set var="activeMenu" value="dashboard"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Admin Dashboard</h5>
                    <div class="text-muted small">Welcome back, <c:out value="${sessionScope.loggedAdmin.fullName}"/></div>
                </div>
            </div>
            <div class="d-flex gap-2">
                <a href="${pageContext.request.contextPath}/admin/exams?action=new" class="btn btn-outline-primary btn-sm">
                    <i class="bi bi-journal-plus me-1"></i> New Exam
                </a>
                <a href="${pageContext.request.contextPath}/admin/questions?action=new" class="btn btn-primary btn-sm">
                    <i class="bi bi-plus-lg me-1"></i> Add Question
                </a>
            </div>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <!-- Required 4 KPI Statistics Cards -->
            <div class="row g-3 g-lg-4 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Total Students</div>
                            <div class="stat-value"><c:out value="${stats.totalStudents}"/></div>
                            <div class="text-muted small mt-1">Registered accounts</div>
                        </div>
                        <div class="stat-icon bg-primary-soft"><i class="bi bi-people-fill"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Total Questions</div>
                            <div class="stat-value"><c:out value="${stats.totalQuestions}"/></div>
                            <div class="text-muted small mt-1">Across all exams</div>
                        </div>
                        <div class="stat-icon" style="background: #e0f2fe; color: #0284c7;"><i class="bi bi-question-circle-fill"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Total Exams</div>
                            <div class="stat-value"><c:out value="${stats.totalExams}"/></div>
                            <div class="text-muted small mt-1"><c:out value="${stats.activeExams}"/> active</div>
                        </div>
                        <div class="stat-icon" style="background: var(--warning-soft); color: var(--warning);"><i class="bi bi-journal-check"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Total Submissions</div>
                            <div class="stat-value"><c:out value="${stats.totalSubmissions}"/></div>
                            <div class="text-muted small mt-1">
                                Avg <fmt:formatNumber value="${stats.averagePercentage}" maxFractionDigits="1"/>%
                            </div>
                        </div>
                        <div class="stat-icon" style="background: var(--success-soft); color: var(--success);"><i class="bi bi-clipboard2-check-fill"></i></div>
                    </div>
                </div>
            </div>

            <div class="row g-4">
                <!-- Recent Submissions -->
                <div class="col-xl-7">
                    <div class="panel-card overflow-hidden h-100">
                        <div class="d-flex align-items-center justify-content-between p-3 px-4 border-bottom">
                            <h6 class="fw-bold mb-0"><i class="bi bi-clock-history me-2 text-primary-custom"></i>Recent Submissions</h6>
                            <a href="${pageContext.request.contextPath}/admin/results" class="small fw-semibold text-decoration-none text-primary-custom">
                                View All &rarr;
                            </a>
                        </div>
                        <div class="table-responsive">
                            <table class="table table-hover mb-0">
                                <thead>
                                    <tr>
                                        <th>Student</th>
                                        <th>Exam</th>
                                        <th>Score</th>
                                        <th>Status</th>
                                        <th></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:choose>
                                        <c:when test="${empty recentResults}">
                                            <tr>
                                                <td colspan="5" class="text-center text-muted py-5">
                                                    <i class="bi bi-inbox fs-2 d-block mb-2 opacity-50"></i>
                                                    No exam submissions recorded yet.
                                                </td>
                                            </tr>
                                        </c:when>
                                        <c:otherwise>
                                            <c:forEach var="r" items="${recentResults}">
                                                <tr>
                                                    <td>
                                                        <div class="fw-semibold small"><c:out value="${r.studentName}"/></div>
                                                        <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${r.studentRollNumber}"/></div>
                                                    </td>
                                                    <td class="small"><c:out value="${r.examTitle}"/></td>
                                                    <td class="small fw-semibold">
                                                        ${r.obtainedMarks}/${r.totalMarks}
                                                        <span class="text-muted fw-normal">
                                                            (<fmt:formatNumber value="${r.percentage}" maxFractionDigits="1"/>%)
                                                        </span>
                                                    </td>
                                                    <td>
                                                        <span class="badge rounded-pill ${r.status == 'PASS' ? 'badge-soft-success' : 'badge-soft-danger'}">
                                                            <c:out value="${r.status}"/>
                                                        </span>
                                                    </td>
                                                    <td class="text-end">
                                                        <a href="${pageContext.request.contextPath}/admin/results?action=view&id=${r.resultId}"
                                                           class="btn btn-sm btn-light border">View</a>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </c:otherwise>
                                    </c:choose>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>

                <!-- Examinations Overview -->
                <div class="col-xl-5">
                    <div class="panel-card overflow-hidden h-100">
                        <div class="d-flex align-items-center justify-content-between p-3 px-4 border-bottom">
                            <h6 class="fw-bold mb-0"><i class="bi bi-journal-text me-2 text-primary-custom"></i>Examinations</h6>
                            <a href="${pageContext.request.contextPath}/admin/exams" class="small fw-semibold text-decoration-none text-primary-custom">
                                Manage &rarr;
                            </a>
                        </div>
                        <div class="list-group list-group-flush">
                            <c:choose>
                                <c:when test="${empty exams}">
                                    <div class="text-center text-muted py-5 px-3">
                                        No exams created yet.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="e" items="${exams}">
                                        <div class="list-group-item px-4 py-3 d-flex justify-content-between align-items-center gap-2">
                                            <div class="overflow-hidden">
                                                <div class="fw-semibold text-truncate small"><c:out value="${e.title}"/></div>
                                                <div class="text-muted" style="font-size: 0.78rem;">
                                                    ${e.questionCount} Qs &bull; ${e.totalMarks} marks &bull; ${e.durationMinutes} min &bull; ${e.submissionCount} attempts
                                                </div>
                                            </div>
                                            <div class="d-flex align-items-center gap-2 flex-shrink-0">
                                                <span class="badge rounded-pill ${e.active ? 'badge-soft-success' : 'badge-soft-secondary'}">
                                                    ${e.active ? 'Active' : 'Draft'}
                                                </span>
                                                <a href="${pageContext.request.contextPath}/admin/questions?examId=${e.examId}"
                                                   class="btn btn-sm btn-outline-primary py-0 px-2" title="Manage Questions">
                                                    <i class="bi bi-list-check"></i>
                                                </a>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
