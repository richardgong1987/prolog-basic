/*  village.pl -- Acorn Village, the knowledge base used throughout the tutorial.

    The story
    ---------
    Acorn Village has four little houses on two streets.  A family of
    rabbits and a family of bears live there.  Grandma Rosie Rabbit has two
    grown-up children, Tom and Lily, and they have children of their own.
    Papa Bruno Bear lives with his son Teddy.  Everybody has favourite
    snacks -- except Tom, who is always too busy to eat -- and nobody, of
    course, likes broccoli.

        Meadow Lane                          River Road
        +-----------+  +-----------+         +-----------+  +------------+
        | red_house |  | blue_house|         |green_house|  |yellow_house|
        | tom       |  | rosie     |         | bruno     |  |  (empty)   |
        | benny     |  | lily      |         | teddy     |  |            |
        | bella     |  | coco      |         |           |  |            |
        +-----------+  +-----------+         +-----------+  +------------+

        Family tree:      rosie                 bruno
                         /     \                  |
                       tom     lily             teddy
                      /   \      |
                  benny  bella  coco

    How to read this file
    ---------------------
    Read it like a MySQL dump: every predicate is a table and every fact is
    one row.  The same data as real SQL is in village.sql, next to this file.

    Load it with:   swipl village/village.pl
    Then ask:       ?- animal(Name, rabbit, Age, House).
*/

% Lesson 13 lets animals move in, have birthdays and move away.  Prolog
% only allows changing predicates declared dynamic -- think of it as
% GRANT INSERT, UPDATE, DELETE on those two tables.
:- dynamic animal/4, likes/2.

%!  house(?House, ?Street)
%
%   CREATE TABLE houses (name PRIMARY KEY, street).
%   Nobody lives in the yellow house yet.

house(red_house,    meadow_lane).
house(blue_house,   meadow_lane).
house(green_house,  river_road).
house(yellow_house, river_road).

%!  animal(?Name, ?Kind, ?Age, ?House)
%
%   CREATE TABLE animals (name PRIMARY KEY, kind, age,
%                         house REFERENCES houses(name)).

animal(rosie, rabbit, 70, blue_house).    % Grandma Rabbit
animal(tom,   rabbit, 40, red_house).     % Rosie's son
animal(lily,  rabbit, 38, blue_house).    % Rosie's daughter
animal(benny, rabbit, 11, red_house).     % Tom's son
animal(bella, rabbit,  9, red_house).     % Tom's daughter
animal(coco,  rabbit,  6, blue_house).    % Lily's daughter
animal(bruno, bear,   45, green_house).   % Papa Bear
animal(teddy, bear,    7, green_house).   % Bruno's son

%!  parent(?Parent, ?Child)
%
%   CREATE TABLE parents (parent, child, PRIMARY KEY (parent, child)).
%   Rosie's and Bruno's parents live far away, so they have no row here.
%   Prolog has no NULL: a missing fact is how you say "not known here".

parent(rosie, tom).
parent(rosie, lily).
parent(tom,   benny).
parent(tom,   bella).
parent(lily,  coco).
parent(bruno, teddy).

%!  food(?Food, ?Colour)
%
%   CREATE TABLE foods (name PRIMARY KEY, colour).

food(carrot,     orange).
food(apple,      red).
food(strawberry, red).
food(honey,      yellow).
food(broccoli,   green).

%!  likes(?Animal, ?Food)
%
%   Who likes which snack.  Many animals like many foods, so this is the
%   junction table of a many-to-many relationship:
%   CREATE TABLE likes (animal, food, PRIMARY KEY (animal, food)).

likes(rosie, carrot).
likes(lily,  carrot).
likes(lily,  strawberry).
likes(benny, carrot).
likes(benny, apple).
likes(bella, strawberry).
likes(coco,  apple).
likes(coco,  strawberry).
likes(bruno, honey).
likes(teddy, honey).
likes(teddy, apple).
