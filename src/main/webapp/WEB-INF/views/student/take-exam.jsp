<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <%@ include file="/WEB-INF/includes/head.jspf" %>
    <title><c:out value="${exam.title}"/> — Live Exam</title>
</head>
<body>
    <!-- Sticky Distraction-Free Exam Header -->
    <header class="exam-header">
        <div class="container-fluid d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-3 overflow-hidden">
                <span class="brand-mark"><i class="bi bi-mortarboard-fill"></i></span>
                <div class="overflow-hidden">
                    <div class="fw-bold text-truncate"><c:out value="${exam.title}"/></div>
                    <div class="small text-light opacity-75 text-truncate">
                        <c:out value="${exam.subject}"/> &bull; ${fn:length(questions)} Questions &bull; ${totalMarks} Marks
                    </div>
                </div>
            </div>

            <div class="d-flex align-items-center gap-3">
                <div id="timerBox" class="timer-box" title="Remaining Time">
                    <i class="bi bi-clock-history"></i>
                    <span id="timerDisplay">--:--</span>
                </div>
                <button type="button" id="submitExamBtn" class="btn btn-success fw-semibold rounded-pill px-4">
                    <i class="bi bi-send-check me-1"></i> Submit Exam
                </button>
            </div>
        </div>
    </header>

    <main class="container-fluid py-4 px-3 px-lg-4">
        <form id="examForm" method="post" action="${pageContext.request.contextPath}/student/exam/submit"
              data-exam-id="${exam.examId}" data-remaining-seconds="${remainingSeconds}">
            <input type="hidden" name="_csrf" value="${sessionScope.csrfToken}">
            <input type="hidden" name="examId" value="${exam.examId}">
            <input type="hidden" name="autoSubmitted" id="autoSubmitted" value="0">

            <div class="row g-4">
                <!-- Question Display Panel -->
                <div class="col-lg-8 col-xl-9">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between small text-muted mb-1">
                            <span>Progress</span>
                            <span><strong id="answeredCount">0</strong> / ${fn:length(questions)} answered</span>
                        </div>
                        <div class="progress" style="height: 8px; border-radius: 999px;">
                            <div id="examProgressBar" class="progress-bar bg-success" role="progressbar"
                                 style="width: 0%;" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div>
                        </div>
                    </div>

                    <c:forEach var="q" items="${questions}" varStatus="st">
                        <section class="question-card ${st.first ? 'active' : ''}" data-index="${st.index}">
                            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                                <span class="badge badge-soft-primary px-3 py-2 fs-6">
                                    Question ${st.index + 1} of ${fn:length(questions)}
                                </span>
                                <span class="badge bg-light text-dark border px-3 py-2">
                                    ${q.marks} mark${q.marks > 1 ? 's' : ''}
                                </span>
                            </div>

                            <h5 class="fw-semibold lh-base mb-4"><c:out value="${q.questionText}"/></h5>

                            <div class="options-group">
                                <input class="option-input" type="radio" name="q_${q.questionId}"
                                       id="q_${q.questionId}_A" value="A">
                                <label class="option-label" for="q_${q.questionId}_A">
                                    <span class="option-letter">A</span>
                                    <span class="pt-1"><c:out value="${q.optionA}"/></span>
                                </label>

                                <input class="option-input" type="radio" name="q_${q.questionId}"
                                       id="q_${q.questionId}_B" value="B">
                                <label class="option-label" for="q_${q.questionId}_B">
                                    <span class="option-letter">B</span>
                                    <span class="pt-1"><c:out value="${q.optionB}"/></span>
                                </label>

                                <input class="option-input" type="radio" name="q_${q.questionId}"
                                       id="q_${q.questionId}_C" value="C">
                                <label class="option-label" for="q_${q.questionId}_C">
                                    <span class="option-letter">C</span>
                                    <span class="pt-1"><c:out value="${q.optionC}"/></span>
                                </label>

                                <input class="option-input" type="radio" name="q_${q.questionId}"
                                       id="q_${q.questionId}_D" value="D">
                                <label class="option-label" for="q_${q.questionId}_D">
                                    <span class="option-letter">D</span>
                                    <span class="pt-1"><c:out value="${q.optionD}"/></span>
                                </label>
                            </div>
                        </section>
                    </c:forEach>

                    <!-- Navigation Controls -->
                    <div class="panel-card p-3 mt-3 d-flex flex-wrap justify-content-between align-items-center gap-2">
                        <div class="d-flex flex-wrap gap-2">
                            <button type="button" id="prevBtn" class="btn btn-outline-secondary">
                                <i class="bi bi-arrow-left me-1"></i> Previous
                            </button>
                            <button type="button" id="nextBtn" class="btn btn-primary">
                                Next <i class="bi bi-arrow-right ms-1"></i>
                            </button>
                        </div>
                        <div class="d-flex flex-wrap gap-2">
                            <button type="button" id="clearAnswerBtn" class="btn btn-light border btn-sm">
                                <i class="bi bi-eraser me-1"></i> Clear Choice
                            </button>
                            <button type="button" id="markReviewBtn" class="btn btn-outline-warning btn-sm">
                                <i class="bi bi-flag me-1"></i> Mark for Review
                            </button>
                        </div>
                    </div>
                </div>

                <!-- Right Sidebar Question Palette -->
                <div class="col-lg-4 col-xl-3">
                    <div class="panel-card p-3 p-md-4 position-sticky" style="top: 86px;">
                        <h6 class="fw-bold mb-3"><i class="bi bi-grid-3x3-gap me-2 text-primary-custom"></i>Question Navigator</h6>

                        <div class="palette-grid mb-4">
                            <c:forEach var="q" items="${questions}" varStatus="st">
                                <button type="button" class="palette-btn ${st.first ? 'current' : ''}"
                                        data-index="${st.index}" title="Jump to Question ${st.index + 1}">
                                    ${st.index + 1}
                                </button>
                            </c:forEach>
                        </div>

                        <div class="border-top pt-3 small">
                            <div class="d-flex justify-content-between mb-2">
                                <span><span class="legend-dot" style="background: var(--success);"></span>Answered</span>
                                <strong id="answeredCountLegend">0</strong>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span><span class="legend-dot" style="background: var(--warning);"></span>Marked for Review</span>
                                <strong id="markedCount">0</strong>
                            </div>
                            <div class="d-flex justify-content-between mb-2">
                                <span><span class="legend-dot" style="background: #fff; border: 1.5px solid #cbd5e1;"></span>Unanswered</span>
                                <strong id="unansweredCount">${fn:length(questions)}</strong>
                            </div>
                        </div>

                        <div class="alert alert-light border small mt-3 mb-0">
                            <i class="bi bi-info-circle text-primary-custom me-1"></i>
                            The exam automatically submits when the timer hits <strong>00:00</strong>.
                            Correct answers are shown after submission.
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </main>

    <!-- Submit Confirmation Modal -->
    <div class="modal fade" id="submitConfirmModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold">Submit Examination?</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <div class="modal-body py-3">
                    <p id="modalSummaryText" class="mb-2"></p>
                    <p class="small text-muted mb-0">
                        Once submitted, you cannot change your answers or re-attempt this examination.
                    </p>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-light border" data-bs-dismiss="modal">Continue Exam</button>
                    <button type="button" id="confirmSubmitBtn" class="btn btn-success px-4 fw-semibold">
                        <i class="bi bi-check2-circle me-1"></i> Confirm &amp; Submit
                    </button>
                </div>
            </div>
        </div>
    </div>

    <%@ include file="/WEB-INF/includes/scripts.jspf" %>
    <script src="${pageContext.request.contextPath}/assets/js/exam.js"></script>
</body>
</html>
