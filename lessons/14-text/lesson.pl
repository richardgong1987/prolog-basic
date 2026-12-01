/*  lesson.pl -- Lesson 14: text rules for the village fair.

    Load it with:   swipl lessons/14-text/lesson.pl
*/

:- ensure_loaded('../../village/village').

%!  capitalised(+Atom, -Capitalised)
%
%   rosie -> 'Rosie'.  The SQL twin is
%   CONCAT(UPPER(SUBSTR(name, 1, 1)), SUBSTR(name, 2)).

capitalised(Atom, Capitalised) :-
    sub_atom(Atom, 0, 1, _, First),
    sub_atom(Atom, 1, _, 0, Rest),
    upcase_atom(First, Upper),
    atom_concat(Upper, Rest, Capitalised).

%!  name_tag(?Name, ?Tag)
%
%   The fair's name tags:  'Rosie the rabbit (70)'.
%   format(atom(Tag), ...) is sprintf: it writes into an atom, not the screen.

name_tag(Name, Tag) :-
    animal(Name, Kind, Age, _),
    capitalised(Name, Pretty),
    format(atom(Tag), "~w the ~w (~d)", [Pretty, Kind, Age]).

%!  name_contains(?Name, +Part)
%
%   SELECT name FROM animals WHERE name LIKE '%Part%';
%   once/1 keeps one answer per name, even when Part occurs twice in it.

name_contains(Name, Part) :-
    animal(Name, _, _, _),
    once(sub_atom(Name, _, _, _, Part)).

%!  pretty_place(+Atom, -Pretty)
%
%   blue_house -> 'Blue House': split on "_", capitalise each word, join
%   with a space.  Python:  " ".join(w.capitalize() for w in s.split("_"))

pretty_place(Atom, Pretty) :-
    atomic_list_concat(Words, '_', Atom),
    maplist(capitalised, Words, Capitalised),
    atomic_list_concat(Capitalised, ' ', Pretty).

%!  print_village
%
%   Prints the animals table with aligned columns, like the mysql client.
%   ~t fills with spaces, ~N| sets a column stop at character N, and a
%   ~t *before* the value right-aligns the age.

print_village :-
    format("~w~t~8|~w~t~16|~t~w~21|  ~w~n", [name, kind, age, house]),
    forall(animal(Name, Kind, Age, House),
           format("~w~t~8|~w~t~16|~t~d~21|  ~w~n", [Name, Kind, Age, House])).
