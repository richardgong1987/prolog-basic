/*  Lesson 05 solutions -- Terms and unification.

    Check them:  swipl -g run_tests -t halt lessons/05-unification/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 5.1 -- the pattern date(_, 12, _) unifies only with December
%   dates; the anonymous variables accept any year and day.

december_letter(From, To) :-
    letter(From, To, date(_, 12, _)).


%   Exercise 5.2 -- unification does all the work, so it runs both ways:
%   whichever side is known fills in the other.

swap(pair(A, B), pair(B, A)).


%   Exercise 5.3 -- why each one does or doesn't unify:
%     1 yes  X = a, Y = b
%     2 no   X would have to be a and b at once
%     3 yes  M = 12, Y = 2026, D = 1
%     4 no   point/2 and point/3 are different functors
%     5 yes  Y = f(X)
%     6 yes  quotes are only spelling: the same atom
%     7 no   1+2 is the tree +(1,2), not the number 3
%     8 no   rabbit and bear are different constants

prediction(1, yes).
prediction(2, no).
prediction(3, yes).
prediction(4, no).
prediction(5, yes).
prediction(6, yes).
prediction(7, no).
prediction(8, no).


%   Exercise 5.4 -- each head pattern picks its formula; there is no
%   clause for triangle(_, _), so perimeter/2 fails for it.

perimeter(square(Side), Perimeter) :-
    Perimeter is 4 * Side.
perimeter(rectangle(Width, Height), Perimeter) :-
    Perimeter is 2 * (Width + Height).


%   Exercise 5.5 -- Date is a whole compound term; unifying it in both
%   goals compares year, month and day at once.

same_day_senders(Sender, OtherSender) :-
    letter(Sender, _, Date),
    letter(OtherSender, _, Date),
    Sender \== OtherSender.


%   Exercise 5.6 -- =.. builds Table(Arg1, Arg2, ...) from a list, and
%   call/1 runs it.  The caller's variables in Arguments get filled in.

query_table(Table, Arguments) :-
    Goal =.. [Table|Arguments],
    call(Goal).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
