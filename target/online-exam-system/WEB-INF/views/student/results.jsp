<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>My Results — Student Portal</title>
</head>
<body>
<c:set var="activeMenu" value="results"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/student-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">My Examination Results</h5>
                    <div class="text-muted small">Review all your previous examination attempts and scorecards</div>
                </div>
            </div>
            <span class="badge badge-soft-primary px-3 py-2">${fn:length(results)} Attempt${fn:length(results) == 1 ? '' : 's'}</span>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <div class="panel-card overflow-hidden">
                <div class="table-responsive">
                    <table class="table table-hover mb-0">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Examination</th>
                                <th>Attempted</th>
                                <th>Correct / Wrong</th>
                                <th>Marks</th>
                                <th>Percentage</th>
                                <th>Status</th>
                                <th>Submitted On</th>
                                <th class="text-end">Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty results}">
                                    <tr>
                                        <td colspan="9" class="text-center text-muted py-5">
                                            <i class="bi bi-award fs-1 d-block mb-2 opacity-50"></i>
                                            You haven't completed any examinations yet.
                                            <div class="mt-2">
                                                <a href="${pageContext.request.contextPath}/student/exams" class="btn btn-sm btn-primary">
                                                    Browse Available Exams
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="r" items="${results}" varStatus="st">
                                        <tr>
                                            <td class="text-muted small">${st.index + 1}</td>
                                            <td>
                                                <div class="fw-semibold small"><c:out value="${r.examTitle}"/></div>
                                                <div class="text-muted" style="font-size: 0.76rem;"><c:out value="${r.examSubject}"/></div>
                                            </td>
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
                                                <a href="${pageContext.request.contextPath}/student/results/view?id=${r.resultId}"
                                                   class="btn btn-sm btn-outline-primary">
                                                    <i class="bi bi-eye me-1"></i>View Details
                                                </a>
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
