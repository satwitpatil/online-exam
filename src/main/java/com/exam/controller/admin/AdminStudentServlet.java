package com.exam.controller.admin;

import com.exam.dao.StudentDAO;
import com.exam.model.Student;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/students")
public class AdminStudentServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String search = ValidationUtil.trimOrEmpty(req.getParameter("q"));
        try {
            List<Student> students = studentDAO.findAllWithStats(search);
            req.setAttribute("students", students);
            req.setAttribute("searchQuery", search);
            req.getRequestDispatcher("/WEB-INF/views/admin/students.jsp").forward(req, resp);
        } catch (SQLException ex) {
            throw new ServletException("Error loading registered students.", ex);
        }
    }
}
