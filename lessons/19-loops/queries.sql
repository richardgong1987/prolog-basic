-- Lesson 19 -- Loops, in SQL.
--
-- Load ../../village/village.sql first.  Portable: MySQL 8+ and SQLite 3.44+.
-- Plain SQL has no REPEAT or WHILE: a loop that makes rows is a
-- recursive common table expression (WITH RECURSIVE).  REPEAT ... UNTIL,
-- WHILE ... DO and cursor loops live in stored procedures (MySQL), which
-- SQLite does not have; README.md shows them as text only.

-- ?- closing_countdown(10).            count down from 10 to 1
WITH RECURSIVE countdown(n) AS (
    SELECT 10
    UNION ALL
    SELECT n - 1 FROM countdown WHERE n > 1
)
SELECT n FROM countdown;

-- ?- sum_to(100, Sum).                 1 + 2 + ... + 100
WITH RECURSIVE numbers(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 100
)
SELECT SUM(n) AS total FROM numbers;

-- ?- print_squares(6, 12).             exercise 19.2
WITH RECURSIVE numbers(n) AS (
    SELECT 6
    UNION ALL
    SELECT n + 1 FROM numbers WHERE n < 12
)
SELECT n, n * n AS square FROM numbers;

-- ?- print_bears.                      exercise 19.1: one row per bear
-- A SELECT is already a "for every row" loop: no repeat, no fail.
SELECT CONCAT(name, ' is a bear') AS line FROM animals WHERE kind = 'bear';

-- ?- forall(animal(N, bear, _, _), likes(N, honey)).
-- "For every bear: does the bear like honey?" = "no bear fails to".
SELECT NOT EXISTS (
    SELECT 1 FROM animals a
    WHERE a.kind = 'bear'
      AND NOT EXISTS (SELECT 1 FROM likes l
                      WHERE l.animal = a.name AND l.food = 'honey')
) AS every_bear_likes_honey;
