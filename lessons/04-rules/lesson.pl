/*  Lesson 04 -- rules about Acorn Village.

    A rule is a named, reusable query: in SQL terms, a VIEW.  Each rule
    shows the SQL it corresponds to; queries.sql has the same views as
    real, runnable SQL.

    Load it with:  swipl lessons/04-rules/lesson.pl
*/

:- ensure_loaded('../../village/village').

%!  lives_on(?Name, ?Street)
%
%   CREATE VIEW lives_on AS
%     SELECT a.name, h.street FROM animals a
%     JOIN houses h ON h.name = a.house;
%
%   The shared variable House *is* the join condition.

lives_on(Name, Street) :-
    animal(Name, _, _, House),
    house(House, Street).

%!  grandparent(?Grandparent, ?Grandchild)
%
%   The parents table joined with itself: my parent's parent.
%     CREATE VIEW grandparents AS
%       SELECT p1.parent AS grandparent, p2.child AS grandchild
%       FROM parents p1 JOIN parents p2 ON p2.parent = p1.child;

grandparent(Grandparent, Grandchild) :-
    parent(Grandparent, Parent),
    parent(Parent, Grandchild).

%!  sibling(?Name, ?Other)
%
%   Two different children of the same parent.
%     CREATE VIEW siblings AS
%       SELECT p1.child AS name, p2.child AS other
%       FROM parents p1 JOIN parents p2
%         ON p2.parent = p1.parent AND p2.child <> p1.child;

sibling(Name, Other) :-
    parent(Parent, Name),
    parent(Parent, Other),
    Name \== Other.

%!  age_next_year(?Name, ?NextAge)
%
%   A computed column:  SELECT name, age + 1 AS next_age FROM animals;

age_next_year(Name, NextAge) :-
    animal(Name, _, Age, _),
    NextAge is Age + 1.

%!  apple_party_guest(?Name)
%
%   Teddy throws an apple party.  He invites his neighbours on River Road
%   and everyone who likes apples.  Two clauses for one predicate behave
%   like UNION ALL -- Teddy is on both lists, so he shows up twice:
%     SELECT name FROM lives_on WHERE street = 'river_road'
%     UNION ALL
%     SELECT animal FROM likes WHERE food = 'apple';

apple_party_guest(Name) :-
    lives_on(Name, river_road).
apple_party_guest(Name) :-
    likes(Name, apple).

%!  birthday_guest(?Name)
%
%   Grandma Rosie's birthday party: she invites Bruno by name (a fact)
%   and everyone else in her own house (a rule).  One predicate can mix
%   both -- SQL needs a UNION of a VALUES row and a SELECT:
%     SELECT 'bruno' AS name
%     UNION ALL
%     SELECT name FROM animals WHERE house = 'blue_house' AND name <> 'rosie';

birthday_guest(bruno).
birthday_guest(Name) :-
    animal(Name, _, _, blue_house),
    Name \== rosie.


%!  lives_on_by_house(?Name, ?Street)
%
%   The same relation as lives_on/2 with the goals swapped: the same
%   answers (declarative reading), in another order (procedural reading).

lives_on_by_house(Name, Street) :-
    house(House, Street),
    animal(Name, _, _, House).
