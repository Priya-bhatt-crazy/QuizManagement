<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Quiz Attempts - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <style>
            .attempts-section {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                min-height: 100vh;
                padding: 50px 0;
            }
            .attempts-card {
                background: rgba(255, 255, 255, 0.95);
                border-radius: 15px;
                box-shadow: 0 0 20px rgba(0,0,0,0.2);
            }
            .attempt-item {
                border-left: 4px solid #4b6cb7;
                margin-bottom: 15px;
                transition: transform 0.2s;
            }
            .attempt-item:hover {
                transform: translateX(5px);
            }
            .score-badge {
                font-size: 1.1em;
                padding: 5px 10px;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="attempts"/>
        </jsp:include>

        <section class="attempts-section">
            <div class="container">
                <div class="card attempts-card">
                    <div class="card-body p-4">
                        <%
                            User user = (User) session.getAttribute("user");
                            if (user == null) {
                                response.sendRedirect("../login.jsp");
                                return;
                            }

                            List<QuizAttempt> attempts = DatabaseUtil.getQuizAttemptsByUserId(user.getId());
                        %>

                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <h2 class="mb-0">Your Quiz Attempts</h2>
                            <a href="dashboard.jsp" class="btn btn-secondary">
                                <i class="fas fa-arrow-left"></i> Back to Dashboard
                            </a>
                        </div>

                        <% if (attempts.isEmpty()) { %>
                            <div class="alert alert-info">
                                <i class="fas fa-info-circle"></i> You haven't attempted any quizzes yet.
                            </div>
                        <% } else { %>
                            <div class="row">
                                <% for (QuizAttempt attempt : attempts) { 
                                    Quiz quiz = DatabaseUtil.getQuizById(attempt.getQuizId());
                                    if (quiz != null) {
                                        int percentage = (int) ((double) attempt.getScore() / attempt.getTotalMarks() * 100);
                                %>
                                    <div class="col-md-6 mb-3">
                                        <div class="card attempt-item">
                                            <div class="card-body">
                                                <h5 class="card-title"><%= quiz.getTitle() %></h5>
                                                <p class="card-text text-muted">
                                                    <i class="fas fa-calendar"></i> 
                                                    <%= new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm").format(attempt.getEndTime()) %>
                                                </p>
                                                <div class="d-flex justify-content-between align-items-center">
                                                    <div>
                                                        <span class="badge bg-primary score-badge">
                                                            <%= percentage %>%
                                                        </span>
                                                        <span class="ms-2">
                                                            <%= attempt.getScore() %> / <%= attempt.getTotalMarks() %> points
                                                        </span>
                                                    </div>
                                                    <a href="quiz-results.jsp?quizId=<%= quiz.getId() %>" class="btn btn-outline-primary btn-sm">
                                                        <i class="fas fa-eye"></i> View Details
                                                    </a>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                <% }} %>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </section>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 