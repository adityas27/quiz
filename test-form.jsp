<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Test Form</title>
</head>
<body>
    <h2>Test Quiz Creation</h2>
    
    <form action="test" method="post">
        <input type="hidden" name="action" value="create">
        <input type="text" name="title" value="Test Quiz" placeholder="Quiz Title">
        <br><br>
        <button type="submit">Test Submit</button>
    </form>
    
    <br>
    <a href="session-debug.jsp">Check Session</a>
</body>
</html>