/*  Lesson 17 solutions -- Operators: your own syntax.

    Check them:  swipl -g run_tests -t halt lessons/17-operators/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 17.1 -- owns is a statement between two things, like likes:
%   700 xfx.  The directive must come before the first fact that uses it.

:- op(700, xfx, owns).

benny owns kite.
bella owns drum.
coco owns bucket.
teddy owns kite.


%   Exercise 17.2 -- =.. turns the tree into [Root | Subtrees].  Asking for
%   exactly two subtrees makes atoms and one-argument terms (5!, - 1) fail.

parts(Expression, Operator, Left, Right) :-
    compound(Expression),
    Expression =.. [Operator, Left, Right].


%   Exercise 17.3 -- fx and xf: "grown_up grown_up tom" means nothing, so
%   neither operator may repeat.  once/1 names Rosie once, although she has
%   three grandchildren.

:- op(200, fx, grown_up).
:- op(200, xf, has_grandkids).

grown_up Who :-
    animal(Who, _, Age, _),
    Age >= 18.

Who has_grandkids :-
    animal(Who, _, _, _),
    once(( parent(Who, Child),
           parent(Child, _)
         )).


%   Exercise 17.4 -- both minus baskets are worked out first, then poured
%   together by or.  They share no snack, so or adds no duplicates.

either_but_not_both(A, B, Foods) :-
    Foods holds (A minus B) or (B minus A).


%   Exercise 17.5 -- the shape of means/2: leaves first, then one clause per
%   operator, each working out both sides before combining them.  There is
%   no catch-all, so age_of an unknown animal simply fails.

:- op(200, fx, age_of).
:- op(500, yfx, avg).

age_value(Value, Number) :-
    number(Number), !,
    Value = Number.
age_value(Age, age_of Name) :- !,
    animal(Name, _, Age, _).
age_value(Value, A avg B) :- !,
    age_value(X, A),
    age_value(Y, B),
    Value is (X + Y) / 2.
age_value(Value, A + B) :- !,
    age_value(X, A),
    age_value(Y, B),
    Value is X + Y.
age_value(Value, A - B) :- !,
    age_value(X, A),
    age_value(Y, B),
    Value is X - Y.
age_value(Value, A * B) :-
    age_value(X, A),
    age_value(Y, B),
    Value is X * Y.


%   Exercise 17.6 -- walk the tree.  A node gets brackets only when its
%   functor is declared as an operator of the matching kind, and
%   current_op/3 knows that.  Everything else is written as it is.

bracketed(Expression, Text) :-
    compound(Expression),
    compound_name_arguments(Expression, Name, Arguments),
    length(Arguments, Arity),
    operator_kind(Name, Arity, Kind), !,
    maplist(bracketed, Arguments, Texts),
    bracket(Kind, Name, Texts, Text).
bracketed(Expression, Text) :-
    format(atom(Text), "~w", [Expression]).

operator_kind(Name, 2, infix) :-
    current_op(_, Type, Name),
    memberchk(Type, [xfx, xfy, yfx]), !.
operator_kind(Name, 1, prefix) :-
    current_op(_, Type, Name),
    memberchk(Type, [fx, fy]), !.
operator_kind(Name, 1, postfix) :-
    current_op(_, Type, Name),
    memberchk(Type, [xf, yf]), !.

bracket(infix, Name, [Left, Right], Text) :-
    format(atom(Text), "(~w ~w ~w)", [Left, Name, Right]).
bracket(prefix, Name, [Argument], Text) :-
    format(atom(Text), "(~w ~w)", [Name, Argument]).
bracket(postfix, Name, [Argument], Text) :-
    format(atom(Text), "(~w ~w)", [Argument, Name]).


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
