-- Lesson 15 -- the picnic puzzle, in SQL.
--
-- Load ../../village/village.sql first (clue 1 reads the likes table).
-- Portable: MySQL 8+ and SQLite 3.44+.
--
-- Generate and test in SQL is a CROSS JOIN (every combination) filtered by
-- WHERE (the clues).  The CTEs filter the snacks and the seats separately
-- before combining them: the same "push the test down" trick as solve/1.

-- How big is the raw search space?  4 seats for each of 4 friends, before
-- "all different":  4^4 = 256 rows.  (Prolog's permutation/2 only ever
-- produces the 4! = 24 orders that are all different.)
WITH seat AS (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4)
SELECT COUNT(*) AS raw_seatings
FROM seat b CROSS JOIN seat e CROSS JOIN seat c CROSS JOIN seat t;

-- ?- solve(Picnic).
WITH
seat AS (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4),
snack AS (SELECT name FROM foods WHERE name <> 'broccoli'),

-- Clue 1, pushed down: every friend brings a different snack they like.
snack_plan AS (
    SELECT b.name AS benny, e.name AS bella, c.name AS coco, t.name AS teddy
    FROM snack b CROSS JOIN snack e CROSS JOIN snack c CROSS JOIN snack t
    WHERE b.name NOT IN (e.name, c.name, t.name)
      AND e.name NOT IN (c.name, t.name)
      AND c.name <> t.name
      AND EXISTS (SELECT 1 FROM likes WHERE animal = 'benny' AND food = b.name)
      AND EXISTS (SELECT 1 FROM likes WHERE animal = 'bella' AND food = e.name)
      AND EXISTS (SELECT 1 FROM likes WHERE animal = 'coco'  AND food = c.name)
      AND EXISTS (SELECT 1 FROM likes WHERE animal = 'teddy' AND food = t.name)
),

-- Every seating where nobody shares a seat: permutation/2.
seat_plan AS (
    SELECT b.n AS benny, e.n AS bella, c.n AS coco, t.n AS teddy
    FROM seat b CROSS JOIN seat e CROSS JOIN seat c CROSS JOIN seat t
    WHERE b.n NOT IN (e.n, c.n, t.n)
      AND e.n NOT IN (c.n, t.n)
      AND c.n <> t.n
),

-- Combine them, and work out where each snack sits.
plan AS (
    SELECT st.benny AS benny_seat, st.bella AS bella_seat,
           st.coco  AS coco_seat,  st.teddy AS teddy_seat,
           sn.benny AS benny_snack, sn.bella AS bella_snack,
           sn.coco  AS coco_snack,  sn.teddy AS teddy_snack,
           CASE 'apple'      WHEN sn.benny THEN st.benny WHEN sn.bella THEN st.bella
                             WHEN sn.coco  THEN st.coco  ELSE st.teddy END AS apple_seat,
           CASE 'carrot'     WHEN sn.benny THEN st.benny WHEN sn.bella THEN st.bella
                             WHEN sn.coco  THEN st.coco  ELSE st.teddy END AS carrot_seat,
           CASE 'honey'      WHEN sn.benny THEN st.benny WHEN sn.bella THEN st.bella
                             WHEN sn.coco  THEN st.coco  ELSE st.teddy END AS honey_seat,
           CASE 'strawberry' WHEN sn.benny THEN st.benny WHEN sn.bella THEN st.bella
                             WHEN sn.coco  THEN st.coco  ELSE st.teddy END AS strawberry_seat
    FROM snack_plan sn CROSS JOIN seat_plan st
)

SELECT benny_seat, benny_snack, bella_seat, bella_snack,
       coco_seat, coco_snack, teddy_seat, teddy_snack
FROM plan
WHERE teddy_seat IN (1, 4)                      -- clue 2
  AND ABS(benny_seat - bella_seat) = 1          -- clue 3
  AND carrot_seat = apple_seat + 1              -- clue 4
  AND honey_seat > strawberry_seat;             -- clue 5
