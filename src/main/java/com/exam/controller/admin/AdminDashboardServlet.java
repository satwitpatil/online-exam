package com.exam.controller.admin;

import com.exam.dao.AdminDAO;
import com.exam.dao.ExamDAO;
import com.exam.dao.ExamResultDAO;
import com.exam.model.DashboardStats;
import com.exam.model.Exam;
import com.exam.model.ExamResult;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/dashboard")
public class AdminDashboardServlet extends HttpServlet {

    private final AdminDAO adminDAO = new AdminDAO();
    private final ExamResultDAO resultDAO = new ExamResultDAO();
    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            DashboardStats stats = adminDAO.getDashboardStats();
            List<ExamResult> recentResults = resultDAO.findRecent(8);
            List<Exam> exams = examDAO.findAllWithStats();

            req.setAttribute("stats", stats);
            req.setAttribute("recentResults", recentResults);
            req.setAttribute("exams", exams);
            req.getRequestDispatcher("/WEB-INF/views/admin/dashboard.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Unable to load admin dashboard statistics.", ex);
        }
    }
}
