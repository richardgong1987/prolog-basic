/*  Lesson 13 -- Changing the database: INSERT, UPDATE, DELETE.

    village.pl declares animal/4 and likes/2 dynamic, so these rules may
    change them.  Every change lives in memory only: restart Prolog and
    the village is back to its story.

    Load it with:   swipl lessons/13-updates/lesson.pl
*/

:- ensure_loaded('../../village/village').

%!  move_in(+Name, +Kind, +Age, +House) is det.
%
%   INSERT INTO animals VALUES (Name, Kind, Age, House);
%
%   Prolog has no schema, so it enforces neither the PRIMARY KEY nor the
%   FOREIGN KEY.  The rule that owns the insert has to check both.
%
%   @error duplicate_key(animal, Name) if Name already lives here.
%   @error existence_error(house, House) if there is no such house.

move_in(Name, Kind, Age, House) :-
    (   animal(Name, _, _, _)
    ->  throw(error(duplicate_key(animal, Name), _))
    ;   \+ house(House, _)
    ->  throw(error(existence_error(house, House), _))
    ;   assertz(animal(Name, Kind, Age, House))
    ).

%!  birthday(+Name) is semidet.
%
%   UPDATE animals SET age = age + 1 WHERE name = Name;
%
%   Prolog has no UPDATE: remove the old row, add the new one.
%   transaction/1 makes the pair atomic, like BEGIN ... COMMIT.

birthday(Name) :-
    transaction(( retract(animal(Name, Kind, Age, House)),
                  NewAge is Age + 1,
                  assertz(animal(Name, Kind, NewAge, House))
                )).

% Print duplicate_key/2 the way MySQL reports a duplicate primary key.
:- multifile prolog:error_message//1.

prolog:error_message(duplicate_key(Table, Key)) -->
    [ 'Duplicate entry ~q for key PRIMARY in ~q'-[Key, Table] ].
