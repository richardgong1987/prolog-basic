-- Lesson 13 -- Changing the database, in SQL.
-- Load ../../village/village.sql first.  Portable: MySQL 8+ and SQLite 3.44+.
--
-- Everything runs inside a transaction that is rolled back at the end, so
-- this file can be run again and again -- like snapshot/1 in Prolog.

BEGIN;

-- ?- assertz(animal(daisy, rabbit, 0, blue_house)).
INSERT INTO animals (name, kind, age, house) VALUES ('daisy', 'rabbit', 0, 'blue_house');

-- ?- assertz(likes(tom, honey)).
INSERT INTO likes (animal, food) VALUES ('tom', 'honey');

-- ?- retract(likes(tom, honey)).
DELETE FROM likes WHERE animal = 'tom' AND food = 'honey';

-- ?- retractall(likes(teddy, _)).
DELETE FROM likes WHERE animal = 'teddy';

-- ?- birthday(teddy).
UPDATE animals SET age = age + 1 WHERE name = 'teddy';

SELECT name, age FROM animals WHERE name IN ('daisy', 'teddy');
SELECT COUNT(*) AS likes_rows FROM likes;

ROLLBACK;

-- After the rollback the village is back to its story:
SELECT COUNT(*) AS animals_rows FROM animals;

-- ?- retract(animal(teddy, _, _, _)).
-- Prolog lets you do this and leaves parent(bruno, teddy) behind.  With
-- foreign keys enforced, SQL refuses instead:
--   MySQL:  ERROR 1451 (23000): Cannot delete or update a parent row:
--           a foreign key constraint fails ...
--   SQLite (after PRAGMA foreign_keys = ON):  FOREIGN KEY constraint failed
-- DELETE FROM animals WHERE name = 'teddy';
