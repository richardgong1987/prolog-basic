/*  Lesson 07 exercises -- Arithmetic.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/07-arithmetic/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 7.1 ★  birth_year(?Name, ?Year)

    The year is 2026.  Year is the year Name was born.

        SELECT name, 2026 - age FROM animals;

        ?- birth_year(rosie, Y).
        Y = 1956.
*/

birth_year(_Name, _Year) :- fail.          % TODO


/*  Exercise 7.2 ★  even_age(?Name)

    Name's age is an even number.

        SELECT name FROM animals WHERE age % 2 = 0;
*/

even_age(_Name) :- fail.                   % TODO


/*  Exercise 7.3 ★★  split_coins(+Coins, +Children, ?Each, ?Left)

    Grandma Rosie shares Coins equally among Children.  Each is how many
    whole coins every child gets, Left is how many stay in her purse.

        ?- split_coins(17, 3, Each, Left).
        Each = 5, Left = 2.

    With no children nobody gets anything: split_coins(5, 0, E, L) must
    simply fail -- not stop with a division-by-zero error.
*/

split_coins(_Coins, _Children, _Each, _Left) :- fail.   % TODO


/*  Exercise 7.4 ★★  twice_as_old_in(?Old, ?Young, ?Years)

    In Years years (counting from now, 0 or more) animal Old will be
    exactly twice as old as animal Young.  No answer if that moment is in
    the past.  Solve the equation on paper first:

        OldAge + Years = 2 * (YoungAge + Years)

        ?- twice_as_old_in(bruno, teddy, Y).
        Y = 31.
*/

twice_as_old_in(_Old, _Young, _Years) :- fail.          % TODO


/*  Exercise 7.5 ★★★  ages_add_up_to(+Total, ?Name, ?Other)

    Two different animals whose ages add up to Total.  Give every pair
    only once (hint from lesson 06:  Name @< Other ).

        ?- ages_add_up_to(47, A, B).
        two answers
*/

ages_add_up_to(_Total, _Name, _Other) :- fail.          % TODO


/*  Exercise 7.6 ★★★  multiple_age_year(?Old, ?Young, ?Years)

    Within the next 50 years (Years = 0 .. 50), in which years will the
    age of Old be a whole-number multiple of the age of Young?  Old and
    Young must be different animals.  Let between/3 produce the years.

        ?- multiple_age_year(bruno, teddy, Y).
        Y = 12 ;      (57 = 3 * 19)
        Y = 31.       (76 = 2 * 38)
*/

multiple_age_year(_Old, _Young, _Years) :- fail.        % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
