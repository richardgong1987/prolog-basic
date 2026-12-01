-- Lesson 12 -- Collecting answers, in SQL.
-- Load ../../village/village.sql first.  Portable: MySQL 8+ and SQLite 3.44+.

-- ?- findall(Name, animal(Name, rabbit, _, _), Names).
SELECT name FROM animals WHERE kind = 'rabbit';

-- ?- bagof(Name, Kind^Age^animal(Name, Kind, Age, House), Names).
SELECT house, GROUP_CONCAT(name) AS names FROM animals GROUP BY house;

-- ?- setof(Food, Name^likes(Name, Food), Foods).
SELECT DISTINCT food FROM likes ORDER BY food;

-- ?- setof(Name, likes(Name, Food), Fans).
SELECT food, GROUP_CONCAT(animal ORDER BY animal) AS fans FROM likes GROUP BY food;

-- ?- aggregate_all(count, animal(_, _, _, _), Count).
SELECT COUNT(*) FROM animals;

-- ?- aggregate_all(sum(Age), animal(_, rabbit, Age, _), Total).
SELECT SUM(age) FROM animals WHERE kind = 'rabbit';

-- ?- aggregate_all(max(Age, Name), animal(Name, _, Age, _), max(Age, Name)).
SELECT age, name FROM animals ORDER BY age DESC LIMIT 1;

-- On no rows at all: Prolog gives count 0, sum 0 and *fails* for max.
-- SQL gives COUNT 0, but SUM and MAX are NULL.
SELECT COUNT(*), SUM(age), MAX(age) FROM animals WHERE kind = 'cat';

-- ?- aggregate(count, Name^likes(Name, Food), Fans).
SELECT food, COUNT(*) AS fans FROM likes GROUP BY food;

-- house_size(H, N) :- house(H, _), aggregate_all(count, animal(_, _, _, H), N).
SELECT h.name, COUNT(a.name) AS residents
FROM houses h LEFT JOIN animals a ON a.house = h.name
GROUP BY h.name;

-- crowded_house(H) :- house_size(H, N), N >= 3.
SELECT h.name
FROM houses h LEFT JOIN animals a ON a.house = h.name
GROUP BY h.name
HAVING COUNT(a.name) >= 3;

-- average_age(H, Avg) :- aggregate(count-sum(Age), ..., N-Total), Avg is Total / N.
-- Plain GROUP BY: the empty yellow house has no group.
SELECT house, AVG(age) AS average_age FROM animals GROUP BY house;

-- ?- distinct(Food, likes(_, Food)).
SELECT DISTINCT food FROM likes;

-- ?- limit(3, order_by([desc(Age)], animal(Name, _, Age, _))).
SELECT name, age FROM animals ORDER BY age DESC LIMIT 3;

-- ?- limit(2, offset(1, order_by([desc(Age)], animal(Name, _, Age, _)))).
SELECT name, age FROM animals ORDER BY age DESC LIMIT 2 OFFSET 1;

-- ?- order_by([asc(Kind), desc(Age)], animal(Name, Kind, Age, _)).
SELECT name, kind, age FROM animals ORDER BY kind ASC, age DESC;

-- ?- children(Parent, Children).
-- The closest SQL gets to a list inside one answer is a string.
SELECT parent, GROUP_CONCAT(child ORDER BY child) AS children
FROM parents GROUP BY parent;

-- ?- family_tree(rosie, Tree).
-- No plain-SQL equivalent: a result row cannot hold a nested tree.
