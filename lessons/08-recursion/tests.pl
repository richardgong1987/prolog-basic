/*  Lesson 08 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson08_examples).

test(ancestors_of_coco, all(Who == [lily, rosie])) :-
    ancestor(Who, coco).

test(descendants_of_rosie_in_clause_order, all(Who == [tom, lily, benny, bella, coco])) :-
    ancestor(rosie, Who).

test(rosie_is_an_ancestor_of_coco, nondet) :-
    ancestor(rosie, coco).

% A small stack makes the overflow quick; the cleanup restores it.
test(left_recursion_overflows_the_stack,
     [ setup(( current_prolog_flag(stack_limit, Old),
               set_prolog_flag(stack_limit, 20_000_000) )),
       cleanup(set_prolog_flag(stack_limit, Old)),
       throws(error(resource_error(_), _))
     ]) :-
    ancestor_left(rosie, _).

test(tabling_makes_left_recursion_terminate,
     set(Who == [bella, benny, coco, lily, tom])) :-
    ancestor_tabled(rosie, Who).

test(untabled_gossip_circles_and_never_reaches_bruno,
     L == [lily, coco, rosie, teddy, lily, coco, rosie, teddy]) :-
    findall(Who, limit(8, hears_untabled(rosie, Who)), L).

test(tabled_gossip_finds_everyone_once,
     all(Who == [lily, coco, rosie, teddy, bruno])) :-
    hears(rosie, Who).

test(grandparent_pairs_two_generations_apart,
     all(A-D == [rosie-benny, rosie-bella, rosie-coco])) :-
    ancestor_at(A, D, 2).

test(factorial_of_five, all(F == [120])) :-
    factorial(5, F).

test(factorial_is_unbounded, [nondet, true(F == 265252859812191058636308480000000)]) :-
    factorial(30, F).

test(accumulator_version_agrees, [nondet, true(F1 == F2)]) :-
    factorial(30, F1),
    factorial_acc(30, F2).

test(factorial_is_one_way, throws(error(instantiation_error, _))) :-
    factorial(_, 120).

test(countdown_prints_then_lifts_off, Output == "3\n2\n1\nlift-off!\n") :-
    with_output_to(string(Output), once(countdown(3))).

test(is_even_four, nondet) :-
    is_even(4).

test(is_odd_seven, nondet) :-
    is_odd(7).

test(four_is_not_odd, fail) :-
    is_odd(4).

test(odd_generations_of_rosie, Ds == [tom, lily]) :-
    findall(D, odd_generation(rosie, D), Ds).

test(even_generations_of_rosie, Ds == [benny, bella, coco]) :-
    findall(D, even_generation(rosie, D), Ds).

:- end_tests(lesson08_examples).


:- begin_tests(lesson08_exercises).

test(ex8_1_descendants_of_rosie, [set(D == [bella, benny, coco, lily, tom]), timeout(5)]) :-
    descendant(rosie, D).

test(ex8_1_coco_has_no_descendants, fail) :-
    descendant(coco, _).

test(ex8_2_sum_to_100, [all(S == [5050]), timeout(5)]) :-
    sum_to(100, S).

test(ex8_2_sum_to_0, [all(S == [0]), timeout(5)]) :-
    sum_to(0, S).

test(ex8_3_two_to_the_ten, [all(R == [1024]), timeout(5)]) :-
    power(2, 10, R).

test(ex8_3_anything_to_the_zero, [all(R == [1]), timeout(5)]) :-
    power(7, 0, R).

test(ex8_3_big_powers, [R == 1267650600228229401496703205376, timeout(5)]) :-
    once(power(2, 100, R)).

test(ex8_4_digits_of_1956, [all(S == [21]), timeout(5)]) :-
    digit_sum(1956, S).

test(ex8_4_single_digit, [all(S == [7]), timeout(5)]) :-
    digit_sum(7, S).

test(ex8_5_cousins_are_same_generation, [nondet, timeout(5)]) :-
    same_generation(benny, coco).

test(ex8_5_coco_generation, [set(X == [bella, benny, coco]), timeout(5)]) :-
    same_generation(coco, X).

test(ex8_5_parent_and_child_differ, [fail, timeout(5)]) :-
    same_generation(benny, tom).

test(ex8_5_teddy_is_alone_in_his_tree, [set(X == [teddy]), timeout(5)]) :-
    same_generation(teddy, X).

test(ex8_6_coco_relatives, [set(X == [bella, benny, lily, rosie, tom]), timeout(5)]) :-
    relative(coco, X).

test(ex8_6_teddy_relatives, [set(X == [bruno]), timeout(5)]) :-
    relative(teddy, X).

test(ex8_6_different_families_are_not_relatives, [fail, timeout(5)]) :-
    relative(coco, teddy).

test(ex8_7_first_turns, all(N-Who == [0-bella, 1-benny, 2-coco, 3-bella])) :-
    between(0, 3, N),
    turn_of(N, Who).

test(ex8_7_turn_seven, all(Who == [benny])) :-
    turn_of(7, Who).

test(ex8_7_turn_twelve, all(Who == [bella])) :-
    turn_of(12, Who).

:- end_tests(lesson08_exercises).
