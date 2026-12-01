/*  Lesson 07 solutions -- Arithmetic.

    Check them:  swipl -g run_tests -t halt lessons/07-arithmetic/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 7.1 -- look the age up first, then compute: is/2 needs Age
%   to have a value.

birth_year(Name, Year) :-
    animal(Name, _, Age, _),
    Year is 2026 - Age.


%   Exercise 7.2 -- mod gives the remainder; =:= compares values, so the
%   remainder is evaluated before it is compared with 0.

even_age(Name) :-
    animal(Name, _, Age, _),
    Age mod 2 =:= 0.


%   Exercise 7.3 -- // and mod are the matching pair for whole coins.
%   The test Children > 0 comes first, so the division is never even
%   attempted when it would be by zero.

split_coins(Coins, Children, Each, Left) :-
    Children > 0,
    Each is Coins // Children,
    Left is Coins mod Children.


%   Exercise 7.4 -- solving OldAge + Y = 2 * (YoungAge + Y) gives
%   Y = OldAge - 2 * YoungAge.  is/2 cannot solve equations, so we do the
%   algebra ourselves and let Prolog evaluate the answer.

twice_as_old_in(Old, Young, Years) :-
    animal(Old, _, OldAge, _),
    animal(Young, _, YoungAge, _),
    Years is OldAge - 2 * YoungAge,
    Years >= 0.


%   Exercise 7.5 -- a self-join of animals with a test on the sum.
%   @< keeps one of A-B / B-A and also rules out pairing an animal
%   with itself.

ages_add_up_to(Total, Name, Other) :-
    animal(Name, _, Age, _),
    animal(Other, _, OtherAge, _),
    Name @< Other,
    Total =:= Age + OtherAge.


%   Exercise 7.6 -- between/3 generates the years; the mod test keeps the
%   ones where the older age divides evenly by the younger one.  The
%   bound 50 keeps the search finite.

multiple_age_year(Old, Young, Years) :-
    animal(Old, _, OldAge, _),
    animal(Young, _, YoungAge, _),
    Old \== Young,
    between(0, 50, Years),
    (OldAge + Years) mod (YoungAge + Years) =:= 0.


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
