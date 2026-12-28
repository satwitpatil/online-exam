package com.exam.controller.admin;

import com.exam.dao.ExamDAO;
import com.exam.dao.QuestionDAO;
import com.exam.model.Exam;
import com.exam.model.Question;
import com.exam.util.AppConstants;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/questions")
public class AdminQuestionServlet extends HttpServlet {

    private final QuestionDAO questionDAO = new QuestionDAO();
    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            List<Exam> exams = examDAO.findAllWithStats();
            req.setAttribute("exams", exams);

            switch (action) {
                case "new" -> {
                    Question q = new Question();
                    q.setMarks(1);
                    q.setCorrectOption("A");
                    Integer preselectedExam = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
                    if (preselectedExam != null) {
                        q.setExamId(preselectedExam);
                    }
                    req.setAttribute("question", q);
                    req.setAttribute("mode", "create");
                    req.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    Integer questionId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
                    if (questionId == null) {
                        redirectWithError(req, resp, "Invalid question ID.", null);
                        return;
                    }
                    Question q = questionDAO.findById(questionId);
                    if (q == null) {
                        redirectWithError(req, resp, "Question not found.", null);
                        return;
                    }
                    req.setAttribute("question", q);
                    req.setAttribute("mode", "edit");
                    req.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(req, resp);
                }
                default -> {
                    Integer examIdFilter = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
                    String search = ValidationUtil.trimOrEmpty(req.getParameter("q"));
                    List<Question> questions = questionDAO.findAll(examIdFilter, search);
                    req.setAttribute("questions", questions);
                    req.setAttribute("selectedExamId", examIdFilter);
                    req.setAttribute("searchQuery", search);
                    req.getRequestDispatcher("/WEB-INF/views/admin/questions.jsp").forward(req, resp);
                }
            }
        } catch (SQLException ex) {
            throw new ServletException("Error loading questions.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "save" -> handleSave(req, resp);
                case "delete" -> handleDelete(req, resp);
                default -> redirectWithError(req, resp, "Unsupported question action.", null);
            }
        } catch (SQLException ex) {
            throw new ServletException("Error saving question changes.", ex);
        }
    }

    private void handleSave(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer questionId = ValidationUtil.parsePositiveInt(req.getParameter("questionId"));
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
        String questionText = ValidationUtil.trimOrEmpty(req.getParameter("questionText"));
        String optionA = ValidationUtil.trimOrEmpty(req.getParameter("optionA"));
        String optionB = ValidationUtil.trimOrEmpty(req.getParameter("optionB"));
        String optionC = ValidationUtil.trimOrEmpty(req.getParameter("optionC"));
        String optionD = ValidationUtil.trimOrEmpty(req.getParameter("optionD"));
        String correctOption = ValidationUtil.normalizeOption(req.getParameter("correctOption"));
        Integer marks = ValidationUtil.parsePositiveInt(req.getParameter("marks"));

        Question q = new Question();
        if (questionId != null) {
            q.setQuestionId(questionId);
        }
        q.setExamId(examId != null ? examId : 0);
        q.setQuestionText(questionText);
        q.setOptionA(optionA);
        q.setOptionB(optionB);
        q.setOptionC(optionC);
        q.setOptionD(optionD);
        q.setCorrectOption(correctOption != null ? correctOption : "A");
        q.setMarks(marks != null ? marks : 1);

        String error = validateQuestion(examId, questionText, optionA, optionB, optionC, optionD, correctOption, marks);
        if (error == null && examDAO.findById(examId) == null) {
            error = "Selected examination does not exist.";
        }

        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("question", q);
            req.setAttribute("exams", examDAO.findAllWithStats());
            req.setAttribute("mode", questionId != null ? "edit" : "create");
            req.getRequestDispatcher("/WEB-INF/views/admin/question-form.jsp").forward(req, resp);
            return;
        }

        if (questionId == null) {
            questionDAO.create(q);
            redirectWithSuccess(req, resp, "Question added successfully.", examId);
        } else {
            boolean updated = questionDAO.update(q);
            if (updated) {
                redirectWithSuccess(req, resp, "Question updated successfully.", examId);
            } else {
                redirectWithError(req, resp, "Question not found.", examId);
            }
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp) throws SQLException, IOException {
        Integer questionId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        Integer filterExamId = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
        if (questionId == null) {
            redirectWithError(req, resp, "Invalid question ID.", filterExamId);
            return;
        }
        if (questionDAO.delete(questionId)) {
            redirectWithSuccess(req, resp, "Question deleted successfully.", filterExamId);
        } else {
            redirectWithError(req, resp, "Question not found.", filterExamId);
        }
    }

    private String validateQuestion(Integer examId, String text, String a, String b, String c, String d,
                                    String correctOption, Integer marks) {
        if (examId == null) {
            return "Please select an examination.";
        }
        if (ValidationUtil.isBlank(text) || ValidationUtil.exceedsLength(text, 2000)) {
            return "Question text is required (max 2000 characters).";
        }
        if (ValidationUtil.isBlank(a) || ValidationUtil.isBlank(b)
                || ValidationUtil.isBlank(c) || ValidationUtil.isBlank(d)) {
            return "All four options (A, B, C, and D) are required.";
        }
        if (ValidationUtil.exceedsLength(a, 500) || ValidationUtil.exceedsLength(b, 500)
                || ValidationUtil.exceedsLength(c, 500) || ValidationUtil.exceedsLength(d, 500)) {
            return "Each option must be 500 characters or fewer.";
        }
        if (correctOption == null) {
            return "Please select a valid correct option (A, B, C, or D).";
        }
        if (marks == null || marks < 1 || marks > 100) {
            return "Marks must be a whole number between 1 and 100.";
        }
        return null;
    }

    private void redirectWithSuccess(HttpServletRequest req, HttpServletResponse resp, String msg, Integer examId)
            throws IOException {
        req.getSession().setAttribute(AppConstants.FLASH_SUCCESS, msg);
        String suffix = examId != null ? "?examId=" + examId : "";
        resp.sendRedirect(req.getContextPath() + "/admin/questions" + suffix);
    }

    private void redirectWithError(HttpServletRequest req, HttpServletResponse resp, String msg, Integer examId)
            throws IOException {
        req.getSession().setAttribute(AppConstants.FLASH_ERROR, msg);
        String suffix = examId != null ? "?examId=" + examId : "";
        resp.sendRedirect(req.getContextPath() + "/admin/questions" + suffix);
    }
}
