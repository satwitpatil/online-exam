package com.exam.controller.student;

import com.exam.dao.StudentDAO;
import com.exam.model.Student;
import com.exam.util.AppConstants;
import com.exam.util.PasswordUtil;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/student-login")
public class StudentLoginServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && AppConstants.ROLE_STUDENT.equals(session.getAttribute(AppConstants.SESSION_ROLE))) {
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }
        req.getRequestDispatcher("/student-login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = ValidationUtil.trimOrEmpty(req.getParameter("email")).toLowerCase();
        String password = req.getParameter("password");

        if (!ValidationUtil.isValidEmail(email) || ValidationUtil.isBlank(password)) {
            req.setAttribute("error", "Please enter a valid email address and password.");
            req.setAttribute("email", email);
            req.getRequestDispatcher("/student-login.jsp").forward(req, resp);
            return;
        }

        try {
            Student student = studentDAO.findByEmail(email);
            if (student == null || !PasswordUtil.verifyPassword(password, student.getPasswordHash())) {
                req.setAttribute("error", "Invalid email or password. Please try again.");
                req.setAttribute("email", email);
                req.getRequestDispatcher("/student-login.jsp").forward(req, resp);
                return;
            }

            // Never keep password hash in session
            student.setPasswordHash(null);

            // Rotate session ID to prevent session fixation
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = req.getSession(true);
            newSession.setAttribute(AppConstants.SESSION_ROLE, AppConstants.ROLE_STUDENT);
            newSession.setAttribute(AppConstants.SESSION_STUDENT, student);
            newSession.setAttribute(AppConstants.SESSION_CSRF_TOKEN, ValidationUtil.generateCsrfToken());

            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
        } catch (SQLException ex) {
            req.setAttribute("error", "Database error while signing in. Please verify MySQL is running.");
            req.setAttribute("email", email);
            req.getRequestDispatcher("/student-login.jsp").forward(req, resp);
        }
    }
}
