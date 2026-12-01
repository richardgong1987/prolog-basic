/*  Lesson 09 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)
*/

% The examples shown in README.md.
:- begin_tests(lesson09_examples).

test(head_and_tail, H-T == carrot-[apple, honey]) :-
    [H|T] = [carrot, apple, honey].

test(two_heads_and_a_rest, A-B-Rest == carrot-apple-[honey]) :-
    [A, B|Rest] = [carrot, apple, honey].

test(empty_list_has_no_head, fail) :-
    [_|_] = [].

test(list_is_a_chain_of_cons_cells, X == [a, b]) :-
    X = '[|]'(a, '[|]'(b, [])).

test(first_item_on_teddys_list, First == honey) :-
    shopping_list(teddy, [First|_]).

test(my_length_counts, N == 3) :-
    my_length([carrot, apple, honey], N).

test(my_sum_adds, S == 148) :-
    my_sum([70, 40, 38], S).

test(my_member_enumerates, all(X == [carrot, apple])) :-
    my_member(X, [carrot, apple]).

test(my_last_finds_the_end, all(X == [honey])) :-
    my_last([carrot, apple, honey], X).

test(accumulator_sum_agrees, S == 148) :-
    sum_acc([70, 40, 38], S).

test(msort_keeps_duplicates, S == [apple, honey, honey, honey]) :-
    shopping_list(teddy, L),
    msort(L, S).

test(sort_drops_duplicates, S == [apple, honey]) :-
    shopping_list(teddy, L),
    sort(L, S).

test(sort4_descending_keeps_duplicates, S == [3, 3, 2, 1]) :-
    sort(0, @>=, [3, 1, 2, 3], S).

test(nth1_backwards_finds_the_position, all(I == [2])) :-
    nth1(I, [carrot, apple, honey], apple).

test(append_splits_every_way,
     all(X-Y == [ []-[a, b, c], [a]-[b, c], [a, b]-[c], [a, b, c]-[] ])) :-
    append(X, Y, [a, b, c]).

test(append_finds_the_prefix, all(X == [[a, b]])) :-
    append(X, [c], [a, b, c]).

test(maplist_maps, L == [12, 24, 36]) :-
    maplist([X, Y]>>(Y is X * 12), [1, 2, 3], L).

test(maplist_checks_all, fail) :-
    maplist(atom, [a, 1, c]).

test(include_filters_with_the_village, Red == [apple, strawberry]) :-
    include([F]>>food(F, red), [carrot, apple, honey, strawberry], Red).

test(partition_splits, Kids-Grown == [6, 11]-[70, 40]) :-
    partition([X]>>(X < 12), [70, 6, 11, 40], Kids, Grown).

test(foldl_reduces, Sum == 6) :-
    foldl([X, A0, A]>>(A is A0 + X), [1, 2, 3], 0, Sum).

test(colours_of_bennys_list, Colours == [orange, red, orange]) :-
    shopping_list(benny, L),
    maplist([F, C]>>food(F, C), L, Colours).

test(findall_collects_rows_into_a_list,
     Rabbits-Count == [rosie, tom, lily, benny, bella, coco]-6) :-
    findall(N, animal(N, rabbit, _, _), Rabbits),
    length(Rabbits, Count).

:- end_tests(lesson09_examples).


:- begin_tests(lesson09_exercises).

test(ex9_1_second_element, all(X == [apple])) :-
    second([carrot, apple, honey], X).

test(ex9_1_too_short, fail) :-
    second([carrot], _).

test(ex9_2_honey_on_teddys_list, [all(N == [3]), timeout(5)]) :-
    shopping_list(teddy, L),
    count_of(honey, L, N).

test(ex9_2_not_on_the_list, [all(N == [0]), timeout(5)]) :-
    count_of(broccoli, [carrot, apple], N).

test(ex9_3_reverse_three, [all(R == [[3, 2, 1]]), timeout(5)]) :-
    my_reverse([1, 2, 3], R).

test(ex9_3_reverse_empty, [all(R == [[]]), timeout(5)]) :-
    my_reverse([], R).

test(ex9_4_red_foods, M == [apple, strawberry]) :-
    foods_of_colour([carrot, apple, honey, strawberry], red, M).

test(ex9_4_no_match_is_empty, M == []) :-
    foods_of_colour([carrot, honey], green, M).

test(ex9_5_ages_forwards, all(A == [[70, 6]])) :-
    ages_of([rosie, coco], A).

test(ex9_5_ages_backwards, all(N == [[rosie, coco]])) :-
    ages_of(N, [70, 6]).

test(ex9_6_rosie_down_to_coco, [all(L == [[rosie, lily, coco]]), timeout(5)]) :-
    family_line(rosie, coco, L).

test(ex9_6_one_step, [all(L == [[tom, bella]]), timeout(5)]) :-
    family_line(tom, bella, L).

test(ex9_6_every_line_from_rosie,
     [ set(D-L == [ bella-[rosie, tom, bella], benny-[rosie, tom, benny],
                    coco-[rosie, lily, coco], lily-[rosie, lily], tom-[rosie, tom] ]),
       timeout(5) ]) :-
    family_line(rosie, D, L).

test(ex9_6_no_line_upwards, [fail, timeout(5)]) :-
    family_line(coco, rosie, _).

:- end_tests(lesson09_exercises).
