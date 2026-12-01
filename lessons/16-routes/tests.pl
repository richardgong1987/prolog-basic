/*  Lesson 16 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against village.pl and lesson.pl.
:- begin_tests(lesson16_examples).

test(lanes_go_both_ways, Neighbours == [bakery-2, pond-5, red_house-3]) :-
    findall(Place-Minutes, connected(well, Place, Minutes), Neighbours).

test(naive_reachability_finds_a_yes) :-
    once(reachable_naive(red_house, green_house)).

test(naive_reachability_never_finishes_a_no, Result == inference_limit_exceeded) :-
    call_with_inference_limit(reachable_naive(red_house, island), 100000, Result).

test(tabled_reachability_says_no, fail) :-
    reachable(red_house, island).

test(tabled_reachability_says_yes) :-
    reachable(red_house, green_house).

test(eight_routes_to_green_house, N == 8) :-
    aggregate_all(count, route(red_house, green_house, _, _), N).

test(first_three_routes_in_search_order,
     First3 == [ [red_house, blue_house, bakery, bridge, green_house]-14,
                 [red_house, blue_house, bakery, bridge, pond, yellow_house, green_house]-22,
                 [red_house, blue_house, bakery, well, pond, bridge, green_house]-17 ]) :-
    findall(R-M, limit(3, route(red_house, green_house, R, M)), First3).

test(quickest_route, Minutes-Route == 12-[red_house, well, pond, bridge, green_house]) :-
    aggregate_all(min(M, R), route(red_house, green_house, R, M), min(Minutes, Route)).

test(top_three_routes,
     all(M-R == [ 12-[red_house, well, pond, bridge, green_house],
                  13-[red_house, well, bakery, bridge, green_house],
                  14-[red_house, blue_house, bakery, bridge, green_house] ])) :-
    limit(3, order_by([asc(M)], route(red_house, green_house, R, M))).

test(tabled_shortest_distances,
     Sorted == [ bakery-5, blue_house-2, bridge-10, green_house-12, pond-8,
                 red_house-4, well-3, yellow_house-13 ]) :-
    findall(P-M, distance(red_house, P, M), L),
    msort(L, Sorted).

test(island_is_unreachable, all(P == [island])) :-
    place(P),
    \+ reachable(red_house, P).

:- end_tests(lesson16_examples).


:- begin_tests(lesson16_exercises).

% connected/3 has two clauses, so a correct walk can leave a choice point
% open; nondet tells plunit that is expected.

test(ex16_1_three_places, [nondet, true(M == 8)]) :-
    walk_time([red_house, well, pond], M).

test(ex16_1_quickest_route_takes_12, [nondet, true(M == 12)]) :-
    walk_time([red_house, well, pond, bridge, green_house], M).

test(ex16_1_one_place_takes_no_time, M == 0) :-
    walk_time([red_house], M).

test(ex16_1_no_lane_fails, fail) :-
    walk_time([red_house, pond], _).

test(ex16_2_routes_avoiding_the_bridge,
     set(Route == [ [red_house, blue_house, bakery, well, pond, yellow_house, green_house],
                    [red_house, well, pond, yellow_house, green_house] ])) :-
    route_avoiding(red_house, green_house, bridge, Route).

test(ex16_3_quickest_to_yellow_house,
     Route-Minutes == [blue_house, bakery, bridge, green_house, yellow_house]-13) :-
    shortest_route(blue_house, yellow_house, Route, Minutes).

test(ex16_3_quickest_to_green_house,
     Route-Minutes == [red_house, well, pond, bridge, green_house]-12) :-
    shortest_route(red_house, green_house, Route, Minutes).

test(ex16_3_no_route_to_the_island, fail) :-
    shortest_route(red_house, island, _, _).

test(ex16_4_only_the_island_is_unreachable, all(Place == [island])) :-
    unreachable_from(red_house, Place).

test(ex16_4_nothing_is_reachable_from_the_island) :-
    unreachable_from(island, red_house).

test(ex16_5_within_five_minutes_of_red_house, set(P == [bakery, blue_house, well])) :-
    within_minutes(red_house, 5, P).

test(ex16_5_within_three_minutes_of_green_house, set(P == [bridge, yellow_house])) :-
    within_minutes(green_house, 3, P).

test(ex16_6_card_for_teddy,
     [ nondet,
       true(Text == 'red_house > well (3) > pond (5) > bridge (2) > green_house (2): 12 minutes') ]) :-
    itinerary(red_house, green_house, Text).

test(ex16_6_card_for_the_yellow_house,
     [ nondet,
       true(Text == 'blue_house > bakery (4) > bridge (6) > green_house (2) > yellow_house (1): 13 minutes') ]) :-
    itinerary(blue_house, yellow_house, Text).

:- end_tests(lesson16_exercises).
