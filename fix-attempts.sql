-- Check current attempts
SELECT id, user_id, quiz_id, status, started_at, submitted_at FROM quiz_attempts;

-- Delete all existing attempts to start fresh
DELETE FROM answers;
DELETE FROM quiz_attempts;

-- Verify the schema
DESCRIBE quiz_attempts;
