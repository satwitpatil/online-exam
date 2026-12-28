package com.exam.controller.admin;

import com.exam.dao.ExamDAO;
import com.exam.dao.ExamResultDAO;
import com.exam.dao.StudentAnswerDAO;
import com.exam.model.Exam;
import com.exam.model.ExamResult;
import com.exam.model.StudentAnswer;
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

@WebServlet("/admin/results")
public class AdminResultServlet extends HttpServlet {

    private final ExamResultDAO resultDAO = new ExamResultDAO();
    private final StudentAnswerDAO answerDAO = new StudentAnswerDAO();
    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        try {
            if ("view".equals(action)) {
                Integer resultId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
                if (resultId == null) {
                    req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Invalid result ID.");
                    resp.sendRedirect(req.getContextPath() + "/admin/results");
                    return;
                }
                ExamResult result = resultDAO.findById(resultId);
                if (result == null) {
                    req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Result not found.");
                    resp.sendRedirect(req.getContextPath() + "/admin/results");
                    return;
                }
                List<StudentAnswer> answers = answerDAO.findDetailedByResultId(resultId);
                req.setAttribute("result", result);
                req.setAttribute("answers", answers);
                req.getRequestDispatcher("/WEB-INF/views/admin/result-detail.jsp").forward(req, resp);
                return;
            }

            Integer examIdFilter = ValidationUtil.parsePositiveInt(req.getParameter("examId"));
            String search = ValidationUtil.trimOrEmpty(req.getParameter("q"));
            List<Exam> exams = examDAO.findAllWithStats();
            List<ExamResult> results = resultDAO.findAll(examIdFilter, search);

            req.setAttribute("exams", exams);
            req.setAttribute("results", results);
            req.setAttribute("selectedExamId", examIdFilter);
            req.setAttribute("searchQuery", search);
            req.getRequestDispatcher("/WEB-INF/views/admin/results.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading student examination results.", ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = ValidationUtil.trimOrEmpty(req.getParameter("action"));
        if (!"reset".equals(action)) {
            req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Unsupported result action.");
            resp.sendRedirect(req.getContextPath() + "/admin/results");
            return;
        }

        Integer resultId = ValidationUtil.parsePositiveInt(req.getParameter("id"));
        if (resultId == null) {
            req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Invalid result ID.");
            resp.sendRedirect(req.getContextPath() + "/admin/results");
            return;
        }

        try {
            ExamResult result = resultDAO.findById(resultId);
            if (result == null) {
                req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Result record not found.");
            } else if (resultDAO.deleteById(resultId)) {
                req.getSession().setAttribute(
                        AppConstants.FLASH_SUCCESS,
                        "Re-attempt allowed! " + result.getStudentName()
                                + " can now take \"" + result.getExamTitle() + "\" again."
                );
            } else {
                req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Could not reset this attempt.");
            }
            resp.sendRedirect(req.getContextPath() + "/admin/results");
        } catch (SQLException ex) {
            throw new ServletException("Error resetting student examination attempt.", ex);
        }
    }
}
