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

@WebServlet("/student-register")
public class StudentRegisterServlet extends HttpServlet {

    private final StudentDAO studentDAO = new StudentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && AppConstants.ROLE_STUDENT.equals(session.getAttribute(AppConstants.SESSION_ROLE))) {
            resp.sendRedirect(req.getContextPath() + "/student/dashboard");
            return;
        }
        req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String fullName = ValidationUtil.trimOrEmpty(req.getParameter("fullName"));
        String email = ValidationUtil.trimOrEmpty(req.getParameter("email")).toLowerCase();
        String rollNumber = ValidationUtil.trimOrEmpty(req.getParameter("rollNumber")).toUpperCase();
        String department = ValidationUtil.trimOrEmpty(req.getParameter("department"));
        String phone = ValidationUtil.trimOrEmpty(req.getParameter("phone"));
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");

        // Keep safe fields for repopulation on validation error (never passwords)
        req.setAttribute("fullName", fullName);
        req.setAttribute("email", email);
        req.setAttribute("rollNumber", rollNumber);
        req.setAttribute("department", department);
        req.setAttribute("phone", phone);

        String error = validate(fullName, email, rollNumber, department, phone, password, confirmPassword);
        if (error != null) {
            req.setAttribute("error", error);
            req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
            return;
        }

        try {
            if (studentDAO.existsByEmail(email)) {
                req.setAttribute("error", "An account with this email address already exists.");
                req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
                return;
            }
            if (studentDAO.existsByRollNumber(rollNumber)) {
                req.setAttribute("error", "This roll number is already registered.");
                req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
                return;
            }

            Student student = new Student();
            student.setFullName(fullName);
            student.setEmail(email);
            student.setRollNumber(rollNumber);
            student.setDepartment(department);
            student.setPhone(phone.isEmpty() ? null : phone);
            student.setPasswordHash(PasswordUtil.hashPassword(password));

            int newId = studentDAO.create(student);
            if (newId > 0) {
                resp.sendRedirect(req.getContextPath() + "/student-login.jsp?registered=1");
            } else {
                req.setAttribute("error", "Could not complete registration. Please try again.");
                req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
            }
        } catch (SQLException ex) {
            req.setAttribute("error", "Database error during registration. Please verify MySQL is running.");
            req.getRequestDispatcher("/student-register.jsp").forward(req, resp);
        }
    }

    private String validate(String fullName, String email, String rollNumber, String department,
                            String phone, String password, String confirmPassword) {
        if (ValidationUtil.isBlank(fullName) || fullName.length() < 2 || ValidationUtil.exceedsLength(fullName, 100)) {
            return "Full name must be between 2 and 100 characters.";
        }
        if (!ValidationUtil.isValidEmail(email)) {
            return "Please enter a valid email address.";
        }
        if (!ValidationUtil.isValidRollNumber(rollNumber)) {
            return "Roll number must be 2–30 characters (letters, digits, -, _, /).";
        }
        if (ValidationUtil.isBlank(department) || ValidationUtil.exceedsLength(department, 80)) {
            return "Department is required (max 80 characters).";
        }
        if (!ValidationUtil.isValidPhone(phone)) {
            return "Please enter a valid phone number (7–20 digits) or leave it blank.";
        }
        if (!ValidationUtil.isValidPassword(password)) {
            return "Password must be between " + AppConstants.MIN_PASSWORD_LENGTH + " and 100 characters.";
        }
        if (!password.equals(confirmPassword)) {
            return "Password and confirm password do not match.";
        }
        return null;
    }
}
