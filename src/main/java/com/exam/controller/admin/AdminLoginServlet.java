package com.exam.controller.admin;

import com.exam.dao.AdminDAO;
import com.exam.model.Admin;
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

@WebServlet("/admin-login")
public class AdminLoginServlet extends HttpServlet {

    private final AdminDAO adminDAO = new AdminDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session != null && AppConstants.ROLE_ADMIN.equals(session.getAttribute(AppConstants.SESSION_ROLE))) {
            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
            return;
        }
        req.getRequestDispatcher("/admin-login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String identifier = ValidationUtil.trimOrEmpty(req.getParameter("identifier"));
        String password = req.getParameter("password");

        if (ValidationUtil.isBlank(identifier) || ValidationUtil.isBlank(password)) {
            req.setAttribute("error", "Please enter both username/email and password.");
            req.setAttribute("identifier", identifier);
            req.getRequestDispatcher("/admin-login.jsp").forward(req, resp);
            return;
        }

        try {
            Admin admin = adminDAO.findByUsernameOrEmail(identifier);
            if (admin == null || !PasswordUtil.verifyPassword(password, admin.getPasswordHash())) {
                req.setAttribute("error", "Invalid admin credentials. Please try again.");
                req.setAttribute("identifier", identifier);
                req.getRequestDispatcher("/admin-login.jsp").forward(req, resp);
                return;
            }

            // Clear password hash from object held in session
            admin.setPasswordHash(null);

            // Mitigate session fixation by rotating the session ID
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession newSession = req.getSession(true);
            newSession.setAttribute(AppConstants.SESSION_ROLE, AppConstants.ROLE_ADMIN);
            newSession.setAttribute(AppConstants.SESSION_ADMIN, admin);
            newSession.setAttribute(AppConstants.SESSION_CSRF_TOKEN, ValidationUtil.generateCsrfToken());

            resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
        } catch (SQLException ex) {
            req.setAttribute("error", "Database error while signing in. Please verify MySQL is running.");
            req.setAttribute("identifier", identifier);
            req.getRequestDispatcher("/admin-login.jsp").forward(req, resp);
        }
    }
}
