<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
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
                <% // Check if user is logged in and is a student if (session==null ||
                    session.getAttribute("user_id")==null || !"student".equalsIgnoreCase((String)
                    session.getAttribute("role"))) { response.sendRedirect("login.jsp"); return; } String
                    attemptIdStr=request.getParameter("attempt_id"); String quizIdStr=request.getParameter("id"); // If
                    quiz ID is provided, start new attempt if (quizIdStr !=null && attemptIdStr==null) { %>
                    <form action="attempt" method="post" id="startForm">
                        <input type="hidden" name="action" value="start">
                        <input type="hidden" name="quiz_id" value="<%= quizIdStr %>">
                    </form>
                    <script>
                        document.getElementById('startForm').submit();
                    </script>
                    <% return; } if (attemptIdStr==null) { response.sendRedirect("index.jsp"); return; } int
                        attemptId=Integer.parseInt(attemptIdStr); int userId=(Integer) session.getAttribute("user_id");
                        // Quiz and attempt data String quizTitle="" ; int quizId=0; int timeLimit=0; Timestamp
                        startedAt=null; String attemptStatus="" ; try { Class.forName("com.mysql.cj.jdbc.Driver");
                        String
                        url="jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
                        ; Connection conn=DriverManager.getConnection(url, "root" , "new_password" ); // Get attempt and
                        quiz details String
                        attemptSql="SELECT qa.quiz_id, qa.started_at, qa.status, q.title, q.time_limit "
                        + "FROM quiz_attempts qa JOIN quizzes q ON qa.quiz_id = q.id "
                        + "WHERE qa.id = ? AND qa.user_id = ?" ; PreparedStatement
                        attemptStmt=conn.prepareStatement(attemptSql); attemptStmt.setInt(1, attemptId);
                        attemptStmt.setInt(2, userId); ResultSet attemptRs=attemptStmt.executeQuery(); if
                        (attemptRs.next()) { quizId=attemptRs.getInt("quiz_id"); quizTitle=attemptRs.getString("title");
                        timeLimit=attemptRs.getInt("time_limit"); startedAt=attemptRs.getTimestamp("started_at");
                        attemptStatus=attemptRs.getString("status"); } else {
                        response.sendRedirect("index.jsp?error=Invalid attempt"); return; } // Check if attempt is
                        already completed System.out.println("DEBUG: Attempt ID: " + attemptId + " ,
                        Status: '" + attemptStatus + "' ,
                        Length: " + (attemptStatus != null ? attemptStatus.length() : " null")); // Handle null status
                        or check case-insensitively if (attemptStatus==null || attemptStatus.trim().isEmpty()) {
                        System.out.println("DEBUG: Status is null or empty, treating as in_progress");
                        attemptStatus="in_progress" ; } else if (!"in_progress".equalsIgnoreCase(attemptStatus.trim()))
                        { System.out.println("DEBUG: Redirecting to results because status is: '" + attemptStatus + "'");
                response.sendRedirect(" results.jsp?attempt_id=" + attemptId);
                return;
            }
            System.out.println(" DEBUG: Continuing with quiz-take, status is in_progress"); attemptRs.close();
                        attemptStmt.close(); conn.close(); } catch (Exception e) { out.println("<div
                        class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading quiz
                        data: " + e.getMessage() + "</div>");
                        }

                        // Calculate remaining time
                        long elapsedSeconds = (System.currentTimeMillis() - startedAt.getTime()) / 1000;
                        long remainingSeconds = (timeLimit * 60) - elapsedSeconds;

                        if (remainingSeconds <= 0) { // Time's up - auto submit %>
                            <form action="attempt" method="post" id="timeoutForm">
                                <input type="hidden" name="action" value="submit">
                                <input type="hidden" name="attempt_id" value="<%= attemptId %>">
                            </form>
                            <script>
                                document.getElementById('timeoutForm').submit();
                            </script>
                            <% return; } %>

                                <div class="container mx-auto px-4 py-4">
                                    <!-- Header with timer -->
                                    <div class="bg-white rounded-lg shadow-md p-4 mb-6">
                                        <div class="flex justify-between items-center">
                                            <div>
                                                <h1 class="text-xl font-bold text-gray-900">
                                                    <%= quizTitle %>
                                                </h1>
                                                <p class="text-sm text-gray-600">Answer all questions and submit before
                                                    time runs out</p>
                                            </div>
                                            <div class="text-center">
                                                <div class="text-2xl font-bold text-red-600" id="timer">
                                                    <span id="minutes">00</span>:<span id="seconds">00</span>
                                                </div>
                                                <p class="text-sm text-gray-600">Time Remaining</p>
                                            </div>
                                        </div>
                                    </div>

                                    <!-- Quiz Questions -->
                                    <div class="bg-white rounded-lg shadow-md p-6">
                                        <form id="quizForm">
                                            <input type="hidden" name="attempt_id" value="<%= attemptId %>">

                                            <% try { Class.forName("com.mysql.cj.jdbc.Driver"); String
                                                url="jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC"
                                                ; Connection conn=DriverManager.getConnection(url, "root"
                                                , "new_password" ); // Get questions for this quiz String
                                                questionSql="SELECT id, question_text, question_type, options FROM questions WHERE quiz_id = ? ORDER BY id"
                                                ; PreparedStatement questionStmt=conn.prepareStatement(questionSql);
                                                questionStmt.setInt(1, quizId); ResultSet
                                                questionRs=questionStmt.executeQuery(); // Get existing answers String
                                                answerSql="SELECT question_id, user_answer FROM answers WHERE attempt_id = ?"
                                                ; PreparedStatement answerStmt=conn.prepareStatement(answerSql);
                                                answerStmt.setInt(1, attemptId); ResultSet
                                                answerRs=answerStmt.executeQuery(); // Store existing answers in a map
                                                Map<Integer, String> existingAnswers = new HashMap<>();
                                                    while (answerRs.next()) {
                                                    existingAnswers.put(answerRs.getInt("question_id"),
                                                    answerRs.getString("user_answer"));
                                                    }

                                                    int questionNumber = 1;

                                                    while (questionRs.next()) {
                                                    int questionId = questionRs.getInt("id");
                                                    String questionText = questionRs.getString("question_text");
                                                    String questionType = questionRs.getString("question_type");
                                                    String optionsJson = questionRs.getString("options");
                                                    String existingAnswer = existingAnswers.get(questionId);

                                                    // Parse options JSON manually
                                                    String[] options = parseJsonArray(optionsJson);

                                                    // Debug output
                                                    System.out.println("DEBUG Question " + questionId + ": Type=" +
                                                    questionType + ", OptionsJSON=" + optionsJson + ", ParsedCount=" +
                                                    options.length);
                                                    for (int debugIdx = 0; debugIdx < options.length; debugIdx++) {
                                                        System.out.println(" Option " + debugIdx + "
                                                        : '" + options[debugIdx] + "'");
                            }
                %>
                    <div class=" mb-8 p-4 border border-gray-200 rounded-lg">
                                                        <h3 class="text-lg font-semibold text-gray-900 mb-4">
                                                            Question <%= questionNumber++ %>: <%= questionText %>
                                                        </h3>
                                                        <!-- DEBUG: Options count: <%= options.length %>, JSON: <%= optionsJson %> -->

                                                        <div class="space-y-2">
                                                            <% if ("multiple_choice".equals(questionType)) { %>
                                                                <% String[] optionLabels={"a", "b" , "c" , "d" }; for
                                                                    (int i=0; i < options.length && i < 4; i++) { String
                                                                    optionValue=optionLabels[i]; String
                                                                    optionText=options[i]; boolean
                                                                    isSelected=optionValue.equals(existingAnswer); %>
                                                                    <label
                                                                        class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                                                                        <input type="radio"
                                                                            name="question_<%= questionId %>"
                                                                            value="<%= optionValue %>" class="mr-3"
                                                                            <%=isSelected ? "checked" : "" %>
                                                                        onchange="saveAnswer(<%= questionId %>,
                                                                            this.value)">
                                                                            <span
                                                                                class="font-medium text-gray-700 mr-2">
                                                                                <%= optionValue.toUpperCase() %>.
                                                                            </span>
                                                                            <span class="text-gray-900">
                                                                                <%= optionText %>
                                                                            </span>
                                                                    </label>
                                                                    <% } %>
                                                                        <% } else if ("true_false".equals(questionType))
                                                                            { %>
                                                                            <label
                                                                                class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                                                                                <input type="radio"
                                                                                    name="question_<%= questionId %>"
                                                                                    value="true" class="mr-3" <%="true"
                                                                                    .equals(existingAnswer) ? "checked"
                                                                                    : "" %>
                                                                                onchange="saveAnswer(<%= questionId %>,
                                                                                    this.value)">
                                                                                    <span
                                                                                        class="text-gray-900">True</span>
                                                                            </label>
                                                                            <label
                                                                                class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                                                                                <input type="radio"
                                                                                    name="question_<%= questionId %>"
                                                                                    value="false" class="mr-3"
                                                                                    <%="false" .equals(existingAnswer)
                                                                                    ? "checked" : "" %>
                                                                                onchange="saveAnswer(<%= questionId %>,
                                                                                    this.value)">
                                                                                    <span
                                                                                        class="text-gray-900">False</span>
                                                                            </label>
                                                                            <% } %>
                                                        </div>
                                    </div>
                                    <% } questionRs.close(); questionStmt.close(); answerRs.close(); answerStmt.close();
                                        conn.close(); } catch (Exception e) { out.println("<div
                                        class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>
                                        Error loading questions: " + e.getMessage() + "
                                </div>");
                                }
                                %>
                                </form>

                                <!-- Submit Button -->
                                <div class="mt-8 pt-6 border-t border-gray-200 text-center">
                                    <button onclick="submitQuiz()"
                                        class="px-8 py-3 bg-green-600 text-white rounded-md hover:bg-green-700 focus:outline-none focus:ring-2 focus:ring-green-500 focus:ring-offset-2 transition duration-200 font-medium">
                                        Submit Quiz
                                    </button>
                                    <p class="text-sm text-gray-600 mt-2">Make sure you've answered all questions before
                                        submitting</p>
                                </div>
                                </div>
                                </div>

                                <%! // Helper method to parse JSON array manually private String[] parseJsonArray(String
                                    jsonStr) { if (jsonStr==null || jsonStr.trim().isEmpty()) { return new String[0]; }
                                    jsonStr=jsonStr.trim(); // Remove outer brackets if (jsonStr.startsWith("[") &&
                                    jsonStr.endsWith("]")) { jsonStr=jsonStr.substring(1, jsonStr.length() - 1).trim();
                                    } if (jsonStr.isEmpty()) { return new String[0]; } // Parse JSON array properly
                                    handling quoted strings java.util.List<String> items = new java.util.ArrayList<>();
                                        StringBuilder currentItem = new StringBuilder();
                                        boolean inQuotes = false;
                                        boolean escapeNext = false;

                                        for (int i = 0; i < jsonStr.length(); i++) { char c=jsonStr.charAt(i); if
                                            (escapeNext) { currentItem.append(c); escapeNext=false; continue; } if
                                            (c=='\\' ) { escapeNext=true; continue; } if (c=='"' ) { inQuotes=!inQuotes;
                                            continue; } if (c==',' && !inQuotes) {
                                            items.add(currentItem.toString().trim()); currentItem=new StringBuilder();
                                            continue; } if (inQuotes || !Character.isWhitespace(c)) {
                                            currentItem.append(c); } } // Add the last item if (currentItem.length()> 0)
                                            {
                                            items.add(currentItem.toString().trim());
                                            }

                                            return items.toArray(new String[0]);
                                            }
                                            %>

                                            <script>
                                                // Store attempt ID in JavaScript variable
                                                const ATTEMPT_ID = <%= attemptId %>;

                                                // Timer functionality
                                                let remainingSeconds = <%= remainingSeconds %>;

                                                function updateTimer() {
                                                    const minutes = Math.floor(remainingSeconds / 60);
                                                    const seconds = remainingSeconds % 60;

                                                    document.getElementById('minutes').textContent = minutes.toString().padStart(2, '0');
                                                    document.getElementById('seconds').textContent = seconds.toString().padStart(2, '0');

                                                    // Change color when time is running low
                                                    const timerElement = document.getElementById('timer');
                                                    if (remainingSeconds <= 300) { // 5 minutes
                                                        timerElement.className = 'text-2xl font-bold text-red-600';
                                                    } else if (remainingSeconds <= 600) { // 10 minutes
                                                        timerElement.className = 'text-2xl font-bold text-yellow-600';
                                                    }

                                                    if (remainingSeconds <= 0) {
                                                        // Time's up - auto submit
                                                        autoSubmitQuiz();
                                                        return;
                                                    }

                                                    remainingSeconds--;
                                                }

                                                // Update timer every second
                                                setInterval(updateTimer, 1000);
                                                updateTimer(); // Initial call

                                                // Auto-save answer function
                                                function saveAnswer(questionId, answer) {
                                                    fetch('attempt', {
                                                        method: 'POST',
                                                        headers: {
                                                            'Content-Type': 'application/x-www-form-urlencoded',
                                                        },
                                                        body: 'action=answer&attempt_id=' + ATTEMPT_ID + '&question_id=' + questionId + '&user_answer=' + encodeURIComponent(answer)
                                                    })
                                                        .then(response => response.text())
                                                        .then(data => {
                                                            if (data !== 'success') {
                                                                console.error('Failed to save answer');
                                                            }
                                                        })
                                                        .catch(error => {
                                                            console.error('Error saving answer:', error);
                                                        });
                                                }

                                                // Submit quiz function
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

                                                // Auto-submit when time runs out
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

                                                // Prevent accidental page refresh
                                                window.addEventListener('beforeunload', function (e) {
                                                    e.preventDefault();
                                                    e.returnValue = 'Are you sure you want to leave? Your progress will be saved but the timer will continue running.';
                                                });
                                            </script>
            </body>

            </html>