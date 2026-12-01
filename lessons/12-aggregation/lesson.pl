/*  Lesson 12 -- Collecting answers (≈ GROUP BY).

    Each rule names the SQL it corresponds to; queries.sql has the same
    queries as real, runnable SQL.

    Load it with:   swipl lessons/12-aggregation/lesson.pl
*/

:- ensure_loaded('../../village/village').


/* ---------------------------------------------------------------------
   Grouping
   --------------------------------------------------------------------- */

%!  house_size(?House, ?Residents)
%
%   SELECT h.name, COUNT(a.name) FROM houses h
%   LEFT JOIN animals a ON a.house = h.name
%   GROUP BY h.name;
%
%   house/2 drives the grouping, so the empty yellow house still gets a
%   row with 0 -- the LEFT JOIN behaviour.

house_size(House, Residents) :-
    house(House, _),
    aggregate_all(count, animal(_, _, _, House), Residents).

%!  crowded_house(?House)
%
%   ... GROUP BY h.name HAVING COUNT(a.name) >= 3;

crowded_house(House) :-
    house_size(House, Residents),
    Residents >= 3.

%!  average_age(?House, ?Average)
%
%   SELECT house, AVG(age) FROM animals GROUP BY house;
%
%   aggregate/3 (unlike aggregate_all/3) groups by every free variable
%   not marked with ^, so the empty yellow house produces no row -- the
%   plain GROUP BY behaviour.

average_age(House, Average) :-
    aggregate(count-sum(Age), Name^Kind^animal(Name, Kind, Age, House),
              Residents-TotalAge),
    Average is TotalAge / Residents.


/* ---------------------------------------------------------------------
   Structured answers
   --------------------------------------------------------------------- */

%!  children(?Parent, ?Children)
%
%   Children is the sorted list of Parent's children.  A list inside one
%   answer has no plain-SQL equivalent; MySQL needs GROUP_CONCAT or
%   JSON_ARRAYAGG to fake it.

children(Parent, Children) :-
    setof(Child, parent(Parent, Child), Children).

%!  family_tree(+Name, -Tree)
%
%   Tree is everyone below Name as nested node(Name, Subtrees) terms --
%   one value holding what SQL would return as many rows.

family_tree(Name, node(Name, Subtrees)) :-
    findall(Subtree,
            ( parent(Name, Child),
              family_tree(Child, Subtree)
            ),
            Subtrees).
