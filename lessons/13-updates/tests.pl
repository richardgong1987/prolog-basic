/*  Lesson 13 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    Every test that changes data runs inside snapshot/1, so nothing leaks
    from one test to the next.  Test bodies run in the unit's own module,
    so direct assertz/retract calls name the user module: user:likes(...).
*/

% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson13_examples).

test(static_predicates_refuse_changes,
     throws(error(permission_error(modify, static_procedure, house/2), _))) :-
    assertz(user:house(purple_house, meadow_lane)).

test(assertz_adds_a_row, Count == 9) :-
    snapshot(( assertz(user:animal(daisy, rabbit, 0, blue_house)),
               animal(daisy, rabbit, 0, blue_house),
               aggregate_all(count, animal(_, _, _, _), Count) )).

test(asserta_puts_the_fact_first, Fans == [tom, bruno, teddy]) :-
    snapshot(( asserta(user:likes(tom, honey)),
               findall(Who, likes(Who, honey), Fans) )).

test(retract_with_variables_removes_one_per_answer, Foods-Left == [carrot, strawberry]-0) :-
    snapshot(( findall(F, retract(user:likes(lily, F)), Foods),
               aggregate_all(count, likes(lily, _), Left) )).

test(retractall_removes_every_match, fail) :-
    snapshot(( retractall(user:likes(teddy, _)),
               likes(teddy, _) )).

test(retract_of_nothing_fails, fail) :-
    retract(user:likes(nobody, nothing)).

test(retractall_of_nothing_succeeds) :-
    retractall(user:likes(nobody, _)).

test(birthday_is_an_update, Age == 8) :-
    snapshot(( birthday(teddy),
               animal(teddy, _, Age, _) )).

test(failed_transaction_rolls_back, Count == 1) :-
    \+ transaction(( retract(user:animal(rosie, _, _, _)), fail )),
    aggregate_all(count, animal(rosie, _, _, _), Count).

test(snapshot_sees_its_changes_then_discards_them, Inside-After == 0-11) :-
    snapshot(( retractall(user:likes(_, _)),
               aggregate_all(count, likes(_, _), Inside) )),
    aggregate_all(count, likes(_, _), After).

test(move_in_adds_a_row, Age == 0) :-
    snapshot(( move_in(daisy, rabbit, 0, blue_house),
               animal(daisy, rabbit, Age, blue_house) )).

test(move_in_rejects_a_duplicate_name,
     throws(error(duplicate_key(animal, tom), _))) :-
    move_in(tom, rabbit, 1, red_house).

test(move_in_rejects_an_unknown_house,
     throws(error(existence_error(house, treehouse), _))) :-
    move_in(olly, owl, 3, treehouse).

test(deleting_leaves_orphans, Child == teddy) :-
    snapshot(( retract(user:animal(teddy, _, _, _)),
               \+ animal(teddy, _, _, _),
               parent(bruno, Child) )).

test(logical_update_view_copies_each_animal_once, Count == 16) :-
    snapshot(( forall(animal(N, K, A, H), assertz(user:animal(N, K, A, H))),
               aggregate_all(count, animal(_, _, _, _), Count) )).

:- end_tests(lesson13_examples).


:- begin_tests(lesson13_exercises).

test(ex13_1_removes_the_row, Left == [honey]) :-
    snapshot(( stop_liking(teddy, apple),
               findall(F, likes(teddy, F), Left) )).

test(ex13_1_nothing_to_delete_still_succeeds, Count == 11) :-
    snapshot(( stop_liking(tom, honey),
               aggregate_all(count, likes(_, _), Count) )).

test(ex13_2_adds_the_row, Fans == [bruno, teddy, tom]) :-
    snapshot(( start_liking(tom, honey),
               findall(Who, likes(Who, honey), Fans) )).

test(ex13_2_never_twice, Count == 1) :-
    snapshot(( start_liking(tom, honey),
               start_liking(tom, honey),
               aggregate_all(count, likes(tom, honey), Count) )).

test(ex13_2_existing_row_kept_once, Count == 1) :-
    snapshot(( start_liking(benny, carrot),
               aggregate_all(count, likes(benny, carrot), Count) )).

test(ex13_3_moves, Row == animal(tom, rabbit, 40, yellow_house)) :-
    snapshot(( move_house(tom, yellow_house),
               animal(tom, Kind, Age, House),
               Row = animal(tom, Kind, Age, House) )).

test(ex13_3_still_one_row, Count == 8) :-
    snapshot(( move_house(tom, yellow_house),
               aggregate_all(count, animal(_, _, _, _), Count) )).

test(ex13_3_unknown_house, throws(error(existence_error(house, treehouse), _))) :-
    snapshot(move_house(tom, treehouse)).

test(ex13_3_unknown_animal, throws(error(existence_error(animal, zed), _))) :-
    snapshot(move_house(zed, red_house)).

test(ex13_4_total_age, Total-Count == 234-8) :-
    snapshot(( everyone_older(1),
               aggregate_all(sum(A), animal(_, _, A, _), Total),
               aggregate_all(count, animal(_, _, _, _), Count) )).

test(ex13_4_rosie, Age == 80) :-
    snapshot(( everyone_older(10),
               animal(rosie, _, Age, _) )).

test(ex13_5_gone_with_likes, Animals-Likes == 7-9) :-
    snapshot(( move_away(teddy),
               \+ animal(teddy, _, _, _),
               \+ likes(teddy, _),
               aggregate_all(count, animal(_, _, _, _), Animals),
               aggregate_all(count, likes(_, _), Likes) )).

test(ex13_5_others_untouched) :-
    snapshot(( move_away(teddy),
               likes(bruno, honey),
               animal(bruno, bear, 45, green_house) )).

test(ex13_5_unknown_animal, throws(error(existence_error(animal, zed), _))) :-
    snapshot(move_away(zed)).

:- end_tests(lesson13_exercises).
