/*  Lesson 14 solutions -- Text: atoms, strings and output.

    Check them:  swipl -g run_tests -t halt lessons/14-text/solutions.pl
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


%   Exercise 14.1 -- upcase first, then glue on the '!'.

shout(Name, Loud) :-
    upcase_atom(Name, Upper),
    atom_concat(Upper, '!', Loud).


%   Exercise 14.2 -- generate the names from animal/4 first; atom_length/2
%   cannot invent atoms (it needs its first argument bound).

short_name(Name) :-
    animal(Name, _, _, _),
    atom_length(Name, Length),
    Length =< 4.


%   Exercise 14.3 -- sub_atom/5 with Before = 0 and Length = 1 is "the
%   first letter".  Because animal/4 binds Name first, Letter may be
%   either given or unknown.

starts_with(Letter, Name) :-
    animal(Name, _, _, _),
    sub_atom(Name, 0, 1, _, Letter).


%   Exercise 14.4 -- the join decides *which* rows; the text predicates
%   only decide how they look.

address(Name, Address) :-
    animal(Name, _, _, House),
    house(House, Street),
    capitalised(Name, PrettyName),
    pretty_place(House, PrettyHouse),
    pretty_place(Street, PrettyStreet),
    atomic_list_concat([PrettyName, PrettyHouse, PrettyStreet], ', ', Address).


%   Exercise 14.5 -- split_string/4 splits on "," and strips the " " pad
%   from each field.  Matching the result against a 4-element list makes a
%   line with the wrong number of fields simply fail.

csv_animal(Line, animal(Name, Kind, Age, House)) :-
    split_string(Line, ",", " ", [NameText, KindText, AgeText, HouseText]),
    atom_string(Name, NameText),
    atom_string(Kind, KindText),
    number_string(Age, AgeText),
    atom_string(House, HouseText).


%   Exercise 14.6 -- house/2 drives the loop so the empty house still gets
%   a line (the LEFT JOIN idea from lesson 12).  The if-then-else picks
%   the wording; format/3 builds the atom.

house_report(House, Line) :-
    house(House, _),
    findall(Name, animal(Name, _, _, House), Names),
    length(Names, Count),
    (   Names == []
    ->  Residents = nobody
    ;   atomic_list_concat(Names, ', ', Residents)
    ),
    format(atom(Line), "~w: ~w (~d)", [House, Residents, Count]).


:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
