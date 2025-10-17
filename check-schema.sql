-- Show the exact table structure
SHOW CREATE TABLE quiz_attempts;

-- Check what values are actually in the status column
SELECT DISTINCT status FROM quiz_attempts;

-- Check the ENUM definition
SELECT COLUMN_TYPE 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'quiz_attempts' 
AND COLUMN_NAME = 'status';
