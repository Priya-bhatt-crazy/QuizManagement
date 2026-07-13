package com.quiz.servlet;

import com.quiz.db.DatabaseUtil;
import com.quiz.model.Quiz;
import com.quiz.model.Question;
import com.quiz.model.User;
import java.io.IOException;
import java.sql.Timestamp;
import java.util.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet(name = "CreateQuizServlet", urlPatterns = {"/CreateQuizServlet"})
public class CreateQuizServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null || !"ADMIN".equals(user.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        try {
            // Create quiz
            Quiz quiz = new Quiz();
            quiz.setTitle(request.getParameter("title"));
            quiz.setDescription(request.getParameter("description"));
            quiz.setDuration(Integer.parseInt(request.getParameter("duration")));
            quiz.setCreatedDate((Timestamp) new Date());
            quiz.setCreatedBy(user.getId());
            quiz.setActive(true);
            
            // Add quiz to database
            boolean quizAdded = DatabaseUtil.addQuiz(quiz);
            
            if (quizAdded) {
                // Get the quiz ID (you'll need to modify DatabaseUtil to return the ID)
                int quizId = DatabaseUtil.getLastInsertedQuizId();
                
                // Add questions
                String[] questionTexts = request.getParameterValues("questionText[]");
                String[] optionAs = request.getParameterValues("optionA[]");
                String[] optionBs = request.getParameterValues("optionB[]");
                String[] optionCs = request.getParameterValues("optionC[]");
                String[] optionDs = request.getParameterValues("optionD[]");
                String[] correctAnswers = request.getParameterValues("correctAnswer[]");
                String[] marks = request.getParameterValues("marks[]");
                
                for (int i = 0; i < questionTexts.length; i++) {
                    Question question = new Question();
                    question.setQuizId(quizId);
                    question.setQuestionText(questionTexts[i]);
                    question.setOptionA(optionAs[i]);
                    question.setOptionB(optionBs[i]);
                    question.setOptionC(optionCs[i]);
                    question.setOptionD(optionDs[i]);
                    question.setCorrectAnswer(correctAnswers[i]);
                    question.setMarks(Integer.parseInt(marks[i]));
                    
                    DatabaseUtil.addQuestion(question);
                }
                
                response.sendRedirect("admin/dashboard.jsp");
            } else {
                request.setAttribute("error", "Failed to create quiz");
                request.getRequestDispatcher("admin/create-quiz.jsp").forward(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "An error occurred while creating the quiz");
            request.getRequestDispatcher("admin/create-quiz.jsp").forward(request, response);
        }
    }
} 