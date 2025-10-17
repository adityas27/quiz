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
            String attemptIdStr = request.getParameter("attempt_id");
            if (attemptIdStr == null) {
                response.sendRedirect("index.jsp");
                return;
            }
            
            int attemptId = Integer.parseInt(attemptIdStr);
            int userId = (Integer) session.getAttribute("user_id");
            
            // Quiz attempt details
            String quizTitle = "";
            int score = 0;
            long timeTaken = 0;
            String status = "";
            Timestamp submittedAt = null;
            int totalPossiblePoints = 0;
            int passingScore = 0;
            
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                Connection conn = DriverManager.getConnection(url, "root", "new_password");
                
                // Get attempt details
                String attemptSql = "SELECT qa.score, qa.time_taken, qa.status, qa.submitted_at, q.title, q.passing_score " +
                                  "FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id " +
                                  "WHERE qa.id = ? AND qa.user_id = ?";
                PreparedStatement attemptStmt = conn.prepareStatement(attemptSql);
                attemptStmt.setInt(1, attemptId);
                attemptStmt.setInt(2, userId);
                
                ResultSet attemptRs = attemptStmt.executeQuery();
                if (attemptRs.next()) {
                    quizTitle = attemptRs.getString("title");
                    score = attemptRs.getInt("score");
                    timeTaken = attemptRs.getLong("time_taken");
                    status = attemptRs.getString("status");
                    submittedAt = attemptRs.getTimestamp("submitted_at");
                    passingScore = attemptRs.getInt("passing_score");
                } else {
                    response.sendRedirect("index.jsp");
                    return;
                }
                
                // Get total possible points
                String totalSql = "SELECT COALESCE(SUM(q.points), 0) as total_points " +
                                "FROM answers a JOIN questions q ON a.question_id = q.id " +
                                "WHERE a.attempt_id = ?";
                PreparedStatement totalStmt = conn.prepareStatement(totalSql);
                totalStmt.setInt(1, attemptId);
                
                ResultSet totalRs = totalStmt.executeQuery();
                if (totalRs.next()) {
                    totalPossiblePoints = totalRs.getInt("total_points");
                }
                
                attemptRs.close();
                attemptStmt.close();
                totalRs.close();
                totalStmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading results</div>");
            }
            
            // Calculate percentage
            double percentage = totalPossiblePoints > 0 ? (double) score / totalPossiblePoints * 100 : 0;
            boolean passed = percentage >= passingScore;
            
            // Format time taken
            long minutes = timeTaken / 60;
            long seconds = timeTaken % 60;
        %>
        
        <div class="max-w-4xl mx-auto">
            <!-- Results Header -->
            <div class="bg-white rounded-lg shadow-md p-6 mb-6">
                <div class="text-center">
                    <h1 class="text-3xl font-bold text-gray-900 mb-2">Quiz Results</h1>
                    <h2 class="text-xl text-gray-600 mb-4"><%= quizTitle %></h2>
                    
                    <div class="flex justify-center mb-6">
                        <div class="text-center">
                            <div class="text-6xl font-bold <%= passed ? "text-green-600" : "text-red-600" %> mb-2">
                                <%= String.format("%.1f", percentage) %>%
                            </div>
                            <div class="text-lg text-gray-600">
                                <%= score %> out of <%= totalPossiblePoints %> points
                            </div>
                        </div>
                    </div>
                    
                    <div class="inline-flex items-center px-4 py-2 rounded-full text-sm font-medium <%= passed ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800" %>">
                        <% if (passed) { %>
                            <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm3.707-9.293a1 1 0 00-1.414-1.414L9 10.586 7.707 9.293a1 1 0 00-1.414 1.414l2 2a1 1 0 001.414 0l4-4z" clip-rule="evenodd"></path>
                            </svg>
                            PASSED
                        <% } else { %>
                            <svg class="w-4 h-4 mr-2" fill="currentColor" viewBox="0 0 20 20">
                                <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"></path>
                            </svg>
                            FAILED
                        <% } %>
                    </div>
                </div>
                
                <div class="grid grid-cols-1 md:grid-cols-3 gap-4 mt-6 pt-6 border-t border-gray-200">
                    <div class="text-center">
                        <div class="text-2xl font-bold text-blue-600"><%= String.format("%d:%02d", minutes, seconds) %></div>
                        <div class="text-sm text-gray-600">Time Taken</div>
                    </div>
                    <div class="text-center">
                        <div class="text-2xl font-bold text-purple-600"><%= passingScore %>%</div>
                        <div class="text-sm text-gray-600">Passing Score</div>
                    </div>
                    <div class="text-center">
                        <div class="text-2xl font-bold text-gray-600"><%= status.toUpperCase() %></div>
                        <div class="text-sm text-gray-600">Status</div>
                    </div>
                </div>
            </div>
            
            <!-- Answer Review -->
            <div class="bg-white rounded-lg shadow-md p-6">
                <h3 class="text-xl font-bold text-gray-900 mb-6">Answer Review</h3>
                
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                        Connection conn = DriverManager.getConnection(url, "root", "new_password");
                        
                        String reviewSql = "SELECT a.user_answer, a.is_correct, a.points_earned, " +
                                         "q.question_text, q.question_type, q.options, q.correct_answer, q.points " +
                                         "FROM answers a JOIN questions q ON a.question_id = q.id " +
                                         "WHERE a.attempt_id = ? ORDER BY q.id";
                        PreparedStatement reviewStmt = conn.prepareStatement(reviewSql);
                        reviewStmt.setInt(1, attemptId);
                        
                        ResultSet reviewRs = reviewStmt.executeQuery();
                        int questionNumber = 1;
                        
                        while (reviewRs.next()) {
                            String questionText = reviewRs.getString("question_text");
                            String questionType = reviewRs.getString("question_type");
                            String optionsJson = reviewRs.getString("options");
                            String correctAnswer = reviewRs.getString("correct_answer");
                            String userAnswer = reviewRs.getString("user_answer");
                            boolean isCorrect = reviewRs.getBoolean("is_correct");
                            int pointsEarned = reviewRs.getInt("points_earned");
                            int maxPoints = reviewRs.getInt("points");
                            
                            // Parse options manually
                            String[] options = parseJsonArray(optionsJson);
                %>
                    <div class="border border-gray-200 rounded-lg p-4 mb-4">
                        <div class="flex justify-between items-start mb-3">
                            <h4 class="font-semibold text-gray-900">Question <%= questionNumber++ %></h4>
                            <div class="flex items-center space-x-2">
                                <span class="text-sm text-gray-600"><%= pointsEarned %>/<%= maxPoints %> points</span>
                                <% if (isCorrect) { %>
                                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-green-100 text-green-800">
                                        <svg class="w-3 h-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
                                            <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
                                        </svg>
                                        Correct
                                    </span>
                                <% } else { %>
                                    <span class="inline-flex items-center px-2 py-1 rounded-full text-xs font-medium bg-red-100 text-red-800">
                                        <svg class="w-3 h-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
                                            <path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd"></path>
                                        </svg>
                                        Incorrect
                                    </span>
                                <% } %>
                            </div>
                        </div>
                        
                        <p class="text-gray-700 mb-4"><%= questionText %></p>
                        
                        <% if ("multiple_choice".equals(questionType)) { %>
                            <div class="space-y-2">
                                <%
                                    String[] labels = {"A", "B", "C", "D"};
                                    for (int i = 0; i < options.length && i < 4; i++) {
                                        String option = options[i];
                                        String optionValue = labels[i].toLowerCase();
                                        boolean isUserChoice = optionValue.equals(userAnswer);
                                        boolean isCorrectChoice = optionValue.equals(correctAnswer);
                                %>
                                    <div class="flex items-center p-2 rounded <%= isCorrectChoice ? "bg-green-50 border border-green-200" : (isUserChoice ? "bg-red-50 border border-red-200" : "bg-gray-50") %>">
                                        <span class="font-medium text-gray-700 mr-3"><%= labels[i] %>.</span>
                                        <span class="flex-1"><%= option %></span>
                                        <div class="flex items-center space-x-2">
                                            <% if (isUserChoice) { %>
                                                <span class="text-xs px-2 py-1 rounded bg-blue-100 text-blue-800">Your Answer</span>
                                            <% } %>
                                            <% if (isCorrectChoice) { %>
                                                <span class="text-xs px-2 py-1 rounded bg-green-100 text-green-800">Correct</span>
                                            <% } %>
                                        </div>
                                    </div>
                                <%
                                    }
                                %>
                            </div>
                        <% } else if ("true_false".equals(questionType)) { %>
                            <div class="space-y-2">
                                <%
                                    String[] tfOptions = {"True", "False"};
                                    String[] tfValues = {"true", "false"};
                                    for (int i = 0; i < 2; i++) {
                                        boolean isUserChoice = tfValues[i].equals(userAnswer);
                                        boolean isCorrectChoice = tfValues[i].equals(correctAnswer);
                                %>
                                    <div class="flex items-center p-2 rounded <%= isCorrectChoice ? "bg-green-50 border border-green-200" : (isUserChoice ? "bg-red-50 border border-red-200" : "bg-gray-50") %>">
                                        <span class="flex-1"><%= tfOptions[i] %></span>
                                        <div class="flex items-center space-x-2">
                                            <% if (isUserChoice) { %>
                                                <span class="text-xs px-2 py-1 rounded bg-blue-100 text-blue-800">Your Answer</span>
                                            <% } %>
                                            <% if (isCorrectChoice) { %>
                                                <span class="text-xs px-2 py-1 rounded bg-green-100 text-green-800">Correct</span>
                                            <% } %>
                                        </div>
                                    </div>
                                <%
                                    }
                                %>
                            </div>
                        <% } %>
                    </div>
                <%
                        }
                        
                        reviewRs.close();
                        reviewStmt.close();
                        conn.close();
                    } catch (Exception e) {
                        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded'>Error loading answer review</div>");
                    }
                %>
            </div>
            
            <!-- Actions -->
            <div class="flex justify-center mt-6 space-x-4">
                <a href="index.jsp" 
                   class="px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 transition duration-200">
                    Back to Dashboard
                </a>
                <a href="my-attempts.jsp" 
                   class="px-6 py-2 bg-gray-600 text-white rounded-md hover:bg-gray-700 transition duration-200">
                    View All Attempts
                </a>
            </div>
        </div>
    </div>
    <%!
        // Helper method to parse JSON array manually
        private String[] parseJsonArray(String jsonStr) {
            if (jsonStr == null || jsonStr.trim().isEmpty()) {
                return new String[0];
            }
            
            // Remove brackets and split by comma
            jsonStr = jsonStr.trim();
            if (jsonStr.startsWith("[") && jsonStr.endsWith("]")) {
                jsonStr = jsonStr.substring(1, jsonStr.length() - 1);
            }
            
            if (jsonStr.trim().isEmpty()) {
                return new String[0];
            }
            
            // Split by comma and clean up quotes
            String[] parts = jsonStr.split(",");
            String[] result = new String[parts.length];
            
            for (int i = 0; i < parts.length; i++) {
                String part = parts[i].trim();
                if (part.startsWith("\"") && part.endsWith("\"")) {
                    part = part.substring(1, part.length() - 1);
                }
                result[i] = part;
            }
            
            return result;
        }
    %>
</body>
</html>