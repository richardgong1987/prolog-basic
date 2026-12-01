/*  Lesson 12 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson12_examples).

test(findall_in_fact_order, Names == [rosie, tom, lily, benny, bella, coco]) :-
    findall(Name, animal(Name, rabbit, _, _), Names).

test(findall_with_pair_template, Kids == [benny-11, bella-9, coco-6, teddy-7]) :-
    findall(Name-Age, (animal(Name, _, Age, _), Age < 12), Kids).

test(findall_on_nothing_is_empty_list, Names == []) :-
    findall(Name, animal(Name, cat, _, _), Names).

test(findall_keeps_duplicates, Foods == [ carrot, carrot, strawberry, carrot, apple,
                                          strawberry, apple, strawberry, honey,
                                          honey, apple ]) :-
    findall(Food, likes(_, Food), Foods).

test(bagof_groups_by_free_variable,
     all(House-Names == [ blue_house-[rosie, lily, coco],
                          green_house-[bruno, teddy],
                          red_house-[tom, benny, bella] ])) :-
    bagof(Name, Kind^Age^animal(Name, Kind, Age, House), Names).

test(bagof_groups_by_two_variables,
     all(Kind-House-Names == [ bear-green_house-[bruno, teddy],
                               rabbit-blue_house-[rosie, lily, coco],
                               rabbit-red_house-[tom, benny, bella] ])) :-
    bagof(Name, Age^animal(Name, Kind, Age, House), Names).

test(bagof_without_caret_gives_one_group_per_row, Count == 8) :-
    aggregate_all(count, bagof(_, animal(_, _, _, _), _), Count).

test(bagof_on_nothing_fails, fail) :-
    bagof(Name, animal(Name, cat, _, _), _).

test(setof_distinct_sorted, Foods == [apple, carrot, honey, strawberry]) :-
    setof(Food, Name^likes(Name, Food), Foods).

test(setof_kinds, Kinds == [bear, rabbit]) :-
    setof(Kind, Name^Age^House^animal(Name, Kind, Age, House), Kinds).

test(setof_sort_by_age_first,
     ByAge == [6-coco, 7-teddy, 9-bella, 11-benny, 38-lily, 40-tom, 45-bruno, 70-rosie]) :-
    setof(Age-Name, Kind^House^animal(Name, Kind, Age, House), ByAge).

test(setof_fans_per_food,
     all(Food-Fans == [ apple-[benny, coco, teddy], carrot-[benny, lily, rosie],
                        honey-[bruno, teddy], strawberry-[bella, coco, lily] ])) :-
    setof(Name, likes(Name, Food), Fans).

test(count_all, N == 8) :-
    aggregate_all(count, animal(_, _, _, _), N).

test(sum_rabbit_ages, S == 174) :-
    aggregate_all(sum(Age), animal(_, rabbit, Age, _), S).

test(max_age, M == 70) :-
    aggregate_all(max(Age), animal(_, _, Age, _), M).

test(min_age, M == 6) :-
    aggregate_all(min(Age), animal(_, _, Age, _), M).

test(bag_of_lily_foods, L == [carrot, strawberry]) :-
    aggregate_all(bag(Food), likes(lily, Food), L).

test(set_of_liked_foods, L == [apple, carrot, honey, strawberry]) :-
    aggregate_all(set(Food), likes(_, Food), L).

test(max_with_witness, Age-Name == 70-rosie) :-
    aggregate_all(max(Age, Name), animal(Name, _, Age, _), max(Age, Name)).

test(count_on_nothing_is_zero, N == 0) :-
    aggregate_all(count, animal(_, cat, _, _), N).

test(sum_on_nothing_is_zero, S == 0) :-
    aggregate_all(sum(Age), animal(_, cat, Age, _), S).

test(max_on_nothing_fails, fail) :-
    aggregate_all(max(Age), animal(_, cat, Age, _), _).

test(aggregate_count_per_food,
     all(Food-Fans == [apple-3, carrot-3, honey-2, strawberry-3])) :-
    aggregate(count, Name^likes(Name, Food), Fans).

test(average_age_skips_empty_houses,
     all(House-Avg == [blue_house-38, green_house-26, red_house-20])) :-
    average_age(House, Avg).

test(house_size_keeps_empty_houses,
     all(House-N == [red_house-3, blue_house-3, green_house-2, yellow_house-0])) :-
    house_size(House, N).

test(crowded_houses, all(House == [red_house, blue_house])) :-
    crowded_house(House).

test(distinct_keeps_first_seen_order, all(Food == [carrot, strawberry, apple, honey])) :-
    distinct(Food, likes(_, Food)).

test(top_three, all(Name-Age == [rosie-70, bruno-45, tom-40])) :-
    limit(3, order_by([desc(Age)], animal(Name, _, Age, _))).

test(limit_outside_offset, all(Name == [bruno, tom])) :-
    limit(2, offset(1, order_by([desc(Age)], animal(Name, _, Age, _)))).

test(offset_outside_limit, all(Name == [bruno])) :-
    offset(1, limit(2, order_by([desc(Age)], animal(Name, _, Age, _)))).

test(two_sort_keys, all(Name == [bruno, teddy, rosie, tom, lily, benny, bella, coco])) :-
    order_by([asc(Kind), desc(Age)], animal(Name, Kind, Age, _)).

test(children_lists,
     all(Parent-Kids == [ bruno-[teddy], lily-[coco],
                          rosie-[lily, tom], tom-[bella, benny] ])) :-
    children(Parent, Kids).

test(children_of_childless_fails, fail) :-
    children(benny, _).

test(family_tree_of_rosie,
     Tree == node(rosie, [ node(tom,  [node(benny, []), node(bella, [])]),
                           node(lily, [node(coco, [])]) ])) :-
    family_tree(rosie, Tree).

:- end_tests(lesson12_examples).


:- begin_tests(lesson12_exercises).

test(ex12_1_rabbit_names, Names == [rosie, tom, lily, benny, bella, coco]) :-
    rabbit_names(Names).

test(ex12_2_fans_per_food,
     set(Food-Count == [ apple-3, broccoli-0, carrot-3, honey-2, strawberry-3 ])) :-
    food_fan_count(Food, Count).

test(ex12_2_broccoli_has_zero, Count == 0) :-
    food_fan_count(broccoli, Count).

test(ex12_3_one_sorted_list_per_house,
     set(House-Names == [ blue_house-[coco, lily, rosie],
                          green_house-[bruno, teddy],
                          red_house-[bella, benny, tom] ])) :-
    house_members(House, Names).

test(ex12_3_empty_house_has_no_answer, fail) :-
    house_members(yellow_house, _).

test(ex12_4_each_street_once,
     set(Street-Count == [meadow_lane-6, river_road-2])) :-
    street_population(Street, Count).

test(ex12_5_second_oldest, all(Name == [bruno])) :-
    second_oldest(Name).

test(ex12_6_descendants,
     set(Name-Count == [ bella-0, benny-0, bruno-1, coco-0,
                         lily-1, rosie-5, teddy-0, tom-2 ])) :-
    descendant_count(Name, Count).

:- end_tests(lesson12_exercises).
