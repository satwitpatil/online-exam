package com.exam.dao;

import com.exam.model.Student;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class StudentDAO {

    public boolean existsByEmail(String email) throws SQLException {
        String sql = "SELECT 1 FROM students WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean existsByRollNumber(String rollNumber) throws SQLException {
        String sql = "SELECT 1 FROM students WHERE roll_number = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, rollNumber);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public int create(Student student) throws SQLException {
        String sql = "INSERT INTO students (full_name, email, roll_number, department, phone, password_hash) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, student.getFullName());
            ps.setString(2, student.getEmail());
            ps.setString(3, student.getRollNumber());
            ps.setString(4, student.getDepartment());
            if (student.getPhone() == null || student.getPhone().isBlank()) {
                ps.setNull(5, java.sql.Types.VARCHAR);
            } else {
                ps.setString(5, student.getPhone());
            }
            ps.setString(6, student.getPasswordHash());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return -1;
    }

    public Student findByEmail(String email) throws SQLException {
        String sql = "SELECT student_id, full_name, email, roll_number, department, phone, password_hash, created_at "
                + "FROM students WHERE email = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapStudent(rs);
                }
            }
        }
        return null;
    }

    public Student findById(int studentId) throws SQLException {
        String sql = "SELECT student_id, full_name, email, roll_number, department, phone, password_hash, created_at "
                + "FROM students WHERE student_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapStudent(rs);
                }
            }
        }
        return null;
    }

    public List<Student> findAllWithStats(String search) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT s.student_id, s.full_name, s.email, s.roll_number, s.department, s.phone, s.created_at, "
                        + "COUNT(r.result_id) AS exams_attempted, "
                        + "COALESCE(AVG(r.percentage), 0) AS avg_percentage "
                        + "FROM students s "
                        + "LEFT JOIN exam_results r ON r.student_id = s.student_id "
        );
        boolean hasSearch = search != null && !search.isBlank();
        if (hasSearch) {
            sql.append("WHERE s.full_name LIKE ? OR s.email LIKE ? OR s.roll_number LIKE ? OR s.department LIKE ? ");
        }
        sql.append("GROUP BY s.student_id, s.full_name, s.email, s.roll_number, s.department, s.phone, s.created_at "
                + "ORDER BY s.created_at DESC");

        List<Student> students = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (hasSearch) {
                String pattern = "%" + search.trim() + "%";
                ps.setString(1, pattern);
                ps.setString(2, pattern);
                ps.setString(3, pattern);
                ps.setString(4, pattern);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Student student = new Student();
                    student.setStudentId(rs.getInt("student_id"));
                    student.setFullName(rs.getString("full_name"));
                    student.setEmail(rs.getString("email"));
                    student.setRollNumber(rs.getString("roll_number"));
                    student.setDepartment(rs.getString("department"));
                    student.setPhone(rs.getString("phone"));
                    student.setCreatedAt(rs.getTimestamp("created_at"));
                    student.setExamsAttempted(rs.getInt("exams_attempted"));
                    student.setAveragePercentage(rs.getDouble("avg_percentage"));
                    students.add(student);
                }
            }
        }
        return students;
    }

    private Student mapStudent(ResultSet rs) throws SQLException {
        Student student = new Student();
        student.setStudentId(rs.getInt("student_id"));
        student.setFullName(rs.getString("full_name"));
        student.setEmail(rs.getString("email"));
        student.setRollNumber(rs.getString("roll_number"));
        student.setDepartment(rs.getString("department"));
        student.setPhone(rs.getString("phone"));
        student.setPasswordHash(rs.getString("password_hash"));
        student.setCreatedAt(rs.getTimestamp("created_at"));
        return student;
    }
}
