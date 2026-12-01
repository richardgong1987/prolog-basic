/*  Lesson 07 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson07_examples).

test(unification_builds_a_term, X == 1+2) :-
    X = 1 + 2.

test(is_evaluates, X == 3) :-
    X is 1 + 2.

test(a_sum_can_be_taken_apart, A-B == 1-2) :-
    X = 1 + 2,
    X = A + B.

test(numeric_equality_evaluates_both_sides) :-
    1 + 2 =:= 3.

test(identity_does_not_evaluate, fail) :-
    1 + 2 == 3.

test(integers_are_unbounded, X == 1267650600228229401496703205376) :-
    X is 2 ** 100.

test(exact_division_stays_integer, X == 2) :-
    X is 10 / 5.

test(inexact_division_gives_a_float, X == 2.5) :-
    X is 10 / 4.

test(int_and_float_are_not_identical, fail) :-
    6 == 6.0.

test(int_and_float_are_numerically_equal) :-
    6 =:= 6.0.

test(truncating_division_pair, X-Y == (-3)-(-2)) :-
    X is -17 // 5,
    Y is -17 rem 5.

test(floor_division_pair, X-Y == (-4)-3) :-
    X is -17 div 5,
    Y is -17 mod 5.

test(power_of_ints_is_int, X == 8) :-
    X is 2 ** 3.

test(caret_groups_from_the_right, X == 512) :-
    X is 2 ^ 3 ^ 2.

test(round_half_away_from_zero, X == 3) :-
    X is round(2.5).

test(unknown_function_is_an_error,
     throws(error(type_error(evaluable, foo/0), _))) :-
    _ is foo + 1.

test(is_needs_a_ground_right_side, throws(error(instantiation_error, _))) :-
    _ is _ + 1.

test(succ_runs_backwards, X == 3) :-
    succ(X, 4).

test(nothing_comes_before_zero, fail) :-
    succ(_, 0).

test(plus_runs_backwards, Y == 3) :-
    plus(2, Y, 5).

test(between_includes_both_ends, all(X == [1, 2, 3])) :-
    between(1, 3, X).

test(age_in_months_of_coco, M == 72) :-
    age_in_months(coco, M).

test(age_in_months_backwards, all(Who == [teddy])) :-
    age_in_months(Who, 84).

test(years_until_rosie_is_100, Y == 30) :-
    years_until(rosie, 100, Y).

test(years_until_ten, all(Who-Y == [bella-1, coco-4, teddy-3])) :-
    years_until(Who, 10, Y).

test(years_until_without_target_is_an_error, throws(error(instantiation_error, _))) :-
    years_until(_, _, 5).

test(biggest_age_gap, all(P-C-G == [bruno-teddy-38])) :-
    age_gap(P, C, G),
    G > 35.

:- end_tests(lesson07_examples).


:- begin_tests(lesson07_exercises).

test(ex7_1_birth_year_of_rosie, Y == 1956) :-
    birth_year(rosie, Y).

test(ex7_1_born_in_2020, all(N == [coco])) :-
    birth_year(N, 2020).

test(ex7_2_even_ages, all(N == [rosie, tom, lily, coco])) :-
    even_age(N).

test(ex7_3_seventeen_coins_three_children, Each-Left == 5-2) :-
    split_coins(17, 3, Each, Left).

test(ex7_3_even_split, Each-Left == 5-0) :-
    split_coins(20, 4, Each, Left).

test(ex7_3_no_children_fails_quietly, fail) :-
    split_coins(5, 0, _, _).

test(ex7_4_bruno_twice_teddy, Y == 31) :-
    twice_as_old_in(bruno, teddy, Y).

test(ex7_4_tom_twice_benny, Y == 18) :-
    twice_as_old_in(tom, benny, Y).

test(ex7_4_moment_in_the_past, fail) :-
    twice_as_old_in(rosie, tom, _).

test(ex7_5_ages_add_up_to_47, set(A-B == [bella-lily, teddy-tom])) :-
    ages_add_up_to(47, A, B).

test(ex7_5_each_pair_once, Count == 2) :-
    aggregate_all(count, ages_add_up_to(47, _, _), Count).

test(ex7_6_bruno_and_teddy, all(Y == [12, 31])) :-
    multiple_age_year(bruno, teddy, Y).

test(ex7_6_tom_and_benny, all(Y == [18])) :-
    multiple_age_year(tom, benny, Y).

test(ex7_6_never_with_itself, fail) :-
    multiple_age_year(teddy, teddy, _).

:- end_tests(lesson07_exercises).
