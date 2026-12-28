package com.exam.controller.student;

import com.exam.dao.ExamDAO;
import com.exam.dao.ExamResultDAO;
import com.exam.model.Exam;
import com.exam.model.ExamResult;
import com.exam.model.Student;
import com.exam.util.AppConstants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/student/dashboard")
public class StudentDashboardServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();
    private final ExamResultDAO resultDAO = new ExamResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Student student = (Student) req.getSession().getAttribute(AppConstants.SESSION_STUDENT);
        try {
            List<Exam> exams = examDAO.findActiveForStudent(student.getStudentId());
            List<ExamResult> results = resultDAO.findByStudentId(student.getStudentId());

            int pendingExams = 0;
            for (Exam e : exams) {
                if (!e.isAttempted()) {
                    pendingExams++;
                }
            }

            double avgPercentage = 0.0;
            double bestPercentage = 0.0;
            int passedCount = 0;
            if (!results.isEmpty()) {
                double sum = 0.0;
                for (ExamResult r : results) {
                    sum += r.getPercentage();
                    if (r.getPercentage() > bestPercentage) {
                        bestPercentage = r.getPercentage();
                    }
                    if ("PASS".equalsIgnoreCase(r.getStatus())) {
                        passedCount++;
                    }
                }
                avgPercentage = sum / results.size();
            }

            req.setAttribute("exams", exams);
            req.setAttribute("results", results);
            req.setAttribute("pendingExams", pendingExams);
            req.setAttribute("completedExams", results.size());
            req.setAttribute("passedCount", passedCount);
            req.setAttribute("averagePercentage", avgPercentage);
            req.setAttribute("bestPercentage", bestPercentage);
            req.getRequestDispatcher("/WEB-INF/views/student/dashboard.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading student dashboard.", ex);
        }
    }
}
