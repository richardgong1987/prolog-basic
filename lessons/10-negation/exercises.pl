/*  Lesson 10 exercises -- Negation and the closed world.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/10-negation/exercises.pl

    You may use the rules in lesson.pl.  You may also add helper
    predicates of your own.  Stuck?  Compare with solutions.pl -- after a
    real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 10.1 ★  childless(?Name)

    Animals who have no children in the village.

        SELECT a.name FROM animals a
        WHERE NOT EXISTS (SELECT 1 FROM parents p WHERE p.parent = a.name);

    Expected, in fact order: benny, bella, coco, teddy.
*/

childless(_Name) :- fail.          % TODO


/*  Exercise 10.2 ★  skips_carrots(?Name)

    Animals who do not like carrots.

    Expected, in fact order: tom, bella, coco, bruno, teddy.
*/

skips_carrots(_Name) :- fail.      % TODO


/*  Exercise 10.3 ★★  no_red_food(?Name)

    Animals who like no red food at all.  "Likes a red food" is a
    conjunction of two goals; negate the whole conjunction at once:
    \+ ( Goal1, Goal2 ).

    Expected, in fact order: rosie, tom, bruno.
*/

no_red_food(_Name) :- fail.        % TODO


/*  Exercise 10.4 ★★  only_child(?Name)

    Animals who have a parent in the village but no brother or sister
    (no other child of the same parent).

    Expected, in any order: coco, teddy.
*/

only_child(_Name) :- fail.         % TODO


/*  Exercise 10.5 ★★★  food_only_children_like(?Food)

    Foods that somebody likes, but that no grown-up (age 18 or more)
    likes.  Each food must appear once, so "somebody likes it" must not
    produce one answer per fan.  Hint: lesson.pl already knows which foods
    nobody likes.

    Expected: apple.
*/

food_only_children_like(_Food) :- fail.   % TODO


/*  Exercise 10.6 ★★★  likes_all_parent_foods(?Child)

    Children who like every food their parent likes.  Think before you
    run it: Tom likes nothing, so what should happen to Benny and Bella?

    Expected, in any order: lily, benny, bella, teddy.
*/

likes_all_parent_foods(_Child) :- fail.   % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
