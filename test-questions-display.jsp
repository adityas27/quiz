<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Test Questions Display</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 p-8">
    <h1 class="text-2xl font-bold mb-4">Test Questions Display</h1>
    
    <%
        // Set test values
        int attemptId = 1; // Change this to your actual attempt ID
        int quizId = 1;    // Change this to your actual quiz ID
    %>
    
    <div class="bg-white rounded-lg shadow-md p-6">
        <%@ include file="quiz-questions-display.jsp" %>
    </div>
    
    <script>
        function saveAnswer(questionId, answer) {
            console.log('Question ' + questionId + ': ' + answer);
            alert('Selected: ' + answer);
        }
    </script>
</body>
</html>