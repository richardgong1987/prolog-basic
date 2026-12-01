/*  Lesson 06 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson06_examples).

test(answers_follow_fact_order, all(X == [tom, lily])) :-
    parent(rosie, X).

test(backtracking_skips_the_failing_bear, all(N == [teddy])) :-
    animal(N, bear, _, _),
    likes(N, apple).

test(grandchildren_in_search_tree_order, all(C-G == [tom-benny, tom-bella, lily-coco])) :-
    parent(rosie, C),
    parent(C, G).

test(clause_order_is_answer_order,
     all(Name-Snack == [ bruno-honey, teddy-honey, rosie-carrot, tom-carrot,
                         lily-carrot, benny-carrot, bella-carrot, coco-carrot ])) :-
    treat(Name, Snack).

test(slow_and_fast_grandparent_agree, Slow == Fast) :-
    findall(G-C, grandparent_slow(G, C), Slow),
    findall(G-C, grandparent_fast(G, C), Fast).

test(fast_grandparent_does_far_less_work, true(Fast * 10 < Slow)) :-
    inferences(grandparent_slow(_, _), Slow),
    inferences(grandparent_fast(_, _), Fast).

test(finite_generator_first_terminates, all(N == [1, 2, 3])) :-
    between(1, 3, N),
    between(1, inf, N).

test(infinite_generator_first_never_finishes, E == time_limit_exceeded) :-
    catch(call_with_time_limit(0.2, forall((between(1, inf, N), between(1, 3, N)), true)),
          E, true).

:- end_tests(lesson06_examples).


:- begin_tests(lesson06_exercises).

test(ex6_1_carrot_order_predicted, Names == [rosie, lily, benny]) :-
    carrot_order(Names).

test(ex6_2_children_first_then_grown_ups,
     all(N == [benny, bella, coco, teddy, rosie, tom, lily, bruno])) :-
    story_order(N).

test(ex6_3_same_answers_as_slow_version, Fast == Slow) :-
    findall(A-B, honey_housemates(A, B), Fast0), msort(Fast0, Fast),
    findall(A-B, honey_housemates_slow(A, B), Slow0), msort(Slow0, Slow),
    Fast \== [].

test(ex6_3_at_most_half_the_work, true(Fast * 2 =< Slow)) :-
    inferences(honey_housemates(_, _), Fast),
    inferences(honey_housemates_slow(_, _), Slow).

test(ex6_4_each_pair_once_per_food, Count == 10) :-
    aggregate_all(count, snack_pair(_, _, _), Count).

test(ex6_4_contains_the_bear_pair) :-
    once(( snack_pair(bruno, teddy, honey)
         ; snack_pair(teddy, bruno, honey)
         )).

test(ex6_4_never_pairs_an_animal_with_itself, fail) :-
    snack_pair(A, A, _).

test(ex6_5_youngest_first_and_terminates,
     [ all(N-A == [ coco-6, teddy-7, bella-9, benny-11,
                    lily-38, tom-40, bruno-45, rosie-70 ]),
       timeout(5)
     ]) :-
    youngest_first(N, A).

:- end_tests(lesson06_exercises).
