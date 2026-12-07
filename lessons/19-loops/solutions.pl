/*  Lesson 19 -- reference solutions.

    Run the tests with:

        swipl -g run_tests -t halt lessons/19-loops/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 19.1 ★  print_bears

    A failure-driven loop: animal/4 offers the bears one by one, fail asks
    for the next, and the second clause lets the loop end with success.
*/

print_bears :-
    animal(Name, bear, _, _),
    format("~w is a bear~n", [Name]),
    fail.
print_bears.


/*  Exercise 19.2 ★  print_squares(+First, +Last)

    A counting loop by recursion.  The line is printed BEFORE the recursive
    call, so the squares come out from small to big.
*/

print_squares(First, Last) :-
    First > Last.
print_squares(First, Last) :-
    First =< Last,
    Square is First * First,
    format("~d * ~d = ~d~n", [First, First, Square]),
    Next is First + 1,
    print_squares(Next, Last).


/*  Exercise 19.3 ★★  ask_cup_size(+In, +Out, -Size)

    repeat starts a new round; the if-then-else either finishes the round
    (a good answer, or the input ran out) or complains and fails back into
    repeat.  The final cut ends the loop for good.
*/

ask_cup_size(In, Out, Size) :-
    repeat,
    format(Out, "Small or big cup? ", []),
    read(In, Reply),
    (   Reply == end_of_file
    ->  Size = none
    ;   cup_size(Reply)
    ->  Size = Reply
    ;   format(Out, "Please say small or big.~n", []),
        fail
    ),
    !.

cup_size(small).
cup_size(big).


/*  Exercise 19.4 ★★  odd_or_even(+In, +Out)

    repeat + fail: every number is handled inside one round.  The round
    "succeeds" only on 100 or at the end of the input, and the cut then
    stops repeat from starting another round.
*/

odd_or_even(In, Out) :-
    repeat,
    read(In, N),
    (   N == end_of_file
    ->  true
    ;   say_odd_or_even(Out, N),
        N == 100
    ),
    !.

say_odd_or_even(Out, N) :-
    (   N mod 2 =:= 0
    ->  Parity = even
    ;   Parity = odd
    ),
    format(Out, "~d is ~w~n", [N, Parity]).


/*  Exercise 19.5 ★★  sell_from_menu(+In, +Out, -Sold)

    The menu must REMEMBER what it sold, so it is a recursive loop: each
    round adds to the list that the next round builds.  repeat + fail
    would forget everything at every fail.
*/

sell_from_menu(In, Out, Sold) :-
    show_menu(Out),
    read(In, Choice),
    sell(Choice, In, Out, Sold).

sell(c, _, Out, []) :- !,
    format(Out, "Goodbye! The stand is closed.~n", []).
sell(end_of_file, _, Out, []) :- !,
    format(Out, "Nobody is left. The stand is closed.~n", []).
sell(Choice, In, Out, [Item|Sold]) :-
    menu_item(Choice, Item),
    !,
    format(Out, "One ~w, here you are!~n", [Item]),
    sell_from_menu(In, Out, Sold).
sell(_, In, Out, Sold) :-
    format(Out, "Please choose a, b or c.~n", []),
    sell_from_menu(In, Out, Sold).

menu_item(a, lemonade).
menu_item(b, cookie).


/*  Exercise 19.6 ★★★  sum_numbers(+In, -Total)

    Why not repeat + fail?  A running total is a binding, and every fail
    undoes the bindings made since repeat.  Each round would start again
    from the same old total, so at the end nothing is left to report.

    Recursion with an accumulator carries the total from one round to the
    next as an argument instead.
*/

sum_numbers(In, Total) :-
    sum_numbers(In, 0, Total).

sum_numbers(In, Sum0, Total) :-
    read(In, Term),
    (   Term == end_of_file
    ->  Total = Sum0
    ;   Sum1 is Sum0 + Term,
        sum_numbers(In, Sum1, Total)
    ).


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
