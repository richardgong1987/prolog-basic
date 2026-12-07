/*  Lesson 17 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    The exercise tests never write owns, grown_up or has_grandkids as
    operators, because you declare those yourself.  Where they check the
    operator spelling, they parse a string with term_string/2 at run time,
    so a missing op/3 fails one test instead of the whole file.
*/

% The examples shown in README.md, run against village.pl and lesson.pl.
:- begin_tests(lesson17_examples).

% Section 1: operators are just terms.
test(operator_form_is_a_compound_term) :-
    1 + 2 * 3 == +(1, *(2, 3)).
test(root_of_the_tree_is_plus, [Op, Left, Right] == [(+), 1, 2*3]) :-
    1 + 2 * 3 =.. [Op, Left, Right].
test(symbol_characters_make_atoms) :-
    atom(+), atom(=..), atom(-->), atom(\==).
test(a_rule_is_one_term,
     Text == ":-(grandparent(A,B),','(parent(A,C),parent(C,B)))") :-
    with_output_to(string(Text),
                   write_canonical((grandparent(G, C) :- parent(G, P), parent(P, C)))).

% Sections 2 and 3: precedence and associativity.
test(times_before_plus, X == 7) :-
    X is 1 + 2 * 3.
test(star_is_400_yfx) :-
    current_op(400, yfx, *).
test(minus_has_two_types, set(P-T == [200-fy, 500-yfx])) :-
    current_op(P, T, -).
test(minus_groups_to_the_left, Text == "-(-(10,4),3)") :-
    with_output_to(string(Text), write_canonical(10 - 4 - 3)).
test(power_groups_to_the_right, X == 512) :-
    X is 2 ^ 3 ^ 2.
test(chained_less_than_is_a_syntax_error,
     throws(error(syntax_error(operator_clash), _))) :-
    term_string(_, "1 < 2 < 3").
test(not_is_not_an_operator_in_swi,
     throws(error(syntax_error(operator_expected), _))) :-
    term_string(_, "not not true").
test(double_negation_with_fy) :-
    \+ \+ likes(coco, apple).
test(prefix_minus_may_repeat, Text == "-(-(1))") :-
    with_output_to(string(Text), write_canonical(- - 1)).

% Section 4: your own operators.
test(likes_is_700_xfx) :-
    current_op(700, xfx, likes).
test(coco_likes_in_operator_form, all(Food == [apple, strawberry])) :-
    coco likes Food.
test(both_coats_are_one_term) :-
    likes(rosie, carrot) == (rosie likes carrot).
test(snack_sharers, all(Who == [benny, teddy, lily, bella])) :-
    coco shares_a_snack_with Who.
test(little_ones, all(Who == [bella, coco, teddy])) :-
    Who is_little.
test(two_700_operators_clash, throws(error(syntax_error(operator_clash), _))) :-
    term_string(_, "X = rosie likes carrot").

% Section 5: operators do not compute.
test(likes_is_not_a_function, throws(error(type_error(evaluable, (likes)/2), _))) :-
    _ is (3 likes 4).
test(minus_one_is_a_number) :-
    X = -1,
    integer(X).
test(minus_space_one_is_a_term, fail) :-
    X = - 1,
    integer(X).
test(minus_space_one_is_minus_of_one, Text == "-(1)") :-
    with_output_to(string(Text), write_canonical(- 1)).

% Section 6: Benny's calculator.
test(first_try_knows_a_lone_factorial, X == 120) :-
    first_try_means(X, 5!).
test(first_try_breaks_inside_a_sum, throws(error(type_error(evaluable, (!)/1), _))) :-
    first_try_means(_, 5! + 6!).
test(factorials_inside_a_sum, X == 840) :-
    X means 5! + 6!.
test(brackets_before_factorial, X == 6) :-
    X means (2 + 1)!.
test(factorial_holds_tighter_than_plus, X == 3) :-
    X means 2 + 1!.
test(glue_words_and_numbers, X == 'rosie is 70') :-
    X means rosie ++ ' is ' ++ 7 * 10.
test(catch_all_hands_over_to_is, X =:= 4) :-
    X means sqrt(16).
test(catch_all_cannot_see_factorial_inside, throws(error(type_error(evaluable, (!)/1), _))) :-
    _ means sqrt(3!).

% Section 7: picnic baskets.
test(coco_basket, X == [apple, strawberry]) :-
    X holds coco.
test(teddy_basket, X == [honey, apple]) :-
    X holds teddy.
test(first_try_or_keeps_two_apples, X == [apple, strawberry, honey, apple]) :-
    first_try_or([apple, strawberry], [honey, apple], X).
test(and_is_intersect, X == [apple]) :-
    X holds coco and teddy.
test(or_is_union, X == [apple, strawberry, honey]) :-
    X holds coco or teddy.
test(minus_is_except, X == [carrot]) :-
    X holds lily minus coco.
test(and_holds_tighter_than_or, X == [apple, carrot, strawberry]) :-
    X holds coco and teddy or lily.
test(brackets_change_the_basket, X == [apple, strawberry]) :-
    X holds coco and (teddy or lily).
test(builtin_intersection, X == [apple]) :-
    intersection([apple, strawberry], [honey, apple], X).
test(builtin_union, X == [strawberry, honey, apple]) :-
    union([apple, strawberry], [honey, apple], X).
test(builtin_subtract, X == [strawberry]) :-
    subtract([apple, strawberry], [honey, apple], X).
test(builtin_list_to_set, X == [apple, strawberry, honey]) :-
    list_to_set([apple, strawberry, honey, apple], X).

:- end_tests(lesson17_examples).


% The exercises.
:- begin_tests(lesson17_exercises).

% 17.1
test(ex17_1_owns_is_declared_like_likes) :-
    current_op(700, xfx, owns).
test(ex17_1_owns_reads_like_a_sentence, Term == owns(benny, kite)) :-
    term_string(Term, "benny owns kite").
test(ex17_1_four_toys, set(Who-Toy == [bella-drum, benny-kite, coco-bucket, teddy-kite])) :-
    owns(Who, Toy).
test(ex17_1_two_kites, all(Who == [benny, teddy])) :-
    owns(Who, kite).

% 17.2
test(ex17_2_minus_groups_to_the_left, [Op, Left, Right] == [(-), 10-4, 3]) :-
    parts(10 - 4 - 3, Op, Left, Right).
test(ex17_2_power_groups_to_the_right, [Op, Left, Right] == [(^), 2, 3^2]) :-
    parts(2 ^ 3 ^ 2, Op, Left, Right).
test(ex17_2_and_before_or, [Op, Left, Right] == [(or), coco and teddy, lily]) :-
    parts(coco and teddy or lily, Op, Left, Right).
test(ex17_2_own_operator, [Op, Left, Right] == [(likes), rosie, carrot]) :-
    parts(rosie likes carrot, Op, Left, Right).
test(ex17_2_an_atom_has_no_parts, fail) :-
    parts(rosie, _, _, _).
test(ex17_2_a_postfix_term_has_one_part, fail) :-
    parts(5!, _, _, _).

% 17.3
test(ex17_3_grown_up_is_prefix) :-
    current_op(200, Type, grown_up),
    memberchk(Type, [fx, fy]).
test(ex17_3_has_grandkids_is_postfix) :-
    current_op(200, Type, has_grandkids),
    memberchk(Type, [xf, yf]).
test(ex17_3_both_read_like_sentences, [A, B] == [grown_up(tom), has_grandkids(rosie)]) :-
    term_string(A, "grown_up tom"),
    term_string(B, "rosie has_grandkids").
test(ex17_3_grown_ups, set(Who == [bruno, lily, rosie, tom])) :-
    grown_up(Who).
test(ex17_3_benny_is_not_grown_up, fail) :-
    grown_up(benny).
test(ex17_3_only_rosie_has_grandkids, all(Who == [rosie])) :-
    has_grandkids(Who).

% 17.4
test(ex17_4_coco_or_teddy_but_not_both, Sorted == [honey, strawberry]) :-
    either_but_not_both(coco, teddy, Foods),
    msort(Foods, Sorted).
test(ex17_4_lily_or_coco_but_not_both, Sorted == [apple, carrot]) :-
    either_but_not_both(lily, coco, Foods),
    msort(Foods, Sorted).
test(ex17_4_bruno_or_teddy_but_not_both, Foods == [apple]) :-
    either_but_not_both(bruno, teddy, Foods).
test(ex17_4_tom_likes_nothing, Foods == [carrot]) :-
    either_but_not_both(tom, rosie, Foods).
test(ex17_4_same_friend_twice, Foods == []) :-
    either_but_not_both(coco, coco, Foods).

% 17.5
test(ex17_5_one_age, V == 70) :-
    age_value(V, age_of rosie).
test(ex17_5_age_gap, V == 64) :-
    age_value(V, age_of rosie - age_of coco).
test(ex17_5_average, V =:= 39) :-
    age_value(V, age_of tom avg age_of lily).
test(ex17_5_avg_and_plus_group_to_the_left, V =:= 20) :-
    age_value(V, age_of benny avg age_of bella + 2 * 5).
test(ex17_5_plain_numbers, V == 12) :-
    age_value(V, 3 * 4).
test(ex17_5_unknown_animal_fails, fail) :-
    age_value(_, age_of daisy).

% 17.6
test(ex17_6_times_before_plus, Text == '(1 + (2 * 3))') :-
    bracketed(1 + 2 * 3, Text).
test(ex17_6_minus_groups_to_the_left, Text == '((10 - 4) - 3)') :-
    bracketed(10 - 4 - 3, Text).
test(ex17_6_power_groups_to_the_right, Text == '(2 ^ (3 ^ 2))') :-
    bracketed(2 ^ 3 ^ 2, Text).
test(ex17_6_prefix_minus, Text == '(- (- 1))') :-
    bracketed(- - 1, Text).
test(ex17_6_postfix_factorial, Text == '(2 + (1 !))') :-
    bracketed(2 + 1 !, Text).
test(ex17_6_own_operators, Text == '((coco and teddy) or lily)') :-
    bracketed(coco and teddy or lily, Text).
test(ex17_6_a_plain_atom, Text == rosie) :-
    bracketed(rosie, Text).
test(ex17_6_a_function_stays_as_it_is, Text == 'sqrt(16)') :-
    bracketed(sqrt(16), Text).

:- end_tests(lesson17_exercises).
