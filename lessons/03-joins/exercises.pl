/*  Lesson 03 exercises -- Joins: combining facts (≈ JOIN).

    Each exercise is a query saved under a name.  Replace `fail` with your
    query, written exactly as you would type it after ?-.

    Check your work from the repository root:

        swipl -g run_tests -t halt lessons/03-joins/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').


/*  Exercise 3.1 ★  street_of(?Name, ?Street)

    Every animal with the street it lives on.

        SELECT a.name, h.street
        FROM animals a JOIN houses h ON h.name = a.house;
*/

street_of(_Name, _Street) :- fail.          % TODO


/*  Exercise 3.2 ★  carrot_lover(?Name, ?House)

    Every animal that likes carrots, with the house it lives in.

        SELECT a.name, a.house
        FROM likes l JOIN animals a ON a.name = l.animal
        WHERE l.food = 'carrot';
*/

carrot_lover(_Name, _House) :- fail.        % TODO


/*  Exercise 3.3 ★★  housemate(?Name, ?Other)

    Two DIFFERENT animals who live in the same house.  Both orders count:
    if tom-benny is an answer, so is benny-tom.

        SELECT a.name, b.name
        FROM animals a JOIN animals b ON b.house = a.house
        WHERE a.name <> b.name;
*/

housemate(_Name, _Other) :- fail.           % TODO


/*  Exercise 3.4 ★★  river_road_snack(?Food)

    Every food liked by an animal who lives on River Road -- one answer
    per (animal, food) pair, so a food liked by two animals appears twice.
    (Three tables: houses, animals, likes.)
*/

river_road_snack(_Food) :- fail.            % TODO


/*  Exercise 3.5 ★★★  cousin(?Name, ?Cousin)

    Cousins are children of two different parents who are siblings
    (they share a parent of their own).  In the village: Benny and Bella
    are Coco's cousins.  Both orders count.

    Hint: you need parent/2 four times.
*/

cousin(_Name, _Cousin) :- fail.             % TODO


/*  Exercise 3.6 ★★★  street_neighbour(?Name, ?Other)

    Illustration: [README.md#exercise-3-6](README.md#exercise-3-6).

    Two animals who live on the same street but in different houses.
    Both orders count.
*/

street_neighbour(_Name, _Other) :- fail.    % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
