<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ page import="java.sql.*" %>
        <!DOCTYPE html>
        <html lang="en">

        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>
                <%= request.getParameter("id") !=null ? "Edit Quiz" : "Create Quiz" %> - Quiz Application
            </title>
            <script src="https://cdn.tailwindcss.com"></script>
        </head>

        <body class="bg-gray-100 min-h-screen">
            <%@ include file="header.jsp" %>

                <div class="container mx-auto px-4 py-8">
                    <div class="max-w-2xl mx-auto bg-white rounded-lg shadow-md p-6">
                        <h1 class="text-2xl font-bold text-gray-900 mb-6">
                            <%= request.getParameter("id") !=null ? "Edit Quiz" : "Create New Quiz" %>
                        </h1>

                        <% if (request.getAttribute("error") !=null) { %>
                            <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4">
                                <%= request.getAttribute("error") %>
                            </div>
                            <% } %>

                                <% // Get quiz data for editing String quizId=request.getParameter("id"); String
                                    title="" ; String description="" ; int timeLimit=30; int passingScore=60; if (quizId
                                    !=null) { try { Class.forName("com.mysql.cj.jdbc.Driver"); String
                                    url="jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
                                    ; Connection conn=DriverManager.getConnection(url, "root" , "new_password" ); String
                                    sql="SELECT title, description, time_limit, passing_score FROM quizzes WHERE id = ? AND creator_id = ?"
                                    ; PreparedStatement stmt=conn.prepareStatement(sql); stmt.setInt(1,
                                    Integer.parseInt(quizId)); stmt.setInt(2, (Integer)
                                    session.getAttribute("user_id")); ResultSet rs=stmt.executeQuery(); if (rs.next()) {
                                    title=rs.getString("title"); description=rs.getString("description");
                                    timeLimit=rs.getInt("time_limit"); passingScore=rs.getInt("passing_score"); }
                                    rs.close(); stmt.close(); conn.close(); } catch (Exception e) { out.println("<div
                                    class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error
                                    loading quiz data
                    </div>");
                    }
                    }
                    %>

                    <form action="quiz" method="post" class="space-y-6" id="quizForm">
                        <input type="hidden" name="action" value="<%= quizId != null ? " update" : "create" %>">
                        <% if (quizId !=null) { %>
                            <input type="hidden" name="id" value="<%= quizId %>">
                            <% } %>

                                <div>
                                    <label for="title" class="block text-sm font-medium text-gray-700 mb-2">Quiz Title
                                        *</label>
                                    <input type="text" id="title" name="title" required value="<%= title %>"
                                        class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                        placeholder="Enter quiz title">
                                </div>

                                <div>
                                    <label for="description"
                                        class="block text-sm font-medium text-gray-700 mb-2">Description</label>
                                    <textarea id="description" name="description" rows="4"
                                        class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                        placeholder="Enter quiz description (optional)"><%= description %></textarea>
                                </div>

                                <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                                    <div>
                                        <label for="time_limit"
                                            class="block text-sm font-medium text-gray-700 mb-2">Time Limit
                                            (minutes)</label>
                                        <input type="number" id="time_limit" name="time_limit" min="1" max="180"
                                            value="<%= timeLimit %>"
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                            placeholder="30">
                                    </div>

                                    <div>
                                        <label for="passing_score"
                                            class="block text-sm font-medium text-gray-700 mb-2">Passing Score
                                            (%)</label>
                                        <input type="number" id="passing_score" name="passing_score" min="0" max="100"
                                            value="<%= passingScore %>"
                                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                            placeholder="60">
                                    </div>
                                </div>

                                <div class="flex justify-between items-center pt-4">
                                    <a href="index.jsp"
                                        class="px-4 py-2 text-gray-600 bg-gray-200 rounded-md hover:bg-gray-300 transition duration-200">
                                        Cancel
                                    </a>

                                    <button type="submit"
                                        class="px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 transition duration-200">
                                        <%= quizId !=null ? "Update Quiz" : "Create Quiz" %>
                                    </button>
                                </div>
                    </form>
                </div>
                </div>

                <script>
                    // Client-side validation
                    document.getElementById('quizForm').addEventListener('submit', function (e) {
                        const title = document.getElementById('title').value.trim();
                        const timeLimit = document.getElementById('time_limit').value;
                        const passingScore = document.getElementById('passing_score').value;

                        if (!title) {
                            e.preventDefault();
                            alert('Quiz title is required.');
                            return false;
                        }

                        if (timeLimit && (timeLimit < 1 || timeLimit > 180)) {
                            e.preventDefault();
                            alert('Time limit must be between 1 and 180 minutes.');
                            return false;
                        }

                        if (passingScore && (passingScore < 0 || passingScore > 100)) {
                            e.preventDefault();
                            alert('Passing score must be between 0 and 100.');
                            return false;
                        }
                    });
                </script>
        </body>

        </html>