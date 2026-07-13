<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Take Quiz - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
        <style>
            .quiz-container {
                max-width: 800px;
                margin: 0 auto;
            }
            .question-card {
                background: white;
                border-radius: 10px;
                box-shadow: 0 0 15px rgba(0,0,0,0.1);
                margin-bottom: 20px;
                padding: 20px;
                transition: all 0.3s ease;
            }
            .question-card:hover {
                transform: translateY(-2px);
                box-shadow: 0 5px 20px rgba(0,0,0,0.15);
            }
            .question-number {
                font-size: 1.2rem;
                font-weight: 600;
                color: #4b6cb7;
                margin-bottom: 10px;
            }
            .question-text {
                font-size: 1.1rem;
                margin-bottom: 20px;
                color: #2c3e50;
            }
            .option-label {
                display: block;
                padding: 12px 15px;
                margin: 8px 0;
                border: 2px solid #e9ecef;
                border-radius: 8px;
                cursor: pointer;
                transition: all 0.2s ease;
            }
            .option-label:hover {
                background: #f8f9fa;
                border-color: #4b6cb7;
            }
            .option-input {
                display: none;
            }
            .option-input:checked + .option-label {
                background: #e8f0fe;
                border-color: #4b6cb7;
                color: #4b6cb7;
            }
            .timer {
                position: fixed;
                top: 20px;
                right: 20px;
                background: #4b6cb7;
                color: white;
                padding: 10px 20px;
                border-radius: 20px;
                font-weight: 600;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            }
            .progress-container {
                position: fixed;
                top: 0;
                left: 0;
                right: 0;
                height: 4px;
                background: #e9ecef;
            }
            .progress-bar {
                height: 100%;
                background: #4b6cb7;
                transition: width 0.3s ease;
            }
            .submit-btn {
                position: fixed;
                bottom: 20px;
                right: 20px;
                padding: 12px 30px;
                font-size: 1.1rem;
                border-radius: 25px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
            }
            .navigation-buttons {
                display: flex;
                justify-content: space-between;
                margin-top: 20px;
            }
            .nav-btn {
                padding: 8px 20px;
                border-radius: 20px;
                font-weight: 500;
            }
        </style>
    </head>
    <body class="bg-light">
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="quiz"/>
        </jsp:include>

        <%
            // Check if user is logged in
            User user = (User) session.getAttribute("user");
            if (user == null) {
                response.sendRedirect("../login.jsp");
                return;
            }

            // Get quiz ID from request
            String quizIdParam = request.getParameter("id");
            System.out.println("Quiz ID from request: " + quizIdParam);
            
            if (quizIdParam == null || quizIdParam.trim().isEmpty()) {
                System.out.println("No quiz ID provided");
                response.sendRedirect("dashboard.jsp");
                return;
            }
            
            int quizId = Integer.parseInt(quizIdParam);
            System.out.println("Parsed quiz ID: " + quizId);
            
            Quiz quiz = DatabaseUtil.getQuizById(quizId);
            System.out.println("Quiz loaded: " + (quiz != null ? quiz.getTitle() : "null"));
            
            List<Question> questions = DatabaseUtil.getQuestionsByQuizId(quizId);
            System.out.println("Questions loaded: " + (questions != null ? questions.size() : "null"));
            
            if (quiz == null || questions == null || questions.isEmpty()) {
                System.out.println("Quiz or questions not found");
                response.sendRedirect("dashboard.jsp");
                return;
            }
        %>

        <div class="progress-container">
            <div class="progress-bar" id="progressBar" style="width: 0%"></div>
        </div>

        <div class="timer" id="timer">
            Time Remaining: <span id="timeLeft"></span>
        </div>

        <div class="container mt-5 mb-5">
            <div class="quiz-container">
                <div class="text-center mb-4">
                    <h2 class="mb-2"><%= quiz.getTitle() %></h2>
                    <p class="text-muted"><%= quiz.getDescription() %></p>
                </div>

                <form id="quizForm" action="/QuizManagement/SubmitQuizServlet" method="post">
                    <input type="hidden" name="quizId" value="<%= quizId %>">
                    
                    <% for (int i = 0; i < questions.size(); i++) { 
                        Question question = questions.get(i);
                    %>
                        <div class="question-card" id="question-<%= i %>" style="display: <%= i == 0 ? "block" : "none" %>">
                            <div class="question-number">Question <%= i + 1 %> of <%= questions.size() %></div>
                            <div class="question-text"><%= question.getQuestionText() %></div>
                            
                            <div class="options">
                                <div class="option">
                                    <input type="radio" name="q<%= question.getId() %>" value="A" id="q<%= question.getId() %>_A" class="option-input">
                                    <label for="q<%= question.getId() %>_A" class="option-label">
                                        <span class="option-letter">A.</span> <%= question.getOptionA() %>
                                    </label>
                                </div>
                                
                                <div class="option">
                                    <input type="radio" name="q<%= question.getId() %>" value="B" id="q<%= question.getId() %>_B" class="option-input">
                                    <label for="q<%= question.getId() %>_B" class="option-label">
                                        <span class="option-letter">B.</span> <%= question.getOptionB() %>
                                    </label>
                                </div>
                                
                                <div class="option">
                                    <input type="radio" name="q<%= question.getId() %>" value="C" id="q<%= question.getId() %>_C" class="option-input">
                                    <label for="q<%= question.getId() %>_C" class="option-label">
                                        <span class="option-letter">C.</span> <%= question.getOptionC() %>
                                    </label>
                                </div>
                                
                                <div class="option">
                                    <input type="radio" name="q<%= question.getId() %>" value="D" id="q<%= question.getId() %>_D" class="option-input">
                                    <label for="q<%= question.getId() %>_D" class="option-label">
                                        <span class="option-letter">D.</span> <%= question.getOptionD() %>
                                    </label>
                                </div>
                            </div>

                            <div class="navigation-buttons">
                                <button type="button" class="btn btn-outline-primary nav-btn" onclick="previousQuestion()" <%= i == 0 ? "disabled" : "" %>>
                                    <i class="bi bi-arrow-left"></i> Previous
                                </button>
                                <button type="button" class="btn btn-primary nav-btn" onclick="nextQuestion()" <%= i == questions.size() - 1 ? "style='display:none'" : "" %>>
                                    Next <i class="bi bi-arrow-right"></i>
                                </button>
                            </div>
                        </div>
                    <% } %>

                    <button type="submit" class="btn btn-success submit-btn">
                        Submit Quiz <i class="bi bi-check-circle"></i>
                    </button>
                </form>
            </div>
        </div>

        <script>
            // Timer functionality
            const duration = <%= quiz.getDuration() %> * 60; // Convert minutes to seconds
            let timeLeft = duration;
            
            function updateTimer() {
                const minutes = Math.floor(timeLeft / 60);
                const seconds = timeLeft % 60;
                document.getElementById('timeLeft').textContent = 
                    `${minutes}:${seconds.toString().padStart(2, '0')}`;
                
                if (timeLeft <= 0) {
                    document.getElementById('quizForm').submit();
                } else {
                    timeLeft--;
                    setTimeout(updateTimer, 1000);
                }
            }
            
            // Progress bar
            function updateProgress() {
                const totalQuestions = <%= questions.size() %>;
                const answeredQuestions = document.querySelectorAll('input[type="radio"]:checked').length;
                const progress = (answeredQuestions / totalQuestions) * 100;
                document.getElementById('progressBar').style.width = progress + '%';
            }
            
            // Navigation
            let currentQuestion = 0;
            const totalQuestions = <%= questions.size() %>;
            
            function showQuestion(index) {
                document.querySelectorAll('.question-card').forEach(card => card.style.display = 'none');
                document.getElementById('question-' + index).style.display = 'block';
                updateProgress();
            }
            
            function nextQuestion() {
                if (currentQuestion < totalQuestions - 1) {
                    currentQuestion++;
                    showQuestion(currentQuestion);
                }
            }
            
            function previousQuestion() {
                if (currentQuestion > 0) {
                    currentQuestion--;
                    showQuestion(currentQuestion);
                }
            }
            
            // Initialize
            document.addEventListener('DOMContentLoaded', function() {
                updateTimer();
                document.querySelectorAll('input[type="radio"]').forEach(radio => {
                    radio.addEventListener('change', updateProgress);
                });
            });
        </script>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 