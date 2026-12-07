/*  Lesson 08 solutions -- Recursion.

    Check them:  swipl -g run_tests -t halt lessons/08-recursion/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 8.1 -- the mirror image of ancestor/2: a child, or a child's
%   descendant.  The fact lookup comes before the recursive call, so each
%   call is one generation further down and the recursion ends.

descendant(Animal, Descendant) :-
    parent(Animal, Descendant).
descendant(Animal, Descendant) :-
    parent(Animal, Child),
    descendant(Child, Descendant).


%   Exercise 8.2 -- base case 0; every step makes N smaller.  The guard
%   N > 0 stops the second clause from running past 0 into negatives.

sum_to(0, 0).
sum_to(N, Sum) :-
    N > 0,
    N1 is N - 1,
    sum_to(N1, Sum1),
    Sum is Sum1 + N.


%   Exercise 8.3 -- B^0 = 1 and B^E = B * B^(E-1).  Without the guard
%   E > 0, backtracking after the answer would try E = -1, -2, ... for ever.

power(_, 0, 1).
power(Base, Exponent, Result) :-
    Exponent > 0,
    Exponent1 is Exponent - 1,
    power(Base, Exponent1, Result1),
    Result is Base * Result1.


%   Exercise 8.4 -- a single digit is its own digit sum; otherwise peel
%   off the last digit.  N // 10 is strictly smaller than N for N >= 10,
%   so the measure shrinks.

digit_sum(N, N) :-
    N < 10.
digit_sum(N, Sum) :-
    N >= 10,
    Last is N mod 10,
    Rest is N // 10,
    digit_sum(Rest, RestSum),
    Sum is RestSum + Last.


%   Exercise 8.5 -- the classic "same generation" rule.  Every step goes
%   one generation UP on both sides at once, and the family tree is
%   finite, so it terminates.

same_generation(Animal, Animal) :-
    animal(Animal, _, _, _).
same_generation(Animal, Other) :-
    parent(Parent, Animal),
    parent(OtherParent, Other),
    same_generation(Parent, OtherParent).


%   Exercise 8.6 -- one step is a parent link in either direction; linked/2
%   is its transitive closure.  Links both ways make cycles, so linked/2
%   is tabled: each pair is found once and the search terminates.

parent_link(Animal, Other) :-
    parent(Animal, Other).
parent_link(Animal, Other) :-
    parent(Other, Animal).

:- table linked/2.

linked(Animal, Other) :-
    parent_link(Animal, Other).
linked(Animal, Other) :-
    linked(Animal, Middle),
    parent_link(Middle, Other).

relative(Animal, Other) :-
    linked(Animal, Other),
    Animal \== Other.


%   Exercise 8.7 -- three rules in a ring: each asks the one before it
%   about the turn before.  Only bella_turn/1 has a base case, and every
%   path through the ring reaches it, because N shrinks on every call.

turn_of(N, bella) :- bella_turn(N).
turn_of(N, benny) :- benny_turn(N).
turn_of(N, coco)  :- coco_turn(N).

bella_turn(0).
bella_turn(N) :-
    N > 0,
    M is N - 1,
    coco_turn(M).

benny_turn(N) :-
    N > 0,
    M is N - 1,
    bella_turn(M).

coco_turn(N) :-
    N > 0,
    M is N - 1,
    benny_turn(M).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
