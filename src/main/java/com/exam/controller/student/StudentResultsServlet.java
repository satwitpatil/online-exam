package com.exam.controller.student;

import com.exam.dao.ExamResultDAO;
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

@WebServlet("/student/results")
public class StudentResultsServlet extends HttpServlet {

    private final ExamResultDAO resultDAO = new ExamResultDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Student student = (Student) req.getSession().getAttribute(AppConstants.SESSION_STUDENT);
        try {
            List<ExamResult> results = resultDAO.findByStudentId(student.getStudentId());
            req.setAttribute("results", results);
            req.getRequestDispatcher("/WEB-INF/views/student/results.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading previous exam results.", ex);
        }
    }
}
