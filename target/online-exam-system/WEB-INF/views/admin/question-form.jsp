<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title>${mode == 'edit' ? 'Edit' : 'Add'} Question — Admin Console</title>
</head>
<body>
<c:set var="activeMenu" value="${mode == 'edit' ? 'questions' : 'add-question'}"/>
<c:url var="backQuestionsUrl" value="/admin/questions">
    <c:if test="${question.examId > 0}">
        <c:param name="examId" value="${question.examId}"/>
    </c:if>
</c:url>
<div class="app-shell">
    <%@ include file="/WEB-INF/includes/admin-sidebar.jspf" %>

    <div class="main-area">
        <header class="topbar">
            <div class="d-flex align-items-center gap-3">
                <button id="sidebarToggleBtn" class="btn btn-light btn-sm d-lg-none border" type="button">
                    <i class="bi bi-list fs-5"></i>
                </button>
                <div>
                    <h5 class="fw-bold mb-0">${mode == 'edit' ? 'Update Question' : 'Add New Question'}</h5>
                    <div class="text-muted small">Enter question text, four options, correct answer, and marks</div>
                </div>
            </div>
            <a href="${backQuestionsUrl}" class="btn btn-outline-secondary btn-sm">
                <i class="bi bi-arrow-left me-1"></i> Back to Question Bank
            </a>
        </header>

        <main class="content-body">
            <div class="row justify-content-center">
                <div class="col-lg-9">
                    <div class="panel-card p-4">
                        <c:if test="${not empty requestScope.error}">
                            <div class="alert alert-danger small d-flex align-items-center gap-2 py-2">
                                <i class="bi bi-exclamation-circle-fill"></i>
                                <span><c:out value="${requestScope.error}"/></span>
                            </div>
                        </c:if>

                        <c:if test="${empty exams}">
                            <div class="alert alert-warning small">
                                Please <a href="${pageContext.request.contextPath}/admin/exams?action=new" class="fw-bold">create an exam</a> first before adding questions.
                            </div>
                        </c:if>

                        <form method="post" action="${pageContext.request.contextPath}/admin/questions" class="needs-validation" novalidate>
                            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
                            <input type="hidden" name="action" value="save">
                            <c:if test="${mode == 'edit'}">
                                <input type="hidden" name="questionId" value="${question.questionId}">
                            </c:if>

                            <div class="row g-3 mb-3">
                                <div class="col-md-8">
                                    <label for="examId" class="form-label fw-semibold small">Select Examination <span class="text-danger">*</span></label>
                                    <select id="examId" name="examId" class="form-select" required>
                                        <option value="">-- Choose an exam --</option>
                                        <c:forEach var="e" items="${exams}">
                                            <option value="${e.examId}" ${question.examId == e.examId ? 'selected' : ''}>
                                                <c:out value="${e.title}"/> (<c:out value="${e.subject}"/>)
                                            </option>
                                        </c:forEach>
                                    </select>
                                    <div class="invalid-feedback">Please choose an examination.</div>
                                </div>
                                <div class="col-md-4">
                                    <label for="marks" class="form-label fw-semibold small">Marks <span class="text-danger">*</span></label>
                                    <input type="number" class="form-control" id="marks" name="marks"
                                           value="${question.marks > 0 ? question.marks : 1}" min="1" max="100" required>
                                    <div class="invalid-feedback">Marks must be between 1 and 100.</div>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="questionText" class="form-label fw-semibold small">Question Text <span class="text-danger">*</span></label>
                                <textarea class="form-control" id="questionText" name="questionText" rows="3" maxlength="2000"
                                          placeholder="Write the multiple-choice question clearly..." required><c:out value="${question.questionText}"/></textarea>
                                <div class="invalid-feedback">Question text is required.</div>
                            </div>

                            <div class="row g-3 mb-4">
                                <div class="col-md-6">
                                    <label for="optionA" class="form-label fw-semibold small">Option A <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="optionA" name="optionA"
                                           value="<c:out value='${question.optionA}'/>" maxlength="500" required>
                                </div>
                                <div class="col-md-6">
                                    <label for="optionB" class="form-label fw-semibold small">Option B <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="optionB" name="optionB"
                                           value="<c:out value='${question.optionB}'/>" maxlength="500" required>
                                </div>
                                <div class="col-md-6">
                                    <label for="optionC" class="form-label fw-semibold small">Option C <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="optionC" name="optionC"
                                           value="<c:out value='${question.optionC}'/>" maxlength="500" required>
                                </div>
                                <div class="col-md-6">
                                    <label for="optionD" class="form-label fw-semibold small">Option D <span class="text-danger">*</span></label>
                                    <input type="text" class="form-control" id="optionD" name="optionD"
                                           value="<c:out value='${question.optionD}'/>" maxlength="500" required>
                                </div>
                            </div>

                            <div class="mb-4">
                                <label class="form-label fw-semibold small d-block">Correct Answer <span class="text-danger">*</span></label>
                                <div class="d-flex flex-wrap gap-3">
                                    <c:forEach var="opt" items="A,B,C,D">
                                        <div class="form-check">
                                            <input class="form-check-input" type="radio" name="correctOption"
                                                   id="correct_${opt}" value="${opt}"
                                                   ${question.correctOption == opt ? 'checked' : ''} required>
                                            <label class="form-check-label fw-semibold" for="correct_${opt}">Option ${opt}</label>
                                        </div>
                                    </c:forEach>
                                </div>
                            </div>

                            <div class="d-flex justify-content-end gap-2 pt-3 border-top">
                                <a href="${backQuestionsUrl}" class="btn btn-light border px-4">Cancel</a>
                                <button type="submit" class="btn btn-primary px-4">
                                    <i class="bi bi-check2-circle me-1"></i>
                                    ${mode == 'edit' ? 'Update Question' : 'Save Question'}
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
