-- Lesson 10 -- Negation and the closed world, in SQL.
-- Load ../../village/village.sql first.  Portable: MySQL 8+ and SQLite 3.44+.

-- ?- \+ likes(tom, _).
SELECT NOT EXISTS (SELECT 1 FROM likes WHERE animal = 'tom') AS answer;

-- empty_house(H) :- house(H, _), \+ animal(_, _, _, H).
SELECT h.name FROM houses h
WHERE NOT EXISTS (SELECT 1 FROM animals a WHERE a.house = h.name);

-- likes_nothing(N) :- animal(N, _, _, _), \+ likes(N, _).
-- The same anti-join written as LEFT JOIN ... IS NULL:
SELECT a.name
FROM animals a LEFT JOIN likes l ON l.animal = a.name
WHERE l.animal IS NULL;

-- unloved_food(F) :- food(F, _), \+ likes(_, F).
SELECT f.name FROM foods f
WHERE NOT EXISTS (SELECT 1 FROM likes l WHERE l.food = f.name);

-- oldest_generation(N) :- animal(N, _, _, _), \+ parent(_, N).
SELECT a.name FROM animals a
WHERE NOT EXISTS (SELECT 1 FROM parents p WHERE p.child = a.name);

-- The wrong order:  ?- \+ likes(N, _), animal(N, _, _, _).
-- An UNcorrelated NOT EXISTS asks "is the likes table empty?" -- no rows.
SELECT a.name FROM animals a
WHERE NOT EXISTS (SELECT 1 FROM likes);

-- likes_every_red_food(N) :-
--     animal(N, _, _, _), forall(food(F, red), likes(N, F)).
-- FOR ALL as a double negative (relational division):
SELECT a.name FROM animals a
WHERE NOT EXISTS (
    SELECT 1 FROM foods f
    WHERE f.colour = 'red'
      AND NOT EXISTS (SELECT 1 FROM likes l
                      WHERE l.animal = a.name AND l.food = f.name));

-- Vacuous truth: there are no purple foods, so everybody "likes every
-- purple food" -- in SQL exactly as in Prolog.
SELECT a.name FROM animals a
WHERE NOT EXISTS (
    SELECT 1 FROM foods f
    WHERE f.colour = 'purple'
      AND NOT EXISTS (SELECT 1 FROM likes l
                      WHERE l.animal = a.name AND l.food = f.name));

-- The NULL trap.  NOT IN works while the list has no NULL ...
SELECT name FROM foods WHERE name NOT IN (SELECT food FROM likes);

-- ... and silently returns nothing once a single NULL sneaks in, because
-- 'broccoli' <> NULL is UNKNOWN, not TRUE.  Prolog has no NULL, so it has
-- no such trap.
SELECT name FROM foods WHERE name NOT IN (SELECT food FROM likes UNION ALL SELECT NULL);
