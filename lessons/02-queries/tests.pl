/*  Lesson 02 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson02_examples).

test(constants_filter_variables_fill_in, Kind-Age-House == bear-7-green_house) :-
    animal(teddy, Kind, Age, House).

test(answers_come_in_fact_order,
     all(Name-Age == [rosie-70, tom-40, lily-38, benny-11, bella-9, coco-6])) :-
    animal(Name, rabbit, Age, _).

test(underscore_skips_a_column, all(Name == [bruno, teddy])) :-
    animal(Name, bear, _, _).

test(all_constants_is_a_yes_no_question) :-
    animal(teddy, _, _, _).

test(repeated_variable_means_equal_columns, all(Who == [coco, teddy])) :-
    photo(Who, Who).

test(nobody_is_their_own_parent, fail) :-
    parent(X, X).

test(comma_is_and, all(Name == [tom, lily, benny])) :-
    animal(Name, rabbit, Age, _),
    Age > 10,
    Age < 50.

test(testing_before_finding_is_an_error, throws(error(instantiation_error, _))) :-
    Age < 12,
    animal(_, _, Age, _).

test(at_less_compares_names, all(Name == [benny, bella, bruno])) :-
    animal(Name, _, _, _),
    Name @< c.

test(arithmetic_equal_evaluates) :-
    70 =:= 70.0.

test(identical_does_not_evaluate, fail) :-
    70 == 70.0.

test(not_identical_filters_names, all(Food == [carrot, honey, broccoli])) :-
    food(Food, Colour),
    Colour \== red.

test(capital_letter_matches_every_kind, all(Bear == [rabbit, rabbit, rabbit, rabbit,
                                                     rabbit, rabbit, bear, bear])) :-
    animal(_, Bear, _, _).

:- end_tests(lesson02_examples).


:- begin_tests(lesson02_exercises).

test(ex2_1_bears, all(Name == [bruno, teddy])) :-
    bear(Name).

test(ex2_2_blue_house, all(Name-Age == [rosie-70, lily-38, coco-6])) :-
    blue_house_resident(Name, Age).

test(ex2_3_grown_ups, all(Name == [rosie, tom, lily, bruno])) :-
    grown_up(Name).

test(ex2_4_no_selfies,
     set(Taker-Subject == [bella-benny, benny-teddy, lily-coco])) :-
    photo_of_someone_else(Taker, Subject).

test(ex2_5_rabbits_strictly_between, all(Name-Age == [lily-38, benny-11, bella-9])) :-
    rabbit_between(Name, Age).

test(ex2_6_early_children, all(Name == [benny, bella])) :-
    early_child(Name).

:- end_tests(lesson02_exercises).
