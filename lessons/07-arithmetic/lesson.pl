/*  lesson.pl -- the rules built in Lesson 07, Arithmetic.

    Load it with:   swipl lessons/07-arithmetic/lesson.pl
*/

:- ensure_loaded('../../village/village').


%!  age_in_months(?Name, ?Months)
%
%   A computed column:  SELECT name, age * 12 FROM animals;

age_in_months(Name, Months) :-
    animal(Name, _, Age, _),
    Months is Age * 12.

%!  years_until(?Name, +Target, ?Years)
%
%   Years from now until Name turns Target.  No answer if Name is already
%   older than Target -- the comparison filters, like a WHERE clause:
%     SELECT name, :target - age FROM animals WHERE :target - age >= 0;

years_until(Name, Target, Years) :-
    animal(Name, _, Age, _),
    Years is Target - Age,
    Years >= 0.

%!  age_gap(?Parent, ?Child, ?Gap)
%
%   How much older a parent is than their child: a join, then a
%   computed column.
%     SELECT p.parent, p.child, a.age - c.age FROM parents p
%     JOIN animals a ON a.name = p.parent
%     JOIN animals c ON c.name = p.child;

age_gap(Parent, Child, Gap) :-
    parent(Parent, Child),
    animal(Parent, _, ParentAge, _),
    animal(Child, _, ChildAge, _),
    Gap is ParentAge - ChildAge.
