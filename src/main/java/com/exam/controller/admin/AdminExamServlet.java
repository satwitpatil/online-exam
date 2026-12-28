package com.exam.controller.admin;

import com.exam.dao.ExamDAO;
import com.exam.model.Admin;
import com.exam.model.Exam;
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
import java.util.List;

@WebServlet("/admin/exams")
public class AdminExamServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "new" -> {
                    Exam exam = new Exam();
                    exam.setDurationMinutes(15);
                    exam.setPassPercentage(40.0);
                    exam.setActive(true);
                    req.setAttribute("exam", exam);
                    req.setAttribute("mode", "create");
                    req.getRequestDispatcher("/WEB-INF/views/admin/exam-form.jsp").forward(req, resp);
                }
                case "edit" -> {
                    Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
                    if (examId == null) {
                        redirectWithError(req, resp, "Invalid exam ID.");
                        return;
                    }
                    Exam exam = examDAO.findById(examId);
                    if (exam == null) {
                        redirectWithError(req, resp, "Exam not found.");
                        return;
                    }
                    req.setAttribute("exam", exam);
                    req.setAttribute("mode", "edit");
                    req.getRequestDispatcher("/WEB-INF/views/admin/exam-form.jsp").forward(req, resp);
                }
                default -> {
                    List<Exam> exams = examDAO.findAllWithStats();
                    req.setAttribute("exams", exams);
                    req.getRequestDispatcher("/WEB-INF/views/admin/exams.jsp").forward(req, resp);
                }
            }
        } catch (SQLException ex) {
            throw new ServletException("Error loading examinations.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            switch (action) {
                case "save" -> handleSave(req, resp);
                case "toggle" -> handleToggle(req, resp);
                case "delete" -> handleDelete(req, resp);
                default -> redirectWithError(req, resp, "Unsupported exam action.");
            }
        } catch (SQLException ex) {
            throw new ServletException("Error saving examination changes.", ex);
        }
    }

    private void handleSave(HttpServletRequest req, HttpServletResponse resp)
            throws SQLException, ServletException, IOException {
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
        String title = ValidationUtil.trimOrEmpty(req.getParameter("title"));
        String subject = ValidationUtil.trimOrEmpty(req.getParameter("subject"));
        String description = ValidationUtil.trimOrEmpty(req.getParameter("description"));
        Integer duration = ValidationUtil.parsePositiveInt(req.getParameter("durationMinutes"));
        Double passPct = ValidationUtil.parsePercentage(req.getParameter("passPercentage"));
        boolean active = "1".equals(req.getParameter("isActive")) || "on".equalsIgnoreCase(req.getParameter("isActive"));

        Exam exam = new Exam();
        if (examId != null) {
            exam.setExamId(examId);
        }
        exam.setTitle(title);
        exam.setSubject(subject);
        exam.setDescription(description);
        exam.setDurationMinutes(duration != null ? duration : 0);
        exam.setPassPercentage(passPct != null ? passPct : 40.0);
        exam.setActive(active);

        String error = validateExam(title, subject, description, duration, passPct);
        if (error != null) {
            req.setAttribute("error", error);
            req.setAttribute("exam", exam);
            req.setAttribute("mode", examId != null ? "edit" : "create");
            req.getRequestDispatcher("/WEB-INF/views/admin/exam-form.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession(false);
        Admin admin = session != null ? (Admin) session.getAttribute(AppConstants.SESSION_ADMIN) : null;

        if (examId == null) {
            if (admin != null) {
                exam.setCreatedBy(admin.getAdminId());
            }
            examDAO.create(exam);
            redirectWithSuccess(req, resp, "Exam created successfully. Now add questions to it.");
        } else {
            boolean updated = examDAO.update(exam);
            if (updated) {
                redirectWithSuccess(req, resp, "Exam updated successfully.");
            } else {
                redirectWithError(req, resp, "Exam not found or could not be updated.");
            }
        }
    }

    private void handleToggle(HttpServletRequest req, HttpServletResponse resp) throws SQLException, IOException {
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (examId == null) {
            redirectWithError(req, resp, "Invalid exam ID.");
            return;
        }
        if (examDAO.toggleActive(examId)) {
            redirectWithSuccess(req, resp, "Exam visibility status updated.");
        } else {
            redirectWithError(req, resp, "Exam not found.");
        }
    }

    private void handleDelete(HttpServletRequest req, HttpServletResponse resp) throws SQLException, IOException {
        Integer examId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (examId == null) {
            redirectWithError(req, resp, "Invalid exam ID.");
            return;
        }
        if (examDAO.delete(examId)) {
            redirectWithSuccess(req, resp, "Exam and its associated questions/results were deleted.");
        } else {
            redirectWithError(req, resp, "Exam not found.");
        }
    }

    private String validateExam(String title, String subject, String description, Integer duration, Double passPct) {
        if (ValidationUtil.isBlank(title) || ValidationUtil.exceedsLength(title, 150)) {
            return "Exam title is required (max 150 characters).";
        }
        if (ValidationUtil.isBlank(subject) || ValidationUtil.exceedsLength(subject, 100)) {
            return "Subject is required (max 100 characters).";
        }
        if (ValidationUtil.exceedsLength(description, 1000)) {
            return "Description must be 1000 characters or fewer.";
        }
        if (duration == null || duration < 1 || duration > 360) {
            return "Duration must be a whole number between 1 and 360 minutes.";
        }
        if (passPct == null) {
            return "Pass percentage must be between 0 and 100.";
        }
        return null;
    }

    private void redirectWithSuccess(HttpServletRequest req, HttpServletResponse resp, String msg) throws IOException {
        req.getSession().setAttribute(AppConstants.FLASH_SUCCESS, msg);
        resp.sendRedirect(req.getContextPath() + "/admin/exams");
    }

    private void redirectWithError(HttpServletRequest req, HttpServletResponse resp, String msg) throws IOException {
        req.getSession().setAttribute(AppConstants.FLASH_ERROR, msg);
        resp.sendRedirect(req.getContextPath() + "/admin/exams");
    }
}
