-- Lesson 22 -- the quiz shell, in SQL.
--
-- The quiz is this lesson's own data (quizzes/village.txt), so this file
-- creates its own tables.  The quiz_ prefix keeps them apart from the
-- village tables.  Portable: MySQL 8+ and SQLite 3.25+.

DROP TABLE IF EXISTS player_answers;
DROP TABLE IF EXISTS quiz_answers;
DROP TABLE IF EXISTS quiz_questions;
DROP TABLE IF EXISTS quiz_feedback;

-- question(Text, Answers, Max): one row per question ...
CREATE TABLE quiz_questions (
    id   INT          PRIMARY KEY,
    text VARCHAR(60)  NOT NULL UNIQUE
);

-- ... and one row per ans(Answer, Points) in its list.
CREATE TABLE quiz_answers (
    question_id INT         NOT NULL,
    answer      VARCHAR(20) NOT NULL,
    points      INT         NOT NULL CHECK (points >= 0),
    PRIMARY KEY (question_id, answer),
    FOREIGN KEY (question_id) REFERENCES quiz_questions (id)
);

-- feedback(Low, High, Message)
CREATE TABLE quiz_feedback (
    low     INT          NOT NULL,
    high    INT          NOT NULL,
    message VARCHAR(60)  NOT NULL,
    PRIMARY KEY (low),
    CHECK (low <= high)
);

-- What one player typed: the lines read during the execution phase.
CREATE TABLE player_answers (
    question_id INT         PRIMARY KEY,
    answer      VARCHAR(20) NOT NULL,
    FOREIGN KEY (question_id, answer) REFERENCES quiz_answers (question_id, answer)
);

-- The setup phase: LOAD DATA from the card box.
INSERT INTO quiz_questions (id, text) VALUES
    (1, 'Who lives in the green house with Teddy?'),
    (2, 'How old is Grandma Rosie?'),
    (3, 'Which snack does nobody like?'),
    (4, 'What kind of animal is Bruno?');

INSERT INTO quiz_answers (question_id, answer, points) VALUES
    (1, 'tom', 0),      (1, 'lily', 0),     (1, 'bruno', 10),
    (2, '7', 0),        (2, '40', 3),       (2, '70', 10),
    (3, 'honey', 0),    (3, 'carrot', 0),   (3, 'broccoli', 10),
    (4, 'rabbit', 0),   (4, 'bear', 10),    (4, 'owl', 0);

INSERT INTO quiz_feedback (low, high, message) VALUES
    (0,  15, 'Come and visit Acorn Village more often!'),
    (16, 30, 'You know the village quite well.'),
    (31, 40, 'You are a true Acorn villager!');

-- The best points of each question: the running max of read_answers/4.
--   question(Text, _, Max)
SELECT q.id, q.text, MAX(a.points) AS max_points
FROM quiz_questions AS q
JOIN quiz_answers AS a ON a.question_id = q.id
GROUP BY q.id, q.text
ORDER BY q.id;

-- The best possible total: total_points(Total).
SELECT SUM(max_points) AS total_points
FROM (SELECT MAX(points) AS max_points
      FROM quiz_answers
      GROUP BY question_id) AS best;

-- CHECK: questions with fewer than two answers -- quiz_problem(too_few_answers(T)).
-- No rows: the cards are fine.
SELECT q.text
FROM quiz_questions AS q
JOIN quiz_answers AS a ON a.question_id = q.id
GROUP BY q.id, q.text
HAVING COUNT(*) < 2;

-- CHECK: every possible score has exactly one feedback -- quiz_problem(no_feedback_for(S))
-- and quiz_problem(two_feedbacks_for(S)).  The scores 0..40 come from a recursive CTE,
-- like between(0, Total, Score).  No rows: the cards are fine.
WITH RECURSIVE scores (score) AS (
    SELECT 0
    UNION ALL
    SELECT score + 1 FROM scores WHERE score < 40
)
SELECT s.score, COUNT(f.low) AS ranges
FROM scores AS s
LEFT JOIN quiz_feedback AS f ON s.score BETWEEN f.low AND f.high
GROUP BY s.score
HAVING COUNT(f.low) <> 1;

-- The execution phase: Teddy plays and types tom, 40, broccoli, bear.
INSERT INTO player_answers (question_id, answer) VALUES
    (1, 'tom'), (2, '40'), (3, 'broccoli'), (4, 'bear');

-- Points for every answer: "You chose 40: 3 points out of 10."
SELECT p.question_id, p.answer, a.points
FROM player_answers AS p
JOIN quiz_answers AS a ON a.question_id = p.question_id AND a.answer = p.answer
ORDER BY p.question_id;

-- The total and its feedback: finish(Out, Score).
--   JOIN feedback ON score BETWEEN low AND high
SELECT t.score, f.message
FROM (SELECT SUM(a.points) AS score
      FROM player_answers AS p
      JOIN quiz_answers AS a ON a.question_id = p.question_id AND a.answer = p.answer) AS t
JOIN quiz_feedback AS f ON t.score BETWEEN f.low AND f.high;

-- A new game, or a new card box: TRUNCATE, like clear_quiz/0 (SQLite has no TRUNCATE).
DELETE FROM player_answers;
SELECT COUNT(*) AS answers_left FROM player_answers;
