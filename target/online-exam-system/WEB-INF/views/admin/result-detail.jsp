<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Result Details — Admin Console</title>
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
                    <h5 class="fw-bold mb-0">Submission Scorecard</h5>
                    <div class="text-muted small"><c:out value="${result.studentName}"/> &bull; <c:out value="${result.examTitle}"/></div>
                </div>
            </div>
            <div class="d-flex gap-2 no-print">
                <form method="post" action="${pageContext.request.contextPath}/admin/results" class="d-inline"
                      data-confirm="Reset this attempt and allow the student to take this exam again? Their previous score will be deleted.">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                    <input type="hidden" name="action" value="reset">
                    <input type="hidden" name="id" value="${result.resultId}">
                    <button type="submit" class="btn btn-warning btn-sm fw-semibold">
                        <i class="bi bi-arrow-clockwise me-1"></i> Allow Re-attempt
                    </button>
                </form>
                <button type="button" onclick="window.print()" class="btn btn-light border btn-sm">
                    <i class="bi bi-printer me-1"></i> Print
                </button>
                <a href="${pageContext.request.contextPath}/admin/results" class="btn btn-outline-secondary btn-sm">
                    <i class="bi bi-arrow-left me-1"></i> Back
                </a>
            </div>
        </header>

        <main class="content-body">
            <!-- Score Summary Hero -->
            <div class="score-hero mb-4">
                <div class="d-flex flex-column flex-md-row align-items-md-center justify-content-between gap-4">
                    <div>
                        <span class="badge ${result.status == 'PASS' ? 'bg-success' : 'bg-danger'} px-3 py-2 mb-3">
                            <i class="bi ${result.status == 'PASS' ? 'bi-trophy-fill' : 'bi-x-circle-fill'} me-1"></i>
                            <c:out value="${result.status}"/>
                        </span>
                        <h3 class="fw-bold mb-1"><c:out value="${result.examTitle}"/></h3>
                        <p class="opacity-75 mb-2"><c:out value="${result.examSubject}"/></p>
                        <div class="small opacity-75">
                            Student: <strong><c:out value="${result.studentName}"/></strong> (<c:out value="${result.studentRollNumber}"/>) &bull;
                            Submitted: <fmt:formatDate value="${result.submittedAt}" pattern="dd MMM yyyy, hh:mm a"/>
                        </div>
                    </div>
                    <div class="score-circle ${result.status == 'PASS' ? 'pass' : 'fail'}">
                        <div class="fs-2 fw-bold lh-1"><fmt:formatNumber value="${result.percentage}" maxFractionDigits="1"/>%</div>
                        <div class="small opacity-75 mt-1">${result.obtainedMarks}/${result.totalMarks} marks</div>
                    </div>
                </div>
            </div>

            <!-- Breakdown Metrics -->
            <div class="row g-3 mb-4">
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Total Qs</div>
                        <div class="fs-4 fw-bold mt-1">${result.totalQuestions}</div>
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Attempted</div>
                        <div class="fs-4 fw-bold text-primary-custom mt-1">${result.attemptedQuestions}</div>
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Correct</div>
                        <div class="fs-4 fw-bold text-success mt-1">${result.correctAnswers}</div>
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Incorrect</div>
                        <div class="fs-4 fw-bold text-danger mt-1">${result.incorrectAnswers}</div>
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Unanswered</div>
                        <div class="fs-4 fw-bold text-secondary mt-1">${result.unansweredQuestions}</div>
                    </div>
                </div>
                <div class="col-6 col-md-4 col-lg-2">
                    <div class="panel-card p-3 text-center h-100">
                        <div class="text-muted small fw-semibold">Final Marks</div>
                        <div class="fs-4 fw-bold mt-1">${result.obtainedMarks}/${result.totalMarks}</div>
                    </div>
                </div>
            </div>

            <!-- Detailed Answer Review -->
            <h6 class="fw-bold mb-3"><i class="bi bi-list-check me-2 text-primary-custom"></i>Answer Sheet Review</h6>
            <div class="d-flex flex-column gap-3">
                <c:forEach var="a" items="${answers}" varStatus="st">
                    <div class="panel-card p-3 p-md-4">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                            <div class="d-flex align-items-center gap-2">
                                <span class="badge badge-soft-primary">Q${st.index + 1}</span>
                                <c:choose>
                                    <c:when test="${empty a.selectedOption}">
                                        <span class="badge badge-soft-secondary">Not Attempted</span>
                                    </c:when>
                                    <c:when test="${a.correct}">
                                        <span class="badge badge-soft-success"><i class="bi bi-check-lg me-1"></i>Correct</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge badge-soft-danger"><i class="bi bi-x-lg me-1"></i>Incorrect</span>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            <span class="small fw-semibold text-muted">${a.marksAwarded}/${a.questionMarks} marks</span>
                        </div>
                        <p class="fw-semibold mb-3"><c:out value="${a.questionText}"/></p>

                        <div class="row g-2 small">
                            <div class="col-md-6">
                                <div class="review-option ${a.correctOption == 'A' ? 'is-correct' : (a.selectedOption == 'A' ? 'is-wrong' : '')}">
                                    <span><strong>A.</strong> <c:out value="${a.optionA}"/></span>
                                    <c:if test="${a.correctOption == 'A'}"><span class="badge bg-success">Correct</span></c:if>
                                    <c:if test="${a.selectedOption == 'A' && a.correctOption != 'A'}"><span class="badge bg-danger">Student</span></c:if>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="review-option ${a.correctOption == 'B' ? 'is-correct' : (a.selectedOption == 'B' ? 'is-wrong' : '')}">
                                    <span><strong>B.</strong> <c:out value="${a.optionB}"/></span>
                                    <c:if test="${a.correctOption == 'B'}"><span class="badge bg-success">Correct</span></c:if>
                                    <c:if test="${a.selectedOption == 'B' && a.correctOption != 'B'}"><span class="badge bg-danger">Student</span></c:if>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="review-option ${a.correctOption == 'C' ? 'is-correct' : (a.selectedOption == 'C' ? 'is-wrong' : '')}">
                                    <span><strong>C.</strong> <c:out value="${a.optionC}"/></span>
                                    <c:if test="${a.correctOption == 'C'}"><span class="badge bg-success">Correct</span></c:if>
                                    <c:if test="${a.selectedOption == 'C' && a.correctOption != 'C'}"><span class="badge bg-danger">Student</span></c:if>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="review-option ${a.correctOption == 'D' ? 'is-correct' : (a.selectedOption == 'D' ? 'is-wrong' : '')}">
                                    <span><strong>D.</strong> <c:out value="${a.optionD}"/></span>
                                    <c:if test="${a.correctOption == 'D'}"><span class="badge bg-success">Correct</span></c:if>
                                    <c:if test="${a.selectedOption == 'D' && a.correctOption != 'D'}"><span class="badge bg-danger">Student</span></c:if>
                                </div>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </main>
    </div>
</div>
<%@ include file="/WEB-INF/includes/scripts.jspf" %>
</body>
</html>
