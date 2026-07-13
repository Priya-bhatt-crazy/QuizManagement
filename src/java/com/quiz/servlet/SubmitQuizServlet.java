package com.quiz.servlet;

import com.quiz.db.DatabaseUtil;
import com.quiz.model.Question;
import com.quiz.model.Quiz;
import com.quiz.model.User;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "SubmitQuizServlet", urlPatterns = {"/SubmitQuizServlet"})
public class SubmitQuizServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            int quizId = Integer.parseInt(request.getParameter("quizId"));
            Quiz quiz = DatabaseUtil.getQuizById(quizId);
            List<Question> questions = DatabaseUtil.getQuestionsByQuizId(quizId);
            
            if (quiz == null || questions == null || questions.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/student/dashboard.jsp");
                return;
            }
            
            // Store user's answers in session for review
            Map<Integer, String> userAnswers = new HashMap<Integer, String>();
            for (Question question : questions) {
                String answer = request.getParameter("q" + question.getId());
                if (answer != null) {
                    userAnswers.put(question.getId(), answer);
                }
            }
            session.setAttribute("userAnswers", userAnswers);
            
            int totalScore = 0;
            int maxScore = 0;
            
            // Calculate score
            for (Question question : questions) {
                String answer = userAnswers.get(question.getId());
                maxScore += question.getMarks();
                
                if (answer != null && answer.equals(question.getCorrectAnswer())) {
                    totalScore += question.getMarks();
                }
            }
            
            // Save attempt
            DatabaseUtil.saveQuizAttempt(user.getId(), quizId, totalScore, maxScore);
            
            // Redirect to results page
            response.sendRedirect(request.getContextPath() + "/student/quiz-results.jsp?quizId=" + quizId);
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/student/dashboard.jsp");
        }
    }
} 