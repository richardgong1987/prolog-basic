/*  lesson.pl -- the rules built in Lesson 08, Recursion.

    Load it with:   swipl lessons/08-recursion/lesson.pl
*/

:- ensure_loaded('../../village/village').


/* ---------------------------------------------------------------------
   Recursion over the family tree
   --------------------------------------------------------------------- */

%!  ancestor(?Ancestor, ?Descendant)
%
%   A parent, or a parent's ancestor -- any number of generations up.
%     WITH RECURSIVE ancestors(ancestor, descendant) AS (
%       SELECT parent, child FROM parents                       -- base case
%       UNION ALL
%       SELECT p.parent, a.descendant FROM parents p            -- recursive case
%       JOIN ancestors a ON a.ancestor = p.child)
%     SELECT * FROM ancestors;

ancestor(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).
ancestor(Ancestor, Descendant) :-
    parent(Ancestor, Child),
    ancestor(Child, Descendant).

%!  ancestor_left(?Ancestor, ?Descendant)
%
%   The same relation written LEFT-recursively: the rule calls itself
%   before doing anything else.  Depth-first search then calls
%   ancestor_left/2 forever and runs out of stack.  Kept here only to
%   show what goes wrong -- see the README before calling it.

ancestor_left(Ancestor, Descendant) :-
    ancestor_left(Ancestor, Child),
    parent(Child, Descendant).
ancestor_left(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).

%!  ancestor_tabled(?Ancestor, ?Descendant)
%
%   ancestor_left/2 plus one line: the table directive.  Tabling
%   remembers answers and evaluates the rule the way SQL evaluates a
%   recursive CTE: repeat until no new rows appear, keeping a set.

:- table ancestor_tabled/2.

ancestor_tabled(Ancestor, Descendant) :-
    ancestor_tabled(Ancestor, Child),
    parent(Child, Descendant).
ancestor_tabled(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).

%!  ancestor_at(?Ancestor, ?Descendant, ?Generations)
%
%   Like ancestor/2, but also counts the steps: 1 for a parent, 2 for a
%   grandparent, and so on.  The SQL version carries a depth column:
%     SELECT parent, child, 1 ... UNION ALL SELECT p.parent, a.descendant, a.depth + 1 ...

ancestor_at(Ancestor, Descendant, 1) :-
    parent(Ancestor, Descendant).
ancestor_at(Ancestor, Descendant, Generations) :-
    parent(Ancestor, Child),
    ancestor_at(Child, Descendant, Below),
    Generations is Below + 1.


/* ---------------------------------------------------------------------
   Recursion over a graph with a cycle: village gossip
   --------------------------------------------------------------------- */

%!  tells(?Teller, ?Listener)
%
%   Who passes a secret on to whom.  Rosie -> Lily -> Coco -> Rosie is a
%   cycle: a secret can come back to where it started.

tells(rosie, lily).
tells(lily,  coco).
tells(coco,  rosie).
tells(coco,  teddy).
tells(teddy, bruno).

%!  hears_untabled(?Teller, ?Listener)
%
%   Everybody a secret can reach.  Correct on a tree, but on a cycle the
%   search goes round and round: infinitely many (repeated) answers.

hears_untabled(Teller, Listener) :-
    tells(Teller, Listener).
hears_untabled(Teller, Listener) :-
    tells(Teller, Middle),
    hears_untabled(Middle, Listener).

%!  hears(?Teller, ?Listener)
%
%   The same rule, tabled: every answer once, and the query terminates.

:- table hears/2.

hears(Teller, Listener) :-
    tells(Teller, Listener).
hears(Teller, Listener) :-
    tells(Teller, Middle),
    hears(Middle, Listener).


/* ---------------------------------------------------------------------
   Recursion over numbers
   --------------------------------------------------------------------- */

%!  factorial(+N, -F)
%
%   F = N! = 1 * 2 * ... * N.  The base case 0! = 1 stops the recursion;
%   N > 0 makes sure we only ever count down towards it.

factorial(0, 1).
factorial(N, F) :-
    N > 0,
    N1 is N - 1,
    factorial(N1, F1),
    F is N * F1.

%!  factorial_acc(+N, -F)
%
%   The same function with an accumulator: the running product is passed
%   down, and the recursive call is the LAST goal, so Prolog runs it as a
%   loop without growing the stack (last-call optimisation).

factorial_acc(N, F) :-
    factorial_acc(N, 1, F).

factorial_acc(0, F, F).
factorial_acc(N, Acc, F) :-
    N > 0,
    Acc1 is Acc * N,
    N1 is N - 1,
    factorial_acc(N1, Acc1, F).

%!  countdown(+N)
%
%   Prints N, N-1, ..., 1 and then "lift-off!" -- a for loop, written as
%   recursion.

countdown(0) :-
    format("lift-off!~n").
countdown(N) :-
    N > 0,
    format("~d~n", [N]),
    N1 is N - 1,
    countdown(N1).


/* ---------------------------------------------------------------------
   Mutual (indirect) recursion
   --------------------------------------------------------------------- */

%!  is_even(+N) is semidet.
%!  is_odd(+N) is semidet.
%
%   Two rules that call each other.  Only is_even/1 needs a base case:
%   every call, to either rule, is one step closer to 0.

is_even(0).
is_even(N) :-
    N > 0,
    M is N - 1,
    is_odd(M).

is_odd(N) :-
    N > 0,
    M is N - 1,
    is_even(M).

%!  odd_generation(?Ancestor, ?Descendant) is nondet.
%!  even_generation(?Ancestor, ?Descendant) is nondet.
%
%   Descendant is an odd (1, 3, ...) or even (2, 4, ...) number of
%   generations below Ancestor.  The rule you are in remembers the
%   parity, so no counter is needed.

odd_generation(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).
odd_generation(Ancestor, Descendant) :-
    parent(Ancestor, Middle),
    even_generation(Middle, Descendant).

even_generation(Ancestor, Descendant) :-
    parent(Ancestor, Middle),
    odd_generation(Middle, Descendant).
