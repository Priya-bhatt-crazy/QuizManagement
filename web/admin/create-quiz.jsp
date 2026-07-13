<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.User"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Create Quiz - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.7.2/font/bootstrap-icons.css" rel="stylesheet">
    </head>
    <body>
        <%
            User user = (User) session.getAttribute("user");
            if (user == null || !"ADMIN".equals(user.getRole())) {
                response.sendRedirect("../login.jsp");
                return;
            }
        %>
        
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="#">Quiz Management System</a>
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav me-auto">
                        <li class="nav-item">
                            <a class="nav-link" href="dashboard.jsp">Dashboard</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link active" href="create-quiz.jsp">Create Quiz</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="manage-quizzes.jsp">Manage Quizzes</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="view-results.jsp">View Results</a>
                        </li>
                    </ul>
                    <div class="d-flex">
                        <span class="navbar-text me-3">
                            Welcome, <%= user.getUsername() %>
                        </span>
                        <a href="../logout" class="btn btn-light btn-sm">Logout</a>
                    </div>
                </div>
            </div>
        </nav>

        <div class="container mt-4">
            <div class="card">
                <div class="card-header">
                    <h5 class="card-title mb-0">Create New Quiz</h5>
                </div>
                <div class="card-body">
                    <form action="../CreateQuizServlet" method="POST" id="quizForm">
                        <div class="mb-3">
                            <label for="title" class="form-label">Quiz Title</label>
                            <input type="text" class="form-control" id="title" name="title" required>
                        </div>
                        
                        <div class="mb-3">
                            <label for="description" class="form-label">Description</label>
                            <textarea class="form-control" id="description" name="description" rows="3"></textarea>
                        </div>
                        
                        <div class="mb-3">
                            <label for="duration" class="form-label">Duration (minutes)</label>
                            <input type="number" class="form-control" id="duration" name="duration" min="1" required>
                        </div>

                        <div id="questionsContainer">
                            <h5 class="mb-3">Questions</h5>
                            <div class="question-item mb-4 p-3 border rounded">
                                <div class="mb-3">
                                    <label class="form-label">Question 1</label>
                                    <textarea class="form-control" name="questionText[]" required></textarea>
                                </div>
                                
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Option A</label>
                                        <input type="text" class="form-control" name="optionA[]" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Option B</label>
                                        <input type="text" class="form-control" name="optionB[]" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Option C</label>
                                        <input type="text" class="form-control" name="optionC[]" required>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Option D</label>
                                        <input type="text" class="form-control" name="optionD[]" required>
                                    </div>
                                </div>
                                
                                <div class="row">
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Correct Answer</label>
                                        <select class="form-select" name="correctAnswer[]" required>
                                            <option value="A">Option A</option>
                                            <option value="B">Option B</option>
                                            <option value="C">Option C</option>
                                            <option value="D">Option D</option>
                                        </select>
                                    </div>
                                    <div class="col-md-6 mb-3">
                                        <label class="form-label">Marks</label>
                                        <input type="number" class="form-control" name="marks[]" min="1" value="1" required>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="mb-3">
                            <button type="button" class="btn btn-secondary" onclick="addQuestion()">
                                <i class="bi bi-plus-circle"></i> Add Question
                            </button>
                        </div>

                        <div class="d-flex justify-content-between">
                            <a href="dashboard.jsp" class="btn btn-secondary">Cancel</a>
                            <button type="submit" class="btn btn-primary">Create Quiz</button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            let questionCount = 1;
            
            function addQuestion() {
                questionCount++;
                const container = document.getElementById('questionsContainer');
                const questionDiv = document.createElement('div');
                questionDiv.className = 'question-item mb-4 p-3 border rounded';
                questionDiv.innerHTML = `
                    <div class="d-flex justify-content-between align-items-center mb-3">
                        <h6 class="mb-0">Question ${questionCount}</h6>
                        <button type="button" class="btn btn-danger btn-sm" onclick="this.parentElement.parentElement.remove()">
                            <i class="bi bi-trash"></i> Remove
                        </button>
                    </div>
                    <div class="mb-3">
                        <textarea class="form-control" name="questionText[]" required></textarea>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Option A</label>
                            <input type="text" class="form-control" name="optionA[]" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Option B</label>
                            <input type="text" class="form-control" name="optionB[]" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Option C</label>
                            <input type="text" class="form-control" name="optionC[]" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Option D</label>
                            <input type="text" class="form-control" name="optionD[]" required>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Correct Answer</label>
                            <select class="form-select" name="correctAnswer[]" required>
                                <option value="A">Option A</option>
                                <option value="B">Option B</option>
                                <option value="C">Option C</option>
                                <option value="D">Option D</option>
                            </select>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label">Marks</label>
                            <input type="number" class="form-control" name="marks[]" min="1" value="1" required>
                        </div>
                    </div>
                `;
                container.appendChild(questionDiv);
            }
        </script>
    </body>
</html> 