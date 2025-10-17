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

public class ResultServlet extends HttpServlet {
    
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
            switch (action) {
                case "view":
                    viewAttemptResults(request, response);
                    break;
                case "my_attempts":
                    getMyAttempts(request, response);
                    break;
                case "quiz_results":
                    getQuizResults(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    private void viewAttemptResults(HttpServletRequest request, HttpServletResponse response) 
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
        String userRole = (String) session.getAttribute("role");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Verify access - students can only view their own results, teachers can view results for their quizzes
            String verifySql;
            PreparedStatement verifyStmt;
            
            if ("student".equalsIgnoreCase(userRole)) {
                verifySql = "SELECT id FROM quiz_attempts WHERE id = ? AND user_id = ?";
                verifyStmt = conn.prepareStatement(verifySql);
                verifyStmt.setInt(1, attemptId);
                verifyStmt.setInt(2, userId);
            } else if ("teacher".equalsIgnoreCase(userRole)) {
                verifySql = "SELECT qa.id FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id WHERE qa.id = ? AND q.creator_id = ?";
                verifyStmt = conn.prepareStatement(verifySql);
                verifyStmt.setInt(1, attemptId);
                verifyStmt.setInt(2, userId);
            } else {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied");
                return;
            }
            
            ResultSet verifyRs = verifyStmt.executeQuery();
            if (!verifyRs.next()) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "Access denied or attempt not found");
                return;
            }
            
            verifyRs.close();
            verifyStmt.close();
            
            // Forward to results page
            response.sendRedirect("results.jsp?attempt_id=" + attemptId);
        }
    }
    
    private void getMyAttempts(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("role");
        
        // Only students can view their attempts
        if (!"student".equalsIgnoreCase(userRole)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only students can view attempt history");
            return;
        }
        
        // Forward to my-attempts page
        response.sendRedirect("my-attempts.jsp");
    }
    
    private void getQuizResults(HttpServletRequest request, HttpServletResponse response) 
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
        
        // Only teachers can view quiz results
        if (!"teacher".equalsIgnoreCase(userRole)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN, "Only teachers can view quiz results");
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // Verify quiz ownership
            String verifySql = "SELECT id FROM quizzes WHERE id = ? AND creator_id = ?";
            try (PreparedStatement verifyStmt = conn.prepareStatement(verifySql)) {
                verifyStmt.setInt(1, quizId);
                verifyStmt.setInt(2, userId);
                ResultSet verifyRs = verifyStmt.executeQuery();
                
                if (!verifyRs.next()) {
                    response.sendError(HttpServletResponse.SC_FORBIDDEN, "Quiz not found or access denied");
                    return;
                }
            }
            
            // Forward to quiz results page
            response.sendRedirect("quiz-results.jsp?quiz_id=" + quizId);
        }
    }
}