package com.exam.controller.student;

import com.exam.dao.ExamResultDAO;
import com.exam.dao.StudentAnswerDAO;
import com.exam.model.ExamResult;
import com.exam.model.Student;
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

@WebServlet("/student/results/view")
public class ResultDetailServlet extends HttpServlet {

    private final ExamResultDAO resultDAO = new ExamResultDAO();
    private final StudentAnswerDAO answerDAO = new StudentAnswerDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Student student = (Student) req.getSession().getAttribute(AppConstants.SESSION_STUDENT);
        Integer resultId = ValidationUtil.parsePositiveInt(req.getParameter("id"));

        if (resultId == null) {
            req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Invalid result reference.");
            resp.sendRedirect(req.getContextPath() + "/student/results");
            return;
        }

        try {
            ExamResult result = resultDAO.findById(resultId);
            if (result == null) {
                req.getSession().setAttribute(AppConstants.FLASH_ERROR, "Examination result not found.");
                resp.sendRedirect(req.getContextPath() + "/student/results");
                return;
            }

            // Ownership enforcement: students can ONLY view their own submitted results
            if (result.getStudentId() != student.getStudentId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "You are not authorized to view this result.");
                return;
            }

            List<StudentAnswer> answers = answerDAO.findDetailedByResultId(resultId);
            req.setAttribute("result", result);
            req.setAttribute("answers", answers);
            req.getRequestDispatcher("/WEB-INF/views/student/result-detail.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading result details.", ex);
        }
    }
}
