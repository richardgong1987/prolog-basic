-- Lesson 14 -- Text: atoms, strings and output, in SQL.
--
-- Load ../../village/village.sql first.  Portable: MySQL 8+ and SQLite 3.44+
-- (SQLite gained CONCAT and CONCAT_WS in 3.44).

-- ?- name_tag(Name, Tag).                     (lesson.pl)
SELECT name,
       CONCAT(UPPER(SUBSTR(name, 1, 1)), SUBSTR(name, 2),
              ' the ', kind, ' (', age, ')') AS tag
FROM animals;

-- ?- name_contains(Name, b).                  sub_atom(Name, _, _, _, b)
SELECT name FROM animals WHERE name LIKE '%b%';

-- ?- animal(Name, _, _, _), sub_atom(Name, 0, 1, _, b).      starts with b
SELECT name FROM animals WHERE name LIKE 'b%';

-- ?- animal(Name, _, _, _), sub_atom(Name, _, 1, 0, y).      ends with y
SELECT name FROM animals WHERE name LIKE '%y';

-- ?- sub_atom(rabbit, Before, 1, After, b).
-- INSTR counts from 1 and finds only the first b;
-- sub_atom counts from 0 and enumerates every b on backtracking.
SELECT INSTR('rabbit', 'b') AS first_position;

-- ?- atom_length(Name, Len).
SELECT name, LENGTH(name) AS len FROM animals;

-- ?- upcase_atom(rosie, U).
SELECT UPPER('rosie') AS u;

-- ?- pretty_place(blue_house, P).   (only the "split on _" half: SQL has no
-- portable way to capitalise every word)
SELECT name, REPLACE(name, '_', ' ') AS words FROM houses;

-- ?- atomic_list_concat([Name, House, Street], ', ', Line).
SELECT CONCAT_WS(', ', a.name, a.house, h.street) AS line
FROM animals a JOIN houses h ON h.name = a.house;
