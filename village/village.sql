-- village.sql -- Acorn Village as a SQL database.
--
-- The same data as village.pl: one table per predicate, one row per fact.
-- Portable SQL: runs on MySQL 8+ and on SQLite 3.44+.
-- How to load it: docs/running.md, section "Running the SQL side".

DROP TABLE IF EXISTS likes;
DROP TABLE IF EXISTS foods;
DROP TABLE IF EXISTS parents;
DROP TABLE IF EXISTS animals;
DROP TABLE IF EXISTS houses;

-- house(House, Street)
CREATE TABLE houses (
    name   VARCHAR(20) PRIMARY KEY,
    street VARCHAR(20) NOT NULL
);

-- animal(Name, Kind, Age, House)
CREATE TABLE animals (
    name  VARCHAR(20) PRIMARY KEY,
    kind  VARCHAR(20) NOT NULL,
    age   INT         NOT NULL,
    house VARCHAR(20) NOT NULL,
    FOREIGN KEY (house) REFERENCES houses (name)
);

-- parent(Parent, Child)
CREATE TABLE parents (
    parent VARCHAR(20) NOT NULL,
    child  VARCHAR(20) NOT NULL,
    PRIMARY KEY (parent, child),
    FOREIGN KEY (parent) REFERENCES animals (name),
    FOREIGN KEY (child)  REFERENCES animals (name)
);

-- food(Food, Colour)
CREATE TABLE foods (
    name   VARCHAR(20) PRIMARY KEY,
    colour VARCHAR(20) NOT NULL
);

-- likes(Animal, Food): the junction table of a many-to-many relationship.
CREATE TABLE likes (
    animal VARCHAR(20) NOT NULL,
    food   VARCHAR(20) NOT NULL,
    PRIMARY KEY (animal, food),
    FOREIGN KEY (animal) REFERENCES animals (name),
    FOREIGN KEY (food)   REFERENCES foods (name)
);

INSERT INTO houses (name, street) VALUES
    ('red_house',    'meadow_lane'),
    ('blue_house',   'meadow_lane'),
    ('green_house',  'river_road'),
    ('yellow_house', 'river_road');     -- nobody lives here yet

INSERT INTO animals (name, kind, age, house) VALUES
    ('rosie', 'rabbit', 70, 'blue_house'),    -- Grandma Rabbit
    ('tom',   'rabbit', 40, 'red_house'),     -- Rosie's son
    ('lily',  'rabbit', 38, 'blue_house'),    -- Rosie's daughter
    ('benny', 'rabbit', 11, 'red_house'),     -- Tom's son
    ('bella', 'rabbit',  9, 'red_house'),     -- Tom's daughter
    ('coco',  'rabbit',  6, 'blue_house'),    -- Lily's daughter
    ('bruno', 'bear',   45, 'green_house'),   -- Papa Bear
    ('teddy', 'bear',    7, 'green_house');   -- Bruno's son

-- Rosie's and Bruno's parents live far away: no rows, rather than NULLs.
INSERT INTO parents (parent, child) VALUES
    ('rosie', 'tom'),
    ('rosie', 'lily'),
    ('tom',   'benny'),
    ('tom',   'bella'),
    ('lily',  'coco'),
    ('bruno', 'teddy');

INSERT INTO foods (name, colour) VALUES
    ('carrot',     'orange'),
    ('apple',      'red'),
    ('strawberry', 'red'),
    ('honey',      'yellow'),
    ('broccoli',   'green');

INSERT INTO likes (animal, food) VALUES
    ('rosie', 'carrot'),
    ('lily',  'carrot'),
    ('lily',  'strawberry'),
    ('benny', 'carrot'),
    ('benny', 'apple'),
    ('bella', 'strawberry'),
    ('coco',  'apple'),
    ('coco',  'strawberry'),
    ('bruno', 'honey'),
    ('teddy', 'honey'),
    ('teddy', 'apple');
