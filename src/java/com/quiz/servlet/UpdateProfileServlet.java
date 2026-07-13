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

@WebServlet("/student/UpdateProfileServlet")
public class UpdateProfileServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect("../login.jsp");
            return;
        }

        String email = request.getParameter("email");
        String currentPassword = request.getParameter("currentPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");

        System.out.println("Debug - User ID: " + user.getId());
        System.out.println("Debug - Current Password: " + currentPassword);
        System.out.println("Debug - New Password: " + newPassword);
        System.out.println("Debug - Confirm Password: " + confirmPassword);

        // First verify current password if provided
        if (currentPassword != null && !currentPassword.isEmpty()) {
            boolean isPasswordValid = DatabaseUtil.verifyPassword(user.getId(), currentPassword);
            if (!isPasswordValid) {
                request.setAttribute("error", "Current password is incorrect");
                request.getRequestDispatcher("profile.jsp").forward(request, response);
                return;
            }
        } else {
            request.setAttribute("error", "Please enter your current password to make changes");
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }

        // Validate email
        if (email == null || email.trim().isEmpty()) {
            request.setAttribute("error", "Email cannot be empty");
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }

        // If new password is provided, validate and update it
        if (newPassword != null && !newPassword.isEmpty()) {
            // Validate new password
            if (newPassword.length() < 6) {
                request.setAttribute("error", "New password must be at least 6 characters long");
                request.getRequestDispatcher("profile.jsp").forward(request, response);
                return;
            }

            if (!newPassword.equals(confirmPassword)) {
                request.setAttribute("error", "New passwords do not match");
                request.getRequestDispatcher("profile.jsp").forward(request, response);
                return;
            }

            // Update password
            boolean passwordUpdated = DatabaseUtil.updateUserPassword(user.getId(), newPassword);
            System.out.println("Debug - Password update result: " + passwordUpdated);
            
            if (!passwordUpdated) {
                request.setAttribute("error", "Failed to update password");
                request.getRequestDispatcher("profile.jsp").forward(request, response);
                return;
            }
        }

        // Update email
        boolean emailUpdated = DatabaseUtil.updateUserEmail(user.getId(), email);
        System.out.println("Debug - Email update result: " + emailUpdated);
        
        if (!emailUpdated) {
            request.setAttribute("error", "Failed to update email");
            request.getRequestDispatcher("profile.jsp").forward(request, response);
            return;
        }

        // Update session user object
        user.setEmail(email);
        session.setAttribute("user", user);

        request.setAttribute("success", "Profile updated successfully");
        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }
} 