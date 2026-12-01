/*  lesson.pl -- Lesson 16: finding routes through Acorn Village.

    The map
    -------
    Little lanes connect the houses, the well, the bakery, the pond and
    the bridge.  Every lane can be walked both ways; the number is how
    many minutes it takes.  The island is on the map, but no lane goes
    there.

        red_house ---2--- blue_house
            |                 |
            3                 4
            |                 |
          well -----2----- bakery
            |                 |
            5                 6
            |                 |
          pond -----2----- bridge ---2--- green_house
            |                                  |
            7                                  1
            |                                  |
            +----------- yellow_house ---------+

        island   (no lanes at all)

    route/4 follows the route planner in SWI-Prolog's own demo
    official/trace.pl (public domain): build the route on the way down,
    add up the minutes on the way back.

    Load it with:   swipl lessons/16-routes/lesson.pl
*/

:- ensure_loaded('../../village/village').


/* ---------------------------------------------------------------------
   The map: a weighted, undirected graph
   --------------------------------------------------------------------- */

%!  place(?Place)
%
%   CREATE TABLE places (name PRIMARY KEY).

place(red_house).
place(blue_house).
place(green_house).
place(yellow_house).
place(well).
place(bakery).
place(pond).
place(bridge).
place(island).          % on the map, but unreachable

%!  lane(?Here, ?There, ?Minutes)
%
%   CREATE TABLE lanes (here, there, minutes).  Each lane is stored once.

lane(red_house,   blue_house,   2).
lane(red_house,   well,         3).
lane(blue_house,  bakery,       4).
lane(well,        bakery,       2).
lane(well,        pond,         5).
lane(bakery,      bridge,       6).
lane(pond,        bridge,       2).
lane(pond,        yellow_house, 7).
lane(bridge,      green_house,  2).
lane(green_house, yellow_house, 1).

%!  connected(?Here, ?There, ?Minutes)
%
%   A lane can be walked in either direction: a UNION ALL view (lesson 04).

connected(Here, There, Minutes) :-
    lane(Here, There, Minutes).
connected(Here, There, Minutes) :-
    lane(There, Here, Minutes).


/* ---------------------------------------------------------------------
   Can I get there?
   --------------------------------------------------------------------- */

%!  reachable_naive(?From, ?To)
%
%   The lesson 08 ancestor/2 pattern applied to a map.  The map has
%   cycles, so this walks round and round for ever when the answer is no.

reachable_naive(From, To) :-
    connected(From, To, _).
reachable_naive(From, To) :-
    connected(From, Next, _),
    reachable_naive(Next, To).

%!  reachable(?From, ?To)
%
%   The same relation, tabled: each answer is computed once and the
%   evaluation stops when no new answers appear -- a recursive CTE with
%   UNION (not UNION ALL).

:- table reachable/2.

reachable(From, To) :-
    connected(From, To, _).
reachable(From, To) :-
    reachable(From, Next),
    connected(Next, To, _).


/* ---------------------------------------------------------------------
   Which way, and how long?
   --------------------------------------------------------------------- */

%!  route(?From, ?To, ?Route, ?Minutes)
%
%   Route is a list of places from From to To that never visits a place
%   twice; Minutes is the total walking time.

route(From, To, [From | Route], Minutes) :-
    walk(From, To, [From], Route, Minutes).

%!  walk(+Here, ?To, +Visited, -Route, -Minutes)
%
%   Visited holds the places already on the route, newest first.  The
%   \+ memberchk/2 test (lesson 10) is what stops the cycles.

walk(To, To, _Visited, [], 0).
walk(Here, To, Visited, [Next | Route], Minutes) :-
    connected(Here, Next, Step),
    \+ memberchk(Next, Visited),
    walk(Next, To, [Next | Visited], Route, Rest),
    Minutes is Step + Rest.

%!  distance(?From, ?To, ?Minutes)
%
%   The shortest walking time from From to To.  The table keeps, for each
%   (From, To) pair, only the smallest Minutes found so far ("answer
%   subsumption"), so the left recursion terminates even on cycles.
%   SQL:  SELECT place, MIN(minutes) ... GROUP BY place.
%   Note: distance(P, P, M) is the shortest round trip from P back to P.

:- table distance(_, _, min).

distance(From, To, Minutes) :-
    connected(From, To, Minutes).
distance(From, To, Minutes) :-
    distance(From, Via, ToVia),
    connected(Via, To, Step),
    Minutes is ToVia + Step.
