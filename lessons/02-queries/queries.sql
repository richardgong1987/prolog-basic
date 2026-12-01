-- Lesson 02 -- Asking questions: the SQL twin of every query in README.md.
-- Load village/village.sql first.  Portable SQL: MySQL 8+ and SQLite 3.44+.

-- photo(Taker, Subject): the extra table from lesson.pl.
DROP TABLE IF EXISTS photos;
CREATE TABLE photos (
    taker   VARCHAR(20) NOT NULL,
    subject VARCHAR(20) NOT NULL,
    PRIMARY KEY (taker, subject)
);
INSERT INTO photos (taker, subject) VALUES
    ('benny', 'teddy'),
    ('coco',  'coco'),
    ('bella', 'benny'),
    ('teddy', 'teddy'),
    ('lily',  'coco');

-- ?- animal(teddy, Kind, Age, House).
SELECT kind, age, house FROM animals WHERE name = 'teddy';

-- ?- animal(Name, rabbit, Age, House).
SELECT name, age, house FROM animals WHERE kind = 'rabbit';

-- ?- animal(Name, bear, _, _).
SELECT name FROM animals WHERE kind = 'bear';

-- ?- animal(teddy, _, _, _).
SELECT EXISTS (SELECT 1 FROM animals WHERE name = 'teddy') AS answer;

-- ?- photo(Who, Who).
SELECT taker FROM photos WHERE taker = subject;

-- ?- parent(X, X).
SELECT parent FROM parents WHERE parent = child;

-- ?- animal(Name, rabbit, Age, _), Age > 10, Age < 50.
SELECT name, age FROM animals WHERE kind = 'rabbit' AND age > 10 AND age < 50;

-- ?- food(Food, Colour), Colour \== red.
SELECT name, colour FROM foods WHERE colour <> 'red';

-- ?- animal(Name, _, _, _), Name @< c.
SELECT name FROM animals WHERE name < 'c';
