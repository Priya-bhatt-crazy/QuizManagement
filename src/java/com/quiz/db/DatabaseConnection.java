/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package com.quiz.db;

import java.sql.*;

/**
 *
 * @author ankita bhatt
 */
public class DatabaseConnection {
    private static final String DB_NAME = "quiz_management";
    private static final String URL = "jdbc:mysql://localhost:3306/" + DB_NAME + "?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "root";
    private static final String DRIVER = "com.mysql.cj.jdbc.Driver";

    static {
        try {
            System.out.println("Loading MySQL JDBC driver...");
            Class.forName(DRIVER);
            System.out.println("MySQL JDBC driver loaded successfully");
            createTables(); // Create tables when the application starts
        } catch (ClassNotFoundException e) {
            System.err.println("Error loading MySQL JDBC driver: " + e.getMessage());
            e.printStackTrace();
        }
    }

    private static void resetDatabase(Connection conn) throws SQLException {
        Statement stmt = null;
        try {
            stmt = conn.createStatement();
            
            // Drop tables in reverse order of dependencies
            stmt.executeUpdate("DROP TABLE IF EXISTS feedback");
            stmt.executeUpdate("DROP TABLE IF EXISTS user_responses");
            stmt.executeUpdate("DROP TABLE IF EXISTS quiz_attempts");
            stmt.executeUpdate("DROP TABLE IF EXISTS questions");
            stmt.executeUpdate("DROP TABLE IF EXISTS quizzes");
            stmt.executeUpdate("DROP TABLE IF EXISTS subjects");
            stmt.executeUpdate("DROP TABLE IF EXISTS users");
            
            System.out.println("All tables dropped successfully");
        } finally {
            if (stmt != null) {
                stmt.close();
            }
        }
    }

    public static Connection getConnection() throws SQLException {
        try {
            System.out.println("Attempting to connect to database...");
            Connection conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("Database connection successful");
            
            // Create tables if they don't exist
            createTables(conn);
            System.out.println("Database tables verified successfully");
            
            return conn;
        } catch (SQLException e) {
            System.err.println("Error connecting to database: " + e.getMessage());
            e.printStackTrace();
            throw e;
        }
    }

    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
                System.out.println("Database connection closed successfully");
            } catch (SQLException e) {
                System.err.println("Error closing database connection: " + e.getMessage());
                e.printStackTrace();
            }
        }
    }

    private static void createTables(Connection conn) throws SQLException {
        Statement stmt = null;
        try {
            stmt = conn.createStatement();

            // Users table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS users (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "username VARCHAR(50) NOT NULL UNIQUE, " +
                    "email VARCHAR(100) NOT NULL UNIQUE, " +
                    "password VARCHAR(100) NOT NULL, " +
                    "role VARCHAR(20) NOT NULL, " +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP)");

            // Subjects table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS subjects (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "name VARCHAR(255) UNIQUE NOT NULL, " +
                    "description VARCHAR(255))");

            // Quizzes table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS quizzes (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "title VARCHAR(255) NOT NULL, " +
                    "description TEXT, " +
                    "subject_id INT, " +
                    "duration INT NOT NULL, " +
                    "difficulty_level VARCHAR(20), " +
                    "created_by INT, " +
                    "created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, " +
                    "is_active BOOLEAN DEFAULT TRUE, " +
                    "FOREIGN KEY (subject_id) REFERENCES subjects(id) ON DELETE SET NULL, " +
                    "FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL)");

            // Questions table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS questions (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "quiz_id INT NOT NULL, " +
                    "question_text TEXT NOT NULL, " +
                    "option_a VARCHAR(255) NOT NULL, " +
                    "option_b VARCHAR(255) NOT NULL, " +
                    "option_c VARCHAR(255) NOT NULL, " +
                    "option_d VARCHAR(255) NOT NULL, " +
                    "correct_answer VARCHAR(255) NOT NULL, " +
                    "marks INT NOT NULL, " +
                    "FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE)");

            // Quiz attempts table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS quiz_attempts (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "user_id INT NOT NULL, " +
                    "quiz_id INT NOT NULL, " +
                    "score INT NOT NULL, " +
                    "total_marks INT NOT NULL, " +
                    "start_time TIMESTAMP NOT NULL, " +
                    "end_time TIMESTAMP NOT NULL, " +
                    "status VARCHAR(20) NOT NULL, " +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE, " +
                    "FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE)");

            // User answers table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS user_answers (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "attempt_id INT NOT NULL, " +
                    "question_id INT NOT NULL, " +
                    "selected_answer VARCHAR(255) NOT NULL, " +
                    "FOREIGN KEY (attempt_id) REFERENCES quiz_attempts(id) ON DELETE CASCADE, " +
                    "FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE)");

            // Feedback table
            stmt.executeUpdate("CREATE TABLE IF NOT EXISTS feedback (" +
                    "id INT AUTO_INCREMENT PRIMARY KEY, " +
                    "user_id INT, " +
                    "quiz_id INT, " +
                    "rating INT, " +
                    "comment TEXT, " +
                    "created_at DATETIME DEFAULT CURRENT_TIMESTAMP, " +
                    "FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE, " +
                    "FOREIGN KEY (quiz_id) REFERENCES quizzes(id) ON DELETE CASCADE)");

            // Create default admin user if not exists
            stmt.executeUpdate("INSERT IGNORE INTO users (username, email, password, role) VALUES " +
                    "('admin', 'admin@example.com', 'admin123', 'ADMIN')");

            System.out.println("Default admin user created/verified");

        } finally {
            if (stmt != null) {
                try {
                    stmt.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }

    public static Connection connect() throws SQLException {
        return getConnection();
    }

    private static void createTables() {
        try (Connection conn = getConnection()) {
            createTables(conn);
        } catch (SQLException e) {
            System.err.println("Error creating tables: " + e.getMessage());
            e.printStackTrace();
        }
    }
}
