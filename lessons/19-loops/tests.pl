/*  Lesson 19 tests.  Included by exercises.pl and solutions.pl, so the
    same tests check your answers and the reference answers.
    (library(plunit) is loaded by the including file: begin_tests/1 is
    ignored when plunit is first loaded from inside an included file.)

    Nothing here touches the keyboard.  "Typed" input comes from a string
    (open_string/2) and the printed output is caught in a string
    (with_output_to/2), so every loop can be checked exactly.
    A forgotten final cut is caught with findall/3 + limit/2: the loop is
    asked for more answers than it should ever give.
*/

%   output_of(:Goal, -Text): run Goal once and catch what it prints.
output_of(Goal, Text) :-
    with_output_to(string(Text), Goal).

%   run_typed(+Typed, -In, -Out, :Goal, -Text): run Goal once, with In
%   reading from the string Typed and Out printing into the string Text.
run_typed(Typed, In, Out, Goal, Text) :-
    setup_call_cleanup(open_string(Typed, In),
                       with_output_to(string(Text),
                                      ( current_output(Out),
                                        once(Goal) )),
                       close(In)).

%   contains(+Text, +Part): Part appears somewhere in Text.
contains(Text, Part) :-
    once(sub_string(Text, _, _, _, Part)).


% The examples shown in README.md, run against lesson.pl.
:- begin_tests(lesson19_examples).

test(countdown_prints_before_the_call,
     Text == "3\n2\n1\nThe stand is closed!\n") :-
    output_of(closing_countdown(3), Text).

test(count_up_prints_after_the_call, Text == "1\n2\n3\n") :-
    output_of(count_up(3), Text).

test(sum_to_100, [nondet, Sum == 5050]) :-
    sum_to(100, Sum).

test(n_minus_1_is_a_term_not_a_number, Text-Ok == "3\n3-1\n3-1-1\n"-false) :-
    with_output_to(string(Text),
                   ( broken_countdown(3) -> Ok = true ; Ok = false )).

test(between_and_forall_count_down_too, Text == "3\n2\n1\nThe stand is closed!\n") :-
    output_of(countdown_with_between(3), Text).

test(failure_driven_loop_thanks_everyone) :-
    output_of(thank_customers, Text),
    Text == "Thank you, coco, for the lemonade!\n\c
             Thank you, teddy, for the lemonade!\n\c
             Thank you, benny, for the cookie!\n\c
             Thank you, rosie, for the lemonade!\n\c
             Thank you, teddy, for the cookie!\n".

test(without_the_second_clause_the_loop_fails, fail) :-
    with_output_to(string(_), thank_customers_no_end).

test(filter_inside_the_loop, Text == "benny is 11\nrosie is 70\n") :-
    output_of(big_customers, Text).

test(stop_early_when_the_test_succeeds,
     Text == "Thank you, coco!\nThank you, teddy!\nThank you, benny!\n") :-
    output_of(thank_up_to(benny), Text).

test(forall_is_the_same_loop) :-
    output_of(thank_customers, Loop),
    output_of(thank_with_forall, Forall),
    Loop == Forall.

test(a_failure_driven_loop_cannot_keep_a_total,
     Count-Text == 0-"so far: 1\nso far: 1\nso far: 1\n") :-
    with_output_to(string(Text), count_lemonades_badly(Count)).

test(an_aggregate_can, Count == 3) :-
    count_lemonades(Count).

test(output_is_not_undone_by_backtracking, Text == "hello\n") :-
    with_output_to(string(Text), ( write(hello), nl, fail ; true )).

test(repeat_reads_until_close, Text == "lemonade\ncookie\nclose\n") :-
    setup_call_cleanup(
        open_string("lemonade. cookie. close. hello.", In),
        with_output_to(string(Text),
                       ( repeat, read(In, X), writeln(X), X == close, ! )),
        close(In)).

test(ask_lemonade_asks_again,
     Answer-Text == yes-"Lemonade? (yes/no) Please answer yes or no.\nLemonade? (yes/no) ") :-
    run_typed("maybe. yes.", In, Out, ask_lemonade(In, Out, Answer), Text).

test(ask_lemonade_repeat_stops_at_the_cut, Answer == yes) :-
    run_typed("maybe. yes.", In, Out, ask_lemonade_repeat(In, Out, Answer), _).

test(without_the_cut_backtracking_asks_again, Answers == [yes, no]) :-
    run_typed("maybe. yes. no.", In, Out,
              findall(A, limit(2, ask_lemonade_no_cut(In, Out, A)), Answers), _).

test(helper_without_guards_lets_minus_three_through, N == -3) :-
    run_typed("-3. 4.", In, Out, ask_cups_buggy(In, Out, N), _).

test(guarded_helper_keeps_asking, N == 4) :-
    run_typed("-3. 0. 4.", In, Out, ask_cups(In, Out, N), _).

test(echo_until_close, Text == "Order: lemonade\nOrder: cookie\nOrder: close\n") :-
    run_typed("lemonade. cookie. close. hello.", In, Out, echo_orders(In, Out), Text).

test(echo_until_the_input_runs_out, Text == "Order: lemonade\nOrder: end_of_file\n") :-
    run_typed("lemonade.", In, Out, echo_orders(In, Out), Text).

test(print_orders_with_repeat,
     Text == "coco wants a lemonade\nteddy wants a cookie\n") :-
    run_typed("order(coco, lemonade). order(teddy, cookie).", In, Out, print_orders(In, Out), Text).

test(read_orders_collects_a_list, Orders == [order(coco, lemonade), order(teddy, cookie)]) :-
    setup_call_cleanup(open_string("order(coco, lemonade). order(teddy, cookie).", In),
                       read_orders(In, Orders),
                       close(In)).

test(print_orders_from_the_file,
     Text == "coco wants a lemonade\nteddy wants a cookie\nMr. Owl wants a lemonade\n") :-
    output_of(print_orders_file, Text).

test(menu_by_recursion,
     Text == "Menu: a. lemonade  b. cookie  c. close the stand\n\c
              One lemonade, coming up!\n\c
              Menu: a. lemonade  b. cookie  c. close the stand\n\c
              Please choose a, b or c.\n\c
              Menu: a. lemonade  b. cookie  c. close the stand\n\c
              Goodbye! The stand is closed.\n") :-
    run_typed("a. x. c. a.", In, Out, lemonade_menu(In, Out), Text).

test(menu_by_repeat_prints_the_same) :-
    run_typed("a. x. b. c. a.", In1, Out1, lemonade_menu(In1, Out1), ByRecursion),
    run_typed("a. x. b. c. a.", In2, Out2, lemonade_menu_repeat(In2, Out2), ByRepeat),
    ByRecursion == ByRepeat.

test(menu_stops_when_the_input_runs_out) :-
    run_typed("b.", In, Out, lemonade_menu(In, Out), Text),
    contains(Text, "Nobody is left. The stand is closed.\n").

:- end_tests(lesson19_examples).


:- begin_tests(lesson19_exercises).

test(ex19_1_print_bears, Text == "bruno is a bear\nteddy is a bear\n") :-
    output_of(print_bears, Text).

test(ex19_2_squares_in_order, Text == "6 * 6 = 36\n7 * 7 = 49\n8 * 8 = 64\n") :-
    output_of(print_squares(6, 8), Text).

test(ex19_2_one_square, Text == "12 * 12 = 144\n") :-
    output_of(print_squares(12, 12), Text).

test(ex19_2_empty_range_prints_nothing, Text == "") :-
    output_of(print_squares(3, 2), Text).

test(ex19_3_asks_until_valid,
     Size-Text == big-"Small or big cup? Please say small or big.\nSmall or big cup? ") :-
    run_typed("huge. big.", In, Out, ask_cup_size(In, Out, Size), Text).

test(ex19_3_first_answer_good, Size == small) :-
    run_typed("small. big.", In, Out, ask_cup_size(In, Out, Size), _).

test(ex19_3_gives_one_answer_only, Sizes == [small]) :-
    run_typed("small. big.", In, Out,
              findall(Size, limit(3, ask_cup_size(In, Out, Size)), Sizes), _).

test(ex19_3_stops_when_input_runs_out, Size == none) :-
    run_typed("medium.", In, Out, ask_cup_size(In, Out, Size), _).

test(ex19_3_no_input_at_all, Size == none) :-
    run_typed("", In, Out, ask_cup_size(In, Out, Size), _).

test(ex19_4_odd_or_even_until_100,
     Text == "23 is odd\n-4 is even\n13 is odd\n24 is even\n100 is even\n") :-
    run_typed("23. -4. 13. 24. 100. 7.", In, Out, odd_or_even(In, Out), Text).

test(ex19_4_stops_at_the_end_of_input, Text == "5 is odd\n") :-
    run_typed("5.", In, Out, odd_or_even(In, Out), Text).

test(ex19_5_remembers_what_was_sold, Sold == [lemonade, cookie, lemonade]) :-
    run_typed("a. x. b. a. c. b.", In, Out, sell_from_menu(In, Out, Sold), _).

test(ex19_5_complains_about_a_wrong_choice) :-
    run_typed("a. x. c.", In, Out, sell_from_menu(In, Out, _), Text),
    contains(Text, "Please choose a, b or c."),
    string_concat("Menu: a. lemonade  b. cookie  c. close the stand\n", _, Text).

test(ex19_5_closed_straight_away, Sold == []) :-
    run_typed("c.", In, Out, sell_from_menu(In, Out, Sold), _).

test(ex19_5_stops_when_input_runs_out, Sold == [cookie]) :-
    run_typed("b.", In, Out, sell_from_menu(In, Out, Sold), _).

test(ex19_6_sum_numbers, Total == 12) :-
    setup_call_cleanup(open_string("3. 4. 5.", In), sum_numbers(In, Total), close(In)).

test(ex19_6_empty_input_sums_to_zero, Total == 0) :-
    setup_call_cleanup(open_string("", In), sum_numbers(In, Total), close(In)).

:- end_tests(lesson19_exercises).
