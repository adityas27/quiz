-- Check what's in the questions table
SELECT id, quiz_id, question_text, question_type, options, correct_answer 
FROM questions 
ORDER BY quiz_id, id;

-- If you see the options are stored correctly as JSON like:
-- ["Option A","Option B","Option C","Option D"]
-- Then the parsing should work

-- If options are NULL or empty, you need to re-add questions
