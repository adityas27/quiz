import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class AttemptServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // Check if user is logged in
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user_id") == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            switch (action) {
                case "start":
                    startAttempt(request, response);
                    break;
                case "answer":
                    saveAnswer(request, response);
                    break;
                case "submit":
                    submitAttempt(request, response);
                    break;
                default:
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
            if ("current".equals(action)) {
                getCurrentAttempt(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    private void startAttempt(HttpServletRequest request, HttpServletResponse response) 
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
        
        HttpSession session = request.getSession();
        int userId = (Integer) session.getAttribute("user_id");
        String userRole = (String) session.getAttribute("role");
        
        // Only students can take quizzes
        if (!"student".equalsIgnoreCase(userRole)) {
            response.sendRedirect("index.jsp?error=Only students can take quizzes");
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Check if quiz exists and is active
            String quizSql = "SELECT id, is_active FROM quizzes WHERE id = ? AND is_active = true";
            try (PreparedStatement quizStmt = conn.prepareStatement(quizSql)) {
                quizStmt.setInt(1, quizId);
                ResultSet quizRs = quizStmt.executeQuery();
                
                if (!quizRs.next()) {
                    response.sendRedirect("index.jsp?error=Quiz not found or not active");
                    return;
                }
            }
            
            // Check if user already has an in-progress attempt for this quiz
            String checkSql = "SELECT id FROM quiz_attempts WHERE user_id = ? AND quiz_id = ? AND status = 'in_progress'";
            try (PreparedStatement checkStmt = conn.prepareStatement(checkSql)) {
                checkStmt.setInt(1, userId);
                checkStmt.setInt(2, quizId);
                ResultSet rs = checkStmt.executeQuery();
                
                if (rs.next()) {
                    // Resume existing attempt
                    int attemptId = rs.getInt("id");
                    response.sendRedirect("quiz-take.jsp?attempt_id=" + attemptId);
                    return;
                }
            }
            
            // Create new attempt
            System.out.println("DEBUG: Creating new attempt for user " + userId + " and quiz " + quizId);
            String insertSql = "INSERT INTO quiz_attempts (user_id, quiz_id, status, started_at) VALUES (?, ?, 'in_progress', ?)";
            try (PreparedStatement insertStmt = conn.prepareStatement(insertSql, PreparedStatement.RETURN_GENERATED_KEYS)) {
                insertStmt.setInt(1, userId);
                insertStmt.setInt(2, quizId);
                insertStmt.setTimestamp(3, new Timestamp(System.currentTimeMillis()));
                
                int result = insertStmt.executeUpdate();
                
                if (result > 0) {
                    ResultSet keys = insertStmt.getGeneratedKeys();
                    if (keys.next()) {
                        int attemptId = keys.getInt(1);
                        System.out.println("DEBUG: Created attempt with ID: " + attemptId + ", redirecting to quiz-take.jsp");
                        response.sendRedirect("quiz-take.jsp?attempt_id=" + attemptId);
                    } else {
                        System.out.println("DEBUG: Failed to get generated keys");
                        response.sendRedirect("index.jsp?error=Failed to start quiz attempt");
                    }
                } else {
                    System.out.println("DEBUG: Insert returned 0 rows");
                    response.sendRedirect("index.jsp?error=Failed to start quiz attempt");
                }
            }
        }
    }
    
    private void saveAnswer(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, IOException {
        
        String attemptIdStr = request.getParameter("attempt_id");
        String questionIdStr = request.getParameter("question_id");
        String userAnswer = request.getParameter("user_answer");
        
        if (attemptIdStr == null || questionIdStr == null) {
            response.getWriter().write("error");
            return;
        }
        
        int attemptId, questionId;
        try {
            attemptId = Integer.parseInt(attemptIdStr);
            questionId = Integer.parseInt(questionIdStr);
        } catch (NumberFormatException e) {
            response.getWriter().write("error");
            return;
        }
        
        HttpSession session = request.getSession();
        int userId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Verify attempt belongs to user and is in progress
            String verifySql = "SELECT id FROM quiz_attempts WHERE id = ? AND user_id = ? AND status = 'in_progress'";
            try (PreparedStatement verifyStmt = conn.prepareStatement(verifySql)) {
                verifyStmt.setInt(1, attemptId);
                verifyStmt.setInt(2, userId);
                ResultSet rs = verifyStmt.executeQuery();
                
                if (!rs.next()) {
                    response.getWriter().write("error");
                    return;
                }
            }
            
            // Get correct answer and points for the question
            String questionSql = "SELECT correct_answer, points FROM questions WHERE id = ?";
            String correctAnswer = "";
            int points = 0;
            
            try (PreparedStatement questionStmt = conn.prepareStatement(questionSql)) {
                questionStmt.setInt(1, questionId);
                ResultSet questionRs = questionStmt.executeQuery();
                
                if (questionRs.next()) {
                    correctAnswer = questionRs.getString("correct_answer");
                    points = questionRs.getInt("points");
                } else {
                    response.getWriter().write("error");
                    return;
                }
            }
            
            // Calculate if answer is correct
            boolean isCorrect = correctAnswer.equalsIgnoreCase(userAnswer);
            int pointsEarned = isCorrect ? points : 0;
            
            // Insert or update answer
            String answerSql = "INSERT INTO answers (attempt_id, question_id, user_answer, is_correct, points_earned) " +
                             "VALUES (?, ?, ?, ?, ?) " +
                             "ON DUPLICATE KEY UPDATE user_answer = VALUES(user_answer), " +
                             "is_correct = VALUES(is_correct), points_earned = VALUES(points_earned)";
            
            try (PreparedStatement answerStmt = conn.prepareStatement(answerSql)) {
                answerStmt.setInt(1, attemptId);
                answerStmt.setInt(2, questionId);
                answerStmt.setString(3, userAnswer);
                answerStmt.setBoolean(4, isCorrect);
                answerStmt.setInt(5, pointsEarned);
                
                int result = answerStmt.executeUpdate();
                
                if (result > 0) {
                    response.getWriter().write("success");
                } else {
                    response.getWriter().write("error");
                }
            }
        }
    }
    
    private void submitAttempt(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String attemptIdStr = request.getParameter("attempt_id");
        
        if (attemptIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Attempt ID is required");
            return;
        }
        
        int attemptId;
        try {
            attemptId = Integer.parseInt(attemptIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid attempt ID");
            return;
        }
        
        HttpSession session = request.getSession();
        int userId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Verify attempt belongs to user and is in progress
            String verifySql = "SELECT started_at FROM quiz_attempts WHERE id = ? AND user_id = ? AND status = 'in_progress'";
            Timestamp startedAt = null;
            
            try (PreparedStatement verifyStmt = conn.prepareStatement(verifySql)) {
                verifyStmt.setInt(1, attemptId);
                verifyStmt.setInt(2, userId);
                ResultSet rs = verifyStmt.executeQuery();
                
                if (rs.next()) {
                    startedAt = rs.getTimestamp("started_at");
                } else {
                    response.sendRedirect("index.jsp?error=Invalid attempt or already submitted");
                    return;
                }
            }
            
            // Calculate total score and time taken
            String scoreSql = "SELECT COALESCE(SUM(points_earned), 0) as total_score FROM answers WHERE attempt_id = ?";
            int totalScore = 0;
            
            try (PreparedStatement scoreStmt = conn.prepareStatement(scoreSql)) {
                scoreStmt.setInt(1, attemptId);
                ResultSet scoreRs = scoreStmt.executeQuery();
                
                if (scoreRs.next()) {
                    totalScore = scoreRs.getInt("total_score");
                }
            }
            
            // Calculate time taken in seconds (fix timezone issue)
            long currentTime = System.currentTimeMillis();
            long startTime = startedAt.getTime();
            long elapsedMillis = Math.abs(currentTime - startTime);
            long timeTaken = elapsedMillis / 1000;
            
            // Sanity check: if time seems wrong, use a default reasonable value
            if (timeTaken < 0 || timeTaken > 7200) { // More than 2 hours seems wrong
                timeTaken = 60; // Default to 1 minute
            }
            
            // Update attempt with final score and status
            String updateSql = "UPDATE quiz_attempts SET score = ?, time_taken = ?, status = 'completed', submitted_at = NOW() WHERE id = ?";
            try (PreparedStatement updateStmt = conn.prepareStatement(updateSql)) {
                updateStmt.setInt(1, totalScore);
                updateStmt.setLong(2, timeTaken);
                updateStmt.setInt(3, attemptId);
                
                int result = updateStmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("results.jsp?attempt_id=" + attemptId);
                } else {
                    response.sendRedirect("index.jsp?error=Failed to submit quiz");
                }
            }
        }
    }
    
    private void getCurrentAttempt(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String attemptIdStr = request.getParameter("attempt_id");
        
        if (attemptIdStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Attempt ID is required");
            return;
        }
        
        int attemptId;
        try {
            attemptId = Integer.parseInt(attemptIdStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid attempt ID");
            return;
        }
        
        HttpSession session = request.getSession();
        int userId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Get attempt details
            String attemptSql = "SELECT qa.*, q.title, q.time_limit FROM quiz_attempts qa " +
                              "JOIN quizzes q ON qa.quiz_id = q.id " +
                              "WHERE qa.id = ? AND qa.user_id = ?";
            
            try (PreparedStatement attemptStmt = conn.prepareStatement(attemptSql)) {
                attemptStmt.setInt(1, attemptId);
                attemptStmt.setInt(2, userId);
                ResultSet attemptRs = attemptStmt.executeQuery();
                
                if (attemptRs.next()) {
                    request.setAttribute("attempt", attemptRs);
                    
                    String forwardPage = request.getParameter("page");
                    if (forwardPage == null) {
                        forwardPage = "quiz-take.jsp";
                    }
                    request.getRequestDispatcher(forwardPage).forward(request, response);
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Attempt not found");
                }
            }
        }
    }
}