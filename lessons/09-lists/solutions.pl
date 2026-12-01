/*  Lesson 09 solutions -- Lists.

    Check them:  swipl -g run_tests -t halt lessons/09-lists/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 9.1 -- [_, Element | _] matches any list of length two or
%   more; shorter lists simply do not match, so there is no answer.

second([_, Element|_], Element).


%   Exercise 9.2 -- three clauses, one per case.  == and \== compare
%   without binding anything, so exactly one of the last two clauses
%   applies to each head and the answer is unique.

count_of(_, [], 0).
count_of(Item, [Head|Tail], Count) :-
    Head == Item,
    count_of(Item, Tail, Rest),
    Count is Rest + 1.
count_of(Item, [Head|Tail], Count) :-
    Head \== Item,
    count_of(Item, Tail, Count).


%   Exercise 9.3 -- pushing each head onto the front of the accumulator
%   reverses the order; when the input is empty the accumulator is the
%   answer.  One pass, no append/3.

my_reverse(List, Reversed) :-
    my_reverse(List, [], Reversed).

my_reverse([], Reversed, Reversed).
my_reverse([Head|Tail], Acc, Reversed) :-
    my_reverse(Tail, [Head|Acc], Reversed).


%   Exercise 9.4 -- include/3 is filter; the lambda looks each food up in
%   the village.  Colour is already bound when the lambda runs, so the
%   lambda can use it.

foods_of_colour(Foods, Colour, Matching) :-
    include([Food]>>food(Food, Colour), Foods, Matching).


%   Exercise 9.5 -- maplist/3 pairs the two lists element by element.  It
%   only uses animal/4, which works with any argument known, so the rule
%   also runs backwards: from ages to names.

ages_of(Names, Ages) :-
    maplist([Name, Age]>>animal(Name, _, Age, _), Names, Ages).


%   Exercise 9.6 -- a parent-child pair is a line of two; otherwise step
%   down to a child and put the ancestor in front of the child's line.
%   The list grows by one per generation, exactly as the recursion does.

family_line(Ancestor, Descendant, [Ancestor, Descendant]) :-
    parent(Ancestor, Descendant).
family_line(Ancestor, Descendant, [Ancestor|Line]) :-
    parent(Ancestor, Child),
    family_line(Child, Descendant, Line).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
