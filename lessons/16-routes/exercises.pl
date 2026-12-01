/*  Lesson 16 exercises -- Capstone: finding routes.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/16-routes/exercises.pl

    lesson.pl is loaded too: place/1, lane/3, connected/3, reachable/2,
    route/4 and distance/3 are ready to use.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 16.1 ★  walk_time(+Route, -Minutes)

    Route is a list of places.  Minutes is how long it takes to walk it,
    lane by lane.  If two neighbouring places in the list have no lane
    between them, walk_time/2 fails.

        ?- walk_time([red_house, well, pond], M).
        M = 8.
        ?- walk_time([red_house, pond], M).
        false.

    Hint: a list with one place takes 0 minutes; otherwise look at the
    first two places (lesson 09).
*/

walk_time(_Route, _Minutes) :- fail.                    % TODO


/*  Exercise 16.2 ★★  route_avoiding(+From, +To, +Avoid, -Route)

    See README.md#the-bridge-is-being-repainted for the illustrated scene.
    The bridge is being repainted.  Route is a route from From to To that
    does not pass through Avoid.

        ?- route_avoiding(red_house, green_house, bridge, Route).
        % two routes, both via the yellow house
*/

route_avoiding(_From, _To, _Avoid, _Route) :- fail.     % TODO


/*  Exercise 16.3 ★★  shortest_route(+From, +To, -Route, -Minutes)

    The quickest route between any two places, and its minutes.  It must
    fail when To cannot be reached at all.

        ?- shortest_route(blue_house, yellow_house, Route, Minutes).
        Route = [blue_house, bakery, bridge, green_house, yellow_house],
        Minutes = 13.
*/

shortest_route(_From, _To, _Route, _Minutes) :- fail.   % TODO


/*  Exercise 16.4 ★★  unreachable_from(+From, ?Place)

    Place is a place on the map that you can never walk to from From.

        ?- unreachable_from(red_house, Place).
        Place = island.

    SQL:  SELECT name FROM places WHERE name NOT IN (<reachable places>);
*/

unreachable_from(_From, _Place) :- fail.                % TODO


/*  Exercise 16.5 ★★  within_minutes(+From, +Limit, -Place)

    Place is another place (not From itself) whose shortest walking time
    from From is at most Limit minutes.

        ?- within_minutes(red_house, 5, Place).
        % blue_house, well and bakery, in some order
*/

within_minutes(_From, _Limit, _Place) :- fail.          % TODO


/*  Exercise 16.6 ★★★  itinerary(+From, +To, -Text)

    Benny wants the quickest route written on a card, as one atom: every
    place after the first is followed by the minutes of the lane that led
    there, then the total.

        ?- itinerary(red_house, green_house, Text).
        Text = 'red_house > well (3) > pond (5) > bridge (2) > green_house (2): 12 minutes'.

    Use your shortest_route/4 from 16.3, recursion over the route
    (lesson 09) and format/3 and atomic_list_concat/3 (lesson 14).
*/

itinerary(_From, _To, _Text) :- fail.                   % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
