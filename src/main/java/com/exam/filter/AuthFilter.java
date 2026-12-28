package com.exam.filter;

import com.exam.util.AppConstants;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * Enforces role-based access control and disables browser caching on protected
 * /admin/* and /student/* routes.
 */
@WebFilter(urlPatterns = {"/admin/*", "/student/*"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse resp = (HttpServletResponse) response;

        // Prevent Back-button from showing stale private views after logout
        resp.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        resp.setHeader("Pragma", "no-cache");
        resp.setDateHeader("Expires", 0);

        String path = req.getRequestURI().substring(req.getContextPath().length());
        HttpSession session = req.getSession(false);
        String role = session != null ? (String) session.getAttribute(AppConstants.SESSION_ROLE) : null;

        if (path.startsWith("/admin/")) {
            if (session == null || role == null || session.getAttribute(AppConstants.SESSION_ADMIN) == null) {
                if (AppConstants.ROLE_STUDENT.equals(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required.");
                    return;
                }
                resp.sendRedirect(req.getContextPath() + "/admin-login.jsp?error=auth");
                return;
            }
            if (!AppConstants.ROLE_ADMIN.equals(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Admin access required.");
                return;
            }
        } else if (path.startsWith("/student/")) {
            if (session == null || role == null || session.getAttribute(AppConstants.SESSION_STUDENT) == null) {
                if (AppConstants.ROLE_ADMIN.equals(role)) {
                    resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Student access required.");
                    return;
                }
                resp.sendRedirect(req.getContextPath() + "/student-login.jsp?error=auth");
                return;
            }
            if (!AppConstants.ROLE_STUDENT.equals(role)) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Student access required.");
                return;
            }
        }

        chain.doFilter(request, response);
    }
}
