/*  Lesson 16 solutions -- Capstone: finding routes.

    Check them:  swipl -g run_tests -t halt lessons/16-routes/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 16.1 -- recursion over neighbouring pairs.  connected/3 fails
%   for a missing lane, and that failure makes the whole walk fail.

walk_time([_], 0).
walk_time([Here, Next | Rest], Minutes) :-
    connected(Here, Next, Step),
    walk_time([Next | Rest], RestMinutes),
    Minutes is Step + RestMinutes.


%   Exercise 16.2 -- generate and test (lesson 15): every route, minus the
%   ones that contain Avoid.  route/4 has bound the list before \+ runs.

route_avoiding(From, To, Avoid, Route) :-
    route(From, To, Route, _),
    \+ memberchk(Avoid, Route).


%   Exercise 16.3 -- min(M, R) keeps the smallest M together with its R.
%   With no routes at all, aggregate_all(min(...)) fails, as required.

shortest_route(From, To, Route, Minutes) :-
    aggregate_all(min(M, R), route(From, To, R, M), min(Minutes, Route)).


%   Exercise 16.4 -- place/1 binds Place first, so the negation is safe.

unreachable_from(From, Place) :-
    place(Place),
    \+ reachable(From, Place).


%   Exercise 16.5 -- distance/3 is already the shortest time, thanks to
%   its min table.  Exclude From: its "distance" is a round trip.

within_minutes(From, Limit, Place) :-
    distance(From, Place, Minutes),
    Place \== From,
    Minutes =< Limit.


%   Exercise 16.6 -- one leg per step of the route, then join the pieces.
%   The logic (which route) stays in shortest_route/4; this predicate
%   only turns it into text.

itinerary(From, To, Text) :-
    shortest_route(From, To, [From | Rest], Minutes),
    legs(From, Rest, Legs),
    atomic_list_concat([From | Legs], ' > ', Line),
    format(atom(Text), "~w: ~d minutes", [Line, Minutes]).

legs(_, [], []).
legs(Here, [Next | Rest], [Leg | Legs]) :-
    connected(Here, Next, Step),
    format(atom(Leg), "~w (~d)", [Next, Step]),
    legs(Next, Rest, Legs).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
