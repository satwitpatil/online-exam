package com.exam.dao;

import com.exam.model.StudentAnswer;
import com.exam.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class StudentAnswerDAO {

    /**
     * Fetches a student's saved answers together with the authoritative correct option.
     * Call ONLY after verifying an exam_results record exists and the caller is authorized.
     */
    public List<StudentAnswer> findDetailedByResultId(int resultId) throws SQLException {
        String sql = "SELECT sa.answer_id, sa.result_id, sa.question_id, sa.selected_option, "
                + "sa.is_correct, sa.marks_awarded, "
                + "q.question_text, q.option_a, q.option_b, q.option_c, q.option_d, "
                + "q.correct_option, q.marks AS question_marks "
                + "FROM student_answers sa "
                + "INNER JOIN questions q ON q.question_id = sa.question_id "
                + "WHERE sa.result_id = ? "
                + "ORDER BY q.question_id ASC";
        List<StudentAnswer> answers = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    StudentAnswer a = new StudentAnswer();
                    a.setAnswerId(rs.getInt("answer_id"));
                    a.setResultId(rs.getInt("result_id"));
                    a.setQuestionId(rs.getInt("question_id"));
                    a.setSelectedOption(rs.getString("selected_option"));
                    a.setCorrect(rs.getBoolean("is_correct"));
                    a.setMarksAwarded(rs.getInt("marks_awarded"));
                    a.setQuestionText(rs.getString("question_text"));
                    a.setOptionA(rs.getString("option_a"));
                    a.setOptionB(rs.getString("option_b"));
                    a.setOptionC(rs.getString("option_c"));
                    a.setOptionD(rs.getString("option_d"));
                    a.setCorrectOption(rs.getString("correct_option"));
                    a.setQuestionMarks(rs.getInt("question_marks"));
                    answers.add(a);
                }
            }
        }
        return answers;
    }
}
