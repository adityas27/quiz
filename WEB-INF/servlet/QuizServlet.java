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

public class QuizServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        System.out.println("=== QuizServlet doPost called ===");
        System.out.println("Action: " + request.getParameter("action"));
        
        // Check if user is logged in and is a teacher
        HttpSession session = request.getSession(false);
        System.out.println("Session: " + session);
        if (session != null) {
            System.out.println("User ID: " + session.getAttribute("user_id"));
            System.out.println("Role: " + session.getAttribute("role"));
        }
        
        if (session == null || session.getAttribute("user_id") == null || 
            !"teacher".equalsIgnoreCase((String)session.getAttribute("role"))) {
            System.out.println("Redirecting to login - session validation failed");
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            switch (action) {
                case "create":
                    createQuiz(request, response);
                    break;
                case "update":
                    updateQuiz(request, response);
                    break;
                case "toggle":
                    toggleQuizStatus(request, response);
                    break;
                case "delete":
                    deleteQuiz(request, response);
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
            switch (action) {
                case "list":
                    listQuizzes(request, response);
                    break;
                case "get":
                    getQuiz(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid action");
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Database error occurred. Please try again.");
            request.getRequestDispatcher("/error.jsp").forward(request, response);
        }
    }
    
    private void createQuiz(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String timeLimitStr = request.getParameter("time_limit");
        String passingScoreStr = request.getParameter("passing_score");
        
        // Debug output
        System.out.println("Creating quiz - Title: " + title + ", Description: " + description);
        
        // Validate input
        if (title == null || title.trim().isEmpty()) {
            request.setAttribute("error", "Quiz title is required.");
            request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
            return;
        }
        
        int timeLimit = 30; // default
        int passingScore = 60; // default
        
        try {
            if (timeLimitStr != null && !timeLimitStr.trim().isEmpty()) {
                timeLimit = Integer.parseInt(timeLimitStr);
            }
            if (passingScoreStr != null && !passingScoreStr.trim().isEmpty()) {
                passingScore = Integer.parseInt(passingScoreStr);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Time limit and passing score must be valid numbers.");
            request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
            return;
        }
        
        HttpSession session = request.getSession();
        int creatorId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "INSERT INTO quizzes (title, description, creator_id, time_limit, passing_score) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, title);
                stmt.setString(2, description);
                stmt.setInt(3, creatorId);
                stmt.setInt(4, timeLimit);
                stmt.setInt(5, passingScore);
                
                int result = stmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("index.jsp?success=Quiz created successfully");
                } else {
                    request.setAttribute("error", "Failed to create quiz. Please try again.");
                    request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
                }
            }
        }
    }
    
    private void updateQuiz(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String idStr = request.getParameter("id");
        String title = request.getParameter("title");
        String description = request.getParameter("description");
        String timeLimitStr = request.getParameter("time_limit");
        String passingScoreStr = request.getParameter("passing_score");
        
        if (idStr == null || title == null || title.trim().isEmpty()) {
            request.setAttribute("error", "Quiz ID and title are required.");
            request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
            return;
        }
        
        int id, timeLimit = 30, passingScore = 60;
        
        try {
            id = Integer.parseInt(idStr);
            if (timeLimitStr != null && !timeLimitStr.trim().isEmpty()) {
                timeLimit = Integer.parseInt(timeLimitStr);
            }
            if (passingScoreStr != null && !passingScoreStr.trim().isEmpty()) {
                passingScore = Integer.parseInt(passingScoreStr);
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid number format.");
            request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
            return;
        }
        
        HttpSession session = request.getSession();
        int creatorId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "UPDATE quizzes SET title = ?, description = ?, time_limit = ?, passing_score = ? WHERE id = ? AND creator_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, title);
                stmt.setString(2, description);
                stmt.setInt(3, timeLimit);
                stmt.setInt(4, passingScore);
                stmt.setInt(5, id);
                stmt.setInt(6, creatorId);
                
                int result = stmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("index.jsp?success=Quiz updated successfully");
                } else {
                    request.setAttribute("error", "Failed to update quiz or you don't have permission.");
                    request.getRequestDispatcher("/quiz-form.jsp").forward(request, response);
                }
            }
        }
    }
    
    private void toggleQuizStatus(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, IOException {
        
        String idStr = request.getParameter("id");
        
        if (idStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Quiz ID is required");
            return;
        }
        
        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid quiz ID");
            return;
        }
        
        HttpSession session = request.getSession();
        int creatorId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "UPDATE quizzes SET is_active = NOT is_active WHERE id = ? AND creator_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, id);
                stmt.setInt(2, creatorId);
                
                int result = stmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("index.jsp?success=Quiz status updated");
                } else {
                    response.sendRedirect("index.jsp?error=Failed to update quiz status");
                }
            }
        }
    }
    
    private void deleteQuiz(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, IOException {
        
        String idStr = request.getParameter("id");
        
        if (idStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Quiz ID is required");
            return;
        }
        
        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid quiz ID");
            return;
        }
        
        HttpSession session = request.getSession();
        int creatorId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "DELETE FROM quizzes WHERE id = ? AND creator_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, id);
                stmt.setInt(2, creatorId);
                
                int result = stmt.executeUpdate();
                
                if (result > 0) {
                    response.sendRedirect("index.jsp?success=Quiz deleted successfully");
                } else {
                    response.sendRedirect("index.jsp?error=Failed to delete quiz");
                }
            }
        }
    }
    
    private void listQuizzes(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        HttpSession session = request.getSession();
        String userRole = (String) session.getAttribute("role");
        int userId = (Integer) session.getAttribute("user_id");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql;
            PreparedStatement stmt;
            
            if ("teacher".equalsIgnoreCase(userRole)) {
                // Teachers see their own quizzes
                sql = "SELECT id, title, description, time_limit, passing_score, is_active, created_at FROM quizzes WHERE creator_id = ? ORDER BY created_at DESC";
                stmt = conn.prepareStatement(sql);
                stmt.setInt(1, userId);
            } else {
                // Students see only active quizzes
                sql = "SELECT q.id, q.title, q.description, q.time_limit, q.passing_score, u.name as creator_name " +
                      "FROM quizzes q JOIN users u ON q.creator_id = u.id WHERE q.is_active = true ORDER BY q.created_at DESC";
                stmt = conn.prepareStatement(sql);
            }
            
            ResultSet rs = stmt.executeQuery();
            request.setAttribute("quizzes", rs);
            request.setAttribute("userRole", userRole);
            
            // Forward to appropriate page based on context
            String forwardPage = request.getParameter("page");
            if (forwardPage == null) {
                forwardPage = "index.jsp";
            }
            request.getRequestDispatcher(forwardPage).forward(request, response);
        }
    }
    
    private void getQuiz(HttpServletRequest request, HttpServletResponse response) 
            throws SQLException, ServletException, IOException {
        
        String idStr = request.getParameter("id");
        
        if (idStr == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Quiz ID is required");
            return;
        }
        
        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Invalid quiz ID");
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            String sql = "SELECT q.*, u.name as creator_name FROM quizzes q JOIN users u ON q.creator_id = u.id WHERE q.id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setInt(1, id);
                ResultSet rs = stmt.executeQuery();
                
                if (rs.next()) {
                    request.setAttribute("quiz", rs);
                    
                    String forwardPage = request.getParameter("page");
                    if (forwardPage == null) {
                        forwardPage = "quiz-detail.jsp";
                    }
                    request.getRequestDispatcher(forwardPage).forward(request, response);
                } else {
                    response.sendError(HttpServletResponse.SC_NOT_FOUND, "Quiz not found");
                }
            }
        }
    }
}