<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>Question Bank — Admin Console</title>
</head>
<body>
<c:set var="activeMenu" value="questions"/>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">Question Bank</h5>
                    <div class="text-muted small">View, filter, update, and delete examination MCQs</div>
                </div>
            </div>
            <c:url var="addQuestionUrl" value="/admin/questions">
                <c:param name="action" value="new"/>
                <c:if test="${not empty selectedExamId}">
                    <c:param name="examId" value="${selectedExamId}"/>
                </c:if>
            </c:url>
            <a href="${addQuestionUrl}" class="btn btn-primary btn-sm">
                <i class="bi bi-plus-lg me-1"></i> Add New Question
            </a>
        </header>

        <main class="content-body">
            <%@ include file="/WEB-INF/includes/flash.jspf" %>

            <!-- Filter Bar -->
            <div class="panel-card p-3 mb-4">
                <form method="get" action="${pageContext.request.contextPath}/admin/questions" class="row g-2 align-items-end">
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold mb-1">Filter by Exam</label>
                        <select name="examId" class="form-select form-select-sm">
                            <option value="">All Examinations</option>
                            <c:forEach var="e" items="${exams}">
                                <option value="${e.examId}" ${selectedExamId == e.examId ? 'selected' : ''}>
                                    <c:out value="${e.title}"/> (${e.questionCount} Qs)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label small fw-semibold mb-1">Search Question Text</label>
                        <input type="text" name="q" class="form-control form-control-sm"
                               value="<c:out value='${searchQuery}'/>" placeholder="Search keyword...">
                    </div>
                    <div class="col-md-2 d-flex gap-2">
                        <button type="submit" class="btn btn-primary btn-sm w-100">Filter</button>
                        <a href="${pageContext.request.contextPath}/admin/questions" class="btn btn-light border btn-sm" title="Reset">
                            <i class="bi bi-x-lg"></i>
                        </a>
                    </div>
                </form>
            </div>

            <div class="d-flex justify-content-between align-items-center mb-3 small text-muted">
                <span>Showing <strong>${fn:length(questions)}</strong> question(s)</span>
            </div>

            <c:choose>
                <c:when test="${empty questions}">
                    <div class="panel-card text-center py-5 text-muted">
                        <i class="bi bi-question-diamond fs-1 d-block mb-2 opacity-50"></i>
                        No questions matched your criteria.
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="q" items="${questions}" varStatus="st">
                            <div class="panel-card p-3 p-md-4">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-3">
                                    <div>
                                        <span class="badge badge-soft-primary me-2">Q${st.index + 1}</span>
                                        <span class="badge badge-soft-secondary me-2"><c:out value="${q.examTitle}"/></span>
                                        <span class="badge bg-dark-subtle text-dark">${q.marks} mark${q.marks > 1 ? 's' : ''}</span>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="${pageContext.request.contextPath}/admin/questions?action=edit&id=${q.questionId}"
                                           class="btn btn-sm btn-outline-primary">
                                            <i class="bi bi-pencil me-1"></i>Edit
                                        </a>
                                        <form method="post" action="${pageContext.request.contextPath}/admin/questions"
                                              data-confirm="Delete this question permanently?">
                                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="id" value="${q.questionId}">
                                            <c:if test="${not empty selectedExamId}">
                                                <input type="hidden" name="examId" value="${selectedExamId}">
                                            </c:if>
                                            <button type="submit" class="btn btn-sm btn-outline-danger">
                                                <i class="bi bi-trash me-1"></i>Delete
                                            </button>
                                        </form>
                                    </div>
                                </div>

                                <p class="fw-semibold mb-3"><c:out value="${q.questionText}"/></p>

                                <div class="row g-2 small">
                                    <div class="col-md-6">
                                        <div class="review-option ${q.correctOption == 'A' ? 'is-correct' : ''}">
                                            <span><strong>A.</strong> <c:out value="${q.optionA}"/></span>
                                            <c:if test="${q.correctOption == 'A'}"><i class="bi bi-check-circle-fill text-success"></i></c:if>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="review-option ${q.correctOption == 'B' ? 'is-correct' : ''}">
                                            <span><strong>B.</strong> <c:out value="${q.optionB}"/></span>
                                            <c:if test="${q.correctOption == 'B'}"><i class="bi bi-check-circle-fill text-success"></i></c:if>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="review-option ${q.correctOption == 'C' ? 'is-correct' : ''}">
                                            <span><strong>C.</strong> <c:out value="${q.optionC}"/></span>
                                            <c:if test="${q.correctOption == 'C'}"><i class="bi bi-check-circle-fill text-success"></i></c:if>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="review-option ${q.correctOption == 'D' ? 'is-correct' : ''}">
                                            <span><strong>D.</strong> <c:out value="${q.optionD}"/></span>
                                            <c:if test="${q.correctOption == 'D'}"><i class="bi bi-check-circle-fill text-success"></i></c:if>
                                        </div>
                                    </div>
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
