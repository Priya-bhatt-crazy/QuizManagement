<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Student Dashboard - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
        <style>
            .dashboard-card {
                transition: transform 0.2s;
                cursor: pointer;
                border: none;
                border-radius: 10px;
                box-shadow: 0 0 15px rgba(0,0,0,0.1);
            }
            .dashboard-card:hover {
                transform: translateY(-5px);
            }
            .dashboard-card .card-body {
                padding: 1.5rem;
            }
            .dashboard-card .icon {
                font-size: 2.5rem;
                margin-bottom: 1rem;
            }
            .quiz-table th {
                background-color: #f8f9fa;
                font-weight: 600;
            }
            .quiz-table td {
                vertical-align: middle;
            }
            .badge {
                padding: 0.5em 1em;
                font-weight: 500;
            }
            .stats-card {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                color: white;
                border: none;
                border-radius: 10px;
            }
            .stats-card .card-body {
                padding: 1.5rem;
            }
            .stats-card .stat-value {
                font-size: 2rem;
                font-weight: bold;
            }
            .stats-card .stat-label {
                font-size: 0.9rem;
                opacity: 0.8;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="dashboard"/>
        </jsp:include>

        <div class="container mt-4">
            <%
                // Check if user is logged in
                User user = (User) session.getAttribute("user");
                if (user == null) {
                    response.sendRedirect("../login.jsp");
                    return;
                }

                // Get user's quiz attempts
                List<QuizAttempt> attempts = DatabaseUtil.getQuizAttemptsByUserId(user.getId());
                int totalAttempts = attempts != null ? attempts.size() : 0;
                int totalScore = 0;
                int maxPossibleScore = 0;
                
                if (attempts != null) {
                    for (QuizAttempt attempt : attempts) {
                        if (attempt != null) {
                            totalScore += attempt.getScore();
                            maxPossibleScore += attempt.getTotalMarks();
                        }
                    }
                }
                
                double averageScore = (maxPossibleScore > 0) ? ((double) totalScore / maxPossibleScore * 100) : 0;

                // Check if there are any quizzes, if not create sample ones
                List<Quiz> quizzes = DatabaseUtil.getAllQuizzes();
                if (quizzes == null || quizzes.isEmpty()) {
                    System.out.println("No quizzes found. Creating sample subjects and quizzes...");
                    DatabaseUtil.createSampleSubjectsAndQuizzes();
                    quizzes = DatabaseUtil.getAllQuizzes();
                }

                // Debug database state
                DatabaseUtil.debugDatabaseState();
            %>

            <div class="row mb-4">
                <div class="col-md-4">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalAttempts %></div>
                            <div class="stat-label">Quizzes Taken</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= String.format("%.1f%%", averageScore) %></div>
                            <div class="stat-label">Average Score</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalScore %></div>
                            <div class="stat-label">Total Points</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row mb-4">
                <div class="col-md-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-journal-text icon text-primary"></i>
                            <h5 class="card-title">Take a Quiz</h5>
                            <p class="card-text">Choose from a variety of quizzes based on subject and difficulty level.</p>
                            <a href="select-quiz.jsp" class="btn btn-primary">Select Quiz</a>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-clock-history icon text-success"></i>
                            <h5 class="card-title">View Attempts</h5>
                            <p class="card-text">Review your previous quiz attempts and scores.</p>
                            <a href="attempts.jsp" class="btn btn-success">View History</a>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4">
                    <div class="card dashboard-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-person-circle icon text-info"></i>
                            <h5 class="card-title">Profile</h5>
                            <p class="card-text">View and update your profile information.</p>
                            <a href="profile.jsp" class="btn btn-info">View Profile</a>
                        </div>
                    </div>
                </div>
            </div>

            <div class="card">
                <div class="card-header bg-white">
                    <div class="d-flex justify-content-between align-items-center">
                        <h5 class="card-title mb-0">Available Quizzes</h5>
                        <div class="d-flex gap-2">
                            <select class="form-select" id="subjectFilter" onchange="filterQuizzes()">
                                <option value="">All Subjects</option>
                                <%
                                    List<Map<String, Object>> subjects = DatabaseUtil.getAllSubjects();
                                    if (subjects != null) {
                                        for (Map<String, Object> subject : subjects) {
                                %>
                                    <option value="<%= subject.get("id") %>"><%= subject.get("name") %></option>
                                <%
                                        }
                                    }
                                %>
                            </select>
                            <select class="form-select" id="difficultyFilter" onchange="filterQuizzes()">
                                <option value="">All Difficulties</option>
                                <option value="easy">Easy</option>
                                <option value="medium">Medium</option>
                                <option value="hard">Hard</option>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover quiz-table" id="quizTable">
                            <thead>
                                <tr>
                                    <th>Title</th>
                                    <th>Description</th>
                                    <th>Subject</th>
                                    <th>Difficulty</th>
                                    <th>Duration</th>
                                    <th>Questions</th>
                                    <th>Total Marks</th>
                                    <th>Status</th>
                                    <th>Action</th>
                                </tr>
                            </thead>
                            <tbody>
                                <%
                                    if (quizzes != null) {
                                        for (Quiz quiz : quizzes) {
                                            if (quiz != null) {
                                                boolean hasAttempted = false;
                                                if (attempts != null) {
                                                    for (QuizAttempt attempt : attempts) {
                                                        if (attempt != null && attempt.getQuizId() == quiz.getId()) {
                                                            hasAttempted = true;
                                                            break;
                                                        }
                                                    }
                                                }
                                                
                                                int questionCount = DatabaseUtil.getQuestionCount(quiz.getId());
                                                int totalMarks = DatabaseUtil.getTotalMarks(quiz.getId());
                                                String subjectName = DatabaseUtil.getSubjectName(quiz.getSubjectId());
                                %>
                                    <tr data-subject="<%= subjectName %>" data-difficulty="<%= quiz.getDifficultyLevel() != null ? quiz.getDifficultyLevel().toLowerCase() : "" %>">
                                        <td><%= quiz.getTitle() != null ? quiz.getTitle() : "" %></td>
                                        <td><%= quiz.getDescription() != null ? quiz.getDescription() : "" %></td>
                                        <td><%= subjectName %></td>
                                        <td>
                                            <span class="badge bg-<%= getDifficultyBadgeColor(quiz.getDifficultyLevel()) %>">
                                                <%= quiz.getDifficultyLevel() != null ? quiz.getDifficultyLevel().toUpperCase() : "NOT SET" %>
                                            </span>
                                        </td>
                                        <td><%= quiz.getDuration() %> minutes</td>
                                        <td><%= questionCount %></td>
                                        <td><%= totalMarks %></td>
                                        <td>
                                            <span class="badge bg-<%= hasAttempted ? "success" : "primary" %>">
                                                <%= hasAttempted ? "Completed" : "Not Attempted" %>
                                            </span>
                                        </td>
                                        <td>
                                            <a href="take-quiz.jsp?id=<%= quiz.getId() %>" class="btn btn-sm btn-outline-primary">
                                                <%= hasAttempted ? "Retake Quiz" : "Start Quiz" %>
                                            </a>
                                            <% if (hasAttempted) { %>
                                                <a href="review-quiz.jsp?id=<%= quiz.getId() %>" class="btn btn-sm btn-outline-info">
                                                    Review
                                                </a>
                                            <% } %>
                                        </td>
                                    </tr>
                                <%
                                            }
                                        }
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            function filterQuizzes() {
                const subjectFilter = document.getElementById('subjectFilter');
                const difficultyFilter = document.getElementById('difficultyFilter');
                const rows = document.querySelectorAll('#quizTable tbody tr');
                
                const selectedSubject = subjectFilter.value;
                const selectedDifficulty = difficultyFilter.value.toLowerCase();
                
                rows.forEach(row => {
                    const subject = row.getAttribute('data-subject');
                    const difficulty = row.getAttribute('data-difficulty');
                    
                    const subjectMatch = !selectedSubject || subject === subjectFilter.options[subjectFilter.selectedIndex].text;
                    const difficultyMatch = !selectedDifficulty || difficulty === selectedDifficulty;
                    
                    row.style.display = subjectMatch && difficultyMatch ? '' : 'none';
                });
            }

            // Add event listeners for both filters
            document.addEventListener('DOMContentLoaded', function() {
                const subjectFilter = document.getElementById('subjectFilter');
                const difficultyFilter = document.getElementById('difficultyFilter');
                
                subjectFilter.addEventListener('change', filterQuizzes);
                difficultyFilter.addEventListener('change', filterQuizzes);
            });
        </script>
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
%> 