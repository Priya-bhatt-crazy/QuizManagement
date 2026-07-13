<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Admin Dashboard - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
        <style>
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
            .action-card {
                transition: transform 0.2s;
                cursor: pointer;
            }
            .action-card:hover {
                transform: translateY(-5px);
            }
            .action-card .card-body {
                padding: 1.5rem;
            }
            .action-card .icon {
                font-size: 2.5rem;
                margin-bottom: 1rem;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="dashboard"/>
        </jsp:include>

        <div class="container mt-4">
            <%
                // Check if user is logged in and is admin
                User user = (User) session.getAttribute("user");
                if (user == null || !"ADMIN".equals(user.getRole())) {
                    response.sendRedirect("../login.jsp");
                    return;
                }

                // Get statistics
                int totalStudents = DatabaseUtil.getUserCountByRole("STUDENT");
                int totalQuizzes = DatabaseUtil.getQuizCount();
                int totalQuestions = DatabaseUtil.getTotalQuestionCount();
                int totalAttempts = DatabaseUtil.getTotalQuizAttempts();
            %>

            <div class="row mb-4">
                <div class="col-md-3">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalStudents %></div>
                            <div class="stat-label">Total Students</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalQuizzes %></div>
                            <div class="stat-label">Total Quizzes</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalQuestions %></div>
                            <div class="stat-label">Total Questions</div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="card stats-card">
                        <div class="card-body text-center">
                            <div class="stat-value"><%= totalAttempts %></div>
                            <div class="stat-label">Quiz Attempts</div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="row">
                <div class="col-md-4 mb-4">
                    <div class="card action-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-journal-plus icon text-primary"></i>
                            <h5 class="card-title">Manage Quizzes</h5>
                            <p class="card-text">Create, edit, and manage quizzes and questions.</p>
                            <a href="manage-quizzes.jsp" class="btn btn-primary">Manage Quizzes</a>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4 mb-4">
                    <div class="card action-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-people icon text-success"></i>
                            <h5 class="card-title">Manage Students</h5>
                            <p class="card-text">View and manage student accounts and their progress.</p>
                            <a href="manage-students.jsp" class="btn btn-success">Manage Students</a>
                        </div>
                    </div>
                </div>
                
                <div class="col-md-4 mb-4">
                    <div class="card action-card h-100">
                        <div class="card-body text-center">
                            <i class="bi bi-graph-up icon text-info"></i>
                            <h5 class="card-title">View Reports</h5>
                            <p class="card-text">View detailed reports and analytics of quiz attempts.</p>
                            <a href="reports.jsp" class="btn btn-info">View Reports</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 