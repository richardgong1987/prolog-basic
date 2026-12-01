/*  Lesson 10 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson10_examples).

test(tom_likes_nothing) :-
    \+ likes(tom, _).

test(benny_likes_something, fail) :-
    \+ likes(benny, _).

test(negation_never_binds, true(var(X))) :-
    \+ likes(X, broccoli).

test(empty_house, all(House == [yellow_house])) :-
    empty_house(House).

test(likes_nothing, all(Name == [tom])) :-
    likes_nothing(Name).

test(unloved_food, all(Food == [broccoli])) :-
    unloved_food(Food).

test(oldest_generation, all(Name == [rosie, bruno])) :-
    oldest_generation(Name).

% The wrong-order rule from README section 4.  Name is a head argument, so
% the compiler does not flag it; written inline, SWI-Prolog would warn
% "Singleton variable in \+: Name".
negate_first(Name) :-
    \+ likes(Name, _),
    animal(Name, _, _, _).

test(negating_before_binding_finds_nothing, fail) :-
    negate_first(_).

test(not_unifiable_with_constants) :-
    tom \= rosie.

test(not_unifiable_fails_for_unbound_variable, fail) :-
    _ \= rosie.

test(dif_waits_then_allows, X == tom) :-
    dif(X, rosie),
    X = tom.

test(dif_waits_then_rejects, fail) :-
    dif(X, rosie),
    X = rosie.

test(coco_likes_every_red_food) :-
    forall(food(F, red), likes(coco, F)).

test(benny_misses_a_red_food, fail) :-
    forall(food(F, red), likes(benny, F)).

test(forall_over_nothing_is_true) :-
    forall(food(F, purple), likes(tom, F)).

test(likes_every_red_food, all(Name == [coco])) :-
    likes_every_red_food(Name).

:- end_tests(lesson10_examples).


:- begin_tests(lesson10_exercises).

test(ex10_1_childless, all(Name == [benny, bella, coco, teddy])) :-
    childless(Name).

test(ex10_2_skips_carrots, all(Name == [tom, bella, coco, bruno, teddy])) :-
    skips_carrots(Name).

test(ex10_3_no_red_food, all(Name == [rosie, tom, bruno])) :-
    no_red_food(Name).

test(ex10_4_only_child, set(Name == [coco, teddy])) :-
    only_child(Name).

test(ex10_5_food_only_children_like, all(Food == [apple])) :-
    food_only_children_like(Food).

test(ex10_6_likes_all_parent_foods, set(Child == [bella, benny, lily, teddy])) :-
    likes_all_parent_foods(Child).

test(ex10_6_coco_misses_carrots, fail) :-
    likes_all_parent_foods(coco).

:- end_tests(lesson10_exercises).
