<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Quiz Results - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <style>
            .result-section {
                background: #f8f9fa;
                min-height: 100vh;
                padding: 50px 0;
            }
            .result-card {
                background: #fff;
                border-radius: 10px;
                box-shadow: 0 0 10px rgba(0,0,0,0.1);
            }
            .score-circle {
                width: 120px;
                height: 120px;
                border-radius: 50%;
                background: #007bff;
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                margin: 0 auto;
            }
            .question-card {
                border: 1px solid #dee2e6;
                margin-bottom: 15px;
            }
            .correct-answer {
                color: #28a745;
            }
            .wrong-answer {
                color: #dc3545;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="results"/>
        </jsp:include>

        <section class="result-section">
            <div class="container">
                <div class="card result-card">
                    <div class="card-body p-4">
                        <%
                            User user = (User) session.getAttribute("user");
                            if (user == null) {
                                response.sendRedirect("../login.jsp");
                                return;
                            }

                            String quizIdParam = request.getParameter("quizId");
                            if (quizIdParam == null || quizIdParam.trim().isEmpty()) {
                                response.sendRedirect("dashboard.jsp");
                                return;
                            }

                            int quizId = Integer.parseInt(quizIdParam);
                            Quiz quiz = DatabaseUtil.getQuizById(quizId);
                            List<Question> questions = DatabaseUtil.getQuestionsByQuizId(quizId);
                            
                            if (quiz == null || questions == null || questions.isEmpty()) {
                                response.sendRedirect("dashboard.jsp");
                                return;
                            }

                            // Get the latest attempt for this quiz
                            List<Map<String, Object>> attempts = DatabaseUtil.getUserQuizAttempts(user.getId());
                            Map<String, Object> currentAttempt = null;
                            for (Map<String, Object> attempt : attempts) {
                                if (((Number)attempt.get("quizId")).intValue() == quizId) {
                                    currentAttempt = attempt;
                                    break;
                                }
                            }

                            if (currentAttempt == null) {
                                response.sendRedirect("dashboard.jsp");
                                return;
                            }

                            int totalScore = ((Number)currentAttempt.get("score")).intValue();
                            int maxScore = ((Number)currentAttempt.get("maxScore")).intValue();
                            int percentage = (int) ((double) totalScore / maxScore * 100);

                            // Get user's answers from the database
                            int attemptId = ((Number)currentAttempt.get("id")).intValue();
                            Map<Integer, String> userAnswers = DatabaseUtil.getUserAnswers(attemptId);
                        %>

                        <div class="text-center mb-4">
                            <h2 class="mb-2">Quiz Results</h2>
                            <p class="text-muted"><%= quiz.getTitle() %></p>
                        </div>

                        <div class="row justify-content-center mb-4">
                            <div class="col-md-6 text-center">
                                <div class="score-circle mb-3">
                                    <div>
                                        <h3 class="mb-0"><%= percentage %>%</h3>
                                        <small>Score</small>
                                    </div>
                                </div>
                                <h4><%= totalScore %> / <%= maxScore %> Points</h4>
                            </div>
                        </div>

                        <div class="question-review">
                            <h4 class="mb-3">Question Review</h4>
                            <% for (Question question : questions) { 
                                String userAnswer = userAnswers.get(question.getId());
                                boolean isCorrect = userAnswer != null && userAnswer.equals(question.getCorrectAnswer());
                            %>
                                <div class="card question-card mb-3">
                                    <div class="card-body">
                                        <h5 class="card-title">Question <%= questions.indexOf(question) + 1 %></h5>
                                        <p class="card-text"><%= question.getQuestionText() %></p>
                                        
                                        <div class="options">
                                            <div class="mb-2">
                                                <strong>A:</strong> <%= question.getOptionA() %>
                                                <% if ("A".equals(question.getCorrectAnswer())) { %>
                                                    <span class="correct-answer ms-2"><i class="fas fa-check"></i> Correct</span>
                                                <% } %>
                                                <% if ("A".equals(userAnswer)) { %>
                                                    <span class="<%= isCorrect ? "correct-answer" : "wrong-answer" %> ms-2">
                                                        <i class="fas fa-user"></i> Your Answer
                                                    </span>
                                                <% } %>
                                            </div>
                                            <div class="mb-2">
                                                <strong>B:</strong> <%= question.getOptionB() %>
                                                <% if ("B".equals(question.getCorrectAnswer())) { %>
                                                    <span class="correct-answer ms-2"><i class="fas fa-check"></i> Correct</span>
                                                <% } %>
                                                <% if ("B".equals(userAnswer)) { %>
                                                    <span class="<%= isCorrect ? "correct-answer" : "wrong-answer" %> ms-2">
                                                        <i class="fas fa-user"></i> Your Answer
                                                    </span>
                                                <% } %>
                                            </div>
                                            <div class="mb-2">
                                                <strong>C:</strong> <%= question.getOptionC() %>
                                                <% if ("C".equals(question.getCorrectAnswer())) { %>
                                                    <span class="correct-answer ms-2"><i class="fas fa-check"></i> Correct</span>
                                                <% } %>
                                                <% if ("C".equals(userAnswer)) { %>
                                                    <span class="<%= isCorrect ? "correct-answer" : "wrong-answer" %> ms-2">
                                                        <i class="fas fa-user"></i> Your Answer
                                                    </span>
                                                <% } %>
                                            </div>
                                            <div class="mb-2">
                                                <strong>D:</strong> <%= question.getOptionD() %>
                                                <% if ("D".equals(question.getCorrectAnswer())) { %>
                                                    <span class="correct-answer ms-2"><i class="fas fa-check"></i> Correct</span>
                                                <% } %>
                                                <% if ("D".equals(userAnswer)) { %>
                                                    <span class="<%= isCorrect ? "correct-answer" : "wrong-answer" %> ms-2">
                                                        <i class="fas fa-user"></i> Your Answer
                                                    </span>
                                                <% } %>
                                            </div>
                                        </div>

                                        <div class="mt-3">
                                            <% if (isCorrect) { %>
                                                <span class="badge bg-success">Correct</span>
                                            <% } else { %>
                                                <span class="badge bg-danger">Incorrect</span>
                                            <% } %>
                                            <span class="ms-2">Points: <%= question.getMarks() %></span>
                                        </div>
                                    </div>
                                </div>
                            <% } %>
                        </div>

                        <div class="text-center mt-4">
                            <a href="take-quiz.jsp?id=<%= quizId %>" class="btn btn-primary me-2">Retake Quiz</a>
                            <a href="dashboard.jsp" class="btn btn-secondary">Back to Dashboard</a>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 