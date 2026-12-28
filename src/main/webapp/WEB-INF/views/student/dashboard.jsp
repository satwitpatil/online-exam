<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Student Dashboard — ExamPulse</title>
</head>
<body>
<c:set var="activeMenu" value="dashboard"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/student-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Welcome, <c:out value="${sessionScope.loggedStudent.fullName}"/></h5>
                    <div class="text-muted small">
                        <c:out value="${sessionScope.loggedStudent.rollNumber}"/> &bull;
                        <c:out value="${sessionScope.loggedStudent.department}"/>
                    </div>
                </div>
            </div>
            <a href="${pageContext.request.contextPath}/student/exams" class="btn btn-primary btn-sm">
                <i class="bi bi-pencil-square me-1"></i> Browse Exams
            </a>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <!-- Summary Metrics -->
            <div class="row g-3 g-lg-4 mb-4">
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Pending Exams</div>
                            <div class="stat-value">${pendingExams}</div>
                            <div class="text-muted small mt-1">Ready to start</div>
                        </div>
                        <div class="stat-icon bg-primary-soft"><i class="bi bi-hourglass-split"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Completed</div>
                            <div class="stat-value">${completedExams}</div>
                            <div class="text-muted small mt-1">${passedCount} passed</div>
                        </div>
                        <div class="stat-icon" style="background: var(--success-soft); color: var(--success);"><i class="bi bi-check2-circle"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Average Score</div>
                            <div class="stat-value"><fmt:formatNumber value="${averagePercentage}" maxFractionDigits="1"/>%</div>
                            <div class="text-muted small mt-1">Across attempts</div>
                        </div>
                        <div class="stat-icon" style="background: #e0f2fe; color: #0284c7;"><i class="bi bi-graph-up-arrow"></i></div>
                    </div>
                </div>
                <div class="col-sm-6 col-xl-3">
                    <div class="stat-card">
                        <div>
                            <div class="stat-label">Best Score</div>
                            <div class="stat-value"><fmt:formatNumber value="${bestPercentage}" maxFractionDigits="1"/>%</div>
                            <div class="text-muted small mt-1">Personal high</div>
                        </div>
                        <div class="stat-icon" style="background: var(--warning-soft); color: var(--warning);"><i class="bi bi-trophy-fill"></i></div>
                    </div>
                </div>
            </div>

            <div class="row g-4">
                <!-- Available Exams Quick List -->
                <div class="col-xl-7">
                    <div class="panel-card overflow-hidden h-100">
                        <div class="d-flex justify-content-between align-items-center p-3 px-4 border-bottom">
                            <h6 class="fw-bold mb-0"><i class="bi bi-journal-bookmark me-2 text-primary-custom"></i>Available Examinations</h6>
                            <a href="${pageContext.request.contextPath}/student/exams" class="small fw-semibold text-decoration-none text-primary-custom">
                                View All &rarr;
                            </a>
                        </div>
                        <div class="list-group list-group-flush">
                            <c:choose>
                                <c:when test="${empty exams}">
                                    <div class="text-center text-muted py-5 px-3">
                                        <i class="bi bi-calendar-x fs-1 d-block mb-2 opacity-50"></i>
                                        No active examinations are available right now.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="e" items="${exams}">
                                        <div class="list-group-item px-4 py-3 d-flex flex-wrap justify-content-between align-items-center gap-3">
                                            <div>
                                                <div class="fw-bold small"><c:out value="${e.title}"/></div>
                                                <div class="text-muted" style="font-size: 0.8rem;">
                                                    <c:out value="${e.subject}"/> &bull;
                                                    ${e.questionCount} Qs &bull; ${e.totalMarks} marks &bull; ${e.durationMinutes} min
                                                </div>
                                            </div>
                                            <div>
                                                <c:choose>
                                                    <c:when test="${e.attempted}">
                                                        <a href="${pageContext.request.contextPath}/student/results/view?id=${e.studentResultId}"
                                                           class="btn btn-sm btn-outline-success">
                                                            <i class="bi bi-check-circle me-1"></i>View Result
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <a href="${pageContext.request.contextPath}/student/exam/start?examId=${e.examId}"
                                                           class="btn btn-sm btn-primary">
                                                            <i class="bi bi-play-fill me-1"></i>Start Exam
                                                        </a>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>

                <!-- Recent Results -->
                <div class="col-xl-5">
                    <div class="panel-card overflow-hidden h-100">
                        <div class="d-flex justify-content-between align-items-center p-3 px-4 border-bottom">
                            <h6 class="fw-bold mb-0"><i class="bi bi-award me-2 text-primary-custom"></i>Recent Results</h6>
                            <a href="${pageContext.request.contextPath}/student/results" class="small fw-semibold text-decoration-none text-primary-custom">
                                History &rarr;
                            </a>
                        </div>
                        <div class="list-group list-group-flush">
                            <c:choose>
                                <c:when test="${empty results}">
                                    <div class="text-center text-muted py-5 px-3">
                                        <i class="bi bi-clipboard-data fs-1 d-block mb-2 opacity-50"></i>
                                        Complete an exam to see your results here.
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="r" items="${results}" begin="0" end="4">
                                        <a href="${pageContext.request.contextPath}/student/results/view?id=${r.resultId}"
                                           class="list-group-item list-group-item-action px-4 py-3 d-flex justify-content-between align-items-center gap-2">
                                            <div class="overflow-hidden">
                                                <div class="fw-semibold small text-truncate"><c:out value="${r.examTitle}"/></div>
                                                <div class="text-muted" style="font-size: 0.76rem;">
                                                    <fmt:formatDate value="${r.submittedAt}" pattern="dd MMM yyyy"/>
                                                </div>
                                            </div>
                                            <div class="text-end flex-shrink-0">
                                                <div class="fw-bold small"><fmt:formatNumber value="${r.percentage}" maxFractionDigits="1"/>%</div>
                                                <span class="badge rounded-pill ${r.status == 'PASS' ? 'badge-soft-success' : 'badge-soft-danger'}" style="font-size: 0.68rem;">
                                                    <c:out value="${r.status}"/>
                                                </span>
                                            </div>
                                        </a>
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
