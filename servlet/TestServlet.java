import java.io.IOException;
import java.io.PrintWriter;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class TestServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        HttpSession session = request.getSession(false);
        
        out.println("<html><body>");
        out.println("<h2>Test Servlet Debug</h2>");
        
        if (session == null) {
            out.println("<p>Session is NULL</p>");
        } else {
            out.println("<p>Session exists: " + session.getId() + "</p>");
            out.println("<p>User ID: " + session.getAttribute("user_id") + "</p>");
            out.println("<p>Role: '" + session.getAttribute("role") + "'</p>");
            
            String role = (String) session.getAttribute("role");
            out.println("<p>Role equals 'teacher': " + "teacher".equals(role) + "</p>");
            out.println("<p>Role equalsIgnoreCase 'teacher': " + "teacher".equalsIgnoreCase(role) + "</p>");
            
            if (session.getAttribute("user_id") == null) {
                out.println("<p>USER_ID IS NULL</p>");
            }
            
            if (!"teacher".equalsIgnoreCase(role)) {
                out.println("<p>ROLE CHECK FAILED - Role is: '" + role + "'</p>");
            } else {
                out.println("<p>ROLE CHECK PASSED</p>");
            }
        }
        
        out.println("<p>Action parameter: " + request.getParameter("action") + "</p>");
        out.println("</body></html>");
    }
}