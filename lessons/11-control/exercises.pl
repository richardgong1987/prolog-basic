/*  Lesson 11 exercises -- Control: cut, if-then-else, errors.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/11-control/exercises.pl

    You may use the rules in lesson.pl.  You may also add helper
    predicates of your own.  A warning "Test succeeded with choicepoint"
    means your predicate should be deterministic but left a choice point.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 11.1 ★  ticket_price(+Name, -Price) is semidet

    The village fair: children under 12 pay 1 coin, elders aged 65 or
    more get in free, everybody else pays 3 coins.  Use one
    if-then-else chain.

        ?- ticket_price(benny, P).        P = 1.
        ?- ticket_price(rosie, P).        P = 0.
        ?- ticket_price(tom, P).          P = 3.
*/

ticket_price(_Name, _Price) :- fail.   % TODO


/*  Exercise 11.2 ★  first_snack(+Name, -Food) is det

    Name's first favourite food in fact order, or the atom `none` when
    Name likes nothing.

        ?- first_snack(benny, F).         F = carrot.
        ?- first_snack(tom, F).           F = none.
*/

first_snack(_Name, _Food) :- fail.     % TODO


/*  Exercise 11.3 ★★  min_of(+X, +Y, -Min) is det

    The smaller of two numbers, written with a cut -- but without the
    red-cut bug of max_buggy/3 in lesson.pl.

        ?- min_of(2, 5, M).               M = 2.
        ?- min_of(2, 5, 5).               false.
*/

min_of(_X, _Y, _Min) :- fail.          % TODO


/*  Exercise 11.4 ★★  share_cookies(+Cookies, +Friends, -Each, -Left) is det

    Teddy shares Cookies equally among Friends.  Each is how many every
    friend gets, Left is how many Teddy keeps.  Bad input must throw the
    standard errors -- let must_be/2 do the work:

        Cookies must be a non-negative integer   (type nonneg)
        Friends must be a positive integer       (type positive_integer)

        ?- share_cookies(10, 3, E, L).    E = 3, L = 1.
        ?- share_cookies(10, 0, E, L).    throws type_error(positive_integer, 0)
*/

share_cookies(_Cookies, _Friends, _Each, _Left) :- fail.   % TODO


/*  Exercise 11.5 ★★★  try_age(+Name, -Result) is det

    Wrap age_of/2 from lesson.pl.  Result is age(Age) for a known animal
    and unknown(Name) when the animal does not exist.  Every OTHER error
    (unbound Name, Name not an atom) must still be thrown: catch only the
    one you expect.

        ?- try_age(rosie, R).             R = age(70).
        ?- try_age(zed, R).               R = unknown(zed).
        ?- try_age(_, R).                 throws instantiation_error
*/

try_age(_Name, _Result) :- fail.       % TODO


/*  Exercise 11.6 ★★★  oldest_in_house(+House, -Name) is semidet

    The oldest animal living in House.  Use lesson 10's negation to say
    "nobody in the house is older", and a cut (or once/1) so that the
    predicate leaves no choice point.  An empty house has no answer.

        ?- oldest_in_house(red_house, N).     N = tom.
        ?- oldest_in_house(yellow_house, N).  false.
*/

oldest_in_house(_House, _Name) :- fail.   % TODO


/*  Exercise 11.7 ★★  oak_climber(?Name) is nondet

    The general rule: every child (younger than 18) may climb the old
    oak.  The exception: Lily says Coco is still too little.  The
    exception is given as a table, too_little/1, below.

    Write oak_climber/1 so that it also works when Name is unknown --
    so not with cut-fail (README section 5 shows why).

        ?- oak_climber(benny).            true.
        ?- oak_climber(coco).             false.
        ?- oak_climber(N).                N = benny ; N = bella ; N = teddy.
*/

too_little(coco).

oak_climber(_Name) :- fail.            % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
