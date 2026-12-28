package com.exam.dao;

import com.exam.model.Question;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class QuestionDAO {

    public List<Question> findAll(Integer examIdFilter, String search) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT q.question_id, q.exam_id, e.title AS exam_title, q.question_text, "
                        + "q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, "
                        + "q.marks, q.created_at, q.updated_at "
                        + "FROM questions q "
                        + "INNER JOIN exams e ON e.exam_id = q.exam_id WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        if (examIdFilter != null && examIdFilter > 0) {
            sql.append("AND q.exam_id = ? ");
            params.add(examIdFilter);
        }
        if (search != null && !search.isBlank()) {
            sql.append("AND (q.question_text LIKE ? OR e.title LIKE ?) ");
            String pattern = "%" + search.trim() + "%";
            params.add(pattern);
            params.add(pattern);
        }
        sql.append("ORDER BY q.exam_id ASC, q.question_id ASC");

        List<Question> questions = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    questions.add(mapQuestion(rs, true));
                }
            }
        }
        return questions;
    }

    /**
     * Loads questions for taking an exam WITHOUT fetching correct_option,
     * ensuring answers cannot leak before submission.
     */
    public List<Question> findByExamForAttempt(int examId) throws SQLException {
        String sql = "SELECT q.question_id, q.exam_id, e.title AS exam_title, q.question_text, "
                + "q.option_a, q.option_b, q.option_c, q.option_d, q.marks, q.created_at, q.updated_at "
                + "FROM questions q "
                + "INNER JOIN exams e ON e.exam_id = q.exam_id "
                + "WHERE q.exam_id = ? ORDER BY q.question_id ASC";
        List<Question> questions = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    questions.add(mapQuestion(rs, false));
                }
            }
        }
        return questions;
    }

    public List<Question> findByExamWithAnswers(Connection conn, int examId) throws SQLException {
        String sql = "SELECT q.question_id, q.exam_id, e.title AS exam_title, q.question_text, "
                + "q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, "
                + "q.marks, q.created_at, q.updated_at "
                + "FROM questions q "
                + "INNER JOIN exams e ON e.exam_id = q.exam_id "
                + "WHERE q.exam_id = ? ORDER BY q.question_id ASC";
        List<Question> questions = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, examId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    questions.add(mapQuestion(rs, true));
                }
            }
        }
        return questions;
    }

    public Question findById(int questionId) throws SQLException {
        String sql = "SELECT q.question_id, q.exam_id, e.title AS exam_title, q.question_text, "
                + "q.option_a, q.option_b, q.option_c, q.option_d, q.correct_option, "
                + "q.marks, q.created_at, q.updated_at "
                + "FROM questions q "
                + "INNER JOIN exams e ON e.exam_id = q.exam_id "
                + "WHERE q.question_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, questionId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapQuestion(rs, true);
                }
            }
        }
        return null;
    }

    public int create(Question q) throws SQLException {
        String sql = "INSERT INTO questions (exam_id, question_text, option_a, option_b, option_c, option_d, correct_option, marks) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, q.getExamId());
            ps.setString(2, q.getQuestionText());
            ps.setString(3, q.getOptionA());
            ps.setString(4, q.getOptionB());
            ps.setString(5, q.getOptionC());
            ps.setString(6, q.getOptionD());
            ps.setString(7, q.getCorrectOption());
            ps.setInt(8, q.getMarks());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return -1;
    }

    public boolean update(Question q) throws SQLException {
        String sql = "UPDATE questions SET exam_id = ?, question_text = ?, option_a = ?, option_b = ?, "
                + "option_c = ?, option_d = ?, correct_option = ?, marks = ? WHERE question_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, q.getExamId());
            ps.setString(2, q.getQuestionText());
            ps.setString(3, q.getOptionA());
            ps.setString(4, q.getOptionB());
            ps.setString(5, q.getOptionC());
            ps.setString(6, q.getOptionD());
            ps.setString(7, q.getCorrectOption());
            ps.setInt(8, q.getMarks());
            ps.setInt(9, q.getQuestionId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean delete(int questionId) throws SQLException {
        String sql = "DELETE FROM questions WHERE question_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, questionId);
            return ps.executeUpdate() > 0;
        }
    }

    private Question mapQuestion(ResultSet rs, boolean includeCorrectOption) throws SQLException {
        Question q = new Question();
        q.setQuestionId(rs.getInt("question_id"));
        q.setExamId(rs.getInt("exam_id"));
        q.setExamTitle(rs.getString("exam_title"));
        q.setQuestionText(rs.getString("question_text"));
        q.setOptionA(rs.getString("option_a"));
        q.setOptionB(rs.getString("option_b"));
        q.setOptionC(rs.getString("option_c"));
        q.setOptionD(rs.getString("option_d"));
        if (includeCorrectOption) {
            q.setCorrectOption(rs.getString("correct_option"));
        }
        q.setMarks(rs.getInt("marks"));
        q.setCreatedAt(rs.getTimestamp("created_at"));
        q.setUpdatedAt(rs.getTimestamp("updated_at"));
        return q;
    }
}
