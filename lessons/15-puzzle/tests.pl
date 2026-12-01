/*  Lesson 15 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against village.pl and lesson.pl.
:- begin_tests(lesson15_examples).

the_answer([ picnic(benny, 2, carrot),
             picnic(bella, 3, strawberry),
             picnic(coco,  1, apple),
             picnic(teddy, 4, honey) ]).

inferences(Goal, Inferences) :-
    call_time(Goal, Time),
    get_dict(inferences, Time, Inferences).

test(select_picks_each_element, all(X-Rest == [a-[b,c], b-[a,c], c-[a,b]])) :-
    select(X, [a, b, c], Rest).

test(my_permutation_matches_the_library, Mine == Library) :-
    findall(P, my_permutation([a, b, c], P), Mine),
    findall(P, permutation([a, b, c], P), Library).

test(there_are_576_candidates, N == 576) :-
    aggregate_all(count, picnic_candidate(_), N).

test(naive_solver_finds_the_answer, Solutions == [Answer]) :-
    the_answer(Answer),
    findall(P, solve_naive(P), Solutions).

test(pushed_down_solver_finds_the_same_answer, Solutions == [Answer]) :-
    the_answer(Answer),
    findall(P, solve(P), Solutions).

test(stepwise_solver_finds_the_same_answer, Solutions == [Answer]) :-
    the_answer(Answer),
    findall(P, solve_stepwise(P), Solutions).

test(testing_early_does_less_work) :-
    inferences(aggregate_all(count, solve_naive(_), _), Naive),
    inferences(aggregate_all(count, solve(_), _), Pushed),
    inferences(aggregate_all(count, solve_stepwise(_), _), Stepwise),
    Naive > Pushed,
    Pushed > Stepwise.

test(testing_too_early_is_an_error, throws(error(instantiation_error, _))) :-
    clue4([ picnic(benny, _, carrot), picnic(bella, _, strawberry),
            picnic(coco, _, apple),   picnic(teddy, _, honey) ]).

test(the_answer_is_unique, N == 1) :-
    aggregate_all(count, solve(_), N).

test(print_picnic_orders_by_seat,
     S == "seat 1: coco with the apple\n\c
           seat 2: benny with the carrot\n\c
           seat 3: bella with the strawberry\n\c
           seat 4: teddy with the honey\n") :-
    the_answer(Answer),
    with_output_to(string(S), print_picnic(Answer)).

test(clpfd_finds_the_same_seats, all(Seats == [[2, 3, 1, 4]])) :-
    seating_clpfd(Seats).

:- end_tests(lesson15_examples).


:- begin_tests(lesson15_exercises).

test(ex15_1_seats_of_everyone, set(Friend-Seat == [bella-3, benny-2, coco-1, teddy-4])) :-
    seat_of(Friend, Seat).

test(ex15_1_who_sat_in_seat_one, all(Friend == [coco])) :-
    seat_of(Friend, 1).

test(ex15_2_two_answers_without_clue5,
     set(P == [ [ picnic(benny, 2, carrot), picnic(bella, 3, strawberry),
                  picnic(coco, 1, apple),   picnic(teddy, 4, honey) ],
                [ picnic(benny, 3, carrot), picnic(bella, 4, strawberry),
                  picnic(coco, 2, apple),   picnic(teddy, 1, honey) ] ])) :-
    solve_without_clue5(P).

test(ex15_3_second_picnic_has_one_answer,
     all(P == [ [ picnic(benny, 3, carrot), picnic(bella, 4, strawberry),
                  picnic(coco, 2, apple),   picnic(teddy, 1, honey) ] ])) :-
    second_picnic(P).

test(ex15_4_unique_goal) :-
    has_unique_solution(solve(_)).

test(ex15_4_single_member_is_unique) :-
    has_unique_solution(member(x, [x])).

test(ex15_4_two_solutions_are_not_unique, fail) :-
    has_unique_solution(member(_, [a, b])).

test(ex15_4_no_solution_is_not_unique, fail) :-
    has_unique_solution(fail).

test(ex15_5_race_has_one_answer, all(Order == [[benny, coco, teddy]])) :-
    race(Order).

:- end_tests(lesson15_exercises).
