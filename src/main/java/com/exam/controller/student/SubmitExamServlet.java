package com.exam.controller.student;

import com.exam.dao.ExamResultDAO;
import com.exam.dao.ExamResultDAO.DuplicateSubmissionException;
import com.exam.model.Student;
import com.exam.util.AppConstants;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/student/exam/submit")
public class SubmitExamServlet extends HttpServlet {

    private final ExamResultDAO resultDAO = new ExamResultDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        Student student = (Student) session.getAttribute(AppConstants.SESSION_STUDENT);
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("examId"));

        if (examId == null) {
            session.setAttribute(AppConstants.FLASH_ERROR, "Invalid exam submission request.");
            resp.sendRedirect(req.getContextPath() + "/student/exams");
            return;
        }

        // Reject if already submitted
        try {
            Integer existingId = resultDAO.findResultId(student.getStudentId(), examId);
            if (existingId != null) {
                clearActiveExamSession(session);
                session.setAttribute(AppConstants.FLASH_ERROR, "This examination has already been submitted. Duplicate submissions are not allowed.");
                resp.sendRedirect(req.getContextPath() + "/student/results/view?id=" + existingId);
                return;
            }

            Integer activeExamId = (Integer) session.getAttribute(AppConstants.SESSION_ACTIVE_EXAM_ID);
            Long startMillis = (Long) session.getAttribute(AppConstants.SESSION_EXAM_START_MILLIS);
            Integer durationSeconds = (Integer) session.getAttribute(AppConstants.SESSION_EXAM_DURATION_SECONDS);
            boolean timedOut = "1".equals(req.getParameter("autoSubmitted"));

            if (activeExamId != null && activeExamId.equals(examId) && startMillis != null && durationSeconds != null) {
                long elapsed = (System.currentTimeMillis() - startMillis) / 1000L;
                if (elapsed > durationSeconds + AppConstants.TIMER_GRACE_SECONDS) {
                    timedOut = true;
                }
            }

            // Collect answers submitted as parameters named "q_<questionId>"
            Map<Integer, String> submittedAnswers = new HashMap<>();
            @SuppressWarnings("unchecked")
            List<Integer> sessionQuestionIds = (List<Integer>) session.getAttribute(AppConstants.SESSION_EXAM_QUESTION_IDS);
            if (sessionQuestionIds != null && activeExamId != null && activeExamId.equals(examId)) {
                for (Integer qId : sessionQuestionIds) {
                    String selected = ValidationUtil.normalizeOption(req.getParameter("q_" + qId));
                    if (selected != null) {
                        submittedAnswers.put(qId, selected);
                    }
                }
            } else {
                // Fallback: extract any valid q_<id> parameter directly (server still validates against DB exam questions)
                for (Map.Entry<String, String[]> entry : req.getParameterMap().entrySet()) {
                    String param = entry.getKey();
                    if (param.startsWith("q_") && entry.getValue().length > 0) {
                        Integer qId = ValidationUtil.parsePositiveInt(param.substring(2));
                        String selected = ValidationUtil.normalizeOption(entry.getValue()[0]);
                        if (qId != null && selected != null) {
                            submittedAnswers.put(qId, selected);
                        }
                    }
                }
            }

            int resultId = resultDAO.evaluateAndSaveSubmission(student.getStudentId(), examId, submittedAnswers);
            clearActiveExamSession(session);

            if (timedOut) {
                session.setAttribute(AppConstants.FLASH_SUCCESS, "Time expired — your examination was automatically submitted and graded.");
            } else {
                session.setAttribute(AppConstants.FLASH_SUCCESS, "Examination submitted successfully! Here is your detailed result.");
            }
            resp.sendRedirect(req.getContextPath() + "/student/results/view?id=" + resultId);
        } catch (DuplicateSubmissionException ex) {
            clearActiveExamSession(session);
            session.setAttribute(AppConstants.FLASH_ERROR, "You have already submitted this examination.");
            if (ex.getExistingResultId() > 0) {
                resp.sendRedirect(req.getContextPath() + "/student/results/view?id=" + ex.getExistingResultId());
            } else {
                resp.sendRedirect(req.getContextPath() + "/student/results");
            }
        } catch (SQLException ex) {
            throw new ServletException("Error saving examination submission.", ex);
        }
    }

    private void clearActiveExamSession(HttpSession session) {
        session.removeAttribute(AppConstants.SESSION_ACTIVE_EXAM_ID);
        session.removeAttribute(AppConstants.SESSION_EXAM_START_MILLIS);
        session.removeAttribute(AppConstants.SESSION_EXAM_DURATION_SECONDS);
        session.removeAttribute(AppConstants.SESSION_EXAM_QUESTION_IDS);
    }
}
