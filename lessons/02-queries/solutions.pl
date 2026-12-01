/*  Lesson 02 solutions -- Asking questions (≈ SELECT … WHERE).

    Check them:  swipl -g run_tests -t halt lessons/02-queries/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 2.1 -- the constant bear sits in the kind position; the two
%   columns we don't want are _.

bear(Name) :-
    animal(Name, bear, _, _).


%   Exercise 2.2 -- the constant goes in the house position.

blue_house_resident(Name, Age) :-
    animal(Name, _, Age, blue_house).


%   Exercise 2.3 -- the comparison comes after animal/4, because Age must
%   have a value before it can be compared.  >= is spelled the SQL way.

grown_up(Name) :-
    animal(Name, _, Age, _),
    Age >= 18.


%   Exercise 2.4 -- two different variables, then \== to insist the two
%   names are different terms.

photo_of_someone_else(Taker, Subject) :-
    photo(Taker, Subject),
    Taker \== Subject.


%   Exercise 2.5 -- strictly: > and <, not >= and =<.

rabbit_between(Name, Age) :-
    animal(Name, rabbit, Age, _),
    Age > 8,
    Age < 40.


%   Exercise 2.6 -- < compares numbers, @< compares atoms alphabetically.
%   Both tests come after animal/4 has given Name and Age their values.

early_child(Name) :-
    animal(Name, _, Age, _),
    Age < 12,
    Name @< c.


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
