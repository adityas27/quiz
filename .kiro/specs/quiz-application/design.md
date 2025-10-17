# Design Document

## Overview

The quiz application is a web-based system built using Java Servlets and JSP that enables teachers to create and manage quizzes while allowing students to take them and view results. The application follows a traditional MVC pattern with servlets handling business logic and JSP pages managing presentation. The system uses MySQL for data persistence with a predefined schema and implements session-based authentication with role-based access control.

## Architecture

### High-Level Architecture

```mermaid
graph TB
    A[Browser] --> B[JSP Pages]
    B --> C[Java Servlets]
    C --> D[MySQL Database]
    C --> E[Session Management]
    C --> F[JSON Processing]
    
    subgraph "Presentation Layer"
        B
    end
    
    subgraph "Business Logic Layer"
        C
        E
        F
    end
    
    subgraph "Data Layer"
        D
    end
```

### Technology Stack

- **Frontend**: JSP with Tailwind CSS for responsive UI
- **Backend**: Java Servlets (no frameworks)
- **Database**: MySQL with JDBC
- **Authentication**: Session-based with BCrypt password hashing
- **JSON Processing**: Gson library for question options
- **Build**: Simple folder structure without Maven

### Folder Structure

```
[Project Root]
├── WEB-INF/
│   ├── classes/          (Compiled servlet classes)
│   ├── lib/              (JAR dependencies)
│   │   ├── servlet-api.jar
│   │   ├── mysql-connector-j-9.4.0.jar
│   │   ├── jbcrypt-0.4.jar
│   │   └── gson-2.10.1.jar
│   └── web.xml          (Servlet configuration)
├── servlet/              (Java servlet source files)
├── *.jsp                 (JSP pages in root)
└── README.md            (Setup instructions)
```

## Components and Interfaces

### Servlet Components

#### 1. AuthServlet.java
**Purpose**: Handles user authentication and session management
**Endpoints**:
- `POST /auth?action=register` - User registration
- `POST /auth?action=login` - User login
- `POST /auth?action=logout` - User logout
- `GET /auth?action=check` - Session validation

**Key Methods**:
- `doPost()` - Routes authentication actions
- `doGet()` - Handles session checks
- `registerUser()` - Creates new user with encrypted password
- `loginUser()` - Validates credentials and creates session
- `logoutUser()` - Destroys session

#### 2. QuizServlet.java
**Purpose**: Manages quiz CRUD operations (teacher-only)
**Endpoints**:
- `POST /quiz?action=create` - Create new quiz
- `POST /quiz?action=update` - Update existing quiz
- `POST /quiz?action=toggle` - Toggle quiz active status
- `GET /quiz?action=list` - List quizzes (filtered by role)
- `GET /quiz?action=get&id=X` - Get specific quiz details

**Key Methods**:
- `doPost()` - Handles quiz modifications
- `doGet()` - Retrieves quiz data
- `createQuiz()` - Inserts new quiz record
- `updateQuiz()` - Updates quiz details
- `toggleQuizStatus()` - Changes is_active flag

#### 3. QuestionServlet.java
**Purpose**: Manages questions within quizzes (teacher-only)
**Endpoints**:
- `POST /question?action=add` - Add question to quiz
- `GET /question?action=list&quiz_id=X` - Get questions for quiz

**Key Methods**:
- `doPost()` - Adds new questions
- `doGet()` - Retrieves questions
- `addQuestion()` - Inserts question with JSON options
- `getQuizQuestions()` - Fetches questions for display

#### 4. AttemptServlet.java
**Purpose**: Handles quiz attempts and answer submission
**Endpoints**:
- `POST /attempt?action=start` - Start new quiz attempt
- `POST /attempt?action=answer` - Save individual answer
- `POST /attempt?action=submit` - Submit completed quiz
- `GET /attempt?action=current` - Get current in-progress attempt

**Key Methods**:
- `doPost()` - Handles attempt actions
- `doGet()` - Retrieves attempt data
- `startAttempt()` - Creates quiz_attempts record
- `saveAnswer()` - Stores user answers
- `submitAttempt()` - Calculates score and finalizes attempt

#### 5. ResultServlet.java
**Purpose**: Displays results and analytics
**Endpoints**:
- `GET /result?action=view&attempt_id=X` - View specific attempt results
- `GET /result?action=my_attempts` - Student's attempt history
- `GET /result?action=quiz_results&quiz_id=X` - Teacher's quiz analytics

**Key Methods**:
- `doGet()` - Routes result requests
- `viewAttemptResults()` - Shows detailed attempt results
- `getMyAttempts()` - Lists student's attempts
- `getQuizResults()` - Provides teacher analytics

### JSP Components

#### Authentication Pages
- **login.jsp**: Login form with email/password fields
- **register.jsp**: Registration form with role selection

#### Student Pages
- **index.jsp**: Dashboard showing available active quizzes
- **quiz-detail.jsp**: Quiz instructions and start button
- **quiz-take.jsp**: Quiz interface with timer and question navigation
- **results.jsp**: Individual attempt results with answer review
- **my-attempts.jsp**: History of all quiz attempts

#### Teacher Pages
- **index.jsp**: Quiz management dashboard (role-based content)
- **quiz-form.jsp**: Create/edit quiz form
- **question-form.jsp**: Add questions with dynamic options
- **quiz-results.jsp**: Student performance analytics

#### Common Components
- **header.jsp**: Navigation bar with role-based menu items
- **footer.jsp**: Common footer elements

## Data Models

### Database Schema Implementation

The application uses the exact database schema provided:

#### Users Table
- Stores user credentials with BCrypt password hashing
- Role-based access control (student, teacher, admin)
- Email uniqueness constraint

#### Quizzes Table
- Links to creator via foreign key
- Boolean active status for student visibility
- Time limit and passing score configuration

#### Questions Table
- JSON storage for multiple choice options using Gson
- Support for multiple_choice and true_false types
- Cascade delete when quiz is removed

#### Quiz Attempts Table
- Status tracking (in_progress, completed, timed_out)
- Time tracking with started_at and submitted_at
- Score calculation and storage

#### Answers Table
- Individual answer storage with correctness tracking
- Points earned calculation
- Links to attempts and questions

### JSON Structure for Question Options

```json
// Multiple Choice Example
{
  "options": ["Programming Language", "Coffee", "Island", "Car"]
}

// True/False Example
{
  "options": ["True", "False"]
}
```

### Database Connection Pattern

```java
private Connection getConnection() throws SQLException {
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        String url = "jdbc:mysql://localhost:3306/quiz?" +
                    "useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
        return DriverManager.getConnection(url, "root", "new_password");
    } catch (ClassNotFoundException e) {
        throw new SQLException("MySQL JDBC Driver not found. Add mysql-connector-j jar.", e);
    }
}
```

## Error Handling

### Exception Management Strategy

1. **Database Errors**: Catch SQLException and provide user-friendly messages
2. **Authentication Errors**: Handle invalid credentials gracefully
3. **Session Errors**: Redirect to login for expired sessions
4. **Validation Errors**: Client-side and server-side validation with clear feedback
5. **JSON Processing Errors**: Handle malformed question options

### Error Response Patterns

```java
try {
    // Database operations
} catch (SQLException e) {
    request.setAttribute("error", "Database error occurred. Please try again.");
    request.getRequestDispatcher("/error.jsp").forward(request, response);
}
```

### Session Validation

```java
private boolean isValidSession(HttpServletRequest request, String requiredRole) {
    HttpSession session = request.getSession(false);
    if (session == null || session.getAttribute("user_id") == null) {
        return false;
    }
    
    String userRole = (String) session.getAttribute("role");
    return requiredRole == null || requiredRole.equals(userRole);
}
```

## Testing Strategy

### Manual Testing Approach

1. **Authentication Testing**
   - Test registration with all roles
   - Verify login/logout functionality
   - Test session persistence and expiration

2. **Quiz Management Testing**
   - Create quizzes with various configurations
   - Test question addition with both question types
   - Verify quiz activation/deactivation

3. **Quiz Taking Testing**
   - Test timer functionality
   - Verify answer saving and submission
   - Test timeout scenarios

4. **Results Testing**
   - Verify score calculations
   - Test answer review functionality
   - Check teacher analytics

### Database Testing

1. **Data Integrity Testing**
   - Verify foreign key constraints
   - Test cascade deletions
   - Validate JSON storage and retrieval

2. **Performance Testing**
   - Test with multiple concurrent users
   - Verify query performance with large datasets

### Browser Compatibility Testing

1. **Cross-browser Testing**
   - Test on Chrome, Firefox, Safari, Edge
   - Verify Tailwind CSS responsiveness
   - Test JavaScript timer functionality

### Security Testing

1. **Authentication Security**
   - Test password hashing with BCrypt
   - Verify session security
   - Test role-based access controls

2. **Input Validation**
   - Test SQL injection prevention
   - Verify XSS protection
   - Test input sanitization

## Security Considerations

### Authentication Security
- BCrypt password hashing with salt
- Session-based authentication with secure session management
- Role-based access control enforcement

### Data Protection
- Prepared statements to prevent SQL injection
- Input validation and sanitization
- Secure session handling

### Access Control
- Teacher-only access to quiz management
- Student-only access to quiz taking
- Session validation on all protected endpoints

## Performance Considerations

### Database Optimization
- Proper indexing on foreign keys
- Efficient queries with appropriate WHERE clauses
- Connection pooling for production deployment

### Frontend Optimization
- Tailwind CSS for minimal CSS footprint
- Efficient JSP rendering
- Client-side timer to reduce server load

### Scalability Considerations
- Stateless servlet design for horizontal scaling
- Database connection management
- Session storage optimization