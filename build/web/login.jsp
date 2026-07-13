<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Login - Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <style>
            .login-section {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                min-height: 100vh;
                display: flex;
                align-items: center;
                padding: 50px 0;
            }
            .login-card {
                max-width: 400px;
                margin: 0 auto;
                border: none;
                border-radius: 10px;
                box-shadow: 0 0 20px rgba(0,0,0,0.2);
                background: rgba(255, 255, 255, 0.95);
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
        <jsp:include page="includes/header.jsp">
            <jsp:param name="page" value="login"/>
        </jsp:include>

        <section class="login-section">
            <div class="container">
                <div class="card login-card">
                    <div class="card-body p-4">
                        <h2 class="text-center mb-4">Login</h2>
                        
                        <% if (request.getParameter("registered") != null) { %>
                            <div class="alert alert-success" role="alert">
                                Registration successful! Please login with your credentials.
                            </div>
                        <% } %>
                        
                        <% if (request.getAttribute("error") != null) { %>
                            <div class="alert alert-danger" role="alert">
                                <%= request.getAttribute("error") %>
                            </div>
                        <% } %>
                        
                        <form action="login" method="POST">
                            <div class="mb-3">
                                <label for="username" class="form-label">Username</label>
                                <input type="text" class="form-control" id="username" name="username" required>
                            </div>
                            
                            <div class="mb-3">
                                <label for="password" class="form-label">Password</label>
                                <input type="password" class="form-control" id="password" name="password" required>
                            </div>
                            
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-primary">Login</button>
                            </div>
                        </form>
                        
                        <div class="text-center mt-3">
                            <p>Don't have an account? <a href="register.jsp">Register here</a></p>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html> 