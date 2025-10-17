# Requirements Document

## Introduction

This document outlines the requirements for a simple quiz application built with Java Servlets and JSP. The application enables teachers to create and manage quizzes while allowing students to take them and view their results. The system uses a specific database schema with MySQL and implements role-based access control with session-based authentication.

## Requirements

### Requirement 1

**User Story:** As a user, I want to register and login to the system, so that I can access role-specific features based on whether I'm a student, teacher, or admin.

#### Acceptance Criteria

1. WHEN a new user visits the registration page THEN the system SHALL display a form with fields for email, password, name, and role selection
2. WHEN a user submits valid registration data THEN the system SHALL create a new user account with encrypted password and redirect to login
3. WHEN a user submits login credentials THEN the system SHALL authenticate against the users table and create a session
4. WHEN an authenticated user accesses the system THEN the system SHALL display role-appropriate navigation and features
5. WHEN a user logs out THEN the system SHALL destroy the session and redirect to login page

### Requirement 2

**User Story:** As a teacher, I want to create and manage quizzes, so that I can provide assessments for my students.

#### Acceptance Criteria

1. WHEN a teacher accesses the quiz management dashboard THEN the system SHALL display all quizzes they have created
2. WHEN a teacher creates a new quiz THEN the system SHALL store the quiz with title, description, time_limit, passing_score, and creator_id
3. WHEN a teacher edits an existing quiz THEN the system SHALL update the quiz details while preserving the creator_id
4. WHEN a teacher toggles quiz active status THEN the system SHALL update the is_active field to control student access
5. WHEN a teacher deletes a quiz THEN the system SHALL remove the quiz and cascade delete all associated questions and attempts

### Requirement 3

**User Story:** As a teacher, I want to add questions to my quizzes, so that I can create comprehensive assessments with different question types.

#### Acceptance Criteria

1. WHEN a teacher adds a question to a quiz THEN the system SHALL store the question with text, type, options as JSON, correct answer, and points
2. WHEN a teacher selects multiple choice question type THEN the system SHALL provide interface for 4 options and designate correct answer
3. WHEN a teacher selects true/false question type THEN the system SHALL provide True/False options and designate correct answer
4. WHEN question options are saved THEN the system SHALL store them as JSON in the options column
5. WHEN a teacher views quiz questions THEN the system SHALL display all questions with their types and correct answers

### Requirement 4

**User Story:** As a student, I want to view and take available quizzes, so that I can complete my assessments.

#### Acceptance Criteria

1. WHEN a student accesses the quiz list THEN the system SHALL display only active quizzes (is_active=true)
2. WHEN a student starts a quiz THEN the system SHALL create a quiz_attempts record with status 'in_progress' and started_at timestamp
3. WHEN a student is taking a quiz THEN the system SHALL display a real-time timer based on the quiz time_limit
4. WHEN a student answers a question THEN the system SHALL save the user_answer to the answers table
5. WHEN the time limit expires THEN the system SHALL automatically submit the quiz with status 'timed_out'
6. WHEN a student submits a quiz THEN the system SHALL calculate score, update attempt status to 'completed', and set submitted_at timestamp

### Requirement 5

**User Story:** As a student, I want to view my quiz results and review my answers, so that I can understand my performance and learn from mistakes.

#### Acceptance Criteria

1. WHEN a student views their results THEN the system SHALL display score, time_taken, and completion status
2. WHEN a student reviews answers THEN the system SHALL show their user_answer alongside the correct answer
3. WHEN displaying answer review THEN the system SHALL indicate is_correct status and points_earned for each question
4. WHEN a student accesses attempt history THEN the system SHALL display all their quiz attempts with started_at and submitted_at times
5. WHEN a student has multiple attempts THEN the system SHALL allow only one in_progress attempt per quiz at a time

### Requirement 6

**User Story:** As a teacher, I want to view student performance on my quizzes, so that I can assess learning outcomes and identify areas for improvement.

#### Acceptance Criteria

1. WHEN a teacher views quiz results THEN the system SHALL display all student attempts for their quizzes
2. WHEN displaying student attempts THEN the system SHALL show student name, score, time_taken, and completion status
3. WHEN a teacher accesses detailed results THEN the system SHALL show individual student answers and correctness
4. WHEN viewing quiz statistics THEN the system SHALL calculate average score and completion rate
5. WHEN filtering results THEN the system SHALL allow teachers to view results by quiz or student

### Requirement 7

**User Story:** As a system administrator, I want the application to handle data persistence correctly, so that quiz data is stored and retrieved accurately using the specified database schema.

#### Acceptance Criteria

1. WHEN storing question options THEN the system SHALL use JSON format in the options column
2. WHEN tracking quiz attempts THEN the system SHALL maintain status as 'in_progress', 'completed', or 'timed_out'
3. WHEN calculating scores THEN the system SHALL sum points_earned from the answers table
4. WHEN enforcing foreign key relationships THEN the system SHALL maintain referential integrity between all tables
5. WHEN deleting quizzes THEN the system SHALL cascade delete questions and attempts as specified in the schema

### Requirement 8

**User Story:** As a user, I want the application to have a responsive and intuitive interface, so that I can easily navigate and use all features.

#### Acceptance Criteria

1. WHEN accessing any page THEN the system SHALL display a consistent header with role-appropriate navigation
2. WHEN using forms THEN the system SHALL provide clear validation messages and error handling
3. WHEN viewing content THEN the system SHALL use Tailwind CSS for consistent styling and responsive design
4. WHEN navigating between pages THEN the system SHALL maintain session state and provide appropriate redirects
5. WHEN encountering errors THEN the system SHALL display user-friendly error messages and recovery options