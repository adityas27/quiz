# Implementation Plan

- [x] 1. Set up project structure and configuration


  - Create servlet directory structure and web.xml configuration
  - Configure servlet mappings for all 5 servlets (AuthServlet, QuizServlet, QuestionServlet, AttemptServlet, ResultServlet)
  - Set up database connection utility with MySQL credentials
  - _Requirements: 7.4, 8.4_



- [ ] 2. Implement authentication system
  - [ ] 2.1 Create AuthServlet with user registration functionality
    - Implement doPost method with BCrypt password hashing
    - Create registerUser method to insert new users into users table

    - Add email uniqueness validation and role assignment
    - _Requirements: 1.1, 1.2_

  - [ ] 2.2 Implement login and session management
    - Create loginUser method with credential validation against users table

    - Implement session creation with user_id, email, name, and role attributes
    - Add session validation helper method for protected endpoints
    - _Requirements: 1.3, 1.4_

  - [ ] 2.3 Add logout functionality and session checks
    - Implement logoutUser method to destroy sessions


    - Create doGet method for session validation endpoint
    - Add role-based access control validation
    - _Requirements: 1.5_



- [ ] 3. Create authentication JSP pages
  - [ ] 3.1 Build login.jsp with Tailwind CSS styling
    - Create responsive login form with email and password fields
    - Add client-side validation and error message display
    - Implement form submission to AuthServlet


    - _Requirements: 1.3, 8.1, 8.3_

  - [ ] 3.2 Build register.jsp with role selection
    - Create registration form with email, password, name, and role dropdown
    - Add form validation and password confirmation

    - Style with Tailwind CSS for responsive design
    - _Requirements: 1.1, 1.2, 8.3_

- [ ] 4. Implement quiz management system
  - [x] 4.1 Create QuizServlet with CRUD operations


    - Implement doPost method for create, update, and toggle actions
    - Create createQuiz method to insert quizzes with creator_id
    - Add updateQuiz method preserving creator_id
    - Add toggleQuizStatus method for is_active field
    - _Requirements: 2.1, 2.2, 2.3, 2.4_



  - [ ] 4.2 Add quiz retrieval and listing functionality
    - Implement doGet method for list and get actions
    - Create role-based quiz filtering (teachers see their quizzes, students see active quizzes)
    - Add quiz details retrieval by ID

    - _Requirements: 2.1, 4.1_

  - [ ] 4.3 Build quiz-form.jsp for quiz creation/editing
    - Create form with title, description, time_limit, and passing_score fields
    - Add Tailwind CSS styling and validation


    - Implement edit mode with pre-populated data
    - _Requirements: 2.2, 2.3, 8.1, 8.3_

- [ ] 5. Implement question management system
  - [ ] 5.1 Create QuestionServlet with JSON options handling
    - Implement doPost method for adding questions


    - Create addQuestion method with Gson JSON serialization for options
    - Add support for multiple_choice and true_false question types
    - Store correct_answer and points for each question
    - _Requirements: 3.1, 3.4, 7.1_


  - [ ] 5.2 Add question retrieval functionality
    - Implement doGet method to fetch questions by quiz_id
    - Create getQuizQuestions method with JSON deserialization
    - Add teacher-only access control for question management
    - _Requirements: 3.5_



  - [ ] 5.3 Build question-form.jsp with dynamic options
    - Create form with question_text, question_type dropdown, and dynamic options
    - Implement JavaScript for switching between multiple_choice (4 options) and true_false (2 options)
    - Add correct answer selection and points assignment
    - Style with Tailwind CSS for responsive design
    - _Requirements: 3.2, 3.3, 8.1, 8.3_

- [ ] 6. Implement quiz attempt system
  - [ ] 6.1 Create AttemptServlet for quiz taking
    - Implement doPost method for start, answer, and submit actions
    - Create startAttempt method to insert quiz_attempts record with 'in_progress' status
    - Add validation to prevent multiple in_progress attempts per quiz
    - _Requirements: 4.2, 5.5_

  - [ ] 6.2 Add answer saving and submission functionality
    - Implement saveAnswer method to store user_answer in answers table
    - Create submitAttempt method to calculate score and update attempt status
    - Add automatic score calculation by summing points_earned
    - Set submitted_at timestamp and status to 'completed'
    - _Requirements: 4.4, 4.6, 7.3_

  - [ ] 6.3 Build quiz-take.jsp with timer functionality
    - Create quiz interface displaying questions with options
    - Implement JavaScript countdown timer based on quiz time_limit

    - Add automatic submission when timer expires with 'timed_out' status
    - Include answer saving via AJAX calls to AttemptServlet
    - _Requirements: 4.3, 4.5, 8.3_

- [ ] 7. Implement results and analytics system
  - [ ] 7.1 Create ResultServlet for viewing results
    - Implement doGet method for view, my_attempts, and quiz_results actions
    - Create viewAttemptResults method showing score, time_taken, and status
    - Add detailed answer review with user_answer vs correct_answer comparison
    - _Requirements: 5.1, 5.2, 5.3_

  - [ ] 7.2 Add student attempt history functionality
    - Implement getMyAttempts method to list all student quiz attempts
    - Display started_at and submitted_at timestamps
    - Show attempt status and scores
    - _Requirements: 5.4_

  - [ ] 7.3 Add teacher analytics functionality
    - Create getQuizResults method for teacher quiz performance view
    - Calculate average scores and completion rates
    - Display all student attempts for teacher's quizzes with student names
    - _Requirements: 6.1, 6.2, 6.4_

- [ ] 8. Create results and dashboard JSP pages
  - [ ] 8.1 Build results.jsp for individual attempt results
    - Display score, time_taken, and completion status
    - Show detailed answer review with is_correct indicators
    - Include points_earned for each question
    - Style with Tailwind CSS for clear result presentation
    - _Requirements: 5.1, 5.2, 5.3, 8.3_



  - [ ] 8.2 Build my-attempts.jsp for student history
    - Create table showing all student quiz attempts
    - Display quiz titles, scores, attempt dates, and status
    - Add links to detailed results for each attempt
    - _Requirements: 5.4, 8.1, 8.3_




  - [ ] 8.3 Build quiz-results.jsp for teacher analytics
    - Create dashboard showing student performance on teacher's quizzes
    - Display student names, scores, completion times, and status
    - Add filtering and sorting capabilities
    - _Requirements: 6.1, 6.2, 6.3, 8.3_

- [ ] 9. Create main dashboard and navigation
  - [ ] 9.1 Build index.jsp with role-based content
    - Create student dashboard showing available active quizzes
    - Create teacher dashboard showing quiz management options
    - Add role-based navigation and feature access
    - _Requirements: 1.4, 2.1, 4.1, 8.1_

  - [ ] 9.2 Create header.jsp and footer.jsp components
    - Build navigation header with role-appropriate menu items
    - Add logout functionality and user information display
    - Create consistent footer with common elements



    - Include responsive design with Tailwind CSS
    - _Requirements: 8.1, 8.3_

  - [ ] 9.3 Build quiz-detail.jsp for quiz instructions
    - Display quiz information including title, description, time_limit, and passing_score
    - Add start quiz button for students
    - Show quiz questions count and total points
    - _Requirements: 4.1, 8.1, 8.3_

- [ ] 10. Add error handling and validation
  - [ ] 10.1 Implement comprehensive error handling in all servlets
    - Add try-catch blocks for SQLException with user-friendly messages
    - Implement session validation with appropriate redirects
    - Add input validation for all form submissions
    - _Requirements: 8.2, 8.5_

  - [ ] 10.2 Create error.jsp for error display
    - Build error page with consistent styling
    - Display user-friendly error messages
    - Add navigation back to appropriate pages
    - _Requirements: 8.2, 8.5_

- [ ]* 10.3 Add comprehensive input validation
    - Implement server-side validation for all user inputs
    - Add client-side JavaScript validation for forms
    - Validate JSON structure for question options
    - _Requirements: 8.2_

- [ ]* 11. Create comprehensive test scenarios
  - [ ]* 11.1 Test authentication and session management
    - Test user registration with all roles
    - Verify login/logout functionality and session persistence
    - Test role-based access control enforcement
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_

  - [ ]* 11.2 Test quiz and question management
    - Test quiz creation, editing, and status toggling
    - Verify question addition with both question types
    - Test JSON options storage and retrieval
    - _Requirements: 2.1, 2.2, 2.3, 2.4, 3.1, 3.2, 3.3, 3.4, 3.5_

  - [ ]* 11.3 Test quiz taking and results functionality
    - Test quiz attempt creation and answer submission
    - Verify timer functionality and automatic submission
    - Test score calculation and result display
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 4.6, 5.1, 5.2, 5.3, 5.4_