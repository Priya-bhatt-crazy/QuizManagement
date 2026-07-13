<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.*"%>
<%@page import="com.quiz.db.*"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Profile - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">
        <style>
            .profile-section {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                min-height: 100vh;
                padding: 50px 0;
            }
            .profile-card {
                background: rgba(255, 255, 255, 0.95);
                border-radius: 15px;
                box-shadow: 0 0 20px rgba(0,0,0,0.2);
            }
            .profile-header {
                text-align: center;
                padding: 20px;
                border-bottom: 1px solid #eee;
            }
            .profile-avatar {
                width: 100px;
                height: 100px;
                border-radius: 50%;
                background: #4b6cb7;
                color: white;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 2.5em;
                margin: 0 auto 15px;
            }
            .stats-card {
                background: #f8f9fa;
                border-radius: 10px;
                padding: 15px;
                text-align: center;
                margin-bottom: 15px;
            }
            .stats-number {
                font-size: 1.5em;
                font-weight: bold;
                color: #4b6cb7;
            }
        </style>
    </head>
    <body>
        <jsp:include page="../includes/header.jsp">
            <jsp:param name="page" value="profile"/>
        </jsp:include>

        <section class="profile-section">
            <div class="container">
                <div class="row justify-content-center">
                    <div class="col-md-8">
                        <div class="card profile-card">
                            <div class="profile-header">
                                <div class="profile-avatar">
                                    <i class="fas fa-user"></i>
                                </div>
                                <h3 class="mb-1">
                                    <%
                                        User user = (User) session.getAttribute("user");
                                        if (user == null) {
                                            response.sendRedirect("../login.jsp");
                                            return;
                                        }
                                        out.print(user.getUsername());
                                    %>
                                </h3>
                                <p class="text-muted mb-0">
                                    <%= user.getRole() %>
                                </p>
                            </div>

                            <div class="card-body p-4">
                                <div class="row mb-4">
                                    <div class="col-md-4">
                                        <div class="stats-card">
                                            <div class="stats-number">
                                                <%= DatabaseUtil.getCompletedQuizzesCount(user.getId()) %>
                                            </div>
                                            <div class="text-muted">Quizzes Completed</div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="stats-card">
                                            <div class="stats-number">
                                                <%= DatabaseUtil.getAverageScore(user.getId()) %>%
                                            </div>
                                            <div class="text-muted">Average Score</div>
                                        </div>
                                    </div>
                                    <div class="col-md-4">
                                        <div class="stats-card">
                                            <div class="stats-number">
                                                <%= DatabaseUtil.getTotalQuizAttempts() %>
                                            </div>
                                            <div class="text-muted">Total Attempts</div>
                                        </div>
                                    </div>
                                </div>

                                <h4 class="mb-3">Profile Information</h4>
                                <form action="UpdateProfileServlet" method="POST" id="profileForm">
                                    <div class="mb-3">
                                        <label class="form-label">Username</label>
                                        <input type="text" class="form-control" value="<%= user.getUsername() %>" readonly>
                                    </div>
                                    <div class="mb-3">
                                        <label class="form-label">Email</label>
                                        <input type="email" class="form-control" name="email" value="<%= user.getEmail() %>" required>
                                    </div>
                                    
                                    <!-- Password Verification Section -->
                                    <div class="mb-3">
                                        <label class="form-label">Current Password</label>
                                        <div class="input-group">
                                            <input type="password" class="form-control" id="currentPassword" name="currentPassword">
                                            <button type="button" class="btn btn-primary" id="verifyPasswordBtn">Verify Password</button>
                                        </div>
                                        <div id="passwordError" class="text-danger mt-2" style="display: none;"></div>
                                    </div>

                                    <!-- New Password Fields (initially hidden) -->
                                    <div id="newPasswordFields" style="display: none;">
                                        <div class="mb-3">
                                            <label class="form-label">New Password</label>
                                            <input type="password" class="form-control" name="newPassword" id="newPassword">
                                        </div>
                                        <div class="mb-3">
                                            <label class="form-label">Confirm New Password</label>
                                            <input type="password" class="form-control" name="confirmPassword" id="confirmPassword">
                                        </div>
                                    </div>

                                    <div class="d-grid gap-2">
                                        <button type="submit" class="btn btn-primary">
                                            <i class="fas fa-save"></i> Update Profile
                                        </button>
                                    </div>
                                </form>

                                <script>
                                    document.getElementById('verifyPasswordBtn').addEventListener('click', function() {
                                        const currentPassword = document.getElementById('currentPassword').value;
                                        if (!currentPassword) {
                                            document.getElementById('passwordError').textContent = 'Please enter your current password';
                                            document.getElementById('passwordError').style.display = 'block';
                                            return;
                                        }

                                        // Send AJAX request to verify password
                                        fetch('VerifyPasswordServlet', {
                                            method: 'POST',
                                            headers: {
                                                'Content-Type': 'application/x-www-form-urlencoded',
                                            },
                                            body: 'currentPassword=' + encodeURIComponent(currentPassword)
                                        })
                                        .then(response => response.text())
                                        .then(result => {
                                            if (result === 'true') {
                                                document.getElementById('passwordError').style.display = 'none';
                                                document.getElementById('newPasswordFields').style.display = 'block';
                                                document.getElementById('verifyPasswordBtn').disabled = true;
                                                document.getElementById('currentPassword').readOnly = true;
                                            } else {
                                                document.getElementById('passwordError').textContent = 'Incorrect password';
                                                document.getElementById('passwordError').style.display = 'block';
                                            }
                                        })
                                        .catch(error => {
                                            console.error('Error:', error);
                                            document.getElementById('passwordError').textContent = 'Error verifying password';
                                            document.getElementById('passwordError').style.display = 'block';
                                        });
                                    });

                                    // Form submission validation
                                    document.getElementById('profileForm').addEventListener('submit', function(e) {
                                        const newPassword = document.getElementById('newPassword').value;
                                        const confirmPassword = document.getElementById('confirmPassword').value;
                                        
                                        if (newPassword || confirmPassword) {
                                            if (newPassword.length < 6) {
                                                e.preventDefault();
                                                alert('New password must be at least 6 characters long');
                                                return;
                                            }
                                            if (newPassword !== confirmPassword) {
                                                e.preventDefault();
                                                alert('New passwords do not match');
                                                return;
                                            }
                                        }
                                    });
                                </script>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 