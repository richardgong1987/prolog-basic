/*  Lesson 05 exercises -- Terms and unification.

    Replace every TODO.  lesson.pl is loaded, so letter/3, chalk_drawing/2
    and area/2 are available.

    Check your work from the repository root:

        swipl -g run_tests -t halt lessons/05-unification/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 5.1 ★  december_letter(?From, ?To)

    Every letter sent in December (month 12) of any year.  Match inside
    the date term; don't take it apart with arg/3.
*/

december_letter(_From, _To) :- fail.          % TODO


/*  Exercise 5.2 ★  swap(?Pair, ?Swapped)

    pair(A, B) swapped is pair(B, A).  Write it as ONE fact -- no body.
    It must work both ways:
        ?- swap(pair(1, 2), P).      P = pair(2, 1).
        ?- swap(P, pair(x, y)).      P = pair(y, x).
*/

swap(_Pair, _Swapped) :- fail.                % TODO


/*  Exercise 5.3 ★★  prediction(?Id, ?Answer)

    For each pair below, predict -- WITHOUT running it -- whether the two
    terms unify.  Write one fact per Id:  prediction(1, yes).  or
    prediction(1, no).  The tests run the real unification and compare.

        1.  f(X, b)                 =  f(a, Y)
        2.  f(X, X)                 =  f(a, b)
        3.  date(2026, M, 1)        =  date(Y, 12, D)
        4.  point(1, 2)             =  point(1, 2, 3)
        5.  g(f(X))                 =  g(Y)
        6.  a                       =  'a'
        7.  1 + 2                   =  3
        8.  animal(N, rabbit, _, _) =  animal(teddy, bear, 7, green_house)
*/

prediction(_Id, _Answer) :- fail.             % TODO: eight facts


/*  Exercise 5.4 ★★  perimeter(+Shape, -Perimeter)

    One clause per shape, chosen by pattern matching in the head:
        square(Side)              4 * Side
        rectangle(Width, Height)  2 * (Width + Height)
    Any other shape (a triangle, say) has no clause, so it simply fails.
*/

perimeter(_Shape, _Perimeter) :- fail.        % TODO


/*  Exercise 5.5 ★★  same_day_senders(?Sender, ?OtherSender)

    Two different people who sent letters on exactly the same date.
    Join the two letters on the whole date term -- one shared variable is
    enough, however many parts the date has.  Both orders count.
*/

same_day_senders(_Sender, _OtherSender) :- fail.   % TODO


/*  Exercise 5.6 ★★★  query_table(+Table, ?Arguments)

    Run the query  Table(Arguments...)  where the table name is only known
    at run time -- Prolog's dynamic SQL.  For example:
        ?- query_table(house, [House, river_road]).
        House = green_house ;
        House = yellow_house.

    Hint: build the goal with =.. and run it with call/1.  In a list,
    [First|Rest] means "First, followed by the list Rest", like JS
    [first, ...rest].
*/

query_table(_Table, _Arguments) :- fail.      % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
