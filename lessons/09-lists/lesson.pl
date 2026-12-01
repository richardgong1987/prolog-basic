/*  lesson.pl -- the rules built in Lesson 09, Lists.

    Hand-written versions of a few list built-ins, so you can see that
    there is no magic: each is two clauses, one for [] and one for [H|T].

    Load it with:   swipl lessons/09-lists/lesson.pl
*/

:- ensure_loaded('../../village/village').


%!  my_length(?List, ?Length)
%
%   The empty list has length 0; a list with a head has one more element
%   than its tail.

my_length([], 0).
my_length([_|Tail], Length) :-
    my_length(Tail, TailLength),
    Length is TailLength + 1.

%!  my_sum(+Numbers, ?Sum)

my_sum([], 0).
my_sum([Number|Numbers], Sum) :-
    my_sum(Numbers, Rest),
    Sum is Number + Rest.

%!  my_member(?Element, ?List)
%
%   Element is the head, or Element is somewhere in the tail.  Like
%   member/2, it enumerates the elements on backtracking.

my_member(Element, [Element|_]).
my_member(Element, [_|Tail]) :-
    my_member(Element, Tail).

%!  my_last(?List, ?Last)
%
%   A one-element list ends with that element; otherwise look in the tail.

my_last([Last], Last).
my_last([_|Tail], Last) :-
    my_last(Tail, Last).

%!  sum_acc(+Numbers, ?Sum)
%
%   my_sum/2 with an accumulator: the running total travels down the
%   recursion, like  total += x  in a loop, and the recursive call is the
%   last goal (last-call optimisation, lesson 08).

sum_acc(Numbers, Sum) :-
    sum_acc(Numbers, 0, Sum).

sum_acc([], Sum, Sum).
sum_acc([Number|Numbers], Total0, Sum) :-
    Total is Total0 + Number,
    sum_acc(Numbers, Total, Sum).

%!  shopping_list(?Animal, ?Foods)
%
%   Each animal's shopping list for market day, written by hand as a
%   list.  (Lesson 12 builds lists like this from likes/2 automatically.)

shopping_list(benny, [carrot, apple, carrot]).
shopping_list(teddy, [honey, honey, apple, honey]).
shopping_list(tom,   []).
