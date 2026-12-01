/*  Lesson 03 solutions -- Joins: combining facts (≈ JOIN).

    Check them:  swipl -g run_tests -t halt lessons/03-joins/solutions.pl
*/

:- ensure_loaded('../../village/village').


%   Exercise 3.1 -- House appears in both goals: that is the join.

street_of(Name, Street) :-
    animal(Name, _, _, House),
    house(House, Street).


%   Exercise 3.2 -- Name joins likes/2 to animal/4; the constant carrot
%   filters.  Starting with likes/2 is the selective order: 3 carrot
%   lovers instead of 8 animals.

carrot_lover(Name, House) :-
    likes(Name, carrot),
    animal(Name, _, _, House).


%   Exercise 3.3 -- a self-join: animal/4 twice, sharing House, and \==
%   so nobody counts as their own housemate.

housemate(Name, Other) :-
    animal(Name, _, _, House),
    animal(Other, _, _, House),
    Name \== Other.


%   Exercise 3.4 -- a three-table chain: house -> animal -> likes.  Food
%   is the only variable in the head; House and Name only connect.

river_road_snack(Food) :-
    house(House, river_road),
    animal(Name, _, _, House),
    likes(Name, Food).


%   Exercise 3.5 -- Parent and AuntOrUncle are siblings (they share
%   Grandparent and are different); Name and Cousin are their children.

cousin(Name, Cousin) :-
    parent(Grandparent, Parent),
    parent(Grandparent, AuntOrUncle),
    Parent \== AuntOrUncle,
    parent(Parent, Name),
    parent(AuntOrUncle, Cousin).


%   Exercise 3.6 -- two houses on one Street, different from each other,
%   then one animal from each.

street_neighbour(Name, Other) :-
    animal(Name, _, _, House),
    house(House, Street),
    house(OtherHouse, Street),
    House \== OtherHouse,
    animal(Other, _, _, OtherHouse).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
