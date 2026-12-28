package com.exam.dao;

import com.exam.model.Admin;
import com.exam.model.DashboardStats;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class AdminDAO {

    public Admin findByUsernameOrEmail(String identifier) throws SQLException {
        String sql = "SELECT admin_id, full_name, username, email, password_hash, created_at "
                + "FROM admins WHERE username = ? OR email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, identifier);
            ps.setString(2, identifier);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Admin admin = new Admin();
                    admin.setAdminId(rs.getInt("admin_id"));
                    admin.setFullName(rs.getString("full_name"));
                    admin.setUsername(rs.getString("username"));
                    admin.setEmail(rs.getString("email"));
                    admin.setPasswordHash(rs.getString("password_hash"));
                    admin.setCreatedAt(rs.getTimestamp("created_at"));
                    return admin;
                }
            }
        }
        return null;
    }

    public DashboardStats getDashboardStats() throws SQLException {
        String sql = "SELECT "
                + "(SELECT COUNT(*) FROM students) AS total_students, "
                + "(SELECT COUNT(*) FROM questions) AS total_questions, "
                + "(SELECT COUNT(*) FROM exams) AS total_exams, "
                + "(SELECT COUNT(*) FROM exams WHERE is_active = 1) AS active_exams, "
                + "(SELECT COUNT(*) FROM exam_results) AS total_submissions, "
                + "(SELECT COALESCE(AVG(percentage), 0) FROM exam_results) AS avg_percentage";
        DashboardStats stats = new DashboardStats();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                stats.setTotalStudents(rs.getInt("total_students"));
                stats.setTotalQuestions(rs.getInt("total_questions"));
                stats.setTotalExams(rs.getInt("total_exams"));
                stats.setActiveExams(rs.getInt("active_exams"));
                stats.setTotalSubmissions(rs.getInt("total_submissions"));
                stats.setAveragePercentage(rs.getDouble("avg_percentage"));
            }
        }
        return stats;
    }
}
