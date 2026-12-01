/*  Lesson 06 solutions -- How Prolog searches: backtracking.

    Check them:  swipl -g run_tests -t halt lessons/06-search/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 6.1 -- answers come in fact order, top to bottom: the
%   carrot facts are rosie's, then lily's, then benny's.

carrot_order([rosie, lily, benny]).


%   Exercise 6.2 -- the first clause produces all of its answers before
%   the second clause is ever tried, so clause order is group order.

story_order(Name) :-
    animal(Name, _, Age, _),
    Age < 12.
story_order(Name) :-
    animal(Name, _, Age, _),
    Age >= 12.


%   Exercise 6.3 -- start from the most selective goal (only two animals
%   like honey) instead of from every animal; the house check then only
%   runs on candidates that already passed the honey test.

honey_housemates(Name, Other) :-
    likes(Name, honey),
    likes(Other, honey),
    Name \== Other,
    animal(Name, _, _, House),
    animal(Other, _, _, House).


%   Exercise 6.4 -- the plain query has 20 answers: each unordered pair
%   appears as A-B and B-A.  Requiring alphabetical order keeps one of
%   the two and also rules out A = B.

snack_pair(Name, Other, Food) :-
    likes(Name, Food),
    likes(Other, Food),
    Name @< Other.


%   Exercise 6.5 -- between/3 drives the order: ages are tried 0, 1, 2,
%   ..., so animals appear youngest first.  A finite upper bound makes the
%   search tree finite, so the query terminates.  between(0, inf, Age)
%   would find the same eight answers and then search forever.

youngest_first(Name, Age) :-
    between(0, 150, Age),
    animal(Name, _, Age, _).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
