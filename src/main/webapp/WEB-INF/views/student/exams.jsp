<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Available Exams — Student Portal</title>
</head>
<body>
<c:set var="activeMenu" value="exams"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/student-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Available Examinations</h5>
                    <div class="text-muted small">Each examination can be attempted once. Submit before the timer expires.</div>
                </div>
            </div>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <c:choose>
                <c:when test="${empty exams}">
                    <div class="panel-card text-center py-5 text-muted">
                        <i class="bi bi-journal-x fs-1 d-block mb-2 opacity-50"></i>
                        No active examinations are published right now. Please check back later.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-4">
                        <c:forEach var="e" items="${exams}">
                            <div class="col-md-6 col-xl-4">
                                <div class="exam-tile">
                                    <div class="d-flex justify-content-between align-items-start gap-2 mb-3">
                                        <span class="badge badge-soft-primary"><c:out value="${e.subject}"/></span>
                                        <c:choose>
                                            <c:when test="${e.attempted}">
                                                <span class="badge rounded-pill badge-soft-success">
                                                    <i class="bi bi-check-circle me-1"></i>Completed
                                                </span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge rounded-pill badge-soft-warning">Not Attempted</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>

                                    <h5 class="fw-bold mb-2"><c:out value="${e.title}"/></h5>
                                    <p class="text-secondary small mb-4 flex-grow-1">
                                        <c:choose>
                                            <c:when test="${not empty e.description}"><c:out value="${e.description}"/></c:when>
                                            <c:otherwise>Multiple-choice assessment covering core syllabus topics.</c:otherwise>
                                        </c:choose>
                                    </p>

                                    <div class="row g-2 text-center bg-light rounded-3 p-2 mb-3 small">
                                        <div class="col-4 border-end">
                                            <div class="fw-bold">${e.questionCount}</div>
                                            <div class="text-muted" style="font-size: 0.72rem;">Questions</div>
                                        </div>
                                        <div class="col-4 border-end">
                                            <div class="fw-bold">${e.totalMarks}</div>
                                            <div class="text-muted" style="font-size: 0.72rem;">Marks</div>
                                        </div>
                                        <div class="col-4">
                                            <div class="fw-bold">${e.durationMinutes}m</div>
                                            <div class="text-muted" style="font-size: 0.72rem;">Duration</div>
                                        </div>
                                    </div>

                                    <div class="d-flex justify-content-between align-items-center small text-muted mb-3">
                                        <span>Pass mark: <fmt:formatNumber value="${e.passPercentage}" maxFractionDigits="1"/>%</span>
                                        <span>Single Attempt</span>
                                    </div>

                                    <c:choose>
                                        <c:when test="${e.attempted}">
                                            <a href="${pageContext.request.contextPath}/student/results/view?id=${e.studentResultId}"
                                               class="btn btn-outline-success w-100">
                                                <i class="bi bi-award me-1"></i> View Result
                                            </a>
                                        </c:when>
                                        <c:otherwise>
                                            <a href="${pageContext.request.contextPath}/student/exam/start?examId=${e.examId}"
                                               class="btn btn-primary w-100">
                                                <i class="bi bi-play-fill me-1"></i> Start Examination
                                            </a>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
