<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>Debug Questions</title>
    <style>
        table { border-collapse: collapse; width: 100%; }
        th, td { border: 1px solid black; padding: 8px; text-align: left; }
        th { background-color: #f2f2f2; }
        .json { font-family: monospace; background: #f5f5f5; padding: 4px; }
    </style>
</head>
<body>
    <h2>All Questions in Database</h2>
    
    <%
        String quizIdParam = request.getParameter("quiz_id");
        if (quizIdParam != null) {
    %>
        <p><a href="debug-questions.jsp">View all questions</a></p>
    <%
        } else {
    %>
        <p>Showing all questions. <a href="index.jsp">Back to Dashboard</a></p>
    <%
        }
    %>
    
    <table>
        <tr>
            <th>ID</th>
            <th>Quiz ID</th>
            <th>Question Text</th>
            <th>Type</th>
            <th>Options (JSON)</th>
            <th>Correct Answer</th>
            <th>Points</th>
        </tr>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                Connection conn = DriverManager.getConnection(url, "root", "new_password");
                
                String sql;
                PreparedStatement stmt;
                
                if (quizIdParam != null) {
                    sql = "SELECT * FROM questions WHERE quiz_id = ? ORDER BY id";
                    stmt = conn.prepareStatement(sql);
                    stmt.setInt(1, Integer.parseInt(quizIdParam));
                } else {
                    sql = "SELECT * FROM questions ORDER BY quiz_id, id";
                    stmt = conn.prepareStatement(sql);
                }
                
                ResultSet rs = stmt.executeQuery();
                
                while (rs.next()) {
                    String optionsJson = rs.getString("options");
        %>
                    <tr>
                        <td><%= rs.getInt("id") %></td>
                        <td><%= rs.getInt("quiz_id") %></td>
                        <td><%= rs.getString("question_text") %></td>
                        <td><%= rs.getString("question_type") %></td>
                        <td class="json"><%= optionsJson %></td>
                        <td><%= rs.getString("correct_answer") %></td>
                        <td><%= rs.getInt("points") %></td>
                    </tr>
        <%
                }
                
                rs.close();
                stmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<tr><td colspan='7' style='color: red;'>Error: " + e.getMessage() + "</td></tr>");
                e.printStackTrace();
            }
        %>
    </table>
</body>
</html>