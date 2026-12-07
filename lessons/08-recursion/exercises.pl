/*  Lesson 08 exercises -- Recursion.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/08-recursion/exercises.pl

    lesson.pl is loaded too, so do not reuse its names for your helpers:
    ancestor, ancestor_left, ancestor_tabled, ancestor_at, tells, hears,
    hears_untabled, factorial, factorial_acc, countdown.

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 8.1 ★  descendant(?Animal, ?Descendant)

    Descendant is a child of Animal, or a child of a child, and so on.
    Write it recursively from parent/2 -- do not call ancestor/2.

        ?- descendant(rosie, D).      five answers
        ?- descendant(coco, D).       false
*/

descendant(_Animal, _Descendant) :- fail.     % TODO


/*  Exercise 8.2 ★  sum_to(+N, ?Sum)

    Sum = 1 + 2 + ... + N  (and 0 for N = 0), by recursion -- no
    formulas, no between/3.

        ?- sum_to(100, S).
        S = 5050.
*/

sum_to(_N, _Sum) :- fail.                      % TODO


/*  Exercise 8.3 ★★  power(+Base, +Exponent, ?Result)

    Result = Base ** Exponent for an exponent of 0 or more, by repeated
    multiplication -- do not use ** or ^.  After the answer, ';' must
    say false (it must not count down into negative exponents forever).

        ?- power(2, 10, R).
        R = 1024.
*/

power(_Base, _Exponent, _Result) :- fail.      % TODO


/*  Exercise 8.4 ★★  digit_sum(+N, ?Sum)

    Sum is the sum of the decimal digits of N (N >= 0).
    Hint: N mod 10 is the last digit, N // 10 drops it.

        ?- digit_sum(1956, S).
        S = 21.
*/

digit_sum(_N, _Sum) :- fail.                   % TODO


/*  Exercise 8.5 ★★  same_generation(?Animal, ?Other)

    Two animals are in the same generation if they are the same animal,
    or if their parents are in the same generation.  So cousins benny
    and coco are (their parents tom and lily are, because both have
    parent rosie).  teddy is in a different family tree, so he is only
    in the same generation as himself.  Duplicate answers are fine.
*/

same_generation(_Animal, _Other) :- fail.      % TODO


/*  Exercise 8.6 ★★★  relative(?Animal, ?Other)

    Animal and Other are different animals connected by a chain of
    parent links, each link followed in EITHER direction (up to a parent
    or down to a child).  coco's relatives are her whole family tree;
    teddy's only relative is bruno.

    Following links both ways creates cycles (coco -> lily -> coco ...),
    so plain recursion will loop.  You will need a helper predicate and
    a  :- table  directive.
*/

relative(_Animal, _Other) :- fail.             % TODO


/*  Exercise 8.7 ★★  turn_of(+N, ?Who)

    Bella, Benny and Coco take turns at hopscotch: turn 0 is Bella's,
    turn 1 Benny's, turn 2 Coco's, turn 3 Bella's again, and so on.
    Write three rules that call each other -- bella_turn/1, benny_turn/1
    and coco_turn/1 -- the way is_even/1 and is_odd/1 do in lesson.pl
    (README section 9), without using mod.  Then turn_of/2 asks them.

        ?- turn_of(4, Who).               Who = benny.
        ?- turn_of(N, coco).              (N must be given; may throw)
*/

turn_of(_N, _Who) :- fail.                     % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
