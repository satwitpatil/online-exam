package com.exam.controller.common;

import com.exam.util.AppConstants;
import com.exam.util.ValidationUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        String role = null;
        if (session != null) {
            role = (String) session.getAttribute(AppConstants.SESSION_ROLE);
            session.invalidate();
        }
        // Issue a fresh session with a new CSRF token for login page forms
        HttpSession fresh = req.getSession(true);
        fresh.setAttribute(AppConstants.SESSION_CSRF_TOKEN, ValidationUtil.generateCsrfToken());

        if (AppConstants.ROLE_ADMIN.equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/admin-login.jsp?loggedOut=1");
        } else {
            resp.sendRedirect(req.getContextPath() + "/student-login.jsp?loggedOut=1");
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        // Logout must be POST to prevent CSRF logout; redirect safely home
        resp.sendRedirect(req.getContextPath() + "/index.jsp");
    }
}
