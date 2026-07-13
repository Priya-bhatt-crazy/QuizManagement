<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.User"%>
<%@page import="com.quiz.model.Quiz"%>
<%@page import="com.quiz.db.DatabaseUtil"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Select Quiz - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    </head>
    <body>
        <%
            User user = (User) session.getAttribute("user");
            if (user == null || !"STUDENT".equals(user.getRole())) {
                response.sendRedirect("../login.jsp");
                return;
            }
            
            // Get all subjects
            List<Map<String, Object>> subjects = DatabaseUtil.getAllSubjects();
            
            // Get selected filters
            String selectedSubject = request.getParameter("subject");
            String selectedDifficulty = request.getParameter("difficulty");
            
            System.out.println("Selected Subject: " + selectedSubject);
            System.out.println("Selected Difficulty: " + selectedDifficulty);
            
            // Get filtered quizzes
            List<Quiz> quizzes = DatabaseUtil.getFilteredQuizzes(selectedSubject, selectedDifficulty);
            System.out.println("Number of quizzes found: " + quizzes.size());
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
        
        <div class="container mt-4">
            <h2>Select a Quiz</h2>
            
            <!-- Filter Form -->
            <div class="card mb-4">
                <div class="card-body">
                    <form method="GET" action="select-quiz.jsp" class="row g-3">
                        <div class="col-md-5">
                            <label for="subject" class="form-label">Subject</label>
                            <select class="form-select" id="subject" name="subject">
                                <option value="">All Subjects</option>
                                <% for (Map<String, Object> subject : subjects) { 
                                    System.out.println("Subject: " + subject.get("name") + " (ID: " + subject.get("id") + ")");
                                %>
                                    <option value="<%= subject.get("id") %>" 
                                            <%= (selectedSubject != null && selectedSubject.equals(subject.get("id").toString())) ? "selected" : "" %>>
                                        <%= subject.get("name") %>
                                    </option>
                                <% } %>
                            </select>
                        </div>
                        <div class="col-md-5">
                            <label for="difficulty" class="form-label">Difficulty Level</label>
                            <select class="form-select" id="difficulty" name="difficulty">
                                <option value="">All Levels</option>
                                <option value="EASY" <%= "EASY".equals(selectedDifficulty) ? "selected" : "" %>>Easy</option>
                                <option value="MEDIUM" <%= "MEDIUM".equals(selectedDifficulty) ? "selected" : "" %>>Medium</option>
                                <option value="HARD" <%= "HARD".equals(selectedDifficulty) ? "selected" : "" %>>Hard</option>
                            </select>
                        </div>
                        <div class="col-md-2 d-flex align-items-end">
                            <button type="submit" class="btn btn-primary w-100">Filter</button>
                        </div>
                    </form>
                </div>
            </div>
            
            <!-- Quiz List -->
            <div class="row">
                <% if (quizzes.isEmpty()) { %>
                    <div class="col-12">
                        <div class="alert alert-info">
                            No quizzes found matching your criteria.
                        </div>
                    </div>
                <% } else { %>
                    <% for (Quiz quiz : quizzes) { %>
                        <div class="col-md-4 mb-4">
                            <div class="card h-100">
                                <div class="card-body">
                                    <h5 class="card-title"><%= quiz.getTitle() %></h5>
                                    <p class="card-text"><%= quiz.getDescription() %></p>
                                    <ul class="list-unstyled">
                                        <li><i class="bi bi-book"></i> Subject: <%= DatabaseUtil.getSubjectName(quiz.getSubjectId()) %></li>
                                        <li><i class="bi bi-clock"></i> Duration: <%= quiz.getDuration() %> minutes</li>
                                        <li><i class="bi bi-bar-chart"></i> Difficulty: <%= quiz.getDifficultyLevel() %></li>
                                    </ul>
                                </div>
                                <div class="card-footer">
                                    <a href="take-quiz.jsp?id=<%= quiz.getId() %>" class="btn btn-primary w-100">Start Quiz</a>
                                </div>
                            </div>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </div>
        
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 