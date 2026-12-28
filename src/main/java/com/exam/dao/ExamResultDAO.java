package com.exam.dao;

import com.exam.model.ExamResult;
import com.exam.model.Question;
import com.exam.util.DBConnection;
import com.exam.util.ValidationUtil;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.SQLIntegrityConstraintViolationException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class ExamResultDAO {

    private final QuestionDAO questionDAO = new QuestionDAO();

    public boolean hasAttempted(int studentId, int examId) throws SQLException {
        String sql = "SELECT 1 FROM exam_results WHERE student_id = ? AND exam_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, examId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public Integer findResultId(int studentId, int examId) throws SQLException {
        String sql = "SELECT result_id FROM exam_results WHERE student_id = ? AND exam_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            ps.setInt(2, examId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("result_id");
                }
            }
        }
        return null;
    }

    /**
     * Atomically evaluates student answers against DB correct answers, inserts the
     * exam_results summary, and batch-inserts all student_answers inside a single transaction.
     *
     * @throws DuplicateSubmissionException if the student has already submitted this exam.
     */
    public int evaluateAndSaveSubmission(int studentId, int examId, Map<Integer, String> submittedAnswers)
            throws SQLException, DuplicateSubmissionException {
        try (Connection conn = DBConnection.getConnection()) {
            boolean originalAutoCommit = conn.getAutoCommit();
            conn.setAutoCommit(false);
            try {
                // Check duplicate attempt inside transaction
                String checkSql = "SELECT result_id FROM exam_results WHERE student_id = ? AND exam_id = ? FOR UPDATE";
                try (PreparedStatement ps = conn.prepareStatement(checkSql)) {
                    ps.setInt(1, studentId);
                    ps.setInt(2, examId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) {
                            throw new DuplicateSubmissionException(rs.getInt("result_id"));
                        }
                    }
                }

                // Fetch exam pass percentage
                double passPercentage;
                String examSql = "SELECT pass_percentage FROM exams WHERE exam_id = ? LIMIT 1";
                try (PreparedStatement ps = conn.prepareStatement(examSql)) {
                    ps.setInt(1, examId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Exam not found: " + examId);
                        }
                        passPercentage = rs.getDouble("pass_percentage");
                    }
                }

                // Load authoritative questions and correct options from DB
                List<Question> questions = questionDAO.findByExamWithAnswers(conn, examId);
                if (questions.isEmpty()) {
                    throw new SQLException("Cannot grade exam without questions: " + examId);
                }

                int totalQuestions = questions.size();
                int attemptedQuestions = 0;
                int correctAnswers = 0;
                int incorrectAnswers = 0;
                int totalMarks = 0;
                int obtainedMarks = 0;

                for (Question q : questions) {
                    totalMarks += q.getMarks();
                    String selected = ValidationUtil.normalizeOption(submittedAnswers.get(q.getQuestionId()));
                    if (selected != null) {
                        attemptedQuestions++;
                        if (selected.equalsIgnoreCase(q.getCorrectOption())) {
                            correctAnswers++;
                            obtainedMarks += q.getMarks();
                        } else {
                            incorrectAnswers++;
                        }
                    }
                }

                double percentage = 0.0;
                if (totalMarks > 0) {
                    percentage = BigDecimal.valueOf((obtainedMarks * 100.0) / totalMarks)
                            .setScale(2, RoundingMode.HALF_UP)
                            .doubleValue();
                }
                String status = percentage >= passPercentage ? "PASS" : "FAIL";

                int resultId;
                String insertResultSql = "INSERT INTO exam_results "
                        + "(student_id, exam_id, total_questions, attempted_questions, correct_answers, "
                        + "incorrect_answers, total_marks, obtained_marks, percentage, status) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(insertResultSql, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, studentId);
                    ps.setInt(2, examId);
                    ps.setInt(3, totalQuestions);
                    ps.setInt(4, attemptedQuestions);
                    ps.setInt(5, correctAnswers);
                    ps.setInt(6, incorrectAnswers);
                    ps.setInt(7, totalMarks);
                    ps.setInt(8, obtainedMarks);
                    ps.setBigDecimal(9, BigDecimal.valueOf(percentage).setScale(2, RoundingMode.HALF_UP));
                    ps.setString(10, status);
                    ps.executeUpdate();
                    try (ResultSet keys = ps.getGeneratedKeys()) {
                        if (!keys.next()) {
                            throw new SQLException("Failed to obtain generated result_id.");
                        }
                        resultId = keys.getInt(1);
                    }
                }

                String insertAnswerSql = "INSERT INTO student_answers "
                        + "(result_id, question_id, selected_option, is_correct, marks_awarded) "
                        + "VALUES (?, ?, ?, ?, ?)";
                try (PreparedStatement ps = conn.prepareStatement(insertAnswerSql)) {
                    for (Question q : questions) {
                        String selected = ValidationUtil.normalizeOption(submittedAnswers.get(q.getQuestionId()));
                        boolean isCorrect = selected != null && selected.equalsIgnoreCase(q.getCorrectOption());
                        int marksAwarded = isCorrect ? q.getMarks() : 0;

                        ps.setInt(1, resultId);
                        ps.setInt(2, q.getQuestionId());
                        if (selected == null) {
                            ps.setNull(3, Types.CHAR);
                        } else {
                            ps.setString(3, selected);
                        }
                        ps.setBoolean(4, isCorrect);
                        ps.setInt(5, marksAwarded);
                        ps.addBatch();
                    }
                    ps.executeBatch();
                }

                conn.commit();
                return resultId;
            } catch (SQLIntegrityConstraintViolationException ex) {
                conn.rollback();
                Integer existingId = findResultId(studentId, examId);
                throw new DuplicateSubmissionException(existingId != null ? existingId : -1, ex);
            } catch (DuplicateSubmissionException ex) {
                conn.rollback();
                throw ex;
            } catch (SQLException | RuntimeException ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(originalAutoCommit);
            }
        }
    }

    public ExamResult findById(int resultId) throws SQLException {
        String sql = "SELECT r.result_id, r.student_id, r.exam_id, r.total_questions, r.attempted_questions, "
                + "r.correct_answers, r.incorrect_answers, r.total_marks, r.obtained_marks, "
                + "r.percentage, r.status, r.submitted_at, "
                + "s.full_name AS student_name, s.roll_number AS student_roll, s.email AS student_email, "
                + "e.title AS exam_title, e.subject AS exam_subject, e.pass_percentage "
                + "FROM exam_results r "
                + "INNER JOIN students s ON s.student_id = r.student_id "
                + "INNER JOIN exams e ON e.exam_id = r.exam_id "
                + "WHERE r.result_id = ? LIMIT 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResult(rs);
                }
            }
        }
        return null;
    }

    public List<ExamResult> findByStudentId(int studentId) throws SQLException {
        String sql = "SELECT r.result_id, r.student_id, r.exam_id, r.total_questions, r.attempted_questions, "
                + "r.correct_answers, r.incorrect_answers, r.total_marks, r.obtained_marks, "
                + "r.percentage, r.status, r.submitted_at, "
                + "s.full_name AS student_name, s.roll_number AS student_roll, s.email AS student_email, "
                + "e.title AS exam_title, e.subject AS exam_subject, e.pass_percentage "
                + "FROM exam_results r "
                + "INNER JOIN students s ON s.student_id = r.student_id "
                + "INNER JOIN exams e ON e.exam_id = r.exam_id "
                + "WHERE r.student_id = ? "
                + "ORDER BY r.submitted_at DESC";
        List<ExamResult> results = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    results.add(mapResult(rs));
                }
            }
        }
        return results;
    }

    public List<ExamResult> findAll(Integer examIdFilter, String search) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT r.result_id, r.student_id, r.exam_id, r.total_questions, r.attempted_questions, "
                        + "r.correct_answers, r.incorrect_answers, r.total_marks, r.obtained_marks, "
                        + "r.percentage, r.status, r.submitted_at, "
                        + "s.full_name AS student_name, s.roll_number AS student_roll, s.email AS student_email, "
                        + "e.title AS exam_title, e.subject AS exam_subject, e.pass_percentage "
                        + "FROM exam_results r "
                        + "INNER JOIN students s ON s.student_id = r.student_id "
                        + "INNER JOIN exams e ON e.exam_id = r.exam_id WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        if (examIdFilter != null && examIdFilter > 0) {
            sql.append("AND r.exam_id = ? ");
            params.add(examIdFilter);
        }
        if (search != null && !search.isBlank()) {
            sql.append("AND (s.full_name LIKE ? OR s.roll_number LIKE ? OR e.title LIKE ?) ");
            String pattern = "%" + search.trim() + "%";
            params.add(pattern);
            params.add(pattern);
            params.add(pattern);
        }
        sql.append("ORDER BY r.submitted_at DESC");

        List<ExamResult> results = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    results.add(mapResult(rs));
                }
            }
        }
        return results;
    }

    public List<ExamResult> findRecent(int limit) throws SQLException {
        String sql = "SELECT r.result_id, r.student_id, r.exam_id, r.total_questions, r.attempted_questions, "
                + "r.correct_answers, r.incorrect_answers, r.total_marks, r.obtained_marks, "
                + "r.percentage, r.status, r.submitted_at, "
                + "s.full_name AS student_name, s.roll_number AS student_roll, s.email AS student_email, "
                + "e.title AS exam_title, e.subject AS exam_subject, e.pass_percentage "
                + "FROM exam_results r "
                + "INNER JOIN students s ON s.student_id = r.student_id "
                + "INNER JOIN exams e ON e.exam_id = r.exam_id "
                + "ORDER BY r.submitted_at DESC LIMIT ?";
        List<ExamResult> results = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(1, limit));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    results.add(mapResult(rs));
                }
            }
        }
        return results;
    }

    public boolean deleteById(int resultId) throws SQLException {
        String sql = "DELETE FROM exam_results WHERE result_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, resultId);
            return ps.executeUpdate() > 0;
        }
    }

    private ExamResult mapResult(ResultSet rs) throws SQLException {
        ExamResult r = new ExamResult();
        r.setResultId(rs.getInt("result_id"));
        r.setStudentId(rs.getInt("student_id"));
        r.setExamId(rs.getInt("exam_id"));
        r.setTotalQuestions(rs.getInt("total_questions"));
        r.setAttemptedQuestions(rs.getInt("attempted_questions"));
        r.setCorrectAnswers(rs.getInt("correct_answers"));
        r.setIncorrectAnswers(rs.getInt("incorrect_answers"));
        r.setTotalMarks(rs.getInt("total_marks"));
        r.setObtainedMarks(rs.getInt("obtained_marks"));
        r.setPercentage(rs.getDouble("percentage"));
        r.setStatus(rs.getString("status"));
        r.setSubmittedAt(rs.getTimestamp("submitted_at"));
        r.setStudentName(rs.getString("student_name"));
        r.setStudentRollNumber(rs.getString("student_roll"));
        r.setStudentEmail(rs.getString("student_email"));
        r.setExamTitle(rs.getString("exam_title"));
        r.setExamSubject(rs.getString("exam_subject"));
        r.setPassPercentage(rs.getDouble("pass_percentage"));
        return r;
    }

    public static class DuplicateSubmissionException extends Exception {
        private static final long serialVersionUID = 1L;
        private final int existingResultId;

        public DuplicateSubmissionException(int existingResultId) {
            super("Exam already submitted.");
            this.existingResultId = existingResultId;
        }

        public DuplicateSubmissionException(int existingResultId, Throwable cause) {
            super("Exam already submitted.", cause);
            this.existingResultId = existingResultId;
        }

        public int getExistingResultId() {
            return existingResultId;
        }
    }
}
