/*  Lesson 13 exercises -- Changing the database.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/13-updates/exercises.pl

    Only animal/4 and likes/2 are dynamic, so only they may change.
    The tests run your predicates inside snapshot/1, so the village is
    never really changed.  You may use the rules in lesson.pl and add
    helper predicates of your own.  Stuck?  Compare with solutions.pl --
    after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 13.1 ★  stop_liking(+Name, +Food) is det

    Name no longer likes Food.  Like SQL's DELETE, it must succeed even
    when there is nothing to delete.

        DELETE FROM likes WHERE animal = Name AND food = Food;
*/

stop_liking(_Name, _Food) :- fail.     % TODO


/*  Exercise 13.2 ★  start_liking(+Name, +Food) is det

    Name now likes Food.  Calling it twice must not store the fact twice
    (the PRIMARY KEY of likes is the pair):

        INSERT IGNORE INTO likes VALUES (Name, Food);           -- MySQL
*/

start_liking(_Name, _Food) :- fail.    % TODO


/*  Exercise 13.3 ★★  move_house(+Name, +House) is det

    Illustration: [README.md#exercise-13-3](README.md#exercise-13-3).

    Name moves to House:

        UPDATE animals SET house = House WHERE name = Name;

    Throw  error(existence_error(animal, Name), _)  for an unknown animal
    and  error(existence_error(house, House), _)  for an unknown house.
    The change must be atomic.
*/

move_house(_Name, _House) :- fail.     % TODO


/*  Exercise 13.4 ★★  everyone_older(+Years) is det

    A big birthday party: every animal gets Years older.

        UPDATE animals SET age = age + Years;

    Hint: the logical update view means a loop over animal/4 does not
    see the facts it adds while it runs.
*/

everyone_older(_Years) :- fail.        % TODO


/*  Exercise 13.5 ★★★  move_away(+Name) is det

    Name leaves the village.  Delete the animal AND all its likes/2 rows,
    like a foreign key declared ON DELETE CASCADE.  Throw
    error(existence_error(animal, Name), _)  if there is no such animal.
    All or nothing.  (parent/2 is static history: leave it alone.)
*/

move_away(_Name) :- fail.              % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
