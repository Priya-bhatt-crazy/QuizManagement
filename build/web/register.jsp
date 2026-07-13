<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Register - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            .register-section {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                padding: 50px 0;
            }
            .register-card {
                max-width: 500px;
                margin: 0 auto;
                border: none;
                border-radius: 10px;
                box-shadow: 0 0 20px rgba(0,0,0,0.2);
                background: rgba(255, 255, 255, 0.95);
            }
            .logo {
                max-height: 80px;
                margin-right: 15px;
            }
            .navbar-brand {
                display: flex;
                align-items: center;
                font-size: 1.5rem;
                font-weight: bold;
            }
            .form-control {
                border-radius: 5px;
                padding: 10px 15px;
            }
            .btn-primary {
                padding: 10px 20px;
                border-radius: 5px;
            }
        </style>
    </head>
    <body>
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="index.jsp">
                    <img src="images/logo.png" alt="Quiz Logo" class="logo">
                    Quiz Management System
                </a>
                <div class="navbar-nav ms-auto">
                    <a class="nav-link" href="login.jsp">Login</a>
                </div>
            </div>
        </nav>

        <section class="register-section">
            <div class="container">
                <div class="card register-card">
                    <div class="card-body p-4">
                        <h2 class="text-center mb-4">Create New Account</h2>
                        
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        
                        <form action="RegisterServlet" method="POST">
                            <div class="mb-3">
                                <label for="username" class="form-label">Username</label>
                                <input type="text" class="form-control" id="username" name="username" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="email" class="form-label">Email</label>
                                <input type="email" class="form-control" id="email" name="email" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="password" class="form-label">Password</label>
                                <input type="password" class="form-control" id="password" name="password" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="confirmPassword" class="form-label">Confirm Password</label>
                                <input type="password" class="form-control" id="confirmPassword" name="confirmPassword" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="role" class="form-label">Register as</label>
                                <select class="form-select" id="role" name="role" required>
                                    <option value="STUDENT">Student</option>
                                    <option value="ADMIN">Admin</option>
                                </select>
                            </div>
                            
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary">Register</button>
                                <a href="login.jsp" class="btn btn-link">Already have an account? Login</a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </section>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <script>
            // Password confirmation validation
            document.querySelector('form').addEventListener('submit', function(e) {
                const password = document.getElementById('password').value;
                const confirmPassword = document.getElementById('confirmPassword').value;
                
                if (password !== confirmPassword) {
                    e.preventDefault();
                    alert('Passwords do not match!');
                }
            });
        </script>
        <jsp:include page="chatbot.jsp"/>
    </body>
</html> 