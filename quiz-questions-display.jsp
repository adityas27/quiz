<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%
    // This file displays quiz questions
    // Expected variables: attemptId, quizId
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/quiz?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
        Connection conn = DriverManager.getConnection(url, "root", "new_password");
        
        // Get questions
        String questionSql = "SELECT id, question_text, question_type, options FROM questions WHERE quiz_id = ? ORDER BY id";
        PreparedStatement questionStmt = conn.prepareStatement(questionSql);
        questionStmt.setInt(1, quizId);
        ResultSet questionRs = questionStmt.executeQuery();
        
        // Get existing answers
        String answerSql = "SELECT question_id, user_answer FROM answers WHERE attempt_id = ?";
        PreparedStatement answerStmt = conn.prepareStatement(answerSql);
        answerStmt.setInt(1, attemptId);
        ResultSet answerRs = answerStmt.executeQuery();
        
        Map<Integer, String> existingAnswers = new HashMap<>();
        while (answerRs.next()) {
            existingAnswers.put(answerRs.getInt("question_id"), answerRs.getString("user_answer"));
        }
        
        int questionNumber = 1;
        
        while (questionRs.next()) {
            int questionId = questionRs.getInt("id");
            String questionText = questionRs.getString("question_text");
            String questionType = questionRs.getString("question_type");
            String optionsJson = questionRs.getString("options");
            String existingAnswer = existingAnswers.get(questionId);
%>
    <div class="mb-8 p-4 border border-gray-200 rounded-lg">
        <h3 class="text-lg font-semibold text-gray-900 mb-4">
            Question <%= questionNumber++ %>: <%= questionText %>
        </h3>
        
        <div class="space-y-2">
            <% if ("multiple_choice".equals(questionType)) { 
                // Simple JSON parsing - remove brackets and quotes, split by comma
                if (optionsJson != null) {
                    optionsJson = optionsJson.replace("[", "").replace("]", "").replace("\"", "");
                    String[] options = optionsJson.split(",");
                    String[] labels = {"a", "b", "c", "d"};
                    
                    for (int i = 0; i < options.length && i < 4; i++) {
                        String label = labels[i];
                        String text = options[i].trim();
                        boolean checked = label.equals(existingAnswer);
            %>
                <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                    <input type="radio" name="question_<%= questionId %>" value="<%= label %>" 
                           class="mr-3" <%= checked ? "checked" : "" %>
                           onchange="saveAnswer(<%= questionId %>, this.value)">
                    <span class="font-medium text-gray-700 mr-2"><%= label.toUpperCase() %>.</span>
                    <span class="text-gray-900"><%= text %></span>
                </label>
            <%      }
                }
            } else if ("true_false".equals(questionType)) { %>
                <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                    <input type="radio" name="question_<%= questionId %>" value="true" 
                           class="mr-3" <%= "true".equals(existingAnswer) ? "checked" : "" %>
                           onchange="saveAnswer(<%= questionId %>, this.value)">
                    <span class="text-gray-900">True</span>
                </label>
                <label class="flex items-center p-3 border border-gray-300 rounded-md hover:bg-gray-50 cursor-pointer">
                    <input type="radio" name="question_<%= questionId %>" value="false" 
                           class="mr-3" <%= "false".equals(existingAnswer) ? "checked" : "" %>
                           onchange="saveAnswer(<%= questionId %>, this.value)">
                    <span class="text-gray-900">False</span>
                </label>
            <% } %>
        </div>
    </div>
<%
        }
        
        questionRs.close();
        questionStmt.close();
        answerRs.close();
        answerStmt.close();
        conn.close();
    } catch (Exception e) {
        out.println("<div class='bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded mb-4'>Error loading questions: " + e.getMessage() + "</div>");
        e.printStackTrace();
    }
%>