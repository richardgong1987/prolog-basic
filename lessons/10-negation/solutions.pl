/*  Lesson 10 solutions -- Negation and the closed world.

    Check them:  swipl -g run_tests -t halt lessons/10-negation/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 10.1 -- choose the animal first, then check: the safety rule.

childless(Name) :-
    animal(Name, _, _, _),
    \+ parent(Name, _).


%   Exercise 10.2 -- the same shape; carrot is a constant, so only Name
%   needs to be bound before the \+.

skips_carrots(Name) :-
    animal(Name, _, _, _),
    \+ likes(Name, carrot).


%   Exercise 10.3 -- \+ (A, B) means "no Food makes both true".  Food is
%   local to the negated goal, so it may stay unbound.

no_red_food(Name) :-
    animal(Name, _, _, _),
    \+ ( likes(Name, Food),
         food(Food, red)
       ).


%   Exercise 10.4 -- parent/2 chooses Name (and so excludes rosie and
%   bruno, who have no parent here); the \+ checks for a sibling.

only_child(Name) :-
    parent(Parent, Name),
    \+ ( parent(Parent, Other),
         Other \== Name
       ).


%   Exercise 10.5 -- "somebody likes it" written as \+ unloved_food/1, so
%   each food is tested once instead of once per fan.  The grown-up check
%   is a negated three-goal conjunction.

food_only_children_like(Food) :-
    food(Food, _),
    \+ unloved_food(Food),
    \+ ( likes(Fan, Food),
         animal(Fan, _, Age, _),
         Age >= 18
       ).


%   Exercise 10.6 -- relational division per parent-child pair.  Tom
%   likes nothing, so for Benny and Bella the condition is empty and
%   forall/2 is vacuously true.

likes_all_parent_foods(Child) :-
    parent(Parent, Child),
    forall(likes(Parent, Food), likes(Child, Food)).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
