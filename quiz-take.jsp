<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Take Quiz - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
<%
    if (session == null || session.getAttribute("user_id") == null || !"student".equalsIgnoreCase((String) session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }
    
    String attemptIdStr = request.getParameter("attempt_id");
    String quizIdStr = request.getParameter("id");
    
    if (quizIdStr != null && attemptIdStr == null) {
%>
    <form action="attempt" method="post" id="startForm">
        <input type="hidden" name="action" value="start">
        <input type="hidden" name="quiz_id" value="<%= quizIdStr %>">
    </form>
    <script>document.getElementById('startForm').submit();</script>
<%
        return;
    }
    
    if (attemptIdStr == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    int attemptId = Integer.parseInt(attemptIdStr);
    int userId = (Integer) session.getAttribute("user_id");
    String quizTitle = "";
    int quizId = 0;
    int timeLimit = 0;
    Timestamp startedAt = null;
    String attemptStatus = "";
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "new_password");
        
        PreparedStatement stmt = conn.prepareStatement("SELECT qa.quiz_id, qa.started_at, qa.status, q.title, q.time_limit FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id WHERE qa.id = ? AND qa.user_id = ?");
        stmt.setInt(1, attemptId);
        stmt.setInt(2, userId);
        ResultSet rs = stmt.executeQuery();
        
        if (rs.next()) {
            quizId = rs.getInt("quiz_id");
            quizTitle = rs.getString("title");
            timeLimit = rs.getInt("time_limit");
            startedAt = rs.getTimestamp("started_at");
            attemptStatus = rs.getString("status");
        } else {
            response.sendRedirect("index.jsp?error=Invalid attempt");
            return;
        }
        
        if (attemptStatus == null || attemptStatus.trim().isEmpty()) {
            attemptStatus = "in_progress";
        } else if (!"in_progress".equalsIgnoreCase(attemptStatus.trim())) {
            response.sendRedirect("results.jsp?attempt_id=" + attemptId);
            return;
        }
        
        rs.close();
        stmt.close();
        conn.close();
    } catch (Exception e) {
        out.println("<div class='alert alert-danger'>Error: " + e.getMessage() + "</div>");
    }
    
    // Fix timezone issue by using absolute time calculation
    long currentTime = System.currentTimeMillis();
    long startTime = startedAt.getTime();
    long elapsedMillis = Math.abs(currentTime - startTime); // Use absolute value to handle timezone issues
    long elapsedSeconds = elapsedMillis / 1000;
    
    // If elapsed time seems wrong (negative or too large), reset to 0
    if (elapsedSeconds < 0 || elapsedSeconds > (timeLimit * 60 * 2)) {
        elapsedSeconds = 0;
    }
    
    long remainingSeconds = (timeLimit * 60) - elapsedSeconds;
    
    // Ensure remaining time is not negative
    if (remainingSeconds < 0) {
        remainingSeconds = 0;
    }
    
    // Debug output
    System.out.println("timeLimit=" + timeLimit + " minutes");
    
    if (remainingSeconds <= 0) {
%>
    <form action="attempt" method="post" id="timeoutForm">
        <input type="hidden" name="action" value="submit">
        <input type="hidden" name="attempt_id" value="<%= attemptId %>">
    </form>
    <script>document.getElementById('timeoutForm').submit();</script>
<%
        return;
    }
%>

<div class="container mx-auto px-4 py-4">
    <div class="bg-white rounded-lg shadow-md p-4 mb-6">
        <div class="flex justify-between items-center">
            <div>
                <h1 class="text-xl font-bold text-gray-900"><%= quizTitle %></h1>
                <p class="text-sm text-gray-600">Answer all questions and submit before time runs out</p>
                <p class="text-xs text-gray-500">Time limit: <%= timeLimit %> min</p>
            </div>
            <div class="text-center">
                <div class="text-2xl font-bold text-red-600" id="timer">
                    <span id="minutes">00</span>:<span id="seconds">00</span>
                </div>
                <p class="text-sm text-gray-600">Time Remaining</p>
            </div>
        </div>
    </div>

    <div class="bg-white rounded-lg shadow-md p-6">
        <form id="quizForm">
            <input type="hidden" name="attempt_id" value="<%= attemptId %>">
<%
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC", "root", "new_password");
        
        PreparedStatement qStmt = conn.prepareStatement("SELECT id, question_text, question_type, options FROM questions WHERE quiz_id = ? ORDER BY id");
        qStmt.setInt(1, quizId);
        ResultSet qRs = qStmt.executeQuery();
        
        PreparedStatement aStmt = conn.prepareStatement("SELECT question_id, user_answer FROM answers WHERE attempt_id = ?");
        aStmt.setInt(1, attemptId);
        ResultSet aRs = aStmt.executeQuery();
        
        Map<Integer, String> existingAnswers = new HashMap<>();
        while (aRs.next()) {
            existingAnswers.put(aRs.getInt("question_id"), aRs.getString("user_answer"));
        }
        
        int questionNumber = 1;
        while (qRs.next()) {
            int questionId = qRs.getInt("id");
            String questionText = qRs.getString("question_text");
            String questionType = qRs.getString("question_type");
            String optionsJson = qRs.getString("options");
            String existingAnswer = existingAnswers.get(questionId);
%>
            <div class="mb-8 p-4 border border-gray-200 rounded-lg">
                <h3 class="text-lg font-semibold text-gray-900 mb-4">
                    Question <%= questionNumber++ %>: <%= questionText %>
                </h3>
                <div class="space-y-2">
<%
            if ("MULTIPLE_CHOICE".equals(questionType)) {
                String cleanJson = optionsJson.replace("[", "").replace("]", "").replace("\"", "");
                String[] options = cleanJson.split(",");
                String[] labels = {"a", "b", "c", "d"};
                for (int i = 0; i < options.length && i < 4; i++) {
                    String label = labels[i];
                    String text = options[i].trim();
                    boolean checked = label.equals(existingAnswer);
%>
                    <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                        <input type="radio" name="question_<%= questionId %>" value="<%= label %>" class="mr-3" <%= checked ? "checked" : "" %> onchange="saveAnswer(<%= questionId %>, this.value)">
                        <span class="font-medium text-gray-700 mr-2"><%= label.toUpperCase() %>.</span>
                        <span class="text-gray-900"><%= text %></span>
                    </label>
<%
                }
            } else if ("TRUE_FALSE".equals(questionType)) {
%>
                    <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                        <input type="radio" name="question_<%= questionId %>" value="true" class="mr-3" <%= "true".equals(existingAnswer) ? "checked" : "" %> onchange="saveAnswer(<%= questionId %>, this.value)">
                        <span class="text-gray-900">True</span>
                    </label>
                    <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                        <input type="radio" name="question_<%= questionId %>" value="false" class="mr-3" <%= "false".equals(existingAnswer) ? "checked" : "" %> onchange="saveAnswer(<%= questionId %>, this.value)">
                        <span class="text-gray-900">False</span>
                    </label>
<%
            }
%>
                </div>
            </div>
<%
        }
        qRs.close();
        qStmt.close();
        aRs.close();
        aStmt.close();
        conn.close();
    } catch (Exception e) {
        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error: " + e.getMessage() + "</div>");
    }
%>
        </form>
        <div class="mt-8 pt-6 border-t border-gray-200 text-center">
            <button onclick="submitQuiz()" class="px-8 py-3 bg-green-600 text-white rounded-md hover:bg-green-700 transition duration-200 font-medium">Submit Quiz</button>
            <p class="text-sm text-gray-600 mt-2">Make sure you have answered all questions before submitting</p>
        </div>
    </div>
</div>

<script>
const ATTEMPT_ID = <%= attemptId %>;
let remainingSeconds = <%= remainingSeconds %>;

function updateTimer() {
    const minutes = Math.floor(remainingSeconds / 60);
    const seconds = remainingSeconds % 60;
    document.getElementById('minutes').textContent = minutes.toString().padStart(2, '0');
    document.getElementById('seconds').textContent = seconds.toString().padStart(2, '0');
    const timerElement = document.getElementById('timer');
    if (remainingSeconds <= 300) timerElement.className = 'text-2xl font-bold text-red-600';
    else if (remainingSeconds <= 600) timerElement.className = 'text-2xl font-bold text-yellow-600';
    if (remainingSeconds <= 0) { autoSubmitQuiz(); return; }
    remainingSeconds--;
}

setInterval(updateTimer, 1000);
updateTimer();

function saveAnswer(questionId, answer) {
    fetch('attempt', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'action=answer&attempt_id=' + ATTEMPT_ID + '&question_id=' + questionId + '&user_answer=' + encodeURIComponent(answer)
    }).then(response => response.text()).then(data => {
        if (data !== 'success') console.error('Failed to save answer');
    }).catch(error => console.error('Error:', error));
}

function submitQuiz() {
    if (confirm('Are you sure you want to submit your quiz? You cannot change your answers after submission.')) {
        const form = document.createElement('form');
        form.method = 'POST';
        form.action = 'attempt';
        const actionInput = document.createElement('input');
        actionInput.type = 'hidden';
        actionInput.name = 'action';
        actionInput.value = 'submit';
        form.appendChild(actionInput);
        const attemptInput = document.createElement('input');
        attemptInput.type = 'hidden';
        attemptInput.name = 'attempt_id';
        attemptInput.value = ATTEMPT_ID;
        form.appendChild(attemptInput);
        document.body.appendChild(form);
        form.submit();
    }
}

function autoSubmitQuiz() {
    alert('Time is up! Your quiz will be submitted automatically.');
    const form = document.createElement('form');
    form.method = 'POST';
    form.action = 'attempt';
    const actionInput = document.createElement('input');
    actionInput.type = 'hidden';
    actionInput.name = 'action';
    actionInput.value = 'submit';
    form.appendChild(actionInput);
    const attemptInput = document.createElement('input');
    attemptInput.type = 'hidden';
    attemptInput.name = 'attempt_id';
    attemptInput.value = ATTEMPT_ID;
    form.appendChild(attemptInput);
    document.body.appendChild(form);
    form.submit();
}

window.addEventListener('beforeunload', function(e) {
    e.preventDefault();
    e.returnValue = 'Your progress will be saved but the timer will continue running.';
});
</script>
</body>
</html>