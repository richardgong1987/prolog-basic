-- Lesson 17 -- Operators, in SQL.
-- Load village/village.sql first.  Portable SQL: SQLite 3.44+ and MySQL 8.0.31+
-- (INTERSECT and EXCEPT arrived in MySQL 8.0.31).
--
-- SQL cannot declare new operators, so this file shows the two things it
-- shares with the lesson: a precedence table, and the set operators.

-- Section 2: * holds tighter than +, as 400 holds tighter than 500 in Prolog.
SELECT 1 + 2 * 3;               -- 7
SELECT (1 + 2) * 3;             -- 9

-- Section 3: minus groups to the left, like Prolog's yfx.
SELECT 10 - 4 - 3;              -- 3

-- Section 3: SQL chains comparisons and compares the 0/1 result.
-- Prolog's < is xfx, so  1 < 2 < 3  is a syntax error there instead.
SELECT 1 < 2 < 3;               -- 1
SELECT 3 > 2 > 1;               -- 0, because 3 > 2 is 1, and 1 > 1 is false

-- AND before OR, like , (1000) before ; (1100).
SELECT 1 OR 0 AND 0;            -- 1
SELECT (1 OR 0) AND 0;          -- 0

-- Section 7:  ?- X holds coco and teddy.
SELECT food FROM likes WHERE animal = 'coco'
INTERSECT
SELECT food FROM likes WHERE animal = 'teddy';

-- ?- X holds coco or teddy.          (UNION drops the second apple;
--                                      UNION ALL is first_try_or/3)
SELECT food FROM likes WHERE animal = 'coco'
UNION
SELECT food FROM likes WHERE animal = 'teddy'
ORDER BY food;

-- ?- X holds lily minus coco.
SELECT food FROM likes WHERE animal = 'lily'
EXCEPT
SELECT food FROM likes WHERE animal = 'coco';

-- ?- X holds coco and teddy or lily.
-- SQLite reads compound SELECTs strictly left to right; standard SQL does
-- INTERSECT first.  Here both give (coco INTERSECT teddy) UNION lily.
SELECT food FROM likes WHERE animal = 'coco'
INTERSECT
SELECT food FROM likes WHERE animal = 'teddy'
UNION
SELECT food FROM likes WHERE animal = 'lily'
ORDER BY food;

-- ?- X holds coco and (teddy or lily).    SQL needs a subquery for the brackets.
SELECT food FROM likes WHERE animal = 'coco'
INTERSECT
SELECT food FROM (
    SELECT food FROM likes WHERE animal = 'teddy'
    UNION
    SELECT food FROM likes WHERE animal = 'lily'
) AS teddy_or_lily
ORDER BY food;
