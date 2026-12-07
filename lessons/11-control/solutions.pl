/*  Lesson 11 solutions -- Control: cut, if-then-else, errors.

    Check them:  swipl -g run_tests -t halt lessons/11-control/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 11.1 -- one chain, tested top to bottom like CASE WHEN.  The
%   lookup is deterministic because animal/4 is indexed on its first
%   argument.

ticket_price(Name, Price) :-
    animal(Name, _, Age, _),
    (   Age < 12
    ->  Price = 1
    ;   Age >= 65
    ->  Price = 0
    ;   Price = 3
    ).


%   Exercise 11.2 -- the condition of -> commits to its first answer, so
%   it doubles as "LIMIT 1 with a default".

first_snack(Name, Food) :-
    (   likes(Name, Liked)
    ->  Food = Liked
    ;   Food = none
    ).


%   Exercise 11.3 -- test, cut, THEN bind the output.  min_of(2, 5, 5)
%   now enters the first clause, commits, and fails at Min = X.

min_of(X, Y, Min) :-
    X =< Y,
    !,
    Min = X.
min_of(_, Y, Y).


%   Exercise 11.4 -- must_be/2 throws instantiation and type errors for
%   us, so the arithmetic below only ever sees good input.

share_cookies(Cookies, Friends, Each, Left) :-
    must_be(nonneg, Cookies),
    must_be(positive_integer, Friends),
    Each is Cookies // Friends,
    Left is Cookies mod Friends.


%   Exercise 11.5 -- the pattern names exactly the error we can handle,
%   with Name in it, so an existence error about something else would
%   still propagate.

try_age(Name, Result) :-
    catch(( age_of(Name, Age),
            Result = age(Age)
          ),
          error(existence_error(animal, Name), _),
          Result = unknown(Name)).


%   Exercise 11.6 -- the \+ keeps only animals nobody in the house beats;
%   the cut commits to the first of them (ties go to fact order) and
%   removes the choice point left by animal/4.

oldest_in_house(House, Name) :-
    animal(Name, _, Age, House),
    \+ ( animal(_, _, Older, House),
         Older > Age
       ),
    !.


%   Exercise 11.7 -- the exception lives in its own table and is
%   checked with \+ after Name is bound, so the rule runs in every
%   direction.  A cut-fail clause  oak_climber(coco) :- !, fail.  would
%   make  ?- oak_climber(N).  answer nobody at all.

too_little(coco).

oak_climber(Name) :-
    animal(Name, _, Age, _),
    Age < 18,
    \+ too_little(Name).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
