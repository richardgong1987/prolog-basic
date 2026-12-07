/*  Lesson 11 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    Tests written as  test(Name, X == Value)  also check determinism:
    plunit warns "Test succeeded with choicepoint" if one is left.
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson11_examples).

test(age_groups, all(Name-Group == [ rosie-elder, tom-adult, lily-adult,
                                     benny-child, bella-child, coco-child,
                                     bruno-adult, teddy-child ])) :-
    age_group(Name, Group).

test(if_then_else_is_deterministic, Group == adult) :-
    age_group(tom, Group).

test(condition_commits_to_first_answer, all(F == [apple])) :-
    ( likes(coco, F) -> true ; F = none ).

test(if_then_without_else_fails, fail) :-
    ( fail -> true ).

test(once_takes_the_first_answer, F == carrot) :-
    once(likes(benny, F)).

test(first_favourite_of_tom_fails, fail) :-
    first_favourite(tom, _).

test(soft_cut_keeps_all_answers, all(F == [apple, strawberry])) :-
    favourite_or_nothing(coco, F).

test(soft_cut_default, all(F == [nothing])) :-
    favourite_or_nothing(tom, F).

test(max_of_first_bigger, M == 5) :-
    max_of(5, 3, M).

test(max_of_second_bigger, M == 5) :-
    max_of(3, 5, M).

test(max_of_checks_a_given_output, fail) :-
    max_of(5, 3, 3).

test(green_cut_checks_a_given_output, fail) :-
    max_green(5, 3, 3).

test(red_cut_bug_says_yes_wrongly) :-
    max_buggy(5, 3, 3).

% max_of/3 without its cut, as described in README section 3.
max_without_cut(X, Y, Max) :-
    X >= Y,
    Max = X.
max_without_cut(_, Y, Y).

test(without_the_cut_a_second_wrong_answer, all(M == [5, 3])) :-
    max_without_cut(5, 3, M).

test(age_of_known_animal, A == 70) :-
    age_of(rosie, A).

test(age_of_unknown_animal, throws(error(existence_error(animal, zed), _))) :-
    age_of(zed, _).

test(age_of_unbound_name, throws(error(instantiation_error, _))) :-
    age_of(_, _).

test(age_of_non_atom, throws(error(type_error(atom, 42), _))) :-
    age_of(42, _).

test(catch_specific_error, A == unknown) :-
    catch(age_of(zed, A), error(existence_error(animal, _), _), A = unknown).

test(division_by_zero_error, E == evaluation_error(zero_divisor)) :-
    catch(_ is 1/0, error(E, _), true).

test(unknown_function_error, E == type_error(evaluable, foo/0)) :-
    catch(_ is foo + 1, error(E, _), true).

test(unbound_arithmetic_error, E == instantiation_error) :-
    catch(_ is _ + 1, error(E, _), true).

test(negative_length_domain_error, E == domain_error(not_less_than_zero, -1)) :-
    catch(length(_, -1), error(E, _), true).

test(unknown_procedure_error, E == existence_error(procedure, nope/1)) :-
    catch(call(user:nope, 1), error(E, _), true).

test(must_be_positive_integer, E == type_error(positive_integer, 0)) :-
    catch(must_be(positive_integer, 0), error(E, _), true).

test(naive_exception_still_says_yes) :-
    boat_rider_naive(bruno).

test(cut_fail_says_no, fail) :-
    boat_rider(bruno).

test(cut_fail_general_rule) :-
    boat_rider(teddy).

test(cut_fail_with_unbound_name_finds_nobody, Riders == []) :-
    findall(N, boat_rider(N), Riders).

test(exceptions_table_works_both_ways,
     Riders == [rosie, tom, lily, benny, bella, coco, teddy]) :-
    findall(N, boat_rider_safe(N), Riders).

test(not_provable_true) :-
    not_provable(likes(tom, _)).

test(not_provable_false, fail) :-
    not_provable(likes(teddy, honey)).

:- end_tests(lesson11_examples).


:- begin_tests(lesson11_exercises).

test(ex11_1_all_prices, all(Name-Price == [ rosie-0, tom-3, lily-3, benny-1,
                                            bella-1, coco-1, bruno-3, teddy-1 ])) :-
    animal(Name, _, _, _),
    ticket_price(Name, Price).

test(ex11_1_deterministic, Price == 3) :-
    ticket_price(tom, Price).

test(ex11_2_first_favourite, Food == carrot) :-
    first_snack(benny, Food).

test(ex11_2_default_none, Food == none) :-
    first_snack(tom, Food).

test(ex11_3_first_smaller, Min == 2) :-
    min_of(2, 5, Min).

test(ex11_3_second_smaller, Min == 3) :-
    min_of(7, 3, Min).

test(ex11_3_equal, Min == 4) :-
    min_of(4, 4, Min).

test(ex11_3_no_red_cut_bug, fail) :-
    min_of(2, 5, 5).

test(ex11_4_fair_share, Each-Left == 3-1) :-
    share_cookies(10, 3, Each, Left).

test(ex11_4_no_friends, throws(error(type_error(positive_integer, 0), _))) :-
    share_cookies(10, 0, _, _).

test(ex11_4_negative_cookies, throws(error(type_error(nonneg, -1), _))) :-
    share_cookies(-1, 2, _, _).

test(ex11_4_unknown_cookies, throws(error(instantiation_error, _))) :-
    share_cookies(_, 2, _, _).

test(ex11_5_known, Result == age(70)) :-
    try_age(rosie, Result).

test(ex11_5_unknown, Result == unknown(zed)) :-
    try_age(zed, Result).

test(ex11_5_unbound_still_throws, throws(error(instantiation_error, _))) :-
    try_age(_, _).

test(ex11_5_wrong_type_still_throws, throws(error(type_error(atom, 42), _))) :-
    try_age(42, _).

test(ex11_6_red_house, Name == tom) :-
    oldest_in_house(red_house, Name).

test(ex11_6_blue_house, Name == rosie) :-
    oldest_in_house(blue_house, Name).

test(ex11_6_green_house, Name == bruno) :-
    oldest_in_house(green_house, Name).

test(ex11_6_one_answer_only, all(Name == [tom])) :-
    oldest_in_house(red_house, Name).

test(ex11_6_empty_house, fail) :-
    oldest_in_house(yellow_house, _).

test(ex11_7_given_child, true) :-
    oak_climber(benny).

test(ex11_7_the_exception, fail) :-
    oak_climber(coco).

test(ex11_7_grown_ups_may_not_climb, fail) :-
    oak_climber(rosie).

test(ex11_7_works_with_unbound_name, set(Name == [bella, benny, teddy])) :-
    oak_climber(Name).

:- end_tests(lesson11_exercises).
