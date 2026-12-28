package com.exam.controller.student;

import com.exam.dao.ExamDAO;
import com.exam.dao.ExamResultDAO;
import com.exam.dao.QuestionDAO;
import com.exam.model.Exam;
import com.exam.model.Question;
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
import java.util.ArrayList;
import java.util.List;

@WebServlet("/student/exam/start")
public class StartExamServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();
    private final QuestionDAO questionDAO = new QuestionDAO();
    private final ExamResultDAO resultDAO = new ExamResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        Student student = (Student) session.getAttribute(AppConstants.SESSION_STUDENT);
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("examId"));

        if (examId == null) {
            session.setAttribute(AppConstants.FLASH_ERROR, "Invalid examination selected.");
            resp.sendRedirect(req.getContextPath() + "/student/exams");
            return;
        }

        try {
            Exam exam = examDAO.findById(examId);
            if (exam == null || !exam.isActive()) {
                session.setAttribute(AppConstants.FLASH_ERROR, "This examination is not currently available.");
                resp.sendRedirect(req.getContextPath() + "/student/exams");
                return;
            }

            // Prevent starting an exam that has already been submitted
            Integer existingResultId = resultDAO.findResultId(student.getStudentId(), examId);
            if (existingResultId != null) {
                session.setAttribute(AppConstants.FLASH_ERROR, "You have already completed this examination. Viewing your result instead.");
                resp.sendRedirect(req.getContextPath() + "/student/results/view?id=" + existingResultId);
                return;
            }

            // Load questions WITHOUT correct_option
            List<Question> questions = questionDAO.findByExamForAttempt(examId);
            if (questions.isEmpty()) {
                session.setAttribute(AppConstants.FLASH_ERROR, "This examination currently has no questions.");
                resp.sendRedirect(req.getContextPath() + "/student/exams");
                return;
            }

            long nowMillis = System.currentTimeMillis();
            int durationSeconds = exam.getDurationMinutes() * 60;

            Integer activeExamId = (Integer) session.getAttribute(AppConstants.SESSION_ACTIVE_EXAM_ID);
            Long startMillis = (Long) session.getAttribute(AppConstants.SESSION_EXAM_START_MILLIS);

            // Preserve original server start time on refresh so timer cannot be reset
            if (activeExamId == null || !activeExamId.equals(examId) || startMillis == null) {
                startMillis = nowMillis;
                List<Integer> qIds = new ArrayList<>();
                for (Question q : questions) {
                    qIds.add(q.getQuestionId());
                }
                session.setAttribute(AppConstants.SESSION_ACTIVE_EXAM_ID, examId);
                session.setAttribute(AppConstants.SESSION_EXAM_START_MILLIS, startMillis);
                session.setAttribute(AppConstants.SESSION_EXAM_DURATION_SECONDS, durationSeconds);
                session.setAttribute(AppConstants.SESSION_EXAM_QUESTION_IDS, qIds);

                // Ensure session stays alive for the full exam plus buffer
                session.setMaxInactiveInterval(Math.max(45 * 60, durationSeconds + 300));
            }

            long elapsedSeconds = Math.max(0L, (nowMillis - startMillis) / 1000L);
            long remainingSeconds = Math.max(0L, durationSeconds - elapsedSeconds);

            req.setAttribute("exam", exam);
            req.setAttribute("questions", questions);
            req.setAttribute("remainingSeconds", remainingSeconds);
            req.setAttribute("totalMarks", exam.getTotalMarks());
            req.getRequestDispatcher("/WEB-INF/views/student/take-exam.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error starting examination.", ex);
        }
    }
}
