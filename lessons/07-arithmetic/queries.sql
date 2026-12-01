-- Lesson 07 -- Arithmetic, in SQL.
-- Load village/village.sql first.  Portable SQL: MySQL 8+ and SQLite 3.44+.
--
-- Careful: integer division differs.  -7 / 2 is -3 in SQLite but -3.5000 in
-- MySQL (MySQL writes integer division as -7 DIV 2).  The queries below
-- avoid it so both engines print the same thing.

-- age_in_months(Name, Months) :- animal(Name, _, Age, _), Months is Age * 12.
SELECT name, age * 12 AS months FROM animals;

-- ?- age_in_months(Who, 84).        (filter on a computed value)
SELECT name FROM animals WHERE age * 12 = 84;

-- ?- years_until(Who, 10, Years).
SELECT name, 10 - age AS years FROM animals WHERE 10 - age >= 0;

-- age_gap(Parent, Child, Gap)
SELECT p.parent, p.child, a.age - c.age AS gap
FROM parents p
JOIN animals a ON a.name = p.parent
JOIN animals c ON c.name = p.child;

-- ?- animal(N, _, A, _), A mod 2 =:= 1.     (odd ages)
SELECT name, age FROM animals WHERE age % 2 = 1;

-- ?- between(1, 5, X).     SQL has no between-generator; a recursive CTE counts.
WITH RECURSIVE numbers (x) AS (
    SELECT 1
    UNION ALL
    SELECT x + 1 FROM numbers WHERE x < 5
)
SELECT x FROM numbers;
