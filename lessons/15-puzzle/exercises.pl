/*  Lesson 15 exercises -- Capstone: a logic puzzle.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/15-puzzle/exercises.pl

    lesson.pl is loaded too: solve/1, picnic_candidate/1, clue1/1 ... clue5/1
    and hand_out_snacks/2 are ready to use.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 15.1 ★  seat_of(?Friend, ?Seat)

    Read the answer out of the puzzle: Seat is where Friend sat.

        ?- seat_of(coco, Seat).
        Seat = 1.
*/

seat_of(_Friend, _Seat) :- fail.                % TODO


/*  Exercise 15.2 ★★  solve_without_clue5(-Picnic)

    Suppose nobody remembered clue 5.  Solve the puzzle with clues 1-4
    only.  There should now be exactly two answers -- which is why the
    puzzle needs clue 5.
*/

solve_without_clue5(_Picnic) :- fail.           % TODO


/*  Exercise 15.3 ★★  second_picnic(-Picnic)

    A week later the same four friends have another picnic.  Clues 1-4
    are true again, but clue 5 is replaced by:

        Clue 5'.  Bella sat at one end of the bench.

    Solve it, and test early: check each clue as soon as the seats it
    reads are known (see solve_stepwise/1 in lesson.pl).  There is exactly
    one answer.
*/

second_picnic(_Picnic) :- fail.                 % TODO


/*  Exercise 15.4 ★★  has_unique_solution(+Goal)

    True when Goal has exactly one solution.

        ?- has_unique_solution(solve(_)).          % true
        ?- has_unique_solution(member(_, [a, b])). % false: two solutions
        ?- has_unique_solution(fail).              % false: none

    Lesson 12 has the tool you need.
*/

has_unique_solution(_Goal) :- fail.             % TODO


/*  Exercise 15.5 ★★★  race(-Order)

    Write a puzzle from scratch.  Benny, Coco and Teddy ran a race.
    Order is the list of the three names from first to last.

      Clue 1.  Teddy did not win.
      Clue 2.  Coco finished immediately before Teddy.
      Clue 3.  Benny did not finish last.

    Generate the orders with permutation/2, encode each clue as a goal.
    There must be exactly one answer.
*/

race(_Order) :- fail.                           % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
