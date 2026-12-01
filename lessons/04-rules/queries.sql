-- Lesson 04 -- Rules are views: every rule in lesson.pl as a SQL VIEW.
-- Load village/village.sql first.  Portable SQL: MySQL 8+ and SQLite 3.44+.

-- lives_on(Name, Street) :- animal(Name, _, _, House), house(House, Street).
DROP VIEW IF EXISTS lives_on;
CREATE VIEW lives_on AS
    SELECT a.name, h.street
    FROM animals a JOIN houses h ON h.name = a.house;

-- grandparent(G, C) :- parent(G, P), parent(P, C).
DROP VIEW IF EXISTS grandparents;
CREATE VIEW grandparents AS
    SELECT p1.parent AS grandparent, p2.child AS grandchild
    FROM parents p1 JOIN parents p2 ON p2.parent = p1.child;

-- sibling(Name, Other) :- parent(P, Name), parent(P, Other), Name \== Other.
DROP VIEW IF EXISTS siblings;
CREATE VIEW siblings AS
    SELECT p1.child AS name, p2.child AS other
    FROM parents p1 JOIN parents p2
      ON p2.parent = p1.parent AND p2.child <> p1.child;

-- age_next_year(Name, NextAge) :- animal(Name, _, Age, _), NextAge is Age + 1.
DROP VIEW IF EXISTS age_next_year;
CREATE VIEW age_next_year AS
    SELECT name, age + 1 AS next_age FROM animals;

-- apple_party_guest(Name) :- lives_on(Name, river_road).
-- apple_party_guest(Name) :- likes(Name, apple).
DROP VIEW IF EXISTS apple_party_guests;
CREATE VIEW apple_party_guests AS
    SELECT name FROM lives_on WHERE street = 'river_road'
    UNION ALL
    SELECT animal FROM likes WHERE food = 'apple';

-- birthday_guest(bruno).
-- birthday_guest(Name) :- animal(Name, _, _, blue_house), Name \== rosie.
DROP VIEW IF EXISTS birthday_guests;
CREATE VIEW birthday_guests AS
    SELECT 'bruno' AS name
    UNION ALL
    SELECT name FROM animals WHERE house = 'blue_house' AND name <> 'rosie';

-- ?- lives_on(Name, river_road).
SELECT name FROM lives_on WHERE street = 'river_road';

-- ?- lives_on(teddy, Street).
SELECT street FROM lives_on WHERE name = 'teddy';

-- ?- grandparent(rosie, Grandchild).
SELECT grandchild FROM grandparents WHERE grandparent = 'rosie';

-- ?- grandparent(Grandparent, coco).
SELECT grandparent FROM grandparents WHERE grandchild = 'coco';

-- ?- sibling(Name, Other).
SELECT name, other FROM siblings;

-- ?- apple_party_guest(Name).                (teddy twice: UNION ALL)
SELECT name FROM apple_party_guests;

-- ?- distinct(Name, apple_party_guest(Name)).
SELECT DISTINCT name FROM apple_party_guests;

-- ?- birthday_guest(Name).
SELECT name FROM birthday_guests;

-- ?- age_next_year(Who, 10).
SELECT name FROM age_next_year WHERE next_age = 10;
