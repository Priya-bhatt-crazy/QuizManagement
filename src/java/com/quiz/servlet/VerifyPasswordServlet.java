package com.quiz.servlet;

import com.quiz.model.User;
import com.quiz.db.DatabaseUtil;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/student/VerifyPasswordServlet")
public class VerifyPasswordServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.getWriter().write("false");
            return;
        }

        String currentPassword = request.getParameter("currentPassword");
        
        if (currentPassword == null || currentPassword.trim().isEmpty()) {
            response.getWriter().write("false");
            return;
        }

        boolean isValid = DatabaseUtil.verifyPassword(user.getId(), currentPassword);
        response.getWriter().write(isValid ? "true" : "false");
    }
} 