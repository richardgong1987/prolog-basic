/*  Lesson 09 exercises -- Lists.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/09-lists/exercises.pl

    lesson.pl is loaded too, so do not reuse its names for your helpers:
    my_length, my_sum, my_member, my_last, sum_acc, shopping_list.

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 9.1 ★  second(?List, ?Element)

    Element is the second element of List.  Use only a pattern in the
    head -- no other goals.  Lists shorter than two have no answer.

        ?- second([carrot, apple, honey], X).
        X = apple.
*/

second(_List, _Element) :- fail.                  % TODO


/*  Exercise 9.2 ★★  count_of(+Item, +List, ?Count)

    Count is how many times Item occurs in List.  Write the recursion
    yourself: one clause for [], one for a head that IS Item, one for a
    head that is NOT Item (compare with == and \==).

        ?- shopping_list(teddy, L), count_of(honey, L, N).
        N = 3.
*/

count_of(_Item, _List, _Count) :- fail.           % TODO


/*  Exercise 9.3 ★★  my_reverse(+List, ?Reversed)

    Reverse a list without reverse/2 and without append/3, using an
    accumulator: start with [] and push each head onto the front.

        ?- my_reverse([1, 2, 3], R).
        R = [3, 2, 1].
*/

my_reverse(_List, _Reversed) :- fail.             % TODO


/*  Exercise 9.4 ★★  foods_of_colour(+Foods, +Colour, ?Matching)

    Illustration: [README.md#exercise-9-4](README.md#exercise-9-4).

    Matching keeps, in order, the foods in Foods whose colour (from
    food/2 in the village) is Colour.  include/3 and a  [F]>>...  lambda
    make this one line.

        ?- foods_of_colour([carrot, apple, honey, strawberry], red, M).
        M = [apple, strawberry].
*/

foods_of_colour(_Foods, _Colour, _Matching) :- fail.   % TODO


/*  Exercise 9.5 ★★  ages_of(?Names, ?Ages)

    Ages lists the ages of the animals in Names, in the same order.
    Use maplist/3.  Then try it backwards:  ?- ages_of(Who, [70, 6]).

        ?- ages_of([rosie, coco], A).
        A = [70, 6].
*/

ages_of(_Names, _Ages) :- fail.                   % TODO


/*  Exercise 9.6 ★★★  family_line(?Ancestor, ?Descendant, ?Line)

    Line is the list of animals on the way from Ancestor DOWN to
    Descendant, both included, following parent/2.  No answer if
    Descendant is not below Ancestor.  (Lesson 08's recursion, with a
    list built along the way.)

        ?- family_line(rosie, coco, L).
        L = [rosie, lily, coco].
*/

family_line(_Ancestor, _Descendant, _Line) :- fail.    % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
