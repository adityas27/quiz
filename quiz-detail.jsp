<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quiz Details - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <%@ include file="header.jsp" %>
    
    <div class="container mx-auto px-4 py-8">
        <div class="max-w-2xl mx-auto bg-white rounded-lg shadow-md p-6">
            <%
                String quizIdStr = request.getParameter("id");
                if (quizIdStr == null) {
                    response.sendRedirect("index.jsp");
                    return;
                }
                
                int quizId = Integer.parseInt(quizIdStr);
                String quizTitle = "";
                String quizDescription = "";
                int timeLimit = 0;
                int passingScore = 0;
                String creatorName = "";
                int questionCount = 0;
                int totalPoints = 0;
                boolean isActive = false;
                
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                    Connection conn = DriverManager.getConnection(url, "root", "new_password");
                    
                    // Get quiz details
                    String quizSql = "SELECT q.title, q.description, q.time_limit, q.passing_score, q.is_active, u.name as creator_name " +
                                   "FROM quizzes q JOIN users u ON q.creator_id = u.id WHERE q.id = ?";
                    PreparedStatement quizStmt = conn.prepareStatement(quizSql);
                    quizStmt.setInt(1, quizId);
                    
                    ResultSet quizRs = quizStmt.executeQuery();
                    if (quizRs.next()) {
                        quizTitle = quizRs.getString("title");
                        quizDescription = quizRs.getString("description");
                        timeLimit = quizRs.getInt("time_limit");
                        passingScore = quizRs.getInt("passing_score");
                        creatorName = quizRs.getString("creator_name");
                        isActive = quizRs.getBoolean("is_active");
                    } else {
                        response.sendRedirect("index.jsp");
                        return;
                    }
                    
                    // Get question count and total points
                    String questionSql = "SELECT COUNT(*) as question_count, COALESCE(SUM(points), 0) as total_points FROM questions WHERE quiz_id = ?";
                    PreparedStatement questionStmt = conn.prepareStatement(questionSql);
                    questionStmt.setInt(1, quizId);
                    
                    ResultSet questionRs = questionStmt.executeQuery();
                    if (questionRs.next()) {
                        questionCount = questionRs.getInt("question_count");
                        totalPoints = questionRs.getInt("total_points");
                    }
                    
                    quizRs.close();
                    quizStmt.close();
                    questionRs.close();
                    questionStmt.close();
                    conn.close();
                } catch (Exception e) {
                    out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading quiz data</div>");
                }
                
                // Check if student role
                boolean isStudent = "student".equalsIgnoreCase(userRole);
            %>
            
            <div class="text-center mb-8">
                <h1 class="text-3xl font-bold text-gray-900 mb-2"><%= quizTitle %></h1>
                <p class="text-gray-600">Created by <%= creatorName %></p>
            </div>

            <% if (!isActive && isStudent) { %>
                <div class="bg-yellow-100 border border-yellow-400 text-yellow-700 px-4 py-3 rounded mb-6">
                    <strong>Notice:</strong> This quiz is currently inactive and cannot be taken.
                </div>
            <% } %>

            <% if (questionCount == 0) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-6">
                    <strong>Notice:</strong> This quiz has no questions yet and cannot be taken.
                </div>
            <% } %>

            <div class="space-y-6">
                <% if (quizDescription != null && !quizDescription.trim().isEmpty()) { %>
                    <div>
                        <h3 class="text-lg font-semibold text-gray-900 mb-2">Description</h3>
                        <p class="text-gray-700"><%= quizDescription %></p>
                    </div>
                <% } %>

                <div class="grid grid-cols-1 md:grid-cols-2 gap-6">
                    <div class="bg-blue-50 rounded-lg p-4">
                        <h4 class="font-semibold text-blue-900 mb-2">Quiz Information</h4>
                        <div class="space-y-2 text-sm text-blue-800">
                            <div class="flex justify-between">
                                <span>Questions:</span>
                                <span class="font-medium"><%= questionCount %></span>
                            </div>
                            <div class="flex justify-between">
                                <span>Total Points:</span>
                                <span class="font-medium"><%= totalPoints %></span>
                            </div>
                            <div class="flex justify-between">
                                <span>Time Limit:</span>
                                <span class="font-medium"><%= timeLimit %> minutes</span>
                            </div>
                            <div class="flex justify-between">
                                <span>Passing Score:</span>
                                <span class="font-medium"><%= passingScore %>%</span>
                            </div>
                        </div>
                    </div>

                    <div class="bg-green-50 rounded-lg p-4">
                        <h4 class="font-semibold text-green-900 mb-2">Instructions</h4>
                        <ul class="space-y-1 text-sm text-green-800">
                            <li>• Read each question carefully</li>
                            <li>• You have <%= timeLimit %> minutes to complete</li>
                            <li>• You need <%= passingScore %>% to pass</li>
                            <li>• Your answers are saved automatically</li>
                            <li>• Submit before time runs out</li>
                        </ul>
                    </div>
                </div>

                <div class="flex justify-between items-center pt-6">
                    <a href="index.jsp" 
                       class="px-4 py-2 text-gray-600 bg-gray-200 rounded-md hover:bg-gray-300 transition duration-200">
                        ← Back to Dashboard
                    </a>
                    
                    <% if (isStudent && isActive && questionCount > 0) { %>
                        <a href="quiz-take.jsp?id=<%= quizId %>" 
                           class="px-6 py-3 bg-green-600 text-white rounded-md hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-green-500 focus:ring-offset-2 transition duration-200 font-medium">
                            Start Quiz
                        </a>
                    <% } else if (!isStudent) { %>
                        <div class="text-gray-500">
                            <span class="text-sm">Teachers cannot take quizzes</span>
                        </div>
                    <% } else { %>
                        <button disabled 
                                class="px-6 py-3 bg-gray-400 text-white rounded-md cursor-not-allowed font-medium">
                            Quiz Not Available
                        </button>
                    <% } %>
                </div>
            </div>
        </div>
    </div>
</body>
</html>