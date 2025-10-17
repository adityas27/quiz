<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Quiz Attempts - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <%@ include file="header.jsp" %>
    
    <div class="container mx-auto px-4 py-8">
        <div class="max-w-6xl mx-auto">
            <h1 class="text-3xl font-bold text-gray-900 mb-6">My Quiz Attempts</h1>
            
            <div class="bg-white rounded-lg shadow-md overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead class="bg-gray-50">
                            <tr>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Quiz</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Score</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Time Taken</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Date</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                            </tr>
                        </thead>
                        <tbody class="bg-white divide-y divide-gray-200">
                            <%
                                int userId = (Integer) session.getAttribute("user_id");
                                boolean hasAttempts = false;
                                
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                                    Connection conn = DriverManager.getConnection(url, "root", "new_password");
                                    
                                    String sql = "SELECT qa.id, qa.score, qa.time_taken, qa.status, qa.started_at, qa.submitted_at, " +
                                               "q.title, q.passing_score, " +
                                               "(SELECT COALESCE(SUM(points), 0) FROM questions WHERE quiz_id = q.id) as total_points " +
                                               "FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id " +
                                               "WHERE qa.user_id = ? ORDER BY qa.started_at DESC";
                                    
                                    PreparedStatement stmt = conn.prepareStatement(sql);
                                    stmt.setInt(1, userId);
                                    
                                    ResultSet rs = stmt.executeQuery();
                                    
                                    while (rs.next()) {
                                        hasAttempts = true;
                                        int attemptId = rs.getInt("id");
                                        String quizTitle = rs.getString("title");
                                        int score = rs.getInt("score");
                                        int totalPoints = rs.getInt("total_points");
                                        long timeTaken = rs.getLong("time_taken");
                                        String status = rs.getString("status");
                                        Timestamp startedAt = rs.getTimestamp("started_at");
                                        Timestamp submittedAt = rs.getTimestamp("submitted_at");
                                        int passingScore = rs.getInt("passing_score");
                                        
                                        // Calculate percentage
                                        double percentage = totalPoints > 0 ? (double) score / totalPoints * 100 : 0;
                                        boolean passed = percentage >= passingScore;
                                        
                                        // Format time taken
                                        long minutes = timeTaken / 60;
                                        long seconds = timeTaken % 60;
                            %>
                                <tr class="hover:bg-gray-50">
                                    <td class="px-6 py-4 whitespace-nowrap">
                                        <div class="text-sm font-medium text-gray-900"><%= quizTitle %></div>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap">
                                        <div class="text-sm text-gray-900">
                                            <%= String.format("%.1f", percentage) %>% 
                                            <span class="text-gray-500">(<%= score %>/<%= totalPoints %>)</span>
                                        </div>
                                        <% if ("completed".equals(status)) { %>
                                            <div class="text-xs <%= passed ? "text-green-600" : "text-red-600" %>">
                                                <%= passed ? "PASSED" : "FAILED" %>
                                            </div>
                                        <% } %>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap">
                                        <span class="inline-flex px-2 py-1 text-xs font-semibold rounded-full 
                                                   <%= "completed".equals(status) ? "bg-green-100 text-green-800" : 
                                                       "in_progress".equals(status) ? "bg-yellow-100 text-yellow-800" : 
                                                       "bg-red-100 text-red-800" %>">
                                            <%= status.replace("_", " ").toUpperCase() %>
                                        </span>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                                        <% if ("completed".equals(status) || "timed_out".equals(status)) { %>
                                            <%= String.format("%d:%02d", minutes, seconds) %>
                                        <% } else { %>
                                            <span class="text-gray-400">-</span>
                                        <% } %>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-900">
                                        <div><%= startedAt %></div>
                                        <% if (submittedAt != null) { %>
                                            <div class="text-xs text-gray-500">Submitted: <%= submittedAt %></div>
                                        <% } %>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap text-sm font-medium space-x-2">
                                        <% if ("completed".equals(status) || "timed_out".equals(status)) { %>
                                            <a href="results.jsp?attempt_id=<%= attemptId %>" 
                                               class="text-blue-600 hover:text-blue-900">View Results</a>
                                        <% } else if ("in_progress".equals(status)) { %>
                                            <a href="quiz-take.jsp?attempt_id=<%= attemptId %>" 
                                               class="text-green-600 hover:text-green-900">Resume Quiz</a>
                                        <% } %>
                                    </td>
                                </tr>
                            <%
                                    }
                                    
                                    rs.close();
                                    stmt.close();
                                    conn.close();
                                } catch (Exception e) {
                                    out.println("<tr><td colspan='6' class='px-6 py-4 text-center text-red-600'>Error loading attempts: " + e.getMessage() + "</td></tr>");
                                }
                                
                                if (!hasAttempts) {
                            %>
                                <tr>
                                    <td colspan="6" class="px-6 py-12 text-center">
                                        <div class="text-gray-500">
                                            <svg class="mx-auto h-12 w-12 text-gray-400 mb-4" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12h6m-6 4h6m2 5H7a2 2 0 01-2-2V5a2 2 0 012-2h5.586a1 1 0 01.707.293l5.414 5.414a1 1 0 01.293.707V19a2 2 0 01-2 2z" />
                                            </svg>
                                            <h3 class="text-lg font-medium text-gray-900 mb-2">No Quiz Attempts Yet</h3>
                                            <p class="text-gray-600 mb-4">You haven't taken any quizzes yet. Browse available quizzes to get started!</p>
                                            <a href="index.jsp" 
                                               class="inline-flex items-center px-4 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition duration-200">
                                                Browse Quizzes
                                            </a>
                                        </div>
                                    </td>
                                </tr>
                            <%
                                }
                            %>
                        </tbody>
                    </table>
                </div>
            </div>
            
            <div class="mt-6 text-center">
                <a href="index.jsp" 
                   class="inline-flex items-center px-4 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700 transition duration-200">
                    ← Back to Dashboard
                </a>
            </div>
        </div>
    </div>
</body>
</html>