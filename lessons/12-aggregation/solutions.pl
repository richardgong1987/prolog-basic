/*  Lesson 12 solutions -- Collecting answers (≈ GROUP BY).

    Check them:  swipl -g run_tests -t halt lessons/12-aggregation/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 12.1 -- findall/3: no grouping, fact order, [] if none.

rabbit_names(Names) :-
    findall(Name, animal(Name, rabbit, _, _), Names).


%   Exercise 12.2 -- food/2 drives the grouping (the LEFT JOIN), so
%   broccoli gets a row with 0.  aggregate/3 would drop it.

food_fan_count(Food, Count) :-
    food(Food, _),
    aggregate_all(count, likes(_, Food), Count).


%   Exercise 12.3 -- House is the only free variable, so it is the group;
%   Kind and Age are hidden with ^.  setof/3 sorts each list.

house_members(House, Names) :-
    setof(Name, Kind^Age^animal(Name, Kind, Age, House), Names).


%   Exercise 12.4 -- grouping by a column of the joined table.  Street is
%   free; House and the animal's columns are hidden with ^.

street_population(Street, Count) :-
    aggregate(count,
              House^Name^Kind^Age^( house(House, Street),
                                    animal(Name, Kind, Age, House) ),
              Count).


%   Exercise 12.5 -- LIMIT 1 OFFSET 1: limit outside, offset inside.

second_oldest(Name) :-
    limit(1, offset(1, order_by([desc(Age)], animal(Name, _, Age, _)))).


%   Exercise 12.6 -- a recursive helper (lesson 08) inside a per-animal
%   count.  animal/4 drives the grouping, so childless animals get 0.

descendant_count(Name, Count) :-
    animal(Name, _, _, _),
    aggregate_all(count, descendant_of(_, Name), Count).

descendant_of(Child, Ancestor) :-
    parent(Ancestor, Child).
descendant_of(Descendant, Ancestor) :-
    parent(Ancestor, Child),
    descendant_of(Descendant, Child).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
