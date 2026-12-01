/*  Lesson 05 -- structured data: letters with dates, chalk drawings.

    Load it with:  swipl lessons/05-unification/lesson.pl
*/

:- ensure_loaded('../../village/village').

%!  letter(?From, ?To, ?Date)
%
%   The village post office keeps a record of every letter.  Date is a
%   compound term date(Year, Month, Day) -- one value with three parts,
%   where SQL would need three columns (or a DATE type).

letter(rosie, coco,  date(2026, 12, 1)).
letter(teddy, benny, date(2026, 11, 28)).
letter(lily,  rosie, date(2026, 12, 1)).
letter(benny, teddy, date(2026, 12, 2)).

%!  chalk_drawing(?Artist, ?Shape)
%
%   The children drew shapes on the pavement.  A Shape is one of
%   square(Side), rectangle(Width, Height) or triangle(Base, Height).

chalk_drawing(bella, square(3)).
chalk_drawing(benny, rectangle(2, 5)).
chalk_drawing(coco,  triangle(4, 3)).
chalk_drawing(teddy, square(2)).

%!  area(+Shape, -Area)
%
%   Pattern matching in the clause head picks the right formula, like
%   Python's  match shape: case Square(side): ...  or a Java switch over
%   record patterns.  A shape with no matching clause simply fails.

area(square(Side), Area) :-
    Area is Side * Side.
area(rectangle(Width, Height), Area) :-
    Area is Width * Height.
area(triangle(Base, Height), Area) :-
    Area is Base * Height / 2.
