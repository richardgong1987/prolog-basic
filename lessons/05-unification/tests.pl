/*  Lesson 05 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson05_examples).

test(compound_terms_are_not_evaluated, X-Y =@= (1+2)-3) :-
    X = 1+2,
    Y is X.

test(destructure_a_date, Y-M-D == 2026-12-1) :-
    date(Y, M, D) = date(2026, 12, 1).

test(unification_runs_both_ways, X-Y == 1-2) :-
    point(X, 2) = point(1, Y).

test(different_constants_do_not_unify, fail) :-
    date(2026, 12, 1) = date(2026, 11, 1).

test(one_variable_cannot_take_two_values, fail) :-
    f(X, X) = f(a, b).

test(different_arity_does_not_unify, fail) :-
    point(1, 2) = point(1, 2, 3).

test(most_general_unifier_links_variables, X-Y == a-Z) :-
    f(X, Y) = f(a, Z).

test(variables_cannot_change, fail) :-
    X = 1,
    X = 2.

test(occurs_check_fails) :-
    \+ unify_with_occurs_check(X, f(X)).

test(tree_is_not_its_value, fail) :-
    1+2 = 3.

test(value_is_compared_by_arithmetic_equality) :-
    1+2 =:= 3.

% Through call/3, because the compiler rejects a literal  _X == _Y  as
% "always false" -- which is exactly the point being tested.
test(unknowns_are_not_identical, fail) :-
    call(==, _X, _Y).

test(unified_variables_are_identical) :-
    X = Y,
    X == Y.

test(not_unifiable_is_false_for_an_unbound_variable, fail) :-
    _X \= a.

test(match_inside_the_date, all(From-To == [rosie-coco, lily-rosie, benny-teddy])) :-
    letter(From, To, date(_, 12, _)).

test(match_and_compare_inside_the_date, all(From-To-Day == [benny-teddy-2])) :-
    letter(From, To, date(2026, 12, Day)),
    Day > 1.

test(head_patterns_pick_the_formula,
     all(Who-Area == [bella-9, benny-10, coco-6, teddy-4])) :-
    chalk_drawing(Who, Shape),
    area(Shape, Area).

test(no_matching_head_fails, fail) :-
    area(circle(1), _).

test(pattern_in_a_query, all(Who == [bella, teddy])) :-
    chalk_drawing(Who, square(_)).

test(functor_names_a_term, Name/Arity == date/3) :-
    functor(date(2026, 12, 1), Name, Arity).

test(arg_picks_an_argument, Month == 12) :-
    arg(2, date(2026, 12, 1), Month).

test(univ_lists_a_term, L == [date, 2026, 12, 1]) :-
    date(2026, 12, 1) =.. L.

test(univ_builds_a_goal, all(Name == [bruno, teddy])) :-
    Goal =.. [animal, Name, bear, _, _],
    call(user:Goal).

:- end_tests(lesson05_examples).


:- begin_tests(lesson05_exercises).

test(ex5_1_december_letters, set(From-To == [benny-teddy, lily-rosie, rosie-coco])) :-
    december_letter(From, To).

test(ex5_2_swap_forwards, P == pair(2, 1)) :-
    swap(pair(1, 2), P).

test(ex5_2_swap_backwards, P == pair(y, x)) :-
    swap(P, pair(x, y)).

% The pairs from exercise 5.3; variables are fresh on every call.
unification_pair(1, f(_X1, b), f(a, _Y1)).
unification_pair(2, f(X2, X2), f(a, b)).
unification_pair(3, date(2026, _M3, 1), date(_Y3, 12, _D3)).
unification_pair(4, point(1, 2), point(1, 2, 3)).
unification_pair(5, g(f(_X5)), g(_Y5)).
unification_pair(6, a, 'a').
unification_pair(7, 1 + 2, 3).
unification_pair(8, animal(_N8, rabbit, _, _), animal(teddy, bear, 7, green_house)).

actual_answer(Left, Right, yes) :- Left = Right, !.
actual_answer(_, _, no).

test(ex5_3_every_prediction_is_correct, WrongIds == []) :-
    findall(Id,
            ( unification_pair(Id, Left, Right),
              actual_answer(Left, Right, Actual),
              \+ prediction(Id, Actual)
            ),
            WrongIds).

test(ex5_4_square_perimeter, P == 12) :-
    perimeter(square(3), P).

test(ex5_4_rectangle_perimeter, P == 14) :-
    perimeter(rectangle(2, 5), P).

test(ex5_4_no_clause_for_a_triangle, fail) :-
    perimeter(triangle(4, 3), _).

test(ex5_5_same_day_senders, set(A-B == [lily-rosie, rosie-lily])) :-
    same_day_senders(A, B).

test(ex5_6_query_houses, all(House == [green_house, yellow_house])) :-
    query_table(house, [House, river_road]).

test(ex5_6_query_parents, all(Child == [tom, lily])) :-
    query_table(parent, [rosie, Child]).

:- end_tests(lesson05_exercises).
