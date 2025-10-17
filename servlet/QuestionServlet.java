import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class QuestionServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Check if user is logged in and is a teacher
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null || 
            !"teacher".equalsIgnoreCase((String)session.getAttribute("role"))) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            if ("add".equals(action)) {
                addQuestion(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            if ("list".equals(action)) {
                getQuizQuestions(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    private void addQuestion(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String quizIdStr = request.getParameter("quiz_id");
        String questionText = request.getParameter("question_text");
        String questionType = request.getParameter("question_type");
        String correctAnswer = request.getParameter("correct_answer");
        String pointsStr = request.getParameter("points");
        
        // Validate input
        if (quizIdStr == null || questionText == null || questionType == null || 
            correctAnswer == null || questionText.trim().isEmpty()) {
            request.setAttribute("error", "All fields are required.");
            request.getRequestDispatcher("/question-form.jsp?quiz_id=" + quizIdStr).forward(request, response);
            return;
        }
        
        int quizId, points = 1;
        
        try {
            quizId = Integer.parseInt(quizIdStr);
            if (pointsStr != null && !pointsStr.trim().isEmpty()) {
                points = Integer.parseInt(pointsStr);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid number format.");
            request.getRequestDispatcher("/question-form.jsp?quiz_id=" + quizIdStr).forward(request, response);
            return;
        }
        
        // Verify quiz ownership
        HttpSession session = request.getSession();
        int userId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Check if user owns the quiz
            String checkSql = "SELECT id FROM quizzes WHERE id = ? AND creator_id = ?";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setInt(1, quizId);
                checkStmt.setInt(2, userId);
                ResultSet rs = checkStmt.executeQuery();
                
                if (!rs.next()) {
                    request.setAttribute("error", "Quiz not found or you don't have permission.");
                    request.getRequestDispatcher("/question-form.jsp?quiz_id=" + quizIdStr).forward(request, response);
                    return;
                }
            }
            
            // Prepare options JSON based on question type
            String optionsJson = "";
            
            if ("multiple_choice".equals(questionType)) {
                String option1 = request.getParameter("option1");
                String option2 = request.getParameter("option2");
                String option3 = request.getParameter("option3");
                String option4 = request.getParameter("option4");
                
                if (option1 == null || option2 == null || option3 == null || option4 == null ||
                    option1.trim().isEmpty() || option2.trim().isEmpty() || 
                    option3.trim().isEmpty() || option4.trim().isEmpty()) {
                    request.setAttribute("error", "All four options are required for multiple choice questions.");
                    request.getRequestDispatcher("/question-form.jsp?quiz_id=" + quizIdStr).forward(request, response);
                    return;
                }
                
                // Create JSON manually
                optionsJson = "[\"" + escapeJson(option1.trim()) + "\",\"" + escapeJson(option2.trim()) + 
                             "\",\"" + escapeJson(option3.trim()) + "\",\"" + escapeJson(option4.trim()) + "\"]";
                
            } else if ("true_false".equals(questionType)) {
                optionsJson = "[\"True\",\"False\"]";
            }
            
            // Insert question
            String insertSql = "INSERT INTO questions (quiz_id, question_text, question_type, options, correct_answer, points) VALUES (?, ?, ?, ?, ?, ?)";
            try (PreparedStatement insertStmt = conn.prepareStatement(insertSql)) {
                insertStmt.setInt(1, quizId);
                insertStmt.setString(2, questionText);
                insertStmt.setString(3, questionType);
                insertStmt.setString(4, optionsJson);
                insertStmt.setString(5, correctAnswer);
                insertStmt.setInt(6, points);
                
                int result = insertStmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("question-form.jsp?quiz_id=" + quizId + "&success=Question added successfully");
                } else {
                    request.setAttribute("error", "Failed to add question. Please try again.");
                    request.getRequestDispatcher("/question-form.jsp?quiz_id=" + quizIdStr).forward(request, response);
                }
            }
        }
    }
    
    private void getQuizQuestions(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String quizIdStr = request.getParameter("quiz_id");
        
        if (quizIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Quiz ID is required");
            return;
        }
        
        int quizId;
        try {
            quizId = Integer.parseInt(quizIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid quiz ID");
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "SELECT id, question_text, question_type, options, correct_answer, points FROM questions WHERE quiz_id = ? ORDER BY id";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, quizId);
                ResultSet rs = stmt.executeQuery();
                
                request.setAttribute("questions", rs);
                request.setAttribute("quiz_id", quizId);
                
                String forwardPage = request.getParameter("page");
                if (forwardPage == null) {
                    forwardPage = "question-list.jsp";
                }
                request.getRequestDispatcher(forwardPage).forward(request, response);
            }
        }
    }
    
    // Helper method to escape JSON strings
    private String escapeJson(String str) {
        if (str == null) return "";
        return str.replace("\\", "\\\\")
                  .replace("\"", "\\\"")
                  .replace("\n", "\\n")
                  .replace("\r", "\\r")
                  .replace("\t", "\\t");
    }
}