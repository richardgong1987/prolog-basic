#!/usr/bin/env swipl
/*  census.pl -- Prolog as a script instead of an interactive prompt.

    Prints how many animals live in each house of Acorn Village.

    Run with:  swipl village/census.pl
*/

:- initialization(main, main).
:- ensure_loaded(village).

main :-
    format("~w~t~16|~w~n", [house, residents]),
    forall(house(House, _),
           ( aggregate_all(count, animal(_, _, _, House), Residents),
             format("~w~t~16|~d~n", [House, Residents])
           )).
