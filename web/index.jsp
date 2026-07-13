<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Quiz Management System</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
        <style>
            .hero-section {
                background: linear-gradient(135deg, #4b6cb7 0%, #182848 100%);
                color: white;
                padding: 100px 0;
            }
            .feature-card {
                border: none;
                border-radius: 10px;
                box-shadow: 0 0 15px rgba(0,0,0,0.1);
                transition: transform 0.3s;
            }
            .feature-card:hover {
                transform: translateY(-5px);
            }
            .feature-icon {
                font-size: 2.5rem;
                margin-bottom: 1rem;
                color: #4b6cb7;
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
        </style>
    </head>
    <body>
        <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
            <div class="container">
                <a class="navbar-brand" href="index.jsp">
                    <img src="images/logo.png" alt="Quiz Logo" class="logo">
                    Quiz Management System
                </a>
                <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#navbarNav">
                    <span class="navbar-toggler-icon"></span>
                </button>
                <div class="collapse navbar-collapse" id="navbarNav">
                    <ul class="navbar-nav ms-auto">
                        <li class="nav-item">
                            <a class="nav-link" href="login.jsp">Login</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="register.jsp">Register</a>
                        </li>
                    </ul>
                </div>
            </div>
        </nav>

        <section class="hero-section">
            <div class="container text-center">
                <h1 class="display-4 mb-4">Welcome to Quiz Management System</h1>
                <p class="lead mb-5">A comprehensive platform for creating, managing, and taking quizzes</p>
                <div class="d-flex justify-content-center gap-3">
                    <a href="login.jsp" class="btn btn-light btn-lg">Get Started</a>
                    <a href="register.jsp" class="btn btn-outline-light btn-lg">Register Now</a>
                </div>
            </div>
        </section>

        <section class="py-5">
            <div class="container">
                <h2 class="text-center mb-5">Key Features</h2>
                <div class="row g-4">
                    <div class="col-md-4">
                        <div class="card feature-card h-100 p-4">
                            <div class="card-body text-center">
                                <i class="fas fa-edit feature-icon"></i>
                                <h3 class="card-title h5">Create Quizzes</h3>
                                <p class="card-text">Easily create and customize quizzes with multiple question types and difficulty levels.</p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card feature-card h-100 p-4">
                            <div class="card-body text-center">
                                <i class="fas fa-tasks feature-icon"></i>
                                <h3 class="card-title h5">Take Quizzes</h3>
                                <p class="card-text">Take quizzes with real-time feedback and automatic scoring system.</p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card feature-card h-100 p-4">
                            <div class="card-body text-center">
                                <i class="fas fa-chart-bar feature-icon"></i>
                                <h3 class="card-title h5">Track Progress</h3>
                                <p class="card-text">Monitor your performance with detailed analytics and progress reports.</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <footer class="bg-dark text-light py-4">
            <div class="container text-center">
                <p class="mb-0">&copy; 2024 Quiz Management System. All rights reserved.</p>
            </div>
        </footer>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.1.3/dist/js/bootstrap.bundle.min.js"></script>
        <jsp:include page="chatbot.jsp"/>
    </body>
</html> 