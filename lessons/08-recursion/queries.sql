-- Lesson 08 -- Recursion, in SQL.
-- Load village/village.sql first.  Portable SQL: MySQL 8+ and SQLite 3.44+.

-- ancestor(A, D) :- parent(A, D).
-- ancestor(A, D) :- parent(A, C), ancestor(C, D).
-- ?- ancestor(Who, coco).
WITH RECURSIVE ancestors (ancestor, descendant) AS (
    SELECT parent, child FROM parents                    -- base case
    UNION ALL
    SELECT p.parent, a.descendant                        -- recursive case
    FROM parents p JOIN ancestors a ON a.ancestor = p.child
)
SELECT ancestor FROM ancestors WHERE descendant = 'coco';

-- ancestor_at(A, D, 1) :- parent(A, D).
-- ancestor_at(A, D, N) :- parent(A, C), ancestor_at(C, D, M), N is M + 1.
-- ?- ancestor_at(rosie, Who, N).
WITH RECURSIVE ancestors (ancestor, descendant, generations) AS (
    SELECT parent, child, 1 FROM parents
    UNION ALL
    SELECT p.parent, a.descendant, a.generations + 1
    FROM parents p JOIN ancestors a ON a.ancestor = p.child
)
SELECT descendant, generations FROM ancestors WHERE ancestor = 'rosie';

-- tells/2 is extra data for this lesson only.
DROP TABLE IF EXISTS tells;
CREATE TABLE tells (
    teller   VARCHAR(20) NOT NULL,
    listener VARCHAR(20) NOT NULL,
    PRIMARY KEY (teller, listener)
);
INSERT INTO tells (teller, listener) VALUES
    ('rosie', 'lily'), ('lily', 'coco'), ('coco', 'rosie'),
    ('coco', 'teddy'), ('teddy', 'bruno');

-- :- table hears/2.
-- hears(T, L) :- tells(T, L).
-- hears(T, L) :- tells(T, M), hears(M, L).
-- ?- hears(rosie, Who).
-- UNION (not UNION ALL) throws away rows already found, so the cycle
-- rosie -> lily -> coco -> rosie stops producing new rows and the query
-- ends -- exactly what tabling does.  With UNION ALL it would never end.
WITH RECURSIVE hears (teller, listener) AS (
    SELECT teller, listener FROM tells
    UNION
    SELECT t.teller, h.listener
    FROM tells t JOIN hears h ON h.teller = t.listener
)
SELECT listener FROM hears WHERE teller = 'rosie';

DROP TABLE tells;
