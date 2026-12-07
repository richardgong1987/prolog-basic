/*  Lesson 19 exercises -- Loops: repeat, fail and menus.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/19-loops/exercises.pl

    lesson.pl is loaded too: show_menu/1, sold/2 and every loop from the
    lesson are ready to use.  The tests never touch your keyboard: they
    feed your loops a string of "typed" terms, such as "huge. big.".
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 19.1 ★  print_bears

    Bella wants to give every bear a honey cookie.  Write a failure-driven
    loop over animal/4 that prints one line per bear, and then succeeds.

        ?- print_bears.
        bruno is a bear
        teddy is a bear
        true.
*/

print_bears :- fail.                            % TODO


/*  Exercise 19.2 ★  print_squares(+First, +Last)

    Bella numbers her square cookie boxes.  Print N * N = Square for every
    N from First to Last, smallest first, using recursion.  When First is
    bigger than Last, print nothing and succeed.

        ?- print_squares(6, 8).
        6 * 6 = 36
        7 * 7 = 49
        8 * 8 = 64
        true ;
        false.
*/

print_squares(_First, _Last) :- fail.           % TODO


/*  Exercise 19.3 ★★  ask_cup_size(+In, +Out, -Size)

    Use repeat and a final cut.  Print "Small or big cup? " to Out and read
    a term from In.  small and big are good answers.  For anything else,
    print "Please say small or big." and a newline, and ask again.  If the
    input runs out (end_of_file), give Size = none.

        ?- ask_cup_size(user_input, user_output, Size).
        Small or big cup? huge.
        Please say small or big.
        Small or big cup? |: big.

        Size = big.
*/

ask_cup_size(_In, _Out, _Size) :- fail.         % TODO


/*  Exercise 19.4 ★★  odd_or_even(+In, +Out)

    Teddy holds up number cards.  Read integers from In and print
    "N is odd" or "N is even" to Out for each one.  Stop after the card
    100 (print it too), or when the input runs out.  Use at least one cut.

        ?- odd_or_even(user_input, user_output).
        |: 23.
        23 is odd
        |: 100.
        100 is even
        true.
*/

odd_or_even(_In, _Out) :- fail.                 % TODO


/*  Exercise 19.5 ★★  sell_from_menu(+In, +Out, -Sold)

    Like lemonade_menu/2, but Bella wants to remember what she sold.
    Each round: show_menu(Out), read a choice from In.
      a -> print "One lemonade, here you are!",
      b -> print "One cookie, here you are!",
      c -> print "Goodbye! The stand is closed." and stop,
      end_of_file -> stop too,
      anything else -> print "Please choose a, b or c."
    (every message ends with a newline).
    Sold is the list of items sold, in order.  (Hint: can repeat + fail
    remember anything?)

        ?- sell_from_menu(user_input, user_output, Sold).
        Menu: a. lemonade  b. cookie  c. close the stand
        |: a.
        One lemonade, here you are!
        Menu: a. lemonade  b. cookie  c. close the stand
        |: x.
        Please choose a, b or c.
        ...
        |: c.
        Goodbye! The stand is closed.
        Sold = [lemonade, cookie].
*/

sell_from_menu(_In, _Out, _Sold) :- fail.       % TODO


/*  Exercise 19.6 ★★★  sum_numbers(+In, -Total)

    Add up every number read from In until end_of_file.  No input at all
    sums to 0.

    First, in a comment, explain in one or two sentences why a repeat/fail
    loop cannot keep the running total.  Then write it with recursion and
    an accumulator.

        ?- open_string("3. 4. 5.", In), sum_numbers(In, Total).
        Total = 12.
*/

% Why not repeat + fail?   TODO: your explanation here.

sum_numbers(_In, _Total) :- fail.               % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
