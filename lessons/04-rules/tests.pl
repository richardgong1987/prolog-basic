/*  Lesson 04 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson04_examples).

test(rule_is_queried_like_a_table, all(Name == [bruno, teddy])) :-
    lives_on(Name, river_road).

test(rule_with_first_argument_bound, all(Street == [river_road])) :-
    lives_on(teddy, Street).

test(grandchildren_of_rosie, all(Child == [benny, bella, coco])) :-
    grandparent(rosie, Child).

test(grandparent_backwards, all(Grandparent == [rosie])) :-
    grandparent(Grandparent, coco).

test(grandparent_yes_no) :-
    grandparent(rosie, coco).

test(every_grandparent_pair, all(G-C == [rosie-benny, rosie-bella, rosie-coco])) :-
    grandparent(G, C).

test(siblings_both_orders,
     all(Name-Other == [tom-lily, lily-tom, benny-bella, bella-benny])) :-
    sibling(Name, Other).

test(several_clauses_are_union_all, all(Name == [bruno, teddy, benny, coco, teddy])) :-
    apple_party_guest(Name).

test(distinct_drops_the_duplicate, all(Name == [bruno, teddy, benny, coco])) :-
    distinct(Name, apple_party_guest(Name)).

test(facts_and_rules_mixed, all(Name == [bruno, lily, coco])) :-
    birthday_guest(Name).

test(computed_column,
     all(Name-Age == [ rosie-71, tom-41, lily-39, benny-12,
                       bella-10, coco-7, bruno-46, teddy-8 ])) :-
    age_next_year(Name, Age).

test(computed_column_backwards, all(Who == [bella])) :-
    age_next_year(Who, 10).

test(rules_cannot_be_typed_as_queries, throws(error(existence_error(procedure, _), _))) :-
    call(user:(:-), foo(_), animal(_, _, _, _)).

test(goal_order_changes_answer_order,
     Pairs == [tom-meadow_lane, benny-meadow_lane, bella-meadow_lane,
               rosie-meadow_lane, lily-meadow_lane, coco-meadow_lane,
               bruno-river_road, teddy-river_road]) :-
    findall(N-S, lives_on_by_house(N, S), Pairs).

test(goal_order_keeps_the_same_answers, Sorted1 == Sorted2) :-
    findall(N-S, lives_on(N, S), Pairs1),
    findall(N-S, lives_on_by_house(N, S), Pairs2),
    msort(Pairs1, Sorted1),
    msort(Pairs2, Sorted2).

:- end_tests(lesson04_examples).


:- begin_tests(lesson04_exercises).

test(ex4_1_rabbits, set(Name == [bella, benny, coco, lily, rosie, tom])) :-
    rabbit(Name).

test(ex4_2_age_in_ten_years, Age == 17) :-
    age_in_ten_years(teddy, Age).

test(ex4_2_every_animal_has_a_row, Count == 8) :-
    aggregate_all(count, age_in_ten_years(_, _), Count).

test(ex4_3_aunts_and_uncles, set(Who-Child == [lily-bella, lily-benny, tom-coco])) :-
    aunt_or_uncle(Who, Child).

test(ex4_4_party_guests, set(Name == [bella, coco, rosie, teddy])) :-
    party_guest(Name).

test(ex4_4_benny_is_the_host_not_a_guest, fail) :-
    party_guest(benny).

test(ex4_5_snack_friends,
     set(Name-Other == [ benny-coco, benny-lily, benny-rosie, benny-teddy,
                         bella-coco, bella-lily,
                         bruno-teddy,
                         coco-bella, coco-benny, coco-lily, coco-teddy,
                         lily-bella, lily-benny, lily-coco, lily-rosie,
                         rosie-benny, rosie-lily,
                         teddy-benny, teddy-bruno, teddy-coco ])) :-
    snack_friend(Name, Other).

test(ex4_5_nobody_is_their_own_snack_friend, fail) :-
    snack_friend(Name, Name).

test(ex4_6_older_siblings, set(Older-Younger == [benny-bella, tom-lily])) :-
    older_sibling(Older, Younger).

:- end_tests(lesson04_exercises).
