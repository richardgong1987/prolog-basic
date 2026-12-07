/*  Lesson 19 -- Loops: repeat, fail and menus.

    Load it with:   swipl lessons/19-loops/lesson.pl

    Bella's lemonade stand at the village fair.  Every predicate that talks
    to someone takes the input stream In and the output stream Out, so the
    tests can feed it a string instead of the keyboard.  The small wrappers
    without In and Out use the keyboard and the screen.
*/

:- ensure_loaded('../../village/village').

% Where this file lives, so data/orders.txt is found from any directory.
:- prolog_load_context(directory, Dir),
   asserta(user:file_search_path(lesson19, Dir)).


/* ---------------------------------------------------------------------
   Bella's sales today
   --------------------------------------------------------------------- */

%!  sold(?Customer, ?Item)
%
%   CREATE TABLE sales (customer, item);  one row per thing sold, in order.

sold(coco,  lemonade).
sold(teddy, lemonade).
sold(benny, cookie).
sold(rosie, lemonade).
sold(teddy, cookie).


/* ---------------------------------------------------------------------
   Counting loops: recursion a fixed number of times
   --------------------------------------------------------------------- */

%!  closing_countdown(+N)
%
%   N, N-1, ..., 1, then the stand closes.  The output comes BEFORE the
%   recursive call, so the numbers go down.

closing_countdown(0) :-
    format("The stand is closed!~n").
closing_countdown(N) :-
    N > 0,
    format("~d~n", [N]),
    N1 is N - 1,
    closing_countdown(N1).

%!  count_up(+N)
%
%   The same recursion, but the output comes AFTER the recursive call, so
%   the numbers come out going up: 1, 2, ..., N.

count_up(0).
count_up(N) :-
    N > 0,
    N1 is N - 1,
    count_up(N1),
    format("~d~n", [N]).

%!  sum_to(+N, -Sum)
%
%   1 + 2 + ... + N.  "The sum up to N is the sum up to N-1, plus N."

sum_to(0, 0).
sum_to(N, Sum) :-
    N > 0,
    N1 is N - 1,
    sum_to(N1, Sum1),
    Sum is Sum1 + N.

%!  broken_countdown(+N)
%
%   The trap: N-1 is passed as a TERM, never as a number.  See README
%   section 2.

broken_countdown(0) :-
    format("The stand is closed!~n").
broken_countdown(N) :-
    N > 0,
    format("~w~n", [N]),
    broken_countdown(N-1).

%!  countdown_with_between(+N)
%
%   The modern shortcut: between/3 generates, forall/2 runs the action.

countdown_with_between(N) :-
    forall(between(1, N, I),
           ( Left is N + 1 - I,
             format("~d~n", [Left]) )),
    format("The stand is closed!~n").


/* ---------------------------------------------------------------------
   Failure-driven loops
   --------------------------------------------------------------------- */

%!  thank_customers
%
%   For every sale, say thank you.  fail asks for the next sale; the
%   second clause makes the whole loop succeed at the end.

thank_customers :-
    sold(Name, Item),
    format("Thank you, ~w, for the ~w!~n", [Name, Item]),
    fail.
thank_customers.

%!  thank_customers_no_end
%
%   The same loop without the second clause: it does its work, then fails.

thank_customers_no_end :-
    sold(Name, Item),
    format("Thank you, ~w, for the ~w!~n", [Name, Item]),
    fail.

%!  big_customers
%
%   Every customer older than 10, once per sale: a join with animal/4 and
%   a filter inside the loop.

big_customers :-
    sold(Name, _),
    animal(Name, _, Age, _),
    Age > 10,
    format("~w is ~d~n", [Name, Age]),
    fail.
big_customers.

%!  thank_up_to(+Stop)
%
%   Thanks customers in order and stops after Stop: the test at the end
%   succeeds, and the cut says "no more rounds".

thank_up_to(Stop) :-
    sold(Name, _),
    format("Thank you, ~w!~n", [Name]),
    Name == Stop,
    !.

%!  thank_with_forall
%
%   thank_customers/0, written with forall/2.

thank_with_forall :-
    forall(sold(Name, Item),
           format("Thank you, ~w, for the ~w!~n", [Name, Item])).

%!  count_lemonades_badly(-Count)
%
%   Tries to keep a running total in a failure-driven loop.  It cannot:
%   fail undoes every binding of the round, so each round starts again
%   from Total = 0, and Count ends up 0.

count_lemonades_badly(Count) :-
    Total = 0,
    (   sold(_, lemonade),
        Total1 is Total + 1,
        format("so far: ~d~n", [Total1]),
        fail
    ;   Count = Total
    ).

%!  count_lemonades(-Count)
%
%   The right tool for a total: an aggregate (lesson 12).

count_lemonades(Count) :-
    aggregate_all(count, sold(_, lemonade), Count).


/* ---------------------------------------------------------------------
   repeat
   --------------------------------------------------------------------- */

%!  my_repeat
%
%   How the built-in repeat/0 could be written: one answer now, and one
%   more every time Prolog backtracks into it -- for ever.

my_repeat.
my_repeat :-
    my_repeat.


/* ---------------------------------------------------------------------
   Asking until the answer is valid
   --------------------------------------------------------------------- */

valid_reply(yes).
valid_reply(no).

%!  ask_lemonade(+In, +Out, -Answer)
%
%   Asks "Lemonade? (yes/no)" until the reply is yes or no.  Recursion:
%   ask once; if the reply is no good, complain and ask again.

ask_lemonade(In, Out, Answer) :-
    format(Out, "Lemonade? (yes/no) ", []),
    read(In, Reply),
    (   valid_reply(Reply)
    ->  Answer = Reply
    ;   format(Out, "Please answer yes or no.~n", []),
        ask_lemonade(In, Out, Answer)
    ).

%!  ask_lemonade(-Answer)
%
%   The keyboard version.

ask_lemonade(Answer) :-
    ask_lemonade(user_input, user_output, Answer).

%!  ask_lemonade_repeat(+In, +Out, -Answer)
%
%   The same question with repeat: the loop lives between repeat and
%   valid_reply/1; the final cut stops it for good.

ask_lemonade_repeat(In, Out, Answer) :-
    repeat,
    format(Out, "Lemonade? (yes/no) ", []),
    read(In, Answer),
    valid_reply(Answer),
    !.

%!  ask_lemonade_no_cut(+In, +Out, -Answer)
%
%   The same loop WITHOUT the final cut.  On backtracking it goes back
%   into repeat and asks again.

ask_lemonade_no_cut(In, Out, Answer) :-
    repeat,
    format(Out, "Lemonade? (yes/no) ", []),
    read(In, Answer),
    valid_reply(Answer).


/* ---------------------------------------------------------------------
   A helper without guards can break a repeat loop
   --------------------------------------------------------------------- */

%!  cup_kind_buggy(+N, -Kind)
%
%   The last clause "catches everything", so on backtracking -3 is also
%   called positive.

cup_kind_buggy(0, zero).
cup_kind_buggy(N, negative) :- N < 0.
cup_kind_buggy(_, positive).

%!  cup_kind(+N, -Kind)
%
%   The fix: every clause says when it applies.

cup_kind(0, zero).
cup_kind(N, negative) :- N < 0.
cup_kind(N, positive) :- N > 0.

%!  ask_cups_buggy(+In, +Out, -N)
%
%   Asks for a positive number of cups.  Accepts -3 because of the helper.

ask_cups_buggy(In, Out, N) :-
    repeat,
    format(Out, "How many cups? ", []),
    read(In, N),
    cup_kind_buggy(N, Kind),
    Kind == positive,
    !.

%!  ask_cups(+In, +Out, -N)
%
%   The fixed loop.

ask_cups(In, Out, N) :-
    repeat,
    format(Out, "How many cups? ", []),
    read(In, N),
    cup_kind(N, Kind),
    Kind == positive,
    !.


/* ---------------------------------------------------------------------
   Reading until "close" or the end of the input
   --------------------------------------------------------------------- */

%!  echo_orders(+In, +Out)
%
%   An "until" loop by recursion: read an order, say it back, and stop
%   after close (or when the input runs out).

echo_orders(In, Out) :-
    read(In, Order),
    format(Out, "Order: ~w~n", [Order]),
    (   memberchk(Order, [close, end_of_file])
    ->  true
    ;   echo_orders(In, Out)
    ).

%!  print_orders(+In, +Out)
%
%   Reads order(Name, Item) terms until the end of the input, with
%   repeat.  The cut leaves the loop at end_of_file; every other term is
%   printed and then fail asks repeat for the next round.

print_orders(In, Out) :-
    repeat,
    read(In, Term),
    (   Term == end_of_file
    ->  !
    ;   Term = order(Name, Item),
        format(Out, "~w wants a ~w~n", [Name, Item]),
        fail
    ).

%!  read_orders(+In, -Orders)
%
%   The recursive version: it can collect the orders into a list.

read_orders(In, Orders) :-
    read(In, Term),
    (   Term == end_of_file
    ->  Orders = []
    ;   Orders = [Term|Rest],
        read_orders(In, Rest)
    ).

%!  print_orders_file
%
%   The same loop over the real file data/orders.txt.

print_orders_file :-
    absolute_file_name(lesson19('data/orders.txt'), File, [access(read)]),
    setup_call_cleanup(open(File, read, In),
                       ( current_output(Out), print_orders(In, Out) ),
                       close(In)).


/* ---------------------------------------------------------------------
   Menus
   --------------------------------------------------------------------- */

%!  show_menu(+Out)
%
%   The menu board, on one line.

show_menu(Out) :-
    format(Out, "Menu: a. lemonade  b. cookie  c. close the stand~n", []).

%!  lemonade_menu(+In, +Out)
%
%   A menu by recursion: show it, read a choice, act, and come back to the
%   menu -- unless the choice was c.

lemonade_menu(In, Out) :-
    show_menu(Out),
    read(In, Choice),
    menu_choice(Choice, In, Out).

menu_choice(a, In, Out) :- !,
    format(Out, "One lemonade, coming up!~n", []),
    lemonade_menu(In, Out).
menu_choice(b, In, Out) :- !,
    format(Out, "One cookie, here you are!~n", []),
    lemonade_menu(In, Out).
menu_choice(c, _, Out) :- !,
    format(Out, "Goodbye! The stand is closed.~n", []).
menu_choice(end_of_file, _, Out) :- !,
    format(Out, "Nobody is left. The stand is closed.~n", []).
menu_choice(_, In, Out) :-
    format(Out, "Please choose a, b or c.~n", []),
    lemonade_menu(In, Out).

%!  lemonade_menu_repeat(+In, +Out)
%
%   The same menu with repeat: act on the choice, then fail back to repeat
%   unless the choice ends the day.

lemonade_menu_repeat(In, Out) :-
    repeat,
    show_menu(Out),
    read(In, Choice),
    act_on(Choice, Out),
    closes_the_stand(Choice),
    !.

act_on(a, Out) :- !, format(Out, "One lemonade, coming up!~n", []).
act_on(b, Out) :- !, format(Out, "One cookie, here you are!~n", []).
act_on(c, Out) :- !, format(Out, "Goodbye! The stand is closed.~n", []).
act_on(end_of_file, Out) :- !, format(Out, "Nobody is left. The stand is closed.~n", []).
act_on(_, Out) :- format(Out, "Please choose a, b or c.~n", []).

closes_the_stand(c).
closes_the_stand(end_of_file).

%!  lemonade_menu
%
%   The keyboard version.

lemonade_menu :-
    lemonade_menu(user_input, user_output).
