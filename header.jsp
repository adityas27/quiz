<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    // Check if user is logged in
    if (session == null || session.getAttribute("user_id") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String userName = (String) session.getAttribute("name");
    String userRole = (String) session.getAttribute("role");
%>

<nav class="bg-blue-600 text-white shadow-lg">
    <div class="container mx-auto px-4">
        <div class="flex justify-between items-center py-4">
            <div class="flex items-center space-x-4">
                <a href="index.jsp" class="text-xl font-bold">Quiz Application</a>
                
                <% if ("teacher".equalsIgnoreCase(userRole)) { %>
                    <div class="hidden md:flex space-x-4">
                        <a href="index.jsp" class="hover:text-blue-200 transition duration-200">My Quizzes</a>
                        <a href="quiz-form.jsp" class="hover:text-blue-200 transition duration-200">Create Quiz</a>
                    </div>
                <% } else if ("student".equals(userRole)) { %>
                    <div class="hidden md:flex space-x-4">
                        <a href="index.jsp" class="hover:text-blue-200 transition duration-200">Available Quizzes</a>
                        <a href="my-attempts.jsp" class="hover:text-blue-200 transition duration-200">My Attempts</a>
                    </div>
                <% } %>
            </div>
            
            <div class="flex items-center space-x-4">
                <span class="text-sm">
                    Welcome, <%= userName %> 
                    <span class="text-blue-200">(<%= userRole %>)</span>
                </span>
                
                <form action="auth" method="post" class="inline">
                    <input type="hidden" name="action" value="logout">
                    <button type="submit" 
                            class="bg-blue-700 hover:bg-blue-800 px-3 py-1 rounded text-sm transition duration-200">
                        Logout
                    </button>
                </form>
            </div>
        </div>
        
        <!-- Mobile menu -->
        <div class="md:hidden pb-4">
            <% if ("teacher".equalsIgnoreCase(userRole)) { %>
                <div class="flex flex-col space-y-2">
                    <a href="index.jsp" class="hover:text-blue-200 transition duration-200">My Quizzes</a>
                    <a href="quiz-form.jsp" class="hover:text-blue-200 transition duration-200">Create Quiz</a>
                </div>
            <% } else if ("student".equals(userRole)) { %>
                <div class="flex flex-col space-y-2">
                    <a href="index.jsp" class="hover:text-blue-200 transition duration-200">Available Quizzes</a>
                    <a href="my-attempts.jsp" class="hover:text-blue-200 transition duration-200">My Attempts</a>
                </div>
            <% } %>
        </div>
    </div>
</nav>