/*  Lesson 03 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson03_examples).

test(shared_variable_is_a_join,
     all(Name-Street == [ rosie-meadow_lane, tom-meadow_lane, lily-meadow_lane,
                          benny-meadow_lane, bella-meadow_lane, coco-meadow_lane,
                          bruno-river_road, teddy-river_road ])) :-
    animal(Name, _, _, House),
    house(House, Street).

test(join_and_filter, all(Name == [rosie, tom, lily, benny, bella, coco])) :-
    animal(Name, _, _, House),
    house(House, meadow_lane).

test(likes_join_food,
     all(Name-Food == [ lily-strawberry, benny-apple, bella-strawberry,
                        coco-apple, coco-strawberry, teddy-apple ])) :-
    likes(Name, Food),
    food(Food, red).

test(three_table_chain, all(Name-Food == [bruno-honey, teddy-honey, teddy-apple])) :-
    house(House, river_road),
    animal(Name, _, _, House),
    likes(Name, Food).

test(four_table_chain,
     all(Name-Food == [ lily-strawberry, benny-apple, bella-strawberry,
                        coco-apple, coco-strawberry ])) :-
    animal(Name, rabbit, _, House),
    house(House, meadow_lane),
    likes(Name, Food),
    food(Food, red).

test(self_join_same_house, all(Other == [tom, bella])) :-
    animal(benny, _, _, House),
    animal(Other, _, _, House),
    Other \== benny.

test(self_join_grandparent, all(Grandma-Parent == [rosie-lily])) :-
    parent(Grandma, Parent),
    parent(Parent, coco).

test(bracketed_or, all(Name == [tom, benny, bella, bruno, teddy])) :-
    animal(Name, _, _, House),
    ( House = red_house ; House = green_house ).

test(unbracketed_or_leaves_name_unbound, Answers =@= [ tom-red_house, benny-red_house,
                                                       bella-red_house, _-green_house ]) :-
    findall(Name-House,
            ( animal(Name, _, _, House), House = red_house ; House = green_house ),
            Answers).

test(no_shared_variable_is_a_cross_join, Count == 4) :-
    aggregate_all(count, ( house(_, meadow_lane), food(_, red) ), Count).

test(joins_repeat_answers, all(Name == [lily, benny, bella, coco, coco, teddy])) :-
    likes(Name, Food),
    food(Food, red).

test(goal_order_changes_order_not_answers, Sorted1 == Sorted2) :-
    findall(N, (animal(N, _, _, H), house(H, river_road)), Names1),
    findall(N, (house(H, river_road), animal(N, _, _, H)), Names2),
    msort(Names1, Sorted1),
    msort(Names2, Sorted2).

:- end_tests(lesson03_examples).


:- begin_tests(lesson03_exercises).

test(ex3_1_every_animal_has_a_street,
     set(Name-Street == [ bella-meadow_lane, benny-meadow_lane, bruno-river_road,
                          coco-meadow_lane, lily-meadow_lane, rosie-meadow_lane,
                          teddy-river_road, tom-meadow_lane ])) :-
    street_of(Name, Street).

test(ex3_2_carrot_lovers,
     set(Name-House == [benny-red_house, lily-blue_house, rosie-blue_house])) :-
    carrot_lover(Name, House).

test(ex3_3_housemates_count, Count == 14) :-
    aggregate_all(count, housemate(_, _), Count).

test(ex3_3_benny_housemates, set(Other == [bella, tom])) :-
    housemate(benny, Other).

test(ex3_3_nobody_is_own_housemate, fail) :-
    housemate(Name, Name).

test(ex3_4_river_road_snacks_keep_duplicates, Sorted == [apple, honey, honey]) :-
    findall(Food, river_road_snack(Food), Foods),
    msort(Foods, Sorted).

test(ex3_5_cousins,
     set(Name-Cousin == [bella-coco, benny-coco, coco-bella, coco-benny])) :-
    cousin(Name, Cousin).

test(ex3_5_siblings_are_not_cousins, fail) :-
    cousin(benny, bella).

test(ex3_6_street_neighbours_count, Count == 18) :-
    aggregate_all(count, street_neighbour(_, _), Count).

test(ex3_6_tom_and_rosie_are_street_neighbours) :-
    street_neighbour(tom, rosie).

test(ex3_6_housemates_are_not_street_neighbours, fail) :-
    street_neighbour(tom, benny).

:- end_tests(lesson03_exercises).
