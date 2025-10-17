<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <%@ include file="header.jsp" %>
    
    <div class="container mx-auto px-4 py-8">
        <% 
            String successMsg = request.getParameter("success");
            String errorMsg = request.getParameter("error");
            
            if (successMsg != null) { 
        %>
            <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded mb-4">
                <%= successMsg %>
            </div>
        <% } %>
        
        <% if (errorMsg != null) { %>
            <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4">
                <%= errorMsg %>
            </div>
        <% } %>

        <% if ("teacher".equalsIgnoreCase(userRole)) { %>
            <!-- Teacher Dashboard -->
            <div class="flex justify-between items-center mb-6">
                <h1 class="text-3xl font-bold text-gray-900">My Quizzes</h1>
                <a href="quiz-form.jsp" 
                   class="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 transition duration-200">
                    Create New Quiz
                </a>
            </div>

            <div class="grid gap-6">
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                        Connection conn = DriverManager.getConnection(url, "root", "new_password");
                        
                        String sql = "SELECT id, title, description, time_limit, passing_score, is_active, created_at FROM quizzes WHERE creator_id = ? ORDER BY created_at DESC";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        stmt.setInt(1, (Integer) session.getAttribute("user_id"));
                        
                        ResultSet rs = stmt.executeQuery();
                        boolean hasQuizzes = false;
                        
                        while (rs.next()) {
                            hasQuizzes = true;
                %>
                    <div class="bg-white rounded-lg shadow-md p-6">
                        <div class="flex justify-between items-start mb-4">
                            <div class="flex-1">
                                <h3 class="text-xl font-semibold text-gray-900 mb-2"><%= rs.getString("title") %></h3>
                                <% if (rs.getString("description") != null && !rs.getString("description").trim().isEmpty()) { %>
                                    <p class="text-gray-600 mb-3"><%= rs.getString("description") %></p>
                                <% } %>
                                <div class="flex flex-wrap gap-4 text-sm text-gray-500">
                                    <span>Time: <%= rs.getInt("time_limit") %> minutes</span>
                                    <span>Passing: <%= rs.getInt("passing_score") %>%</span>
                                    <span>Created: <%= rs.getTimestamp("created_at") %></span>
                                </div>
                            </div>
                            
                            <div class="flex items-center space-x-2 ml-4">
                                <span class="px-2 py-1 text-xs rounded-full <%= rs.getBoolean("is_active") ? "bg-green-100 text-green-800" : "bg-red-100 text-red-800" %>">
                                    <%= rs.getBoolean("is_active") ? "Active" : "Inactive" %>
                                </span>
                            </div>
                        </div>
                        
                        <div class="flex flex-wrap gap-2">
                            <a href="quiz-form.jsp?id=<%= rs.getInt("id") %>" 
                               class="bg-blue-600 text-white px-3 py-1 rounded text-sm hover:bg-blue-700 transition duration-200">
                                Edit
                            </a>
                            
                            <a href="question-form.jsp?quiz_id=<%= rs.getInt("id") %>" 
                               class="bg-green-600 text-white px-3 py-1 rounded text-sm hover:bg-green-700 transition duration-200">
                                Add Questions
                            </a>
                            
                            <form action="quiz" method="post" class="inline">
                                <input type="hidden" name="action" value="toggle">
                                <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                <button type="submit" 
                                        class="<%= rs.getBoolean("is_active") ? "bg-yellow-600 hover:bg-yellow-700" : "bg-green-600 hover:bg-green-700" %> text-white px-3 py-1 rounded text-sm transition duration-200">
                                    <%= rs.getBoolean("is_active") ? "Deactivate" : "Activate" %>
                                </button>
                            </form>
                            
                            <a href="quiz-results.jsp?quiz_id=<%= rs.getInt("id") %>" 
                               class="bg-purple-600 text-white px-3 py-1 rounded text-sm hover:bg-purple-700 transition duration-200">
                                View Results
                            </a>
                            
                            <form action="quiz" method="post" class="inline" 
                                  onsubmit="return confirm('Are you sure you want to delete this quiz? This action cannot be undone.')">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="<%= rs.getInt("id") %>">
                                <button type="submit" 
                                        class="bg-red-600 text-white px-3 py-1 rounded text-sm hover:bg-red-700 transition duration-200">
                                    Delete
                                </button>
                            </form>
                        </div>
                    </div>
                <%
                        }
                        
                        if (!hasQuizzes) {
                %>
                    <div class="bg-white rounded-lg shadow-md p-8 text-center">
                        <h3 class="text-xl font-semibold text-gray-900 mb-4">No Quizzes Yet</h3>
                        <p class="text-gray-600 mb-6">You haven't created any quizzes yet. Get started by creating your first quiz!</p>
                        <a href="quiz-form.jsp" 
                           class="bg-blue-600 text-white px-6 py-2 rounded-md hover:bg-blue-700 transition duration-200">
                            Create Your First Quiz
                        </a>
                    </div>
                <%
                        }
                        
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded'>Error loading quizzes: " + e.getMessage() + "</div>");
                    }
                %>
            </div>

        <% } else if ("student".equals(userRole)) { %>
            <!-- Student Dashboard -->
            <h1 class="text-3xl font-bold text-gray-900 mb-6">Available Quizzes</h1>

            <div class="grid gap-6">
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                        Connection conn = DriverManager.getConnection(url, "root", "new_password");
                        
                        String sql = "SELECT q.id, q.title, q.description, q.time_limit, q.passing_score, u.name as creator_name " +
                                   "FROM quizzes q JOIN users u ON q.creator_id = u.id WHERE q.is_active = true ORDER BY q.created_at DESC";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        
                        ResultSet rs = stmt.executeQuery();
                        boolean hasQuizzes = false;
                        
                        while (rs.next()) {
                            hasQuizzes = true;
                %>
                    <div class="bg-white rounded-lg shadow-md p-6">
                        <div class="flex justify-between items-start mb-4">
                            <div class="flex-1">
                                <h3 class="text-xl font-semibold text-gray-900 mb-2"><%= rs.getString("title") %></h3>
                                <% if (rs.getString("description") != null && !rs.getString("description").trim().isEmpty()) { %>
                                    <p class="text-gray-600 mb-3"><%= rs.getString("description") %></p>
                                <% } %>
                                <div class="flex flex-wrap gap-4 text-sm text-gray-500">
                                    <span>Time: <%= rs.getInt("time_limit") %> minutes</span>
                                    <span>Passing: <%= rs.getInt("passing_score") %>%</span>
                                    <span>By: <%= rs.getString("creator_name") %></span>
                                </div>
                            </div>
                        </div>
                        
                        <div class="flex gap-2">
                            <a href="quiz-detail.jsp?id=<%= rs.getInt("id") %>" 
                               class="bg-blue-600 text-white px-4 py-2 rounded-md hover:bg-blue-700 transition duration-200">
                                Take Quiz
                            </a>
                        </div>
                    </div>
                <%
                        }
                        
                        if (!hasQuizzes) {
                %>
                    <div class="bg-white rounded-lg shadow-md p-8 text-center">
                        <h3 class="text-xl font-semibold text-gray-900 mb-4">No Active Quizzes</h3>
                        <p class="text-gray-600">There are no active quizzes available at the moment. Please check back later!</p>
                    </div>
                <%
                        }
                        
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded'>Error loading quizzes: " + e.getMessage() + "</div>");
                    }
                %>
            </div>
        <% } %>
    </div>
</body>
</html>