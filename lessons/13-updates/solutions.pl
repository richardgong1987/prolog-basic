/*  Lesson 13 solutions -- Changing the database.

    Check them:  swipl -g run_tests -t halt lessons/13-updates/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 13.1 -- retractall/1 is DELETE ... WHERE: zero rows is fine.

stop_liking(Name, Food) :-
    retractall(likes(Name, Food)).


%   Exercise 13.2 -- check the key before inserting; ( -> ; true ) makes
%   the "already there" case a quiet success, like INSERT IGNORE.

start_liking(Name, Food) :-
    (   likes(Name, Food)
    ->  true
    ;   assertz(likes(Name, Food))
    ).


%   Exercise 13.3 -- validate first, then retract + assert inside one
%   transaction so the animal can never be lost half-way.

move_house(Name, House) :-
    (   \+ animal(Name, _, _, _)
    ->  throw(error(existence_error(animal, Name), _))
    ;   \+ house(House, _)
    ->  throw(error(existence_error(house, House), _))
    ;   transaction(( retract(animal(Name, Kind, Age, _)),
                      assertz(animal(Name, Kind, Age, House))
                    ))
    ).


%   Exercise 13.4 -- forall/2 iterates over the animals as they were when
%   it started (logical update view), so the new facts are not visited.

everyone_older(Years) :-
    transaction(
        forall(retract(animal(Name, Kind, Age, House)),
               ( NewAge is Age + Years,
                 assertz(animal(Name, Kind, NewAge, House))
               ))).


%   Exercise 13.5 -- the cascade: the animal and its dependent rows go in
%   one transaction.

move_away(Name) :-
    (   animal(Name, _, _, _)
    ->  transaction(( retract(animal(Name, _, _, _)),
                      retractall(likes(Name, _))
                    ))
    ;   throw(error(existence_error(animal, Name), _))
    ).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
