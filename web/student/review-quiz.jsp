<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Review Quiz - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
        <style>
            .question-card {
                border: 1px solid #dee2e6;
                border-radius: 10px;
                margin-bottom: 20px;
                box-shadow: 0 2px 4px rgba(0,0,0,0.1);
            }
            .question-header {
                background-color: #f8f9fa;
                padding: 15px;
                border-radius: 10px 10px 0 0;
                border-bottom: 1px solid #dee2e6;
            }
            .question-body {
                padding: 20px;
            }
            .option {
                padding: 10px;
                margin: 5px 0;
                border: 1px solid #dee2e6;
                border-radius: 5px;
            }
            .option.correct {
                background-color: #d4edda;
                border-color: #c3e6cb;
            }
            .option.selected {
                background-color: #e2e3e5;
                border-color: #d6d8db;
            }
            .option.selected.correct {
                background-color: #d4edda;
                border-color: #c3e6cb;
            }
            .option.selected.incorrect {
                background-color: #f8d7da;
                border-color: #f5c6cb;
            }
            .marks-badge {
                font-size: 0.9rem;
                padding: 5px 10px;
                border-radius: 15px;
            }
            .explanation {
                margin-top: 20px;
                padding: 15px;
                background-color: #f8f9fa;
                border-radius: 8px;
            }
            .answer-card {
                margin-bottom: 15px;
                border-radius: 8px;
                overflow: hidden;
            }
            .answer-card .card-header {
                font-weight: 600;
                padding: 12px 15px;
            }
            .answer-card .card-body {
                padding: 15px;
            }
            .answer-text {
                font-size: 1.1rem;
                margin-bottom: 0;
            }
            .icon-large {
                font-size: 1.2rem;
            }
            .result-badge {
                font-size: 0.9rem;
                padding: 5px 10px;
                border-radius: 15px;
                margin-left: 10px;
            }
            .answer-status {
                font-size: 0.9rem;
                padding: 5px 10px;
                border-radius: 15px;
                font-weight: 500;
            }
            .answer-status.correct {
                background-color: #d4edda;
                color: #155724;
            }
            .answer-status.incorrect {
                background-color: #f8d7da;
                color: #721c24;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="review"/>
        </jsp:include>

        <div class="container mt-4">
            <%
                // Check if user is logged in
                User user = (User) session.getAttribute("user");
                if (user == null) {
                    response.sendRedirect("../login.jsp");
                    return;
                }

                // Get quiz ID from request
                int quizId = Integer.parseInt(request.getParameter("id"));
                Quiz quiz = DatabaseUtil.getQuizById(quizId);
                
                if (quiz == null) {
                    response.sendRedirect("dashboard.jsp");
                    return;
                }

                // Get questions for the quiz
                List<Question> questions = DatabaseUtil.getQuestionsByQuizId(quizId);
                
                // Get user's answers if this is a review of an attempt
                Map<Integer, String> userAnswers = new HashMap<>();
                int attemptId = -1;
                if (request.getParameter("attemptId") != null) {
                    attemptId = Integer.parseInt(request.getParameter("attemptId"));
                    userAnswers = DatabaseUtil.getUserAnswers(attemptId);
                }
            %>

            <div class="card mb-4">
                <div class="card-body">
                    <h2 class="card-title"><%= quiz.getTitle() %></h2>
                    <p class="card-text"><%= quiz.getDescription() %></p>
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <span class="badge bg-primary me-2">Duration: <%= quiz.getDuration() %> minutes</span>
                            <span class="badge bg-info me-2">Total Questions: <%= questions.size() %></span>
                            <span class="badge bg-<%= getDifficultyBadgeColor(quiz.getDifficultyLevel()) %>">
                                Difficulty: <%= quiz.getDifficultyLevel() != null ? quiz.getDifficultyLevel().toUpperCase() : "NOT SET" %>
                            </span>
                        </div>
                    </div>
                </div>
            </div>

            <%
                if (questions != null) {
                    for (int i = 0; i < questions.size(); i++) {
                        Question question = questions.get(i);
                        String userAnswer = userAnswers.get(question.getId());
            %>
                        <div class="question-card">
                            <div class="question-header">
                                <div class="d-flex justify-content-between align-items-center">
                                    <h5 class="mb-0">Question <%= i + 1 %></h5>
                                    <div>
                                        <span class="badge bg-<%= getDifficultyBadgeColor(quiz.getDifficultyLevel()) %> me-2">
                                            <%= quiz.getDifficultyLevel() != null ? quiz.getDifficultyLevel().toUpperCase() : "NOT SET" %>
                                        </span>
                                        <span class="badge bg-primary marks-badge"><%= question.getMarks() %> marks</span>
                                    </div>
                                </div>
                            </div>
                            <div class="question-body">
                                <p class="question-text mb-4"><%= question.getQuestionText() %></p>
                                
                                <div class="options">
                                    <div class="option <%= "A".equals(question.getCorrectAnswer()) ? "correct" : (userAnswer != null && "A".equals(userAnswer) ? "selected" : "") %>">
                                        A) <%= question.getOptionA() %>
                                        <% if ("A".equals(question.getCorrectAnswer())) { %>
                                            <span class="ms-2 text-success"><i class="bi bi-check-circle-fill"></i> Correct</span>
                                        <% } %>
                                        <% if (userAnswer != null && "A".equals(userAnswer)) { %>
                                            <% if ("A".equals(question.getCorrectAnswer())) { %>
                                                <span class="ms-2 text-success"><i class="bi bi-person-check-fill"></i> Your Answer (Correct)</span>
                                            <% } else { %>
                                                <span class="ms-2 text-danger"><i class="bi bi-x-circle-fill"></i> Your Answer (Incorrect)</span>
                                            <% } %>
                                        <% } %>
                                    </div>
                                    <div class="option <%= "B".equals(question.getCorrectAnswer()) ? "correct" : (userAnswer != null && "B".equals(userAnswer) ? "selected" : "") %>">
                                        B) <%= question.getOptionB() %>
                                        <% if ("B".equals(question.getCorrectAnswer())) { %>
                                            <span class="ms-2 text-success"><i class="bi bi-check-circle-fill"></i> Correct</span>
                                        <% } %>
                                        <% if (userAnswer != null && "B".equals(userAnswer)) { %>
                                            <% if ("B".equals(question.getCorrectAnswer())) { %>
                                                <span class="ms-2 text-success"><i class="bi bi-person-check-fill"></i> Your Answer (Correct)</span>
                                            <% } else { %>
                                                <span class="ms-2 text-danger"><i class="bi bi-x-circle-fill"></i> Your Answer (Incorrect)</span>
                                            <% } %>
                                        <% } %>
                                    </div>
                                    <div class="option <%= "C".equals(question.getCorrectAnswer()) ? "correct" : (userAnswer != null && "C".equals(userAnswer) ? "selected" : "") %>">
                                        C) <%= question.getOptionC() %>
                                        <% if ("C".equals(question.getCorrectAnswer())) { %>
                                            <span class="ms-2 text-success"><i class="bi bi-check-circle-fill"></i> Correct</span>
                                        <% } %>
                                        <% if (userAnswer != null && "C".equals(userAnswer)) { %>
                                            <% if ("C".equals(question.getCorrectAnswer())) { %>
                                                <span class="ms-2 text-success"><i class="bi bi-person-check-fill"></i> Your Answer (Correct)</span>
                                            <% } else { %>
                                                <span class="ms-2 text-danger"><i class="bi bi-x-circle-fill"></i> Your Answer (Incorrect)</span>
                                            <% } %>
                                        <% } %>
                                    </div>
                                    <div class="option <%= "D".equals(question.getCorrectAnswer()) ? "correct" : (userAnswer != null && "D".equals(userAnswer) ? "selected" : "") %>">
                                        D) <%= question.getOptionD() %>
                                        <% if ("D".equals(question.getCorrectAnswer())) { %>
                                            <span class="ms-2 text-success"><i class="bi bi-check-circle-fill"></i> Correct</span>
                                        <% } %>
                                        <% if (userAnswer != null && "D".equals(userAnswer)) { %>
                                            <% if ("D".equals(question.getCorrectAnswer())) { %>
                                                <span class="ms-2 text-success"><i class="bi bi-person-check-fill"></i> Your Answer (Correct)</span>
                                            <% } else { %>
                                                <span class="ms-2 text-danger"><i class="bi bi-x-circle-fill"></i> Your Answer (Incorrect)</span>
                                            <% } %>
                                        <% } %>
                                    </div>
                                </div>

                                <% if (userAnswer != null) { 
                                    boolean isCorrect = userAnswer.trim().equals(question.getCorrectAnswer().trim());
                                %>
                                    <div class="explanation">
                                        <div class="row">
                                            <div class="col-md-6">
                                                <div class="answer-card card <%= isCorrect ? "border-success" : "border-danger" %>">
                                                    <div class="card-header bg-light">
                                                        <strong>Your Answer</strong>
                                                    </div>
                                                    <div class="card-body">
                                                        <p class="answer-text">
                                                            <%= userAnswer %>) <%= getOptionText(question, userAnswer) %>
                                                            <% if (isCorrect) { %>
                                                                <i class="bi bi-check-circle-fill text-success float-end icon-large"></i>
                                                            <% } else { %>
                                                                <i class="bi bi-x-circle-fill text-danger float-end icon-large"></i>
                                                            <% } %>
                                                        </p>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-md-6">
                                                <div class="answer-card card border-success">
                                                    <div class="card-header bg-light">
                                                        <strong>Correct Answer</strong>
                                                    </div>
                                                    <div class="card-body">
                                                        <p class="answer-text">
                                                            <%= question.getCorrectAnswer() %>) <%= getOptionText(question, question.getCorrectAnswer()) %>
                                                            <i class="bi bi-check-circle-fill text-success float-end icon-large"></i>
                                                        </p>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                <% } %>
                            </div>
                        </div>
            <%
                    }
                }
            %>

            <div class="text-center mt-4 mb-4">
                <a href="dashboard.jsp" class="btn btn-primary">Back to Dashboard</a>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>

<%!
    private String getDifficultyBadgeColor(String difficulty) {
        if (difficulty == null) return "secondary";
        
        if ("easy".equalsIgnoreCase(difficulty)) {
            return "success";
        } else if ("medium".equalsIgnoreCase(difficulty)) {
            return "warning";
        } else if ("hard".equalsIgnoreCase(difficulty)) {
            return "danger";
        } else {
            return "secondary";
        }
    }

    private String getOptionText(Question question, String option) {
        switch (option) {
            case "A": return question.getOptionA();
            case "B": return question.getOptionB();
            case "C": return question.getOptionC();
            case "D": return question.getOptionD();
            default: return "";
        }
    }
%> 