/*  Lesson 17 exercises -- Operators: your own syntax.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/17-operators/exercises.pl

    lesson.pl is loaded too, so the operators likes, means, !, ++, holds,
    and, or and minus are ready to use.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 17.1 ★  owns as an operator

    It is toy day at the schoolhouse.  Benny brought a kite, Bella a drum,
    Coco a bucket and Teddy a kite.

    1. Declare owns as an infix operator with the same priority and type
       as likes.  (Ask Prolog:  ?- current_op(P, T, likes).)
    2. Write the four facts in operator form, like  benny owns kite.

        ?- Who owns kite.
        Who = benny ;
        Who = teddy.

    SQL:  CREATE TABLE toys (owner VARCHAR(20), toy VARCHAR(20));
*/

% :- op(_Priority, _Type, owns).                % TODO: fill in, then remove the %
owns(_Who, _Toy) :- fail.                       % TODO: replace with four facts


/*  Exercise 17.2 ★  parts(+Expression, -Operator, -Left, -Right)

    Cut an expression with two arguments at its root: the operator that is
    used last, and the two subtrees under it.  Fail for anything else.

        ?- parts(10 - 4 - 3, Op, Left, Right).
        Op = (-),
        Left = 10-4,
        Right = 3.

        ?- parts(coco and teddy or lily, Op, Left, Right).
        Op = or,
        Left = coco and teddy,
        Right = lily.
*/

parts(_Expression, _Operator, _Left, _Right) :- fail.    % TODO


/*  Exercise 17.3 ★★  grown_up (prefix) and has_grandkids (postfix)

    1. Declare grown_up as a prefix operator and has_grandkids as a postfix
       operator, both with priority 200.
    2. Write the two rules in operator form:
         grown_up Who       -- Who is 18 or older
         Who has_grandkids  -- one of Who's children has a child

        ?- grown_up tom.
        true.

        ?- Who has_grandkids.
        Who = rosie.
*/

% :- op(200, _Type, grown_up).                  % TODO: a prefix type
% :- op(200, _Type, has_grandkids).             % TODO: a postfix type
grown_up(_Who) :- fail.                         % TODO: write it as  grown_up Who :- ...
has_grandkids(_Who) :- fail.                    % TODO: write it as  Who has_grandkids :- ...


/*  Exercise 17.4 ★★  either_but_not_both(+A, +B, -Foods)

    The picnic question from the picture: the snacks that exactly one of
    A and B likes.  Build it from the basket operators of section 7 in
    one holds expression -- no new findall.

        ?- either_but_not_both(coco, teddy, Foods).
        Foods = [strawberry, honey].

    SQL:  (A's foods EXCEPT B's foods) UNION (B's foods EXCEPT A's foods)
*/

either_but_not_both(_A, _B, _Foods) :- fail.    % TODO


/*  Exercise 17.5 ★★  age_value(-Value, +Expression)

    Benny's age calculator.  The two operators below are given.  An
    expression is built from numbers, age_of Name (that animal's age),
    +, -, *, and A avg B (the average of A and B).  Work out both sides
    first, as means/2 does.  age_of an unknown animal fails.

        ?- age_value(V, age_of rosie - age_of coco).
        V = 64.

        ?- age_value(V, age_of tom avg age_of lily).
        V = 39.
*/

:- op(200, fx, age_of).
:- op(500, yfx, avg).

age_value(_Value, _Expression) :- fail.         % TODO


/*  Exercise 17.6 ★★★  bracketed(+Expression, -Text)

    Show how Prolog grouped an expression: write it with a pair of
    brackets around every operator, and a space on each side of the
    operator name.  Text is an atom.  Anything that is not written with an
    operator (a number, an atom, sqrt(16), ...) is written as it is.
    Hint: =.. and current_op/3 tell you the operator and its type.

        ?- bracketed(10 - 4 - 3, Text).
        Text = '((10 - 4) - 3)'.

        ?- bracketed(- - 1, Text).
        Text = '(- (- 1))'.

        ?- bracketed(2 + 1 !, Text).
        Text = '(2 + (1 !))'.
*/

bracketed(_Expression, _Text) :- fail.          % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
