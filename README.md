# Quiz Application

A simple quiz application built with Java Servlets and JSP that allows teachers to create quizzes and students to take them.

## Current Status

### ✅ Completed Features
- **User Authentication**: Registration and login with role-based access (student/teacher)
- **Quiz Management**: Teachers can create, edit, activate/deactivate, and delete quizzes
- **Question Management**: Teachers can add multiple choice and true/false questions with JSON options
- **Quiz Taking**: Students can take quizzes with real-time timer and auto-save functionality
- **Results & Analytics**: Comprehensive results display with answer review and teacher analytics
- **Attempt Management**: Students can view attempt history, resume in-progress quizzes
- **Teacher Analytics**: Teachers can view detailed student performance and quiz statistics
- **Dashboard**: Role-based dashboard showing appropriate content for students and teachers
- **Responsive UI**: Clean interface using Tailwind CSS with real-time updates

## Technology Stack
- **Backend**: Java Servlets
- **Frontend**: JSP with Tailwind CSS
- **Database**: MySQL
- **Authentication**: Session-based with BCrypt password hashing

## Database Configuration
- Database: `quiz`
- Host: `localhost:3306`
- Username: `root`
- Password: `new_password`

## Setup Instructions

1. Ensure MySQL is running with the quiz database created
2. Place the following JAR files in `WEB-INF/lib/`:
   - `servlet-api.jar`
   - `mysql-connector-j-9.4.0.jar`
   - `jbcrypt-0.4.jar`
   - `gson-2.10.1.jar`
3. Compile servlets: `javac -cp "WEB-INF/lib/*" -d WEB-INF/classes servlet/*.java`
4. Deploy to Tomcat

## Current Functionality

### For Teachers:
- Register/Login as teacher
- Create new quizzes with title, description, time limit, and passing score
- Add questions to quizzes (multiple choice with 4 options or true/false)
- Edit existing quizzes and manage question content
- Activate/deactivate quizzes to control student access
- Delete quizzes (with cascade deletion of questions and attempts)
- View comprehensive analytics: student performance, completion rates, average scores
- Monitor individual student attempts and detailed answer reviews

### For Students:
- Register/Login as student
- Browse available active quizzes with detailed information
- Take quizzes with real-time countdown timer
- Auto-save answers during quiz (no data loss on refresh)
- Submit quizzes manually or automatic submission on timeout
- View detailed results with score, percentage, pass/fail status
- Review all answers with correct/incorrect indicators
- Access complete attempt history with resume capability for in-progress quizzes

## Features Implemented

### Core Functionality ✅
- Complete user authentication system with BCrypt password hashing
- Role-based access control (student/teacher/admin)
- Full quiz lifecycle management (create, edit, activate, delete)
- Dynamic question management with JSON options storage
- Real-time quiz taking with countdown timer
- Comprehensive results and analytics system
- Answer review with detailed feedback

### Technical Features ✅
- Session-based authentication with proper validation
- JSON handling for question options using Gson library
- Auto-save functionality during quiz attempts
- Automatic quiz submission on timeout
- Database integrity with foreign key constraints
- Responsive design with Tailwind CSS
- Cross-browser compatible JavaScript timer

### Security Features ✅
- BCrypt password hashing
- SQL injection prevention with prepared statements
- Session validation on all protected endpoints
- Role-based access control enforcement
- Input validation and sanitization