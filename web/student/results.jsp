<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.User"%>
<%@page import="com.quiz.model.Quiz"%>
<%@page import="com.quiz.db.DatabaseUtil"%>
<%@page import="com.quiz.db.DatabaseConnection"%>
<%@page import="java.sql.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Quiz Results</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            .result-card {
                max-width: 800px;
                margin: 2rem auto;
                padding: 2rem;
                border-radius: 10px;
                box-shadow: 0 0 10px rgba(0,0,0,0.1);
            }
            .score-circle {
                width: 150px;
                height: 150px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                margin: 0 auto;
                font-size: 2.5rem;
                font-weight: bold;
                color: white;
                background: linear-gradient(45deg, #2196F3, #4CAF50);
            }
            .stats-grid {
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 1rem;
                margin-top: 2rem;
            }
            .stat-card {
                padding: 1rem;
                border-radius: 5px;
                background-color: #f8f9fa;
                text-align: center;
            }
            .stat-value {
                font-size: 1.5rem;
                font-weight: bold;
                color: #2196F3;
            }
        </style>
    </head>
    <body>
        <%
            User user = (User) session.getAttribute("user");
            if (user == null || !"STUDENT".equals(user.getRole())) {
                response.sendRedirect("../login.jsp");
                return;
            }
            
            int quizId = Integer.parseInt(request.getParameter("quizId"));
            Quiz quiz = DatabaseUtil.getQuizById(quizId);
            
            // Get quiz attempt details
            String query = "SELECT * FROM quiz_attempts WHERE user_id = ? AND quiz_id = ? ORDER BY end_time DESC LIMIT 1";
            try (Connection conn = DatabaseConnection.getConnection();
                 PreparedStatement pstmt = conn.prepareStatement(query)) {
                
                pstmt.setInt(1, user.getId());
                pstmt.setInt(2, quizId);
                
                try (ResultSet rs = pstmt.executeQuery()) {
                    if (rs.next()) {
                        int score = rs.getInt("score");
                        int maxScore = rs.getInt("max_score");
                        Timestamp startTime = rs.getTimestamp("start_time");
                        Timestamp endTime = rs.getTimestamp("end_time");
                        int timeTaken = (int) ((endTime.getTime() - startTime.getTime()) / 1000 / 60);
                        int percentage = (score * 100) / maxScore;
        %>
        
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="dashboard.jsp">Quiz Management System</a>
                <div class="navbar-nav ms-auto">
                    <span class="nav-item nav-link text-white">Welcome, <%= user.getUsername() %></span>
                    <a class="nav-link" href="../LogoutServlet">Logout</a>
                </div>
            </div>
        </nav>
        
        <div class="container">
            <div class="result-card">
                <h2 class="text-center mb-4"><%= quiz.getTitle() %> - Results</h2>
                
                <div class="score-circle mb-4">
                    <%= percentage %>%
                </div>
                
                <div class="stats-grid">
                    <div class="stat-card">
                        <div class="stat-value"><%= score %>/<%= maxScore %></div>
                        <div class="stat-label">Score</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= timeTaken %> min</div>
                        <div class="stat-label">Time Taken</div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-value"><%= DatabaseUtil.getQuestionCount(quizId) %></div>
                        <div class="stat-label">Questions</div>
                    </div>
                </div>
                
                <div class="text-center mt-4">
                    <a href="dashboard.jsp" class="btn btn-primary">Back to Dashboard</a>
                </div>
            </div>
        </div>
        
        <%
                    }
                }
            } catch (SQLException e) {
                e.printStackTrace();
                request.setAttribute("error", "Failed to retrieve quiz results");
                request.getRequestDispatcher("dashboard.jsp").forward(request, response);
            }
        %>
        
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 