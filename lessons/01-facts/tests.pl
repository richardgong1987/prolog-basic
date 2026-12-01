/*  Lesson 01 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against village.pl.
:- begin_tests(lesson01_examples).

test(stored_row_is_true) :-
    house(red_house, meadow_lane).

test(missing_row_is_false, fail) :-
    house(red_house, river_road).

test(variables_are_filled_in, Kind-Age-House == rabbit-70-blue_house) :-
    animal(rosie, Kind, Age, House).

% Read the text as Prolog would read it from a file.
test(lowercase_is_an_atom) :-
    term_string(Term, "rosie"),
    atom(Term).

test(uppercase_is_a_variable) :-
    term_string(Term, "Rosie"),
    var(Term).

% Test bodies run in the unit's own module, so name the user module
% explicitly to get the same error as at the ?- prompt.
test(wrong_arity_is_an_unknown_procedure,
     throws(error(existence_error(procedure, animal/2), _))) :-
    call(user:animal, rosie, rabbit).

:- end_tests(lesson01_examples).


:- begin_tests(lesson01_exercises).

test(ex1_1_toys, set(Owner-Toy == [ bella-ball, bella-doll, benny-kite,
                                    coco-ball, teddy-drum ])) :-
    toy(Owner, Toy).

test(ex1_2_trees, set(Name-Kind-Height == [ little_apple-apple-4,
                                            old_oak-oak-30,
                                            tall_pine-pine-25 ])) :-
    tree(Name, Kind, Height).

test(ex1_3_coco_has_four_friends,
     set(Friend == ['Mr. Owl', bella, benny, teddy])) :-
    friend(coco, Friend).

test(ex1_4_weather_today, all(Today == [sunny])) :-
    weather(Today).

test(ex1_4_weather_by_day, set(Day-Weather == [monday-rainy, tuesday-windy])) :-
    weather(Day, Weather).

test(ex1_5_known_colours, set(Animal-Colour == [lily-pink, rosie-blue])) :-
    favourite_colour(Animal, Colour).

test(ex1_5_unknown_colour_has_no_answer, fail) :-
    favourite_colour(tom, _).

:- end_tests(lesson01_exercises).
