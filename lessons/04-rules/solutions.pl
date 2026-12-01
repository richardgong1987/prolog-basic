/*  Lesson 04 solutions -- Rules: saved queries (≈ CREATE VIEW).

    Check them:  swipl -g run_tests -t halt lessons/04-rules/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 4.1 -- the body is the lesson 02 query; the head names it.

rabbit(Name) :-
    animal(Name, rabbit, _, _).


%   Exercise 4.2 -- a computed column: is/2 calculates the right side.

age_in_ten_years(Name, Age) :-
    animal(Name, _, Now, _),
    Age is Now + 10.


%   Exercise 4.3 -- reuse sibling/2 instead of repeating its join; Parent
%   is a body-only variable ("there exists a parent ...").

aunt_or_uncle(Who, Child) :-
    parent(Parent, Child),
    sibling(Parent, Who).


%   Exercise 4.4 -- one fact and one rule for the same predicate: either
%   clause is enough to be invited.

party_guest(rosie).
party_guest(Name) :-
    animal(Name, _, Age, _),
    Age < 12,
    Name \== benny.


%   Exercise 4.5 -- likes/2 twice, sharing Food; \== keeps an animal from
%   being its own snack friend.

snack_friend(Name, Other) :-
    likes(Name, Food),
    likes(Other, Food),
    Name \== Other.


%   Exercise 4.6 -- sibling/2 finds the pairs, animal/4 supplies both
%   ages, and the comparison runs last, once both ages are known.

older_sibling(Older, Younger) :-
    sibling(Older, Younger),
    animal(Older, _, OlderAge, _),
    animal(Younger, _, YoungerAge, _),
    OlderAge > YoungerAge.


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
