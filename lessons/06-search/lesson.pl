/*  lesson.pl -- the rules built in Lesson 06, How Prolog searches.

    Load it with:   swipl lessons/06-search/lesson.pl
*/

:- ensure_loaded('../../village/village').


%!  inferences(:Goal, -Count)
%
%   Count is how much work it takes to find *all* answers of Goal,
%   measured in inferences (roughly: predicate calls).  Like the "rows
%   examined" column of MySQL's EXPLAIN ANALYZE.

inferences(Goal, Count) :-
    call_time(forall(Goal, true), Time),
    get_dict(inferences, Time, Count).


%!  treat(?Name, ?Snack)
%
%   Clause order decides answer order: every bear's answer comes before
%   any rabbit's, because the bear clause is written first.

treat(Name, honey) :-
    animal(Name, bear, _, _).
treat(Name, carrot) :-
    animal(Name, rabbit, _, _).


%!  grandparent_slow(?Grandparent, ?Grandchild)
%
%   Generate and test: pair up every animal with every animal (8 x 8 = 64
%   pairs), then check whether the pair is linked by two parent steps.

grandparent_slow(Grandparent, Grandchild) :-
    animal(Grandparent, _, _, _),
    animal(Grandchild, _, _, _),
    parent(Grandparent, Parent),
    parent(Parent, Grandchild).

%!  grandparent_fast(?Grandparent, ?Grandchild)
%
%   The same answers, but every goal follows a link the previous goal
%   produced, so nothing is generated only to be thrown away.

grandparent_fast(Grandparent, Grandchild) :-
    parent(Grandparent, Parent),
    parent(Parent, Grandchild).


%!  honey_housemates_slow(?Name, ?Other)
%
%   Two different animals who share a house and both like honey.  Correct,
%   but the cheap, selective tests come last.  Exercise 6.3 asks you to
%   write a faster version.

honey_housemates_slow(Name, Other) :-
    animal(Name, _, _, House),
    animal(Other, _, _, House),
    Name \== Other,
    likes(Name, honey),
    likes(Other, honey).
