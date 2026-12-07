/*  Lesson 11 -- Control: cut, if-then-else, errors.

    Load it with:   swipl lessons/11-control/lesson.pl
*/

:- ensure_loaded('../../village/village').


/* ---------------------------------------------------------------------
   If-then-else
   --------------------------------------------------------------------- */

%!  age_group(?Name, ?Group) is nondet.
%
%   SELECT name, CASE WHEN age < 18 THEN 'child'
%                     WHEN age < 60 THEN 'adult'
%                     ELSE 'elder' END
%   FROM animals;

age_group(Name, Group) :-
    animal(Name, _, Age, _),
    (   Age < 18
    ->  Group = child
    ;   Age < 60
    ->  Group = adult
    ;   Group = elder
    ).


/* ---------------------------------------------------------------------
   once/1 and the soft cut
   --------------------------------------------------------------------- */

%!  first_favourite(+Name, -Food) is semidet.
%
%   Only the first food Name likes, in fact order:  ... LIMIT 1.

first_favourite(Name, Food) :-
    once(likes(Name, Food)).

%!  favourite_or_nothing(+Name, -Food) is multi.
%
%   Every food Name likes; or the single answer `nothing` when there is
%   none.  *-> keeps all answers of the condition, unlike ->.

favourite_or_nothing(Name, Food) :-
    (   likes(Name, Liked)
    *-> Food = Liked
    ;   Food = nothing
    ).


/* ---------------------------------------------------------------------
   The cut
   --------------------------------------------------------------------- */

%!  max_of(+X, +Y, -Max) is det.
%
%   The cut commits to the first clause once X >= Y is known.  The output
%   is unified *after* the cut, so the rule also works when Max is given.

max_of(X, Y, Max) :-
    X >= Y,
    !,
    Max = X.
max_of(_, Y, Y).

%!  max_green(+X, +Y, -Max) is det.
%
%   A green cut: the second clause tests X < Y itself, so deleting the cut
%   would not change any answer -- it only saves work.

max_green(X, Y, X) :-
    X >= Y,
    !.
max_green(X, Y, Y) :-
    X < Y.

%!  max_buggy(+X, +Y, ?Max)
%
%   A red cut with the output in the head.  Kept on purpose: it shows the
%   classic bug,  ?- max_buggy(5, 3, 3).  succeeds.

max_buggy(X, Y, X) :-
    X >= Y,
    !.
max_buggy(_, Y, Y).


/* ---------------------------------------------------------------------
   Cut-fail: an exception to a general rule
   --------------------------------------------------------------------- */

%!  boat_rider_naive(+Name) is semidet.
%
%   Wrong on purpose: the failing first clause does not say "no", Prolog
%   just goes on to the general rule, so  ?- boat_rider_naive(bruno).
%   succeeds.

boat_rider_naive(bruno) :- fail.
boat_rider_naive(Name) :-
    animal(Name, _, _, _).

%!  boat_rider(+Name) is semidet.
%
%   Everyone may ride the pond boat except bruno, who is too heavy.
%   Cut-fail makes the exception a real "no".  Only correct when Name is
%   given:  ?- boat_rider(X).  has no answers at all.

boat_rider(bruno) :- !, fail.
boat_rider(Name) :-
    animal(Name, _, _, _).

%!  too_heavy(?Name)
%
%   The exceptions, kept as a table of their own.

too_heavy(bruno).

%!  boat_rider_safe(?Name) is nondet.
%
%   SELECT name FROM animals WHERE name NOT IN (SELECT name FROM too_heavy);
%   Works in every direction, unlike boat_rider/1.

boat_rider_safe(Name) :-
    animal(Name, _, _, _),
    \+ too_heavy(Name).

%!  not_provable(:Goal) is semidet.
%
%   Negation as failure written with cut-fail: the same as \+ Goal.

not_provable(Goal) :-
    call(Goal),
    !,
    fail.
not_provable(_).


/* ---------------------------------------------------------------------
   Errors
   --------------------------------------------------------------------- */

%!  age_of(+Name, -Age) is det.
%
%   Like a Python dict lookup  ages[name]:  either an answer, or an
%   exception.  Never a silent failure.
%
%   @error instantiation_error if Name is unbound.
%   @error type_error(atom, Name) if Name is not an atom.
%   @error existence_error(animal, Name) if there is no such animal.

age_of(Name, Age) :-
    must_be(atom, Name),
    (   animal(Name, _, Found, _)
    ->  Age = Found
    ;   throw(error(existence_error(animal, Name), _))
    ).
