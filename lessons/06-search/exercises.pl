/*  Lesson 06 exercises -- How Prolog searches: backtracking.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/06-search/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 6.1 ★  carrot_order(?Names)

    Do NOT run the query yet.  Look at the likes/2 facts in
    village/village.pl and predict the order in which

        ?- likes(Name, carrot).

    gives its answers.  Write your prediction as ONE fact whose argument
    is a list of the names, in order, e.g.  carrot_order([a, b, c]).
    Then run the query and see whether you were right.
*/

carrot_order(_Names) :- fail.     % TODO: replace this line with one fact


/*  Exercise 6.2 ★★  story_order(?Name)

    Illustration: [README.md#exercise-6-2](README.md#exercise-6-2).

    At bedtime the story is read to the children first.  Write a rule
    whose answers are every animal, children (younger than 12) first,
    then grown-ups (12 or older); within each group, in the order of the
    animal/4 facts.  Use clause order -- no sorting.

        ?- story_order(N).
        N = benny ; N = bella ; N = coco ; N = teddy ; N = rosie ; ...
*/

story_order(_Name) :- fail.       % TODO


/*  Exercise 6.3 ★★  honey_housemates(?Name, ?Other)

    lesson.pl defines honey_housemates_slow/2: two different animals who
    share a house and both like honey.  Write honey_housemates/2 with the
    same answers (any order) but at most HALF the work, measured with

        ?- inferences(honey_housemates_slow(_, _), Slow).
        ?- inferences(honey_housemates(_, _), Fast).

    Only reorder goals; do not add new ones.
*/

honey_housemates(_Name, _Other) :- fail.   % TODO


/*  Exercise 6.4 ★★  snack_pair(?Name, ?Other, ?Food)

    First predict how many answers this query has, then run it:

        ?- likes(A, F), likes(B, F), A \== B.

    Every pair turns up twice (A-B and B-A).  Write snack_pair/3 so that
    every two animals who like the same food come out ONCE per food.
    Hint:  A @< B  is true when atom A comes before atom B in
    alphabetical order.
*/

snack_pair(_Name, _Other, _Food) :- fail.  % TODO


/*  Exercise 6.5 ★★★  youngest_first(?Name, ?Age)

    Without sorting, list every animal with its age, youngest first, by
    letting between/3 generate the ages:  between(Low, High, X)  gives
    X = Low, Low+1, ..., High  on backtracking (High may be  inf ).

    The obvious version produces all eight answers and then never
    finishes.  Yours must also TERMINATE: after the last answer, ';'
    must say false.  You may assume no animal is older than 150.
*/

youngest_first(_Name, _Age) :- fail.       % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
