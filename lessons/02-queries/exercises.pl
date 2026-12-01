/*  Lesson 02 exercises -- Asking questions (≈ SELECT … WHERE).

    Each exercise is a query saved under a name.  Replace `fail` with your
    query, written exactly as you would type it after ?- (but without the
    full stop inside -- the rule's own full stop ends it).

    Check your work from the repository root:

        swipl -g run_tests -t halt lessons/02-queries/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 2.1 ★  bear(?Name)

    The names of all the bears.

        SELECT name FROM animals WHERE kind = 'bear';
*/

bear(_Name) :- fail.                       % TODO


/*  Exercise 2.2 ★  blue_house_resident(?Name, ?Age)

    Everybody who lives in the blue house, with their age.

        SELECT name, age FROM animals WHERE house = 'blue_house';
*/

blue_house_resident(_Name, _Age) :- fail.  % TODO


/*  Exercise 2.3 ★  grown_up(?Name)

    The grown-ups: every animal aged 18 or more.

        SELECT name FROM animals WHERE age >= 18;
*/

grown_up(_Name) :- fail.                   % TODO


/*  Exercise 2.4 ★★  photo_of_someone_else(?Taker, ?Subject)

    Every photo that is NOT a selfie (use photo/2 from lesson.pl).

        SELECT taker, subject FROM photos WHERE taker <> subject;
*/

photo_of_someone_else(_Taker, _Subject) :- fail.   % TODO


/*  Exercise 2.5 ★★  rabbit_between(?Name, ?Age)

    Rabbits strictly older than 8 and strictly younger than 40.

        SELECT name, age FROM animals
        WHERE kind = 'rabbit' AND age > 8 AND age < 40;
*/

rabbit_between(_Name, _Age) :- fail.      % TODO


/*  Exercise 2.6 ★★★  early_child(?Name)

    Children (younger than 12) whose name comes before the atom c in
    alphabetical order.  Think about which operator compares numbers and
    which compares names -- and in which order the goals must run.

        SELECT name FROM animals WHERE age < 12 AND name < 'c';
*/

early_child(_Name) :- fail.                % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
