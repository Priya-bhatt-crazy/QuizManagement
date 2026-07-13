<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.quiz.model.User"%>
<%
    User user = (User) session.getAttribute("user");
    String currentPage = request.getParameter("page");
%>
<nav class="navbar navbar-expand-lg navbar-dark bg-primary">
    <div class="container">
        <a class="navbar-brand" href="<%= user != null && "ADMIN".equals(user.getRole()) ? "admin/dashboard.jsp" : "dashboard.jsp" %>">
            <img src="../images/logo.png" alt="Quiz Logo" class="logo" style="height: 40px; margin-right: 10px;">
            Quiz Management System
        </a>
        <div class="navbar-nav ms-auto">
            <% if (user != null) { %>
                <span class="nav-item nav-link text-white">Welcome, <%= user.getUsername() %></span>
                <a class="nav-link" href="../LogoutServlet">Logout</a>
            <% } else { %>
                <a class="nav-link <%= "login".equals(currentPage) ? "active" : "" %>" href="../login.jsp">Login</a>
                <a class="nav-link <%= "register".equals(currentPage) ? "active" : "" %>" href="../register.jsp">Register</a>
            <% } %>
        </div>
    </div>
</nav>

<style>
    .logo {
        height: 40px;
        margin-right: 10px;
    }
    .navbar-brand {
        display: flex;
        align-items: center;
        font-size: 1.5rem;
        font-weight: bold;
    }
    .navbar-brand img {
        filter: brightness(0) invert(1);
    }
</style> 