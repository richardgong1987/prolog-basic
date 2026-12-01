-- Lesson 03 -- Joins: the SQL twin of every query in README.md.
-- Load village/village.sql first.  Portable SQL: MySQL 8+ and SQLite 3.44+.

-- ?- animal(Name, _, _, House), house(House, Street).
SELECT a.name, a.house, h.street
FROM animals a JOIN houses h ON h.name = a.house;

-- ?- animal(Name, _, _, House), house(House, meadow_lane).
SELECT a.name, a.house
FROM animals a JOIN houses h ON h.name = a.house
WHERE h.street = 'meadow_lane';

-- ?- likes(Name, Food), food(Food, red).
SELECT l.animal, l.food
FROM likes l JOIN foods f ON f.name = l.food
WHERE f.colour = 'red';

-- ?- house(House, river_road), animal(Name, _, _, House), likes(Name, Food).
SELECT h.name, a.name, l.food
FROM houses h
JOIN animals a ON a.house = h.name
JOIN likes   l ON l.animal = a.name
WHERE h.street = 'river_road';

-- ?- animal(Name, rabbit, _, House), house(House, meadow_lane),
--    likes(Name, Food), food(Food, red).
SELECT a.name, a.house, l.food
FROM animals a
JOIN houses h ON h.name = a.house
JOIN likes  l ON l.animal = a.name
JOIN foods  f ON f.name = l.food
WHERE a.kind = 'rabbit' AND h.street = 'meadow_lane' AND f.colour = 'red';

-- ?- animal(benny, _, _, House), animal(Other, _, _, House), Other \== benny.
SELECT b.house, o.name
FROM animals b JOIN animals o ON o.house = b.house
WHERE b.name = 'benny' AND o.name <> 'benny';

-- ?- parent(Grandma, Parent), parent(Parent, coco).
SELECT p1.parent, p1.child
FROM parents p1 JOIN parents p2 ON p2.parent = p1.child
WHERE p2.child = 'coco';

-- ?- animal(Name, _, _, House), (House = red_house ; House = green_house).
SELECT name, house FROM animals WHERE house = 'red_house' OR house = 'green_house';

-- ?- house(House, meadow_lane), food(Food, red).
SELECT h.name, f.name FROM houses h CROSS JOIN foods f
WHERE h.street = 'meadow_lane' AND f.colour = 'red';

-- ?- likes(Name, _Food), food(_Food, red).      (coco twice: no DISTINCT)
SELECT l.animal FROM likes l JOIN foods f ON f.name = l.food WHERE f.colour = 'red';

-- ?- house(_House, river_road), animal(Name, _, _, _House).
SELECT a.name FROM houses h JOIN animals a ON a.house = h.name
WHERE h.street = 'river_road';
