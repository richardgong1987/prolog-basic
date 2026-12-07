/*  Lesson 17 -- Operators: your own syntax.

    Load it with:   swipl lessons/17-operators/lesson.pl

    Every op/3 directive below comes before the first clause that uses
    the operator.  Prolog reads a file from top to bottom, and an operator
    it has not heard of yet is a syntax error.
*/

:- ensure_loaded('../../village/village').


% ---- Section 4: likes/2 in a nicer coat ----------------------------------

% likes/2 already lives in village.pl.  The directive changes only how we
% may *write* it:  rosie likes carrot  is the term  likes(rosie, carrot).
% 700 xfx is the strength and type of =, < and is.
:- op(700, xfx, likes).

% A rule written in operator form.  The second goal uses the ordinary
% notation on purpose: both spell the same predicate, likes/2.
:- op(700, xfx, shares_a_snack_with).

A shares_a_snack_with B :-
    A likes Food,
    likes(B, Food),
    A \== B.

% A postfix operator: the argument comes first, the name after it.
:- op(200, xf, is_little).

Name is_little :-
    animal(Name, _, Age, _),
    Age < 10.


% ---- Section 6: Benny's chalkboard calculator ---------------------------

:- op(700, xfx, means).     % Value means Expression
:- op(200, xf,  !).         % 5!  is  5 * 4 * 3 * 2 * 1
:- op(500, yfx, ++).        % rosie ++ ' and ' ++ tom  glues words together

% Benny's first try knows ! only at the very top of the tree.  Section 6
% shows where it breaks.
first_try_means(Value, N !) :- !,
    factorial(N, Value).
first_try_means(Value, Expression) :-
    Value is Expression.

%!  means(-Value, +Expression)
%
%   Like is/2, but it also understands ! and ++.  Every operator clause
%   works out both of its sides *first*, so the new operators may sit
%   anywhere inside a bigger expression.  The cut at the start of each
%   clause says "this is the right clause: never try the catch-all".
%   (A lone ! with nothing on its left is still the cut; 5! is factorial.)

Value means Number :-
    number(Number), !,
    Value = Number.
Value means Word :-
    atom(Word), !,
    Value = Word.
Value means A + B :- !,
    X means A,
    Y means B,
    Value is X + Y.
Value means A - B :- !,
    X means A,
    Y means B,
    Value is X - Y.
Value means A * B :- !,
    X means A,
    Y means B,
    Value is X * Y.
Value means A / B :- !,
    X means A,
    Y means B,
    Value is X / Y.
Value means N ! :- !,
    M means N,
    factorial(M, Value).
Value means A ++ B :- !,
    X means A,
    Y means B,
    atomic_list_concat([X, Y], Value).
Value means Expression :-           % anything else: sqrt(16), max(3, 7), ...
    Value is Expression.

%!  factorial(+N, -F)
%
%   F = 1 * 2 * ... * N, the number of ways N friends can stand in a line.

factorial(N, F) :-
    (   N =:= 0
    ->  F = 1
    ;   N > 0,
        N1 is N - 1,
        factorial(N1, F1),
        F is N * F1
    ).


% ---- Section 7: picnic baskets ------------------------------------------

:- op(700, xfx, holds).     % Basket holds SetExpression
:- op(400, yfx, and).       % in both baskets       (SQL INTERSECT)
:- op(500, yfx, or).        % in either basket      (SQL UNION)
:- op(500, yfx, minus).     % in the first one only (SQL EXCEPT)

% The first try at "or" just pours both baskets into one: a snack both
% friends like ends up in it twice.  Section 7 shows it.
first_try_or(Basket1, Basket2, Basket) :-
    findall(Food, (member(Food, Basket1) ; member(Food, Basket2)), Basket).

%!  holds(-Basket, +SetExpression)
%
%   A list stands for itself; an animal's name stands for the list of
%   snacks it likes.  Both sides of and / or / minus are worked out first,
%   so expressions nest:  coco and teddy or lily.

Basket holds List :-
    is_list(List), !,
    Basket = List.
Basket holds Name :-
    atom(Name), !,
    findall(Food, Name likes Food, Basket).
Basket holds A and B :- !,
    X holds A,
    Y holds B,
    findall(Food, (member(Food, X), memberchk(Food, Y)), Basket).
Basket holds A or B :- !,
    X holds A,
    Y holds B,
    findall(Food,
            (   member(Food, X)
            ;   member(Food, Y), \+ memberchk(Food, X)    % no second apple
            ),
            Basket).
Basket holds A minus B :-
    X holds A,
    Y holds B,
    findall(Food, (member(Food, X), \+ memberchk(Food, Y)), Basket).
