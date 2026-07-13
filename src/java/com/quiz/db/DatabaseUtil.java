package com.quiz.db;

import static com.quiz.db.DatabaseConnection.getConnection;
import com.quiz.model.User;
import com.quiz.model.Quiz;
import com.quiz.model.Question;
import com.quiz.model.QuizAttempt;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.HashMap;

public class DatabaseUtil {
    
    // User operations
    public static User authenticateUser(String username, String password) {
        String query = "SELECT * FROM users WHERE username = ? AND password = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            System.out.println("Attempting to authenticate user: " + username);
            
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    System.out.println("User authenticated successfully: " + username);
                    User user = new User();
                    user.setId(rs.getInt("id"));
                    user.setUsername(rs.getString("username"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    return user;
                } else {
                    System.out.println("Authentication failed: Invalid username or password for user: " + username);
                }
            }
        } catch (SQLException e) {
            System.err.println("Database error during authentication: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // Quiz operations
    public static List<Quiz> getAllQuizzes() {
        List<Quiz> quizzes = new ArrayList<>();
        String query = "SELECT * FROM quizzes WHERE is_active = true";
        
        System.out.println("Debug - Attempting to fetch all quizzes...");
        
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {
            
            System.out.println("Debug - Query executed successfully");
            
            while (rs.next()) {
                System.out.println("Debug - Found quiz with ID: " + rs.getInt("id"));
                Quiz quiz = new Quiz(
                    rs.getInt("id"),
                    rs.getString("title"),
                    rs.getString("description"),
                    rs.getInt("duration"),
                    rs.getTimestamp("created_at"),
                    rs.getInt("created_by"),
                    rs.getBoolean("is_active")
                );
                System.out.println("Debug - Added quiz: " + quiz.getTitle());
                quizzes.add(quiz);
            }
            
            System.out.println("Debug - Total quizzes found: " + quizzes.size());
            
        } catch (SQLException e) {
            System.err.println("Error getting quizzes: " + e.getMessage());
            e.printStackTrace();
        }
        return quizzes;
    }
    
    // Get quiz by ID
    public static Quiz getQuizById(int quizId) {
        String query = "SELECT * FROM quizzes WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            System.out.println("Fetching quiz with ID: " + quizId);
            pstmt.setInt(1, quizId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    Quiz quiz = new Quiz(
                        rs.getInt("id"),
                        rs.getString("title"),
                        rs.getString("description"),
                        rs.getInt("duration"),
                        rs.getTimestamp("created_at"),
                        rs.getInt("created_by"),
                        rs.getBoolean("is_active")
                    );
                    System.out.println("Quiz found: " + quiz.getTitle());
                    return quiz;
                } else {
                    System.out.println("No quiz found with ID: " + quizId);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error fetching quiz: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // Question operations
    public static List<Question> getQuestionsByQuizId(int quizId) {
        List<Question> questions = new ArrayList<>();
        String query = "SELECT * FROM questions WHERE quiz_id = ?";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            System.out.println("Fetching questions for quiz ID: " + quizId);
            pstmt.setInt(1, quizId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Question question = new Question(
                        rs.getInt("id"),
                        rs.getInt("quiz_id"),
                        rs.getString("question_text"),
                        rs.getString("option_a"),
                        rs.getString("option_b"),
                        rs.getString("option_c"),
                        rs.getString("option_d"),
                        rs.getString("correct_answer"),
                        rs.getInt("marks")
                    );
                    questions.add(question);
                }
                System.out.println("Found " + questions.size() + " questions for quiz ID: " + quizId);
            }
        } catch (SQLException e) {
            System.err.println("Error fetching questions: " + e.getMessage());
            e.printStackTrace();
        }
        return questions;
    }
    
    // Add new quiz
    public static boolean addQuiz(Quiz quiz) {
        String query = "INSERT INTO quizzes (title, description, duration, created_at, created_by, is_active) " +
                      "VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            
            pstmt.setString(1, quiz.getTitle());
            pstmt.setString(2, quiz.getDescription());
            pstmt.setInt(3, quiz.getDuration());
            pstmt.setTimestamp(4, new Timestamp(quiz.getCreatedDate().getTime()));
            pstmt.setInt(5, quiz.getCreatedBy());
            pstmt.setBoolean(6, quiz.isActive());
            
            int affectedRows = pstmt.executeUpdate();
            
            if (affectedRows > 0) {
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        quiz.setId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error adding quiz: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // Get last inserted quiz ID
    public static int getLastInsertedQuizId() {
        String query = "SELECT LAST_INSERT_ID()";
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(query)) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return -1;
    }
    
    // Add new question
    public static boolean addQuestion(Question question) {
        String query = "INSERT INTO questions (quiz_id, question_text, option_a, option_b, option_c, option_d, " +
                      "correct_answer, marks) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, question.getQuizId());
            pstmt.setString(2, question.getQuestionText());
            pstmt.setString(3, question.getOptionA());
            pstmt.setString(4, question.getOptionB());
            pstmt.setString(5, question.getOptionC());
            pstmt.setString(6, question.getOptionD());
            pstmt.setString(7, question.getCorrectAnswer());
            pstmt.setInt(8, question.getMarks());
            
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // Get question count for a quiz
    public static int getQuestionCount(int quizId) {
        String query = "SELECT COUNT(*) FROM questions WHERE quiz_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, quizId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get total marks for a quiz
    public static int getTotalMarks(int quizId) {
        String query = "SELECT COALESCE(SUM(marks), 0) FROM questions WHERE quiz_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, quizId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Check if user has attempted a quiz
    public static boolean hasAttemptedQuiz(int userId, int quizId) {
        String query = "SELECT COUNT(*) FROM quiz_attempts WHERE user_id = ? AND quiz_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, quizId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    // Get completed quizzes count for a user
    public static int getCompletedQuizzesCount(int userId) {
        String query = "SELECT COUNT(DISTINCT quiz_id) FROM quiz_attempts WHERE user_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get average score for a user
    public static int getAverageScore(int userId) {
        String query = "SELECT AVG((score * 100.0) / total_marks) as avg_score FROM quiz_attempts WHERE user_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return (int) rs.getDouble("avg_score");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }
    
    // Get quiz attempts for a user
    public static List<Map<String, Object>> getUserQuizAttempts(int userId) {
        List<Map<String, Object>> attempts = new ArrayList<>();
        String query = "SELECT qa.*, q.title as quiz_title, q.description as quiz_description " +
                      "FROM quiz_attempts qa " +
                      "JOIN quizzes q ON qa.quiz_id = q.id " +
                      "WHERE qa.user_id = ? " +
                      "ORDER BY qa.end_time DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            System.out.println("Fetching quiz attempts for user ID: " + userId);
            pstmt.setInt(1, userId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> attempt = new HashMap<>();
                    attempt.put("id", rs.getInt("id"));
                    attempt.put("quizId", rs.getInt("quiz_id"));
                    attempt.put("quizTitle", rs.getString("quiz_title"));
                    attempt.put("quizDescription", rs.getString("quiz_description"));
                    attempt.put("startTime", rs.getTimestamp("start_time"));
                    attempt.put("endTime", rs.getTimestamp("end_time"));
                    attempt.put("score", rs.getInt("score"));
                    attempt.put("maxScore", rs.getInt("total_marks"));
                    attempts.add(attempt);
                    System.out.println("Found attempt: Quiz ID=" + attempt.get("quizId") + 
                                     ", Score=" + attempt.get("score") + 
                                     "/" + attempt.get("maxScore"));
                }
                System.out.println("Total attempts found: " + attempts.size());
            }
        } catch (SQLException e) {
            System.err.println("Error getting quiz attempts: " + e.getMessage());
            e.printStackTrace();
        }
        return attempts;
    }
    
    // Get all subjects
    public static List<Map<String, Object>> getAllSubjects() {
        List<Map<String, Object>> subjects = new ArrayList<>();
        String query = "SELECT * FROM subjects ORDER BY name";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                Map<String, Object> subject = new HashMap<>();
                subject.put("id", rs.getInt("id"));
                subject.put("name", rs.getString("name"));
                subject.put("description", rs.getString("description"));
                subjects.add(subject);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return subjects;
    }
    
    // Get filtered quizzes
    public static List<Quiz> getFilteredQuizzes(String subjectId, String difficulty) {
        List<Quiz> quizzes = new ArrayList<>();
        StringBuilder query = new StringBuilder(
            "SELECT q.*, s.name as subject_name FROM quizzes q " +
            "LEFT JOIN subjects s ON q.subject_id = s.id " +
            "WHERE q.is_active = true"
        );
        
        List<Object> params = new ArrayList<>();
        
        if (subjectId != null && !subjectId.isEmpty()) {
            query.append(" AND q.subject_id = ?");
            params.add(Integer.parseInt(subjectId));
        }
        
        if (difficulty != null && !difficulty.isEmpty()) {
            query.append(" AND q.difficulty_level = ?");
            params.add(difficulty);
        }
        
        query.append(" ORDER BY q.title");
        
        System.out.println("Executing query: " + query.toString());
        System.out.println("Parameters: " + params);
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query.toString())) {
            
            for (int i = 0; i < params.size(); i++) {
                pstmt.setObject(i + 1, params.get(i));
            }
            
            try (ResultSet rs = pstmt.executeQuery()) {
                while (rs.next()) {
                    Quiz quiz = new Quiz();
                    quiz.setId(rs.getInt("id"));
                    quiz.setTitle(rs.getString("title"));
                    quiz.setDescription(rs.getString("description"));
                    quiz.setSubjectId(rs.getInt("subject_id"));
                    quiz.setDuration(rs.getInt("duration"));
                    quiz.setDifficultyLevel(rs.getString("difficulty_level"));
                    quiz.setCreatedBy(rs.getInt("created_by"));
                    quiz.setCreatedAt(rs.getTimestamp("created_at"));
                    quiz.setActive(true);
                    
                    System.out.println("Found quiz: " + quiz.getTitle() + " (Subject ID: " + quiz.getSubjectId() + ")");
                    quizzes.add(quiz);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error in getFilteredQuizzes: " + e.getMessage());
            e.printStackTrace();
        }
        return quizzes;
    }
    
    // Get subject name by ID
    public static String getSubjectName(int subjectId) {
        String query = "SELECT name FROM subjects WHERE id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, subjectId);
            
            try (ResultSet rs = pstmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("name");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "Unknown Subject";
    }
    
    // Save quiz attempt
    public static void saveQuizAttempt(int userId, int quizId, int score, int maxScore) {
        String query = "INSERT INTO quiz_attempts (user_id, quiz_id, score, total_marks, start_time, end_time, status) " +
                      "VALUES (?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, quizId);
            pstmt.setInt(3, score);
            pstmt.setInt(4, maxScore);
            pstmt.setTimestamp(5, new Timestamp(System.currentTimeMillis() - (30 * 60 * 1000))); // 30 minutes ago
            pstmt.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            pstmt.setString(7, "COMPLETED");
            
            pstmt.executeUpdate();
        } catch (SQLException e) {
            System.err.println("Error saving quiz attempt: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Get quiz attempts by user ID
    public static List<QuizAttempt> getQuizAttemptsByUserId(int userId) {
        List<QuizAttempt> attempts = new ArrayList<>();
        String query = "SELECT * FROM quiz_attempts WHERE user_id = ? ORDER BY end_time DESC";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                QuizAttempt attempt = new QuizAttempt();
                attempt.setId(rs.getInt("id"));
                attempt.setUserId(rs.getInt("user_id"));
                attempt.setQuizId(rs.getInt("quiz_id"));
                attempt.setScore(rs.getInt("score"));
                attempt.setTotalMarks(rs.getInt("total_marks"));
                attempt.setStartTime(rs.getTimestamp("start_time"));
                attempt.setEndTime(rs.getTimestamp("end_time"));
                attempts.add(attempt);
            }
        } catch (SQLException e) {
            System.err.println("Error getting quiz attempts: " + e.getMessage());
            e.printStackTrace();
        }
        
        return attempts;
    }

    // Get total quiz attempts
    public static int getTotalQuizAttempts() {
        String query = "SELECT COUNT(*) FROM quiz_attempts";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error getting total quiz attempts: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    // Get user count by role
    public static int getUserCountByRole(String role) {
        String query = "SELECT COUNT(*) FROM users WHERE role = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setString(1, role);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error getting user count: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    // Get quiz count
    public static int getQuizCount() {
        String query = "SELECT COUNT(*) FROM quizzes";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error getting quiz count: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    // Get total question count
    public static int getTotalQuestionCount() {
        String query = "SELECT COUNT(*) FROM questions";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query);
             ResultSet rs = pstmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("Error getting total question count: " + e.getMessage());
            e.printStackTrace();
        }
        return 0;
    }

    public static boolean updateUserEmail(int userId, String email) {
        try {
            String query = "UPDATE users SET email = ? WHERE id = ?";
            PreparedStatement stmt = getConnection().prepareStatement(query);
            stmt.setString(1, email);
            stmt.setInt(2, userId);
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public static boolean updateUserPassword(int userId, String newPassword) {
        try {
            String query = "UPDATE users SET password = ? WHERE id = ?";
            try (Connection conn = getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                
                System.out.println("Debug - Updating password for user ID: " + userId);
                pstmt.setString(1, newPassword);
                pstmt.setInt(2, userId);
                
                int result = pstmt.executeUpdate();
                System.out.println("Debug - Password update rows affected: " + result);
                return result > 0;
            }
        } catch (SQLException e) {
            System.err.println("Error updating password: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public static boolean verifyPassword(int userId, String password) {
        try {
            String query = "SELECT password FROM users WHERE id = ?";
            try (Connection conn = getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                
                System.out.println("Debug - Verifying password for user ID: " + userId);
                pstmt.setInt(1, userId);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        String storedPassword = rs.getString("password");
                        System.out.println("Debug - Stored password: " + storedPassword);
                        System.out.println("Debug - Input password: " + password);
                        boolean matches = password.equals(storedPassword);
                        System.out.println("Debug - Password matches: " + matches);
                        return matches;
                    }
                }
            }
            return false;
        } catch (SQLException e) {
            System.err.println("Error verifying password: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // Save user answers for a quiz attempt
    public static void saveUserAnswers(int attemptId, Map<Integer, String> userAnswers) {
        String query = "INSERT INTO user_answers (attempt_id, question_id, selected_answer) VALUES (?, ?, ?)";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            for (Map.Entry<Integer, String> entry : userAnswers.entrySet()) {
                pstmt.setInt(1, attemptId);
                pstmt.setInt(2, entry.getKey());
                pstmt.setString(3, entry.getValue());
                pstmt.executeUpdate();
            }
        } catch (SQLException e) {
            System.err.println("Error saving user answers: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Get user answers for a quiz attempt
    public static Map<Integer, String> getUserAnswers(int attemptId) {
        Map<Integer, String> answers = new HashMap<>();
        String query = "SELECT question_id, selected_answer FROM user_answers WHERE attempt_id = ?";
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, attemptId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                answers.put(rs.getInt("question_id"), rs.getString("selected_answer"));
            }
        } catch (SQLException e) {
            System.err.println("Error getting user answers: " + e.getMessage());
            e.printStackTrace();
        }
        return answers;
    }

    // Save quiz attempt with answers
    public static int saveQuizAttempt(int userId, int quizId, int score, int maxScore, Map<Integer, String> userAnswers) {
        String query = "INSERT INTO quiz_attempts (user_id, quiz_id, score, total_marks, start_time, end_time, status) " +
                      "VALUES (?, ?, ?, ?, ?, ?, ?) RETURNING id";
        
        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(query)) {
            
            pstmt.setInt(1, userId);
            pstmt.setInt(2, quizId);
            pstmt.setInt(3, score);
            pstmt.setInt(4, maxScore);
            pstmt.setTimestamp(5, new Timestamp(System.currentTimeMillis() - (30 * 60 * 1000))); // 30 minutes ago
            pstmt.setTimestamp(6, new Timestamp(System.currentTimeMillis()));
            pstmt.setString(7, "COMPLETED");
            
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                int attemptId = rs.getInt(1);
                saveUserAnswers(attemptId, userAnswers);
                return attemptId;
            }
        } catch (SQLException e) {
            System.err.println("Error saving quiz attempt: " + e.getMessage());
            e.printStackTrace();
        }
        return -1;
    }

    // Debug method to check database state
    public static void debugDatabaseState() {
        try (Connection conn = DatabaseConnection.getConnection();
             Statement stmt = conn.createStatement()) {
            
            // Check quizzes table
            System.out.println("\n=== Database Debug Info ===");
            
            // Check total quizzes
            try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM quizzes")) {
                if (rs.next()) {
                    System.out.println("Total quizzes in database: " + rs.getInt(1));
                }
            }
            
            // Check active quizzes
            try (ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM quizzes WHERE is_active = true")) {
                if (rs.next()) {
                    System.out.println("Active quizzes in database: " + rs.getInt(1));
                }
            }
            
            // List all quizzes
            System.out.println("\nAll quizzes in database:");
            try (ResultSet rs = stmt.executeQuery("SELECT id, title, is_active FROM quizzes")) {
                while (rs.next()) {
                    System.out.println("Quiz ID: " + rs.getInt("id") + 
                                     ", Title: " + rs.getString("title") + 
                                     ", Active: " + rs.getBoolean("is_active"));
                }
            }
            
            System.out.println("=== End Debug Info ===\n");
            
        } catch (SQLException e) {
            System.err.println("Error checking database state: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Create sample quiz with questions
    public static void createSampleQuiz() {
        try (Connection conn = DatabaseConnection.getConnection()) {
            // First create a quiz
            String quizQuery = "INSERT INTO quizzes (title, description, duration, created_at, created_by, is_active) " +
                             "VALUES (?, ?, ?, ?, ?, ?)";
            
            try (PreparedStatement pstmt = conn.prepareStatement(quizQuery, Statement.RETURN_GENERATED_KEYS)) {
                pstmt.setString(1, "Sample Quiz");
                pstmt.setString(2, "A sample quiz to test the system");
                pstmt.setInt(3, 30); // 30 minutes
                pstmt.setTimestamp(4, new Timestamp(System.currentTimeMillis()));
                pstmt.setInt(5, 1); // Assuming admin user has ID 1
                pstmt.setBoolean(6, true);
                
                int affectedRows = pstmt.executeUpdate();
                
                if (affectedRows > 0) {
                    try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            int quizId = generatedKeys.getInt(1);
                            
                            // Add sample questions
                            String questionQuery = "INSERT INTO questions (quiz_id, question_text, option_a, option_b, option_c, option_d, correct_answer, marks) " +
                                                "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
                            
                            try (PreparedStatement questionStmt = conn.prepareStatement(questionQuery)) {
                                // Question 1
                                questionStmt.setInt(1, quizId);
                                questionStmt.setString(2, "What is the capital of France?");
                                questionStmt.setString(3, "London");
                                questionStmt.setString(4, "Paris");
                                questionStmt.setString(5, "Berlin");
                                questionStmt.setString(6, "Madrid");
                                questionStmt.setString(7, "B");
                                questionStmt.setInt(8, 5);
                                questionStmt.executeUpdate();
                                
                                // Question 2
                                questionStmt.setInt(1, quizId);
                                questionStmt.setString(2, "Which planet is known as the Red Planet?");
                                questionStmt.setString(3, "Venus");
                                questionStmt.setString(4, "Mars");
                                questionStmt.setString(5, "Jupiter");
                                questionStmt.setString(6, "Saturn");
                                questionStmt.setString(7, "B");
                                questionStmt.setInt(8, 5);
                                questionStmt.executeUpdate();
                                
                                // Question 3
                                questionStmt.setInt(1, quizId);
                                questionStmt.setString(2, "What is 2 + 2?");
                                questionStmt.setString(3, "3");
                                questionStmt.setString(4, "4");
                                questionStmt.setString(5, "5");
                                questionStmt.setString(6, "6");
                                questionStmt.setString(7, "B");
                                questionStmt.setInt(8, 5);
                                questionStmt.executeUpdate();
                            }
                            
                            System.out.println("Sample quiz created successfully with ID: " + quizId);
                        }
                    }
                }
            }
        } catch (SQLException e) {
            System.err.println("Error creating sample quiz: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // Create sample subjects with quizzes and questions
    public static void createSampleSubjectsAndQuizzes() {
        try (Connection conn = DatabaseConnection.getConnection()) {
            // Create subjects
            String subjectQuery = "INSERT INTO subjects (name, description) VALUES (?, ?)";
            
            // Sample subjects
            String[][] subjects = {
                {"Mathematics", "Basic and advanced mathematics topics"},
                {"Science", "Physics, Chemistry, and Biology"},
                {"History", "World history and important events"},
                {"Geography", "Countries, capitals, and physical geography"}
            };
            
            for (String[] subject : subjects) {
                try (PreparedStatement pstmt = conn.prepareStatement(subjectQuery, Statement.RETURN_GENERATED_KEYS)) {
                    pstmt.setString(1, subject[0]);
                    pstmt.setString(2, subject[1]);
                    pstmt.executeUpdate();
                    
                    try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                        if (generatedKeys.next()) {
                            int subjectId = generatedKeys.getInt(1);
                            createQuizzesForSubject(conn, subjectId, subject[0]);
                        }
                    }
                }
            }
            
            System.out.println("Sample subjects and quizzes created successfully!");
            
        } catch (SQLException e) {
            System.err.println("Error creating sample subjects: " + e.getMessage());
            e.printStackTrace();
        }
    }
    
    private static void createQuizzesForSubject(Connection conn, int subjectId, String subjectName) throws SQLException {
        // Create quizzes based on subject
        String quizQuery = "INSERT INTO quizzes (title, description, duration, created_at, created_by, is_active, subject_id, difficulty_level) " +
                          "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        // Sample quizzes for each subject
        String[][] quizzes = getQuizzesForSubject(subjectName);
        
        for (String[] quiz : quizzes) {
            try (PreparedStatement pstmt = conn.prepareStatement(quizQuery, Statement.RETURN_GENERATED_KEYS)) {
                pstmt.setString(1, quiz[0]); // title
                pstmt.setString(2, quiz[1]); // description
                pstmt.setInt(3, Integer.parseInt(quiz[2])); // duration
                pstmt.setTimestamp(4, new Timestamp(System.currentTimeMillis()));
                pstmt.setInt(5, 1); // admin user ID
                pstmt.setBoolean(6, true);
                pstmt.setInt(7, subjectId);
                pstmt.setString(8, quiz[3]); // difficulty level
                
                pstmt.executeUpdate();
                
                try (ResultSet generatedKeys = pstmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        int quizId = generatedKeys.getInt(1);
                        createQuestionsForQuiz(conn, quizId, subjectName, quiz[0]);
                    }
                }
            }
        }
    }
    
    private static String[][] getQuizzesForSubject(String subjectName) {
        switch (subjectName) {
            case "Mathematics":
                return new String[][] {
                    {"Basic Arithmetic", "Test your knowledge of basic arithmetic operations", "30", "easy"},
                    {"Algebra Fundamentals", "Basic algebraic concepts and equations", "45", "medium"},
                    {"Geometry Basics", "Introduction to geometric shapes and properties", "40", "medium"}
                };
            case "Science":
                return new String[][] {
                    {"Physics Basics", "Fundamental concepts in physics", "35", "medium"},
                    {"Chemistry Elements", "Periodic table and basic chemical reactions", "40", "hard"},
                    {"Biology Basics", "Introduction to cell biology and organisms", "45", "medium"}
                };
            case "History":
                return new String[][] {
                    {"Ancient Civilizations", "Early human civilizations and their achievements", "40", "easy"},
                    {"World Wars", "Major events and impacts of World Wars", "45", "hard"},
                    {"Modern History", "Important events from the last century", "35", "medium"}
                };
            case "Geography":
                return new String[][] {
                    {"World Capitals", "Test your knowledge of country capitals", "30", "easy"},
                    {"Physical Geography", "Mountains, rivers, and natural features", "40", "medium"},
                    {"Countries and Continents", "Basic geography of countries and continents", "35", "easy"}
                };
            default:
                return new String[0][0];
        }
    }
    
    private static void createQuestionsForQuiz(Connection conn, int quizId, String subjectName, String quizTitle) throws SQLException {
        String questionQuery = "INSERT INTO questions (quiz_id, question_text, option_a, option_b, option_c, option_d, correct_answer, marks) " +
                             "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        String[][] questions = getQuestionsForQuiz(subjectName, quizTitle);
        
        try (PreparedStatement pstmt = conn.prepareStatement(questionQuery)) {
            for (String[] question : questions) {
                pstmt.setInt(1, quizId);
                pstmt.setString(2, question[0]); // question text
                pstmt.setString(3, question[1]); // option A
                pstmt.setString(4, question[2]); // option B
                pstmt.setString(5, question[3]); // option C
                pstmt.setString(6, question[4]); // option D
                pstmt.setString(7, question[5]); // correct answer
                pstmt.setInt(8, 5); // marks
                pstmt.executeUpdate();
            }
        }
    }
    
    private static String[][] getQuestionsForQuiz(String subjectName, String quizTitle) {
        if (subjectName.equals("Mathematics")) {
            if (quizTitle.equals("Basic Arithmetic")) {
                return new String[][] {
                    {"What is 15 + 27?", "32", "42", "52", "62", "B"},
                    {"What is 8 × 9?", "56", "72", "64", "81", "B"},
                    {"What is 100 ÷ 5?", "15", "20", "25", "30", "B"},
                    {"What is 45 - 18?", "27", "37", "47", "57", "A"},
                    {"What is 7²?", "49", "56", "63", "70", "A"}
                };
            } else if (quizTitle.equals("Algebra Fundamentals")) {
                return new String[][] {
                    {"Solve for x: 2x + 5 = 13", "x = 3", "x = 4", "x = 5", "x = 6", "B"},
                    {"What is (x + 3)(x - 3)?", "x² - 9", "x² + 9", "x² - 6", "x² + 6", "A"},
                    {"If y = 2x + 1, what is y when x = 3?", "5", "7", "9", "11", "B"},
                    {"Solve: 3x - 4 = 8", "x = 3", "x = 4", "x = 5", "x = 6", "B"},
                    {"What is the slope of y = 2x + 3?", "1", "2", "3", "4", "B"}
                };
            }
        } else if (subjectName.equals("Science")) {
            if (quizTitle.equals("Physics Basics")) {
                return new String[][] {
                    {"What is the SI unit of force?", "Joule", "Newton", "Watt", "Pascal", "B"},
                    {"What is the formula for kinetic energy?", "mgh", "½mv²", "Fd", "Pt", "B"},
                    {"What is the speed of light?", "299,792 km/s", "299,792 m/s", "299,792,458 m/s", "299,792,458 km/s", "C"},
                    {"What is Ohm's Law?", "V = IR", "P = VI", "F = ma", "E = mc²", "A"},
                    {"What is the unit of electric current?", "Volt", "Ampere", "Watt", "Ohm", "B"}
                };
            }
        } else if (subjectName.equals("History")) {
            if (quizTitle.equals("Ancient Civilizations")) {
                return new String[][] {
                    {"Which civilization built the Great Wall?", "Egyptian", "Chinese", "Roman", "Greek", "B"},
                    {"The ancient city of Rome was built on how many hills?", "5", "6", "7", "8", "C"},
                    {"Which ancient wonder was located in Alexandria?", "Colossus", "Lighthouse", "Gardens", "Temple", "B"},
                    {"The ancient city of Babylon was located in which modern country?", "Egypt", "Iran", "Iraq", "Syria", "C"},
                    {"Which ancient civilization used hieroglyphics?", "Greek", "Roman", "Egyptian", "Chinese", "C"}
                };
            }
        } else if (subjectName.equals("Geography")) {
            if (quizTitle.equals("World Capitals")) {
                return new String[][] {
                    {"What is the capital of Japan?", "Seoul", "Tokyo", "Beijing", "Bangkok", "B"},
                    {"What is the capital of Brazil?", "Rio de Janeiro", "São Paulo", "Brasília", "Salvador", "C"},
                    {"What is the capital of Australia?", "Sydney", "Melbourne", "Canberra", "Perth", "C"},
                    {"What is the capital of South Africa?", "Cape Town", "Pretoria", "Johannesburg", "Durban", "B"},
                    {"What is the capital of Canada?", "Toronto", "Vancouver", "Ottawa", "Montreal", "C"}
                };
            }
        }
        
        // Default questions if no specific ones are defined
        return new String[][] {
            {"Sample Question 1?", "Option A", "Option B", "Option C", "Option D", "B"},
            {"Sample Question 2?", "Option A", "Option B", "Option C", "Option D", "B"},
            {"Sample Question 3?", "Option A", "Option B", "Option C", "Option D", "B"}
        };
    }
} 