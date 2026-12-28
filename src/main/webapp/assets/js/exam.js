/* Examination interface: timer, navigation, palette, mark-for-review, auto-submit */
document.addEventListener("DOMContentLoaded", function () {
    const examForm = document.getElementById("examForm");
    if (!examForm) return;

    const cards = Array.from(document.querySelectorAll(".question-card"));
    const paletteBtns = Array.from(document.querySelectorAll(".palette-btn"));
    const prevBtn = document.getElementById("prevBtn");
    const nextBtn = document.getElementById("nextBtn");
    const markBtn = document.getElementById("markReviewBtn");
    const clearBtn = document.getElementById("clearAnswerBtn");
    const submitTriggerBtn = document.getElementById("submitExamBtn");
    const confirmSubmitBtn = document.getElementById("confirmSubmitBtn");
    const timerBox = document.getElementById("timerBox");
    const timerDisplay = document.getElementById("timerDisplay");
    const autoSubmittedInput = document.getElementById("autoSubmitted");
    const progressBar = document.getElementById("examProgressBar");
    const answeredCountEl = document.getElementById("answeredCount");
    const answeredCountLegendEl = document.getElementById("answeredCountLegend");
    const unansweredCountEl = document.getElementById("unansweredCount");
    const markedCountEl = document.getElementById("markedCount");
    const modalSummaryText = document.getElementById("modalSummaryText");

    const examId = examForm.getAttribute("data-exam-id");
    const storageKey = "oes_exam_draft_" + examId;
    let remainingSeconds = parseInt(examForm.getAttribute("data-remaining-seconds"), 10) || 0;
    const totalQuestions = cards.length;
    let currentIndex = 0;
    let isSubmitting = false;
    const markedSet = new Set();

    // Restore in-progress draft answers on accidental refresh
    try {
        const saved = sessionStorage.getItem(storageKey);
        if (saved) {
            const parsed = JSON.parse(saved);
            Object.keys(parsed).forEach(function (name) {
                const val = parsed[name];
                const radio = examForm.querySelector('input[type="radio"][name="' + CSS.escape(name) + '"][value="' + CSS.escape(val) + '"]');
                if (radio) radio.checked = true;
            });
        }
    } catch (e) {
        // Ignore storage errors
    }

    function saveDraft() {
        try {
            const data = {};
            examForm.querySelectorAll('input[type="radio"]:checked').forEach(function (radio) {
                data[radio.name] = radio.value;
            });
            sessionStorage.setItem(storageKey, JSON.stringify(data));
        } catch (e) {
            // Ignore storage errors
        }
    }

    function isQuestionAnswered(idx) {
        const card = cards[idx];
        return Boolean(card && card.querySelector('input[type="radio"]:checked'));
    }

    function updateStatus() {
        let answered = 0;
        cards.forEach(function (_, idx) {
            const btn = paletteBtns[idx];
            const hasAnswer = isQuestionAnswered(idx);
            if (hasAnswer) answered++;

            if (btn) {
                btn.classList.toggle("current", idx === currentIndex);
                btn.classList.toggle("answered", hasAnswer && !markedSet.has(idx));
                btn.classList.toggle("marked", markedSet.has(idx));
            }
        });

        const unanswered = totalQuestions - answered;
        if (answeredCountEl) answeredCountEl.textContent = answered;
        if (answeredCountLegendEl) answeredCountLegendEl.textContent = answered;
        if (unansweredCountEl) unansweredCountEl.textContent = unanswered;
        if (markedCountEl) markedCountEl.textContent = markedSet.size;
        if (progressBar && totalQuestions > 0) {
            const pct = Math.round((answered / totalQuestions) * 100);
            progressBar.style.width = pct + "%";
            progressBar.setAttribute("aria-valuenow", String(pct));
        }
        if (markBtn) {
            if (markedSet.has(currentIndex)) {
                markBtn.innerHTML = '<i class="bi bi-flag-fill me-1"></i> Unmark Review';
                markBtn.classList.add("btn-warning");
                markBtn.classList.remove("btn-outline-warning");
            } else {
                markBtn.innerHTML = '<i class="bi bi-flag me-1"></i> Mark for Review';
                markBtn.classList.add("btn-outline-warning");
                markBtn.classList.remove("btn-warning");
            }
        }
    }

    function showQuestion(index) {
        if (index < 0 || index >= totalQuestions) return;
        cards[currentIndex].classList.remove("active");
        currentIndex = index;
        cards[currentIndex].classList.add("active");

        if (prevBtn) prevBtn.disabled = currentIndex === 0;
        if (nextBtn) {
            if (currentIndex === totalQuestions - 1) {
                nextBtn.classList.add("d-none");
            } else {
                nextBtn.classList.remove("d-none");
            }
        }
        updateStatus();
    }

    // Bind navigation
    if (prevBtn) {
        prevBtn.addEventListener("click", function () {
            showQuestion(currentIndex - 1);
        });
    }
    if (nextBtn) {
        nextBtn.addEventListener("click", function () {
            showQuestion(currentIndex + 1);
        });
    }
    paletteBtns.forEach(function (btn, idx) {
        btn.addEventListener("click", function () {
            showQuestion(idx);
        });
    });

    if (markBtn) {
        markBtn.addEventListener("click", function () {
            if (markedSet.has(currentIndex)) {
                markedSet.delete(currentIndex);
            } else {
                markedSet.add(currentIndex);
            }
            updateStatus();
        });
    }

    if (clearBtn) {
        clearBtn.addEventListener("click", function () {
            const checked = cards[currentIndex].querySelector('input[type="radio"]:checked');
            if (checked) {
                checked.checked = false;
                saveDraft();
                updateStatus();
            }
        });
    }

    examForm.querySelectorAll('input[type="radio"]').forEach(function (radio) {
        radio.addEventListener("change", function () {
            saveDraft();
            updateStatus();
        });
    });

    // Submission helper preventing double submits
    function submitExam(auto) {
        if (isSubmitting) return;
        isSubmitting = true;
        if (auto && autoSubmittedInput) {
            autoSubmittedInput.value = "1";
        }
        try {
            sessionStorage.removeItem(storageKey);
        } catch (e) {
            // Ignore
        }
        if (submitTriggerBtn) submitTriggerBtn.disabled = true;
        if (confirmSubmitBtn) {
            confirmSubmitBtn.disabled = true;
            confirmSubmitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Submitting...';
        }
        examForm.submit();
    }

    // Submit confirmation modal
    if (submitTriggerBtn) {
        submitTriggerBtn.addEventListener("click", function () {
            let answered = 0;
            cards.forEach(function (_, idx) {
                if (isQuestionAnswered(idx)) answered++;
            });
            const unanswered = totalQuestions - answered;
            if (modalSummaryText) {
                modalSummaryText.innerHTML =
                    "You have answered <strong>" + answered + "</strong> out of <strong>" + totalQuestions + "</strong> questions."
                    + (unanswered > 0
                        ? '<br><span class="text-warning fw-semibold mt-1 d-inline-block"><i class="bi bi-exclamation-triangle me-1"></i>' + unanswered + ' question(s) are still unanswered.</span>'
                        : '<br><span class="text-success fw-semibold mt-1 d-inline-block"><i class="bi bi-check-circle me-1"></i>All questions attempted!</span>');
            }
            const modalEl = document.getElementById("submitConfirmModal");
            if (modalEl && window.bootstrap && bootstrap.Modal) {
                bootstrap.Modal.getOrCreateInstance(modalEl).show();
            } else if (window.confirm("Submit your examination now? You cannot re-attempt it.")) {
                submitExam(false);
            }
        });
    }

    if (confirmSubmitBtn) {
        confirmSubmitBtn.addEventListener("click", function () {
            submitExam(false);
        });
    }

    // Warn before accidental tab close while exam is active
    window.addEventListener("beforeunload", function (event) {
        if (!isSubmitting) {
            event.preventDefault();
            event.returnValue = "";
        }
    });

    // Countdown timer
    function formatTime(secs) {
        const s = Math.max(0, secs);
        const h = Math.floor(s / 3600);
        const m = Math.floor((s % 3600) / 60);
        const rem = s % 60;
        const mm = String(m).padStart(2, "0");
        const ss = String(rem).padStart(2, "0");
        return h > 0 ? String(h).padStart(2, "0") + ":" + mm + ":" + ss : mm + ":" + ss;
    }

    function tickTimer() {
        if (timerDisplay) {
            timerDisplay.textContent = formatTime(remainingSeconds);
        }
        if (timerBox) {
            timerBox.classList.remove("timer-warning", "timer-danger");
            if (remainingSeconds <= 60) {
                timerBox.classList.add("timer-danger");
            } else if (remainingSeconds <= 300) {
                timerBox.classList.add("timer-warning");
            }
        }
        if (remainingSeconds <= 0) {
            clearInterval(timerInterval);
            submitExam(true);
            return;
        }
        remainingSeconds--;
    }

    // Initialize UI
    showQuestion(0);
    tickTimer();
    const timerInterval = setInterval(tickTimer, 1000);
});
