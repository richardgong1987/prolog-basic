-- Lesson 16 -- finding routes, in SQL.
--
-- The map is this lesson's own data (lesson.pl), so this file creates its
-- own tables.  Portable: MySQL 8+ and SQLite 3.44+.
--
-- MySQL note: a recursive CTE takes its column types from the first
-- (non-recursive) SELECT.  'red_house' alone would be a 9-character column
-- and longer names would not fit, hence the CASTs.

DROP VIEW IF EXISTS connected;
DROP TABLE IF EXISTS lanes;
DROP TABLE IF EXISTS places;

-- place(Place)
CREATE TABLE places (
    name VARCHAR(20) PRIMARY KEY
);

-- lane(Here, There, Minutes)
CREATE TABLE lanes (
    here    VARCHAR(20) NOT NULL,
    there   VARCHAR(20) NOT NULL,
    minutes INT         NOT NULL,
    PRIMARY KEY (here, there),
    FOREIGN KEY (here)  REFERENCES places (name),
    FOREIGN KEY (there) REFERENCES places (name)
);

INSERT INTO places (name) VALUES
    ('red_house'), ('blue_house'), ('green_house'), ('yellow_house'),
    ('well'), ('bakery'), ('pond'), ('bridge'), ('island');

INSERT INTO lanes (here, there, minutes) VALUES
    ('red_house',   'blue_house',   2),
    ('red_house',   'well',         3),
    ('blue_house',  'bakery',       4),
    ('well',        'bakery',       2),
    ('well',        'pond',         5),
    ('bakery',      'bridge',       6),
    ('pond',        'bridge',       2),
    ('pond',        'yellow_house', 7),
    ('bridge',      'green_house',  2),
    ('green_house', 'yellow_house', 1);

-- connected(Here, There, Minutes): both directions, a UNION ALL view.
CREATE VIEW connected AS
    SELECT here, there, minutes FROM lanes
    UNION ALL
    SELECT there, here, minutes FROM lanes;

-- ?- reachable(red_house, Place).        (tabled)
-- UNION, not UNION ALL: a row already found is not added again, so the
-- recursion stops even though the map has cycles.  That is what tabling
-- does in Prolog.
WITH RECURSIVE reachable (place) AS (
    SELECT CAST('red_house' AS CHAR(20))
    UNION
    SELECT c.there
    FROM reachable r JOIN connected c ON c.here = r.place
)
SELECT place FROM reachable ORDER BY place;

-- ?- place(P), \+ reachable(red_house, P).
WITH RECURSIVE reachable (place) AS (
    SELECT CAST('red_house' AS CHAR(20))
    UNION
    SELECT c.there
    FROM reachable r JOIN connected c ON c.here = r.place
)
SELECT name FROM places WHERE name NOT IN (SELECT place FROM reachable);

-- ?- route(red_house, green_house, Route, Minutes).
-- The path travels along as a comma-separated string; the INSTR test is
-- the "\+ memberchk(Next, Visited)" cycle check.
WITH RECURSIVE routes (place, path, minutes) AS (
    SELECT CAST('red_house' AS CHAR(20)), CAST('red_house' AS CHAR(200)), 0
    UNION ALL
    SELECT c.there, CONCAT(r.path, ',', c.there), r.minutes + c.minutes
    FROM routes r JOIN connected c ON c.here = r.place
    WHERE INSTR(CONCAT(',', r.path, ','), CONCAT(',', c.there, ',')) = 0
)
SELECT path, minutes FROM routes
WHERE place = 'green_house'
ORDER BY minutes;

-- ?- aggregate_all(min(M, R), route(red_house, green_house, R, M), Min).
WITH RECURSIVE routes (place, path, minutes) AS (
    SELECT CAST('red_house' AS CHAR(20)), CAST('red_house' AS CHAR(200)), 0
    UNION ALL
    SELECT c.there, CONCAT(r.path, ',', c.there), r.minutes + c.minutes
    FROM routes r JOIN connected c ON c.here = r.place
    WHERE INSTR(CONCAT(',', r.path, ','), CONCAT(',', c.there, ',')) = 0
)
SELECT path, minutes FROM routes
WHERE place = 'green_house'
ORDER BY minutes
LIMIT 1;

-- ?- distance(red_house, Place, Minutes).   (tabled with min)
-- Every simple route from red_house, grouped by where it ends.
WITH RECURSIVE routes (place, path, minutes) AS (
    SELECT CAST('red_house' AS CHAR(20)), CAST('red_house' AS CHAR(200)), 0
    UNION ALL
    SELECT c.there, CONCAT(r.path, ',', c.there), r.minutes + c.minutes
    FROM routes r JOIN connected c ON c.here = r.place
    WHERE INSTR(CONCAT(',', r.path, ','), CONCAT(',', c.there, ',')) = 0
)
SELECT place, MIN(minutes) AS distance
FROM routes
WHERE place <> 'red_house'
GROUP BY place
ORDER BY place;
