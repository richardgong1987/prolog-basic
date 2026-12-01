/*  Lesson 10 -- Negation and the closed world.

    Every rule here says "there is no such fact".  In SQL terms each one
    is a NOT EXISTS (or a LEFT JOIN ... IS NULL); queries.sql has the SQL.

    Load it with:   swipl lessons/10-negation/lesson.pl
*/

:- ensure_loaded('../../village/village').

%!  empty_house(?House)
%
%   SELECT h.name FROM houses h
%   WHERE NOT EXISTS (SELECT 1 FROM animals a WHERE a.house = h.name);

empty_house(House) :-
    house(House, _),
    \+ animal(_, _, _, House).

%!  likes_nothing(?Name)
%
%   The classic anti-join:
%   SELECT a.name FROM animals a
%   LEFT JOIN likes l ON l.animal = a.name
%   WHERE l.animal IS NULL;

likes_nothing(Name) :-
    animal(Name, _, _, _),
    \+ likes(Name, _).

%!  unloved_food(?Food)
%
%   SELECT f.name FROM foods f
%   WHERE NOT EXISTS (SELECT 1 FROM likes l WHERE l.food = f.name);

unloved_food(Food) :-
    food(Food, _),
    \+ likes(_, Food).

%!  oldest_generation(?Name)
%
%   Animals whose parents are not in the village.  Where SQL would test
%   parent_id IS NULL, Prolog tests that no parent/2 fact exists.

oldest_generation(Name) :-
    animal(Name, _, _, _),
    \+ parent(_, Name).

%!  likes_every_red_food(?Name)
%
%   "For every red food, Name likes it" -- relational division.  SQL can
%   only say FOR ALL as a double negative:
%   SELECT a.name FROM animals a WHERE NOT EXISTS (
%     SELECT 1 FROM foods f WHERE f.colour = 'red' AND NOT EXISTS (
%       SELECT 1 FROM likes l WHERE l.animal = a.name AND l.food = f.name));

likes_every_red_food(Name) :-
    animal(Name, _, _, _),
    forall(food(Food, red), likes(Name, Food)).
