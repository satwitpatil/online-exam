package com.exam.dao;

import com.exam.model.Exam;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;

public class ExamDAO {

    public List<Exam> findAllWithStats() throws SQLException {
        String sql = "SELECT e.exam_id, e.title, e.subject, e.description, e.duration_minutes, "
                + "e.pass_percentage, e.is_active, e.created_by, e.created_at, e.updated_at, "
                + "COUNT(DISTINCT q.question_id) AS question_count, "
                + "COALESCE((SELECT SUM(q2.marks) FROM questions q2 WHERE q2.exam_id = e.exam_id), 0) AS total_marks, "
                + "COUNT(DISTINCT r.result_id) AS submission_count "
                + "FROM exams e "
                + "LEFT JOIN questions q ON q.exam_id = e.exam_id "
                + "LEFT JOIN exam_results r ON r.exam_id = e.exam_id "
                + "GROUP BY e.exam_id, e.title, e.subject, e.description, e.duration_minutes, "
                + "e.pass_percentage, e.is_active, e.created_by, e.created_at, e.updated_at "
                + "ORDER BY e.created_at DESC";
        List<Exam> exams = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Exam exam = mapExam(rs);
                exam.setQuestionCount(rs.getInt("question_count"));
                exam.setTotalMarks(rs.getInt("total_marks"));
                exam.setSubmissionCount(rs.getInt("submission_count"));
                exams.add(exam);
            }
        }
        return exams;
    }

    public List<Exam> findActiveForStudent(int studentId) throws SQLException {
        String sql = "SELECT e.exam_id, e.title, e.subject, e.description, e.duration_minutes, "
                + "e.pass_percentage, e.is_active, e.created_by, e.created_at, e.updated_at, "
                + "COUNT(DISTINCT q.question_id) AS question_count, "
                + "COALESCE((SELECT SUM(q2.marks) FROM questions q2 WHERE q2.exam_id = e.exam_id), 0) AS total_marks, "
                + "r.result_id AS student_result_id "
                + "FROM exams e "
                + "LEFT JOIN questions q ON q.exam_id = e.exam_id "
                + "LEFT JOIN exam_results r ON r.exam_id = e.exam_id AND r.student_id = ? "
                + "WHERE e.is_active = 1 "
                + "GROUP BY e.exam_id, e.title, e.subject, e.description, e.duration_minutes, "
                + "e.pass_percentage, e.is_active, e.created_by, e.created_at, e.updated_at, r.result_id "
                + "HAVING COUNT(DISTINCT q.question_id) > 0 "
                + "ORDER BY e.created_at DESC";
        List<Exam> exams = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Exam exam = mapExam(rs);
                    exam.setQuestionCount(rs.getInt("question_count"));
                    exam.setTotalMarks(rs.getInt("total_marks"));
                    int resultId = rs.getInt("student_result_id");
                    if (!rs.wasNull()) {
                        exam.setAttempted(true);
                        exam.setStudentResultId(resultId);
                    }
                    exams.add(exam);
                }
            }
        }
        return exams;
    }

    public Exam findById(int examId) throws SQLException {
        String sql = "SELECT e.exam_id, e.title, e.subject, e.description, e.duration_minutes, "
                + "e.pass_percentage, e.is_active, e.created_by, e.created_at, e.updated_at, "
                + "(SELECT COUNT(*) FROM questions q WHERE q.exam_id = e.exam_id) AS question_count, "
                + "COALESCE((SELECT SUM(q2.marks) FROM questions q2 WHERE q2.exam_id = e.exam_id), 0) AS total_marks "
                + "FROM exams e WHERE e.exam_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Exam exam = mapExam(rs);
                    exam.setQuestionCount(rs.getInt("question_count"));
                    exam.setTotalMarks(rs.getInt("total_marks"));
                    return exam;
                }
            }
        }
        return null;
    }

    public int create(Exam exam) throws SQLException {
        String sql = "INSERT INTO exams (title, subject, description, duration_minutes, pass_percentage, is_active, created_by) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, exam.getTitle());
            ps.setString(2, exam.getSubject());
            ps.setString(3, exam.getDescription());
            ps.setInt(4, exam.getDurationMinutes());
            ps.setDouble(5, exam.getPassPercentage());
            ps.setBoolean(6, exam.isActive());
            if (exam.getCreatedBy() == null) {
                ps.setNull(7, Types.INTEGER);
            } else {
                ps.setInt(7, exam.getCreatedBy());
            }
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return -1;
    }

    public boolean update(Exam exam) throws SQLException {
        String sql = "UPDATE exams SET title = ?, subject = ?, description = ?, "
                + "duration_minutes = ?, pass_percentage = ?, is_active = ? WHERE exam_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, exam.getTitle());
            ps.setString(2, exam.getSubject());
            ps.setString(3, exam.getDescription());
            ps.setInt(4, exam.getDurationMinutes());
            ps.setDouble(5, exam.getPassPercentage());
            ps.setBoolean(6, exam.isActive());
            ps.setInt(7, exam.getExamId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleActive(int examId) throws SQLException {
        String sql = "UPDATE exams SET is_active = NOT is_active WHERE exam_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int examId) throws SQLException {
        String sql = "DELETE FROM exams WHERE exam_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            return ps.executeUpdate() > 0;
        }
    }

    private Exam mapExam(ResultSet rs) throws SQLException {
        Exam exam = new Exam();
        exam.setExamId(rs.getInt("exam_id"));
        exam.setTitle(rs.getString("title"));
        exam.setSubject(rs.getString("subject"));
        exam.setDescription(rs.getString("description"));
        exam.setDurationMinutes(rs.getInt("duration_minutes"));
        exam.setPassPercentage(rs.getDouble("pass_percentage"));
        exam.setActive(rs.getBoolean("is_active"));
        int createdBy = rs.getInt("created_by");
        exam.setCreatedBy(rs.wasNull() ? null : createdBy);
        exam.setCreatedAt(rs.getTimestamp("created_at"));
        exam.setUpdatedAt(rs.getTimestamp("updated_at"));
        return exam;
    }
}
