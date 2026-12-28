<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Examination Results — Admin Console</title>
</head>
<body>
<c:set var="activeMenu" value="results"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Student Examination Results</h5>
                    <div class="text-muted small">Inspect scores and answer-by-answer submissions</div>
                </div>
            </div>
            <span class="badge badge-soft-primary px-3 py-2">${fn:length(results)} Submissions</span>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <div class="panel-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/results" class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold mb-1">Filter by Exam</label>
                        <select name="examId" class="form-select form-select-sm">
                            <option value="">All Examinations</option>
                            <c:forEach var="e" items="${exams}">
                                <option value="${e.examId}" ${selectedExamId == e.examId ? 'selected' : ''}>
                                    <c:out value="${e.title}"/>
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold mb-1">Search Student / Roll / Exam</label>
                        <input type="text" name="q" class="form-control form-control-sm"
                               value="<c:out value='${searchQuery}'/>" placeholder="Search keyword...">
                    </div>
                    <div class="col-md-2 d-flex gap-2">
                        <button type="submit" class="btn btn-primary btn-sm w-100">Filter</button>
                        <a href="${pageContext.request.contextPath}/admin/results" class="btn btn-light border btn-sm">
                            <i class="bi bi-x-lg"></i>
                        </a>
                    </div>
                </form>
            </div>

            <div class="panel-card overflow-hidden">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead>
                            <tr>
                                <th>Student</th>
                                <th>Exam</th>
                                <th>Attempted</th>
                                <th>Correct / Wrong</th>
                                <th>Marks</th>
                                <th>Percentage</th>
                                <th>Status</th>
                                <th>Submitted</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty results}">
                                    <tr>
                                        <td colspan="9" class="text-center text-muted py-5">
                                            <i class="bi bi-bar-chart fs-1 d-block mb-2 opacity-50"></i>
                                            No examination results found.
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="r" items="${results}">
                                        <tr>
                                            <td>
                                                <div class="fw-semibold small"><c:out value="${r.studentName}"/></div>
                                                <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${r.studentRollNumber}"/></div>
                                            </td>
                                            <td class="small"><c:out value="${r.examTitle}"/></td>
                                            <td class="small">${r.attemptedQuestions}/${r.totalQuestions}</td>
                                            <td class="small">
                                                <span class="text-success fw-semibold">${r.correctAnswers}</span> /
                                                <span class="text-danger fw-semibold">${r.incorrectAnswers}</span>
                                            </td>
                                            <td class="small fw-semibold">${r.obtainedMarks}/${r.totalMarks}</td>
                                            <td class="small fw-semibold"><fmt:formatNumber value="${r.percentage}" maxFractionDigits="2"/>%</td>
                                            <td>
                                                <span class="badge rounded-pill ${r.status == 'PASS' ? 'badge-soft-success' : 'badge-soft-danger'}">
                                                    <c:out value="${r.status}"/>
                                                </span>
                                            </td>
                                            <td class="small text-muted">
                                                <fmt:formatDate value="${r.submittedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                                            </td>
                                            <td class="text-end">
                                                <div class="d-inline-flex gap-1">
                                                    <a href="${pageContext.request.contextPath}/admin/results?action=view&id=${r.resultId}"
                                                       class="btn btn-sm btn-outline-primary">Details</a>
                                                    <form method="post" action="${pageContext.request.contextPath}/admin/results" class="d-inline"
                                                          data-confirm="Reset this attempt and allow the student to take the exam again? Their previous score will be deleted.">
                                                        <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                                        <input type="hidden" name="action" value="reset">
                                                        <input type="hidden" name="id" value="${r.resultId}">
                                                        <button type="submit" class="btn btn-sm btn-outline-warning" title="Reset Attempt & Allow Re-attempt">
                                                            <i class="bi bi-arrow-clockwise me-1"></i>Re-attempt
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
