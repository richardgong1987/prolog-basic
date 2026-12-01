/*  Lesson 12 exercises -- Collecting answers (≈ GROUP BY).

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/12-aggregation/exercises.pl

    You may use the rules in lesson.pl.  You may also add helper
    predicates of your own.  Stuck?  Compare with solutions.pl -- after a
    real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 12.1 ★  rabbit_names(-Names)

    Names is the list of all rabbits, in fact order.

        SELECT name FROM animals WHERE kind = 'rabbit';

        ?- rabbit_names(L).    L = [rosie, tom, lily, benny, bella, coco].
*/

rabbit_names(_Names) :- fail.      % TODO


/*  Exercise 12.2 ★  food_fan_count(?Food, ?Count)

    Illustration: [README.md#exercise-12-2](README.md#exercise-12-2).

    How many animals like each food.  Every food must appear, broccoli
    with 0.

        SELECT f.name, COUNT(l.animal) FROM foods f
        LEFT JOIN likes l ON l.food = f.name GROUP BY f.name;
*/

food_fan_count(_Food, _Count) :- fail.   % TODO


/*  Exercise 12.3 ★★  house_members(?House, ?Names)

    Names is the sorted list of the animals living in House.  One answer
    per house; the empty yellow house has no answer.  Decide which
    variables need ^.

        ?- house_members(red_house, L).    L = [bella, benny, tom].
*/

house_members(_House, _Names) :- fail.   % TODO


/*  Exercise 12.4 ★★  street_population(?Street, ?Count)

    How many animals live on each street.  Each street appears exactly
    once:  meadow_lane-6  and  river_road-2.

        SELECT h.street, COUNT(*) FROM houses h
        JOIN animals a ON a.house = h.name GROUP BY h.street;
*/

street_population(_Street, _Count) :- fail.   % TODO


/*  Exercise 12.5 ★★  second_oldest(-Name)

    The second-oldest animal in the village.

        SELECT name FROM animals ORDER BY age DESC LIMIT 1 OFFSET 1;
*/

second_oldest(_Name) :- fail.      % TODO


/*  Exercise 12.6 ★★★  descendant_count(?Name, ?Count)

    For every animal: how many descendants (children, grandchildren, ...)
    it has in the village.  Every animal appears, the youngest ones with 0.
    You will need a recursive helper predicate (lesson 08) -- give it a
    name of your own.

        ?- descendant_count(rosie, N).     N = 5.
        ?- descendant_count(benny, N).     N = 0.
*/

descendant_count(_Name, _Count) :- fail.   % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
