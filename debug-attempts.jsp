<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <title>Debug Attempts</title>
</head>
<body>
    <h2>All Quiz Attempts in Database</h2>
    <table border="1">
        <tr>
            <th>ID</th>
            <th>User ID</th>
            <th>Quiz ID</th>
            <th>Status</th>
            <th>Score</th>
            <th>Started At</th>
            <th>Submitted At</th>
        </tr>
        <%
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                Connection conn = DriverManager.getConnection(url, "root", "new_password");
                
                String sql = "SELECT * FROM quiz_attempts ORDER BY id DESC LIMIT 20";
                PreparedStatement stmt = conn.prepareStatement(sql);
                ResultSet rs = stmt.executeQuery();
                
                while (rs.next()) {
        %>
                    <tr>
                        <td><%= rs.getInt("id") %></td>
                        <td><%= rs.getInt("user_id") %></td>
                        <td><%= rs.getInt("quiz_id") %></td>
                        <td><strong><%= rs.getString("status") %></strong></td>
                        <td><%= rs.getInt("score") %></td>
                        <td><%= rs.getTimestamp("started_at") %></td>
                        <td><%= rs.getTimestamp("submitted_at") %></td>
                    </tr>
        <%
                }
                
                rs.close();
                stmt.close();
                conn.close();
            } catch (Exception e) {
                out.println("<tr><td colspan='7'>Error: " + e.getMessage() + "</td></tr>");
                e.printStackTrace();
            }
        %>
    </table>
    
    <h3>Session Info</h3>
    <p>User ID: <%= session.getAttribute("user_id") %></p>
    <p>Role: <%= session.getAttribute("role") %></p>
    
    <br>
    <a href="index.jsp">Back to Dashboard</a>
</body>
</html>