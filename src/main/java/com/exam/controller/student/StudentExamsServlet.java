package com.exam.controller.student;

import com.exam.dao.ExamDAO;
import com.exam.model.Exam;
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

@WebServlet("/student/exams")
public class StudentExamsServlet extends HttpServlet {

    private final ExamDAO examDAO = new ExamDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Student student = (Student) req.getSession().getAttribute(AppConstants.SESSION_STUDENT);
        try {
            List<Exam> exams = examDAO.findActiveForStudent(student.getStudentId());
            req.setAttribute("exams", exams);
            req.getRequestDispatcher("/WEB-INF/views/student/exams.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading available examinations.", ex);
        }
    }
}
