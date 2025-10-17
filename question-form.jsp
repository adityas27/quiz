<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Add Question - Quiz Application</title>
    <script src="https://cdn.tailwindcss.com"></script>
</head>
<body class="bg-gray-100 min-h-screen">
    <%@ include file="header.jsp" %>
    
    <div class="container mx-auto px-4 py-8">
        <div class="max-w-3xl mx-auto bg-white rounded-lg shadow-md p-6">
            <%
                String quizIdStr = request.getParameter("quiz_id");
                String successMsg = request.getParameter("success");
                String errorMsg = (String) request.getAttribute("error");
                
                if (quizIdStr == null) {
                    response.sendRedirect("index.jsp");
                    return;
                }
                
                int quizId = Integer.parseInt(quizIdStr);
                String quizTitle = "";
                
                // Get quiz details
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                    Connection conn = DriverManager.getConnection(url, "root", "new_password");
                    
                    String sql = "SELECT title FROM quizzes WHERE id = ? AND creator_id = ?";
                    PreparedStatement stmt = conn.prepareStatement(sql);
                    stmt.setInt(1, quizId);
                    stmt.setInt(2, (Integer) session.getAttribute("user_id"));
                    
                    ResultSet rs = stmt.executeQuery();
                    if (rs.next()) {
                        quizTitle = rs.getString("title");
                    } else {
                        response.sendRedirect("index.jsp");
                        return;
                    }
                    
                    rs.close();
                    stmt.close();
                    conn.close();
                } catch (Exception e) {
                    out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading quiz data</div>");
                }
            %>
            
            <div class="flex justify-between items-center mb-6">
                <div>
                    <h1 class="text-2xl font-bold text-gray-900">Add Question</h1>
                    <p class="text-gray-600 mt-1">Quiz: <%= quizTitle %></p>
                </div>
                <a href="index.jsp" class="text-blue-600 hover:text-blue-500">← Back to Dashboard</a>
            </div>

            <% if (successMsg != null) { %>
                <div class="bg-green-100 border border-green-400 text-green-700 px-4 py-3 rounded mb-4">
                    <%= successMsg %>
                </div>
            <% } %>

            <% if (errorMsg != null) { %>
                <div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4">
                    <%= errorMsg %>
                </div>
            <% } %>

            <form action="question" method="post" class="space-y-6" id="questionForm">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="quiz_id" value="<%= quizId %>">
                
                <div>
                    <label for="question_text" class="block text-sm font-medium text-gray-700 mb-2">Question Text *</label>
                    <textarea id="question_text" name="question_text" rows="3" required
                              class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                              placeholder="Enter your question here..."></textarea>
                </div>

                <div>
                    <label for="question_type" class="block text-sm font-medium text-gray-700 mb-2">Question Type *</label>
                    <select id="question_type" name="question_type" required onchange="toggleOptions()"
                            class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
                        <option value="">Select question type</option>
                        <option value="multiple_choice">Multiple Choice</option>
                        <option value="true_false">True/False</option>
                    </select>
                </div>

                <!-- Multiple Choice Options -->
                <div id="multipleChoiceOptions" class="space-y-4" style="display: none;">
                    <h3 class="text-lg font-medium text-gray-900">Answer Options</h3>
                    
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
                        <div>
                            <label for="option1" class="block text-sm font-medium text-gray-700 mb-1">Option A *</label>
                            <input type="text" id="option1" name="option1"
                                   class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                   placeholder="Enter option A">
                        </div>
                        
                        <div>
                            <label for="option2" class="block text-sm font-medium text-gray-700 mb-1">Option B *</label>
                            <input type="text" id="option2" name="option2"
                                   class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                   placeholder="Enter option B">
                        </div>
                        
                        <div>
                            <label for="option3" class="block text-sm font-medium text-gray-700 mb-1">Option C *</label>
                            <input type="text" id="option3" name="option3"
                                   class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                   placeholder="Enter option C">
                        </div>
                        
                        <div>
                            <label for="option4" class="block text-sm font-medium text-gray-700 mb-1">Option D *</label>
                            <input type="text" id="option4" name="option4"
                                   class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                                   placeholder="Enter option D">
                        </div>
                    </div>
                    
                    <div>
                        <label for="correct_answer_mc" class="block text-sm font-medium text-gray-700 mb-2">Correct Answer *</label>
                        <select id="correct_answer_mc" name="correct_answer"
                                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
                            <option value="">Select correct answer</option>
                            <option value="a">Option A</option>
                            <option value="b">Option B</option>
                            <option value="c">Option C</option>
                            <option value="d">Option D</option>
                        </select>
                    </div>
                </div>

                <!-- True/False Options -->
                <div id="trueFalseOptions" class="space-y-4" style="display: none;">
                    <div>
                        <label for="correct_answer_tf" class="block text-sm font-medium text-gray-700 mb-2">Correct Answer *</label>
                        <select id="correct_answer_tf" name="correct_answer"
                                class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent">
                            <option value="">Select correct answer</option>
                            <option value="true">True</option>
                            <option value="false">False</option>
                        </select>
                    </div>
                </div>

                <div>
                    <label for="points" class="block text-sm font-medium text-gray-700 mb-2">Points</label>
                    <input type="number" id="points" name="points" min="1" max="10" value="1"
                           class="w-full px-3 py-2 border border-gray-300 rounded-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
                           placeholder="1">
                </div>

                <div class="flex justify-between items-center pt-4">
                    <a href="index.jsp" 
                       class="px-4 py-2 text-gray-600 bg-gray-200 rounded-md hover:bg-gray-300 transition duration-200">
                        Cancel
                    </a>
                    
                    <button type="submit" 
                            class="px-6 py-2 bg-blue-600 text-white rounded-md hover:bg-blue-700 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2 transition duration-200">
                        Add Question
                    </button>
                </div>
            </form>

            <!-- Existing Questions -->
            <div class="mt-8 pt-8 border-t border-gray-200">
                <h2 class="text-xl font-bold text-gray-900 mb-4">Existing Questions</h2>
                
                <%
                    try {
                        Class.forName("com.mysql.cj.jdbc.Driver");
                        String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
                        Connection conn = DriverManager.getConnection(url, "root", "new_password");
                        
                        String sql = "SELECT id, question_text, question_type, options, correct_answer, points FROM questions WHERE quiz_id = ? ORDER BY id";
                        PreparedStatement stmt = conn.prepareStatement(sql);
                        stmt.setInt(1, quizId);
                        
                        ResultSet rs = stmt.executeQuery();
                        boolean hasQuestions = false;
                        int questionNumber = 1;
                        
                        while (rs.next()) {
                            hasQuestions = true;
                %>
                    <div class="bg-gray-50 rounded-lg p-4 mb-4">
                        <div class="flex justify-between items-start mb-2">
                            <h4 class="font-medium text-gray-900">Question <%= questionNumber++ %></h4>
                            <span class="text-sm text-gray-500"><%= rs.getInt("points") %> point(s)</span>
                        </div>
                        <p class="text-gray-700 mb-2"><%= rs.getString("question_text") %></p>
                        <div class="text-sm text-gray-600">
                            <span class="font-medium">Type:</span> <%= rs.getString("question_type").replace("_", " ") %>
                            <span class="ml-4 font-medium">Correct Answer:</span> <%= rs.getString("correct_answer") %>
                        </div>
                    </div>
                <%
                        }
                        
                        if (!hasQuestions) {
                %>
                    <p class="text-gray-500 text-center py-8">No questions added yet. Add your first question above!</p>
                <%
                        }
                        
                        rs.close();
                        stmt.close();
                        conn.close();
                    } catch (Exception e) {
                        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded'>Error loading questions</div>");
                    }
                %>
            </div>
        </div>
    </div>

    <script>
        function toggleOptions() {
            const questionType = document.getElementById('question_type').value;
            const mcOptions = document.getElementById('multipleChoiceOptions');
            const tfOptions = document.getElementById('trueFalseOptions');
            
            // Hide both sections first
            mcOptions.style.display = 'none';
            tfOptions.style.display = 'none';
            
            // Clear correct answer fields
            document.getElementById('correct_answer_mc').value = '';
            document.getElementById('correct_answer_tf').value = '';
            
            // Show appropriate section
            if (questionType === 'multiple_choice') {
                mcOptions.style.display = 'block';
                // Make MC options required
                document.getElementById('option1').required = true;
                document.getElementById('option2').required = true;
                document.getElementById('option3').required = true;
                document.getElementById('option4').required = true;
                document.getElementById('correct_answer_mc').required = true;
                document.getElementById('correct_answer_tf').required = false;
            } else if (questionType === 'true_false') {
                tfOptions.style.display = 'block';
                // Make TF answer required
                document.getElementById('correct_answer_tf').required = true;
                document.getElementById('correct_answer_mc').required = false;
                // Make MC options not required
                document.getElementById('option1').required = false;
                document.getElementById('option2').required = false;
                document.getElementById('option3').required = false;
                document.getElementById('option4').required = false;
            }
        }

        // Form validation
        document.getElementById('questionForm').addEventListener('submit', function(e) {
            const questionText = document.getElementById('question_text').value.trim();
            const questionType = document.getElementById('question_type').value;
            
            if (!questionText) {
                e.preventDefault();
                alert('Question text is required.');
                return false;
            }
            
            if (!questionType) {
                e.preventDefault();
                alert('Please select a question type.');
                return false;
            }
            
            if (questionType === 'multiple_choice') {
                const option1 = document.getElementById('option1').value.trim();
                const option2 = document.getElementById('option2').value.trim();
                const option3 = document.getElementById('option3').value.trim();
                const option4 = document.getElementById('option4').value.trim();
                const correctAnswer = document.getElementById('correct_answer_mc').value;
                
                if (!option1 || !option2 || !option3 || !option4) {
                    e.preventDefault();
                    alert('All four options are required for multiple choice questions.');
                    return false;
                }
                
                if (!correctAnswer) {
                    e.preventDefault();
                    alert('Please select the correct answer.');
                    return false;
                }
            } else if (questionType === 'true_false') {
                const correctAnswer = document.getElementById('correct_answer_tf').value;
                
                if (!correctAnswer) {
                    e.preventDefault();
                    alert('Please select the correct answer.');
                    return false;
                }
            }
        });
    </script>
</body>
</html>