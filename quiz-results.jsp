<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quiz Results - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <%@ include file="header.jsp" %>
    
    <div class="container mx-auto px-4 py-8">
        <%
            String quizIdStr = request.getParameter("quiz_id");
            if (quizIdStr == null) {
                response.sendRedirect("index.jsp");
                return;
            }
            
            int quizId = Integer.parseInt(quizIdStr);
            int userId = (Integer) session.getAttribute("user_id");
            String userRole = (String) session.getAttribute("role");
            
            // Only teachers can view quiz results
            if (!"teacher".equalsIgnoreCase(userRole)) {
                response.sendRedirect("index.jsp");
                return;
            }
            
            String quizTitle = "";
            int totalAttempts = 0;
            int completedAttempts = 0;
            double averageScore = 0;
            int totalQuestions = 0;
            int totalPoints = 0;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                Connection conn = DriverManager.getConnection(url, "root", "new_password");
                
                // Verify quiz ownership and get quiz details
                String quizSql = "SELECT title FROM quizzes WHERE id = ? AND creator_id = ?";
                PreparedStatement quizStmt = conn.prepareStatement(quizSql);
                quizStmt.setInt(1, quizId);
                quizStmt.setInt(2, userId);
                
                ResultSet quizRs = quizStmt.executeQuery();
                if (quizRs.next()) {
                    quizTitle = quizRs.getString("title");
                } else {
                    response.sendRedirect("index.jsp");
                    return;
                }
                
                // Get quiz statistics
                String statsSql = "SELECT COUNT(*) as total_questions, COALESCE(SUM(points), 0) as total_points FROM questions WHERE quiz_id = ?";
                PreparedStatement statsStmt = conn.prepareStatement(statsSql);
                statsStmt.setInt(1, quizId);
                
                ResultSet statsRs = statsStmt.executeQuery();
                if (statsRs.next()) {
                    totalQuestions = statsRs.getInt("total_questions");
                    totalPoints = statsRs.getInt("total_points");
                }
                
                // Get attempt statistics
                String attemptStatsSql = "SELECT COUNT(*) as total_attempts, " +
                                       "COUNT(CASE WHEN status IN ('completed', 'timed_out') THEN 1 END) as completed_attempts, " +
                                       "AVG(CASE WHEN status IN ('completed', 'timed_out') THEN score ELSE NULL END) as avg_score " +
                                       "FROM quiz_attempts WHERE quiz_id = ?";
                PreparedStatement attemptStatsStmt = conn.prepareStatement(attemptStatsSql);
                attemptStatsStmt.setInt(1, quizId);
                
                ResultSet attemptStatsRs = attemptStatsStmt.executeQuery();
                if (attemptStatsRs.next()) {
                    totalAttempts = attemptStatsRs.getInt("total_attempts");
                    completedAttempts = attemptStatsRs.getInt("completed_attempts");
                    averageScore = attemptStatsRs.getDouble("avg_score");
                }
                
                quizRs.close();
                quizStmt.close();
                statsRs.close();
                statsStmt.close();
                attemptStatsRs.close();
                attemptStatsStmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading quiz results</div>");
            }
            
            double averagePercentage = totalPoints > 0 ? (averageScore / totalPoints) * 100 : 0;
        %>
        
        <div class="max-w-6xl mx-auto">
            <!-- Header -->
            <div class="flex justify-between items-center mb-6">
                <div>
                    <h1 class="text-3xl font-bold text-gray-900">Quiz Results</h1>
                    <p class="text-gray-600 mt-1"><%= quizTitle %></p>
                </div>
                <a href="index.jsp" 
                   class="px-4 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700 transition duration-200">
                    ← Back to Dashboard
                </a>
            </div>
            
            <!-- Statistics Cards -->
            <div class="grid grid-cols-1 md:grid-cols-4 gap-6 mb-8">
                <div class="bg-white rounded-lg shadow-md p-6">
                    <div class="text-center">
                        <div class="text-3xl font-bold text-blue-600"><%= totalAttempts %></div>
                        <div class="text-sm text-gray-600">Total Attempts</div>
                    </div>
                </div>
                
                <div class="bg-white rounded-lg shadow-md p-6">
                    <div class="text-center">
                        <div class="text-3xl font-bold text-green-600"><%= completedAttempts %></div>
                        <div class="text-sm text-gray-600">Completed</div>
                    </div>
                </div>
                
                <div class="bg-white rounded-lg shadow-md p-6">
                    <div class="text-center">
                        <div class="text-3xl font-bold text-purple-600"><%= String.format("%.1f", averagePercentage) %>%</div>
                        <div class="text-sm text-gray-600">Average Score</div>
                    </div>
                </div>
                
                <div class="bg-white rounded-lg shadow-md p-6">
                    <div class="text-center">
                        <div class="text-3xl font-bold text-orange-600"><%= totalQuestions %></div>
                        <div class="text-sm text-gray-600">Questions</div>
                    </div>
                </div>
            </div>
            
            <!-- Student Attempts Table -->
            <div class="bg-white rounded-lg shadow-md overflow-hidden">
                <div class="px-6 py-4 border-b border-gray-200">
                    <h2 class="text-xl font-semibold text-gray-900">Student Attempts</h2>
                </div>
                
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead class="bg-gray-50">
                            <tr>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Student</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Score</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Time Taken</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Started</th>
                                <th class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Actions</th>
                            </tr>
                        </thead>
                        <tbody class="bg-white divide-y divide-gray-200">
                            <%
                                boolean hasAttempts = false;
                                
                                try {
                                    Class.forName("com.mysql.cj.jdbc.Driver");
                                    String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                                    Connection conn = DriverManager.getConnection(url, "root", "new_password");
                                    
                                    String attemptsSql = "SELECT qa.id, qa.score, qa.time_taken, qa.status, qa.started_at, qa.submitted_at, " +
                                                       "u.name, u.email, q.passing_score " +
                                                       "FROM quiz_attempts qa " +
                                                       "JOIN users u ON qa.user_id = u.id " +
                                                       "JOIN quizzes q ON qa.quiz_id = q.id " +
                                                       "WHERE qa.quiz_id = ? ORDER BY qa.started_at DESC";
                                    
                                    PreparedStatement attemptsStmt = conn.prepareStatement(attemptsSql);
                                    attemptsStmt.setInt(1, quizId);
                                    
                                    ResultSet attemptsRs = attemptsStmt.executeQuery();
                                    
                                    while (attemptsRs.next()) {
                                        hasAttempts = true;
                                        int attemptId = attemptsRs.getInt("id");
                                        String studentName = attemptsRs.getString("name");
                                        String studentEmail = attemptsRs.getString("email");
                                        int score = attemptsRs.getInt("score");
                                        long timeTaken = attemptsRs.getLong("time_taken");
                                        String status = attemptsRs.getString("status");
                                        Timestamp startedAt = attemptsRs.getTimestamp("started_at");
                                        Timestamp submittedAt = attemptsRs.getTimestamp("submitted_at");
                                        int passingScore = attemptsRs.getInt("passing_score");
                                        
                                        // Calculate percentage
                                        double percentage = totalPoints > 0 ? (double) score / totalPoints * 100 : 0;
                                        boolean passed = percentage >= passingScore;
                                        
                                        // Format time taken
                                        long minutes = timeTaken / 60;
                                        long seconds = timeTaken % 60;
                            %>
                                <tr class="hover:bg-gray-50">
                                    <td class="px-6 py-4 whitespace-nowrap">
                                        <div class="text-sm font-medium text-gray-900"><%= studentName %></div>
                                        <div class="text-sm text-gray-500"><%= studentEmail %></div>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap">
                                        <div class="text-sm text-gray-900">
                                            <%= String.format("%.1f", percentage) %>% 
                                            <span class="text-gray-500">(<%= score %>/<%= totalPoints %>)</span>
                                        </div>
                                        <% if ("completed".equals(status) || "timed_out".equals(status)) { %>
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
                                        <%= startedAt %>
                                    </td>
                                    <td class="px-6 py-4 whitespace-nowrap text-sm font-medium">
                                        <% if ("completed".equals(status) || "timed_out".equals(status)) { %>
                                            <a href="results.jsp?attempt_id=<%= attemptId %>" 
                                               class="text-blue-600 hover:text-blue-900">View Details</a>
                                        <% } else { %>
                                            <span class="text-gray-400">In Progress</span>
                                        <% } %>
                                    </td>
                                </tr>
                            <%
                                    }
                                    
                                    attemptsRs.close();
                                    attemptsStmt.close();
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
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z" />
                                            </svg>
                                            <h3 class="text-lg font-medium text-gray-900 mb-2">No Attempts Yet</h3>
                                            <p class="text-gray-600">No students have attempted this quiz yet.</p>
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
        </div>
    </div>
</body>
</html>