<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Test JSON Parsing</title>
</head>
<body>
    <h2>Testing JSON Array Parsing</h2>
    
    <%!
        // Same parser as in quiz-take.jsp
        private String[] parseJsonArray(String jsonStr) {
            if (jsonStr == null || jsonStr.trim().isEmpty()) {
                return new String[0];
            }
            
            jsonStr = jsonStr.trim();
            
            // Remove outer brackets
            if (jsonStr.startsWith("[") && jsonStr.endsWith("]")) {
                jsonStr = jsonStr.substring(1, jsonStr.length() - 1).trim();
            }
            
            if (jsonStr.isEmpty()) {
                return new String[0];
            }
            
            // Parse JSON array properly handling quoted strings
            java.util.List<String> items = new java.util.ArrayList<>();
            StringBuilder currentItem = new StringBuilder();
            boolean inQuotes = false;
            boolean escapeNext = false;
            
            for (int i = 0; i < jsonStr.length(); i++) {
                char c = jsonStr.charAt(i);
                
                if (escapeNext) {
                    currentItem.append(c);
                    escapeNext = false;
                    continue;
                }
                
                if (c == '\\') {
                    escapeNext = true;
                    continue;
                }
                
                if (c == '"') {
                    inQuotes = !inQuotes;
                    continue;
                }
                
                if (c == ',' && !inQuotes) {
                    items.add(currentItem.toString().trim());
                    currentItem = new StringBuilder();
                    continue;
                }
                
                if (inQuotes || !Character.isWhitespace(c)) {
                    currentItem.append(c);
                }
            }
            
            // Add the last item
            if (currentItem.length() > 0) {
                items.add(currentItem.toString().trim());
            }
            
            return items.toArray(new String[0]);
        }
    %>
    
    <%
        // Test cases
        String test1 = "[\"Programming Language\",\"Coffee\",\"Island\",\"Car\"]";
        String test2 = "[\"True\",\"False\"]";
        
        String[] result1 = parseJsonArray(test1);
        String[] result2 = parseJsonArray(test2);
    %>
    
    <h3>Test 1: Multiple Choice</h3>
    <p>Input: <%= test1 %></p>
    <p>Parsed count: <%= result1.length %></p>
    <ul>
        <% for (int i = 0; i < result1.length; i++) { %>
            <li>Option <%= i %>: "<%= result1[i] %>"</li>
        <% } %>
    </ul>
    
    <h3>Test 2: True/False</h3>
    <p>Input: <%= test2 %></p>
    <p>Parsed count: <%= result2.length %></p>
    <ul>
        <% for (int i = 0; i < result2.length; i++) { %>
            <li>Option <%= i %>: "<%= result2[i] %>"</li>
        <% } %>
    </ul>
    
    <br>
    <a href="index.jsp">Back to Dashboard</a>
</body>
</html>