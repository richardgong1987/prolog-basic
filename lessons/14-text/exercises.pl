/*  Lesson 14 exercises -- Text: atoms, strings and output.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/14-text/exercises.pl

    lesson.pl is loaded too, so capitalised/2 and pretty_place/2 are ready
    to use.  Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 14.1 ★  shout(+Name, -Loud)

    Teddy shouts everyone's name across the fair, in capitals, with an
    exclamation mark:

        ?- shout(rosie, Loud).
        Loud = 'ROSIE!'.

    SQL:  SELECT CONCAT(UPPER(name), '!') FROM animals;
*/

shout(_Name, _Loud) :- fail.                    % TODO


/*  Exercise 14.2 ★  short_name(?Name)

    The tags for small animals are small.  Name is an animal whose name has
    at most 4 letters.  Answers in fact order: tom, lily, coco.

    SQL:  SELECT name FROM animals WHERE LENGTH(name) <= 4;
*/

short_name(_Name) :- fail.                      % TODO


/*  Exercise 14.3 ★★  starts_with(?Letter, ?Name)

    Name is an animal and Letter is the first letter of its name.  It must
    work in both directions:

        ?- starts_with(b, Name).        % benny, bella, bruno
        ?- starts_with(Letter, coco).   % Letter = c

    SQL (one direction only):  SELECT name FROM animals WHERE name LIKE 'b%';
*/

starts_with(_Letter, _Name) :- fail.            % TODO


/*  Exercise 14.4 ★★  address(?Name, ?Address)

    The postman wants a printed address for every animal:

        ?- address(rosie, A).
        A = 'Rosie, Blue House, Meadow Lane'.

    Join animal/4 with house/2 (lesson 03), then build the text.
    capitalised/2 and pretty_place/2 from lesson.pl will help.
*/

address(_Name, _Address) :- fail.              % TODO


/*  Exercise 14.5 ★★  csv_animal(+Line, -Animal)

    Illustration: [README.md#exercise-14-5](README.md#exercise-14-5).

    A new animal registers for the fair by handing in one CSV line, as a
    string.  Turn it into an animal/4 term -- the Age must be a number, the
    rest atoms.  Spaces around the commas must not matter.

        ?- csv_animal("daisy, rabbit, 0, blue_house", A).
        A = animal(daisy, rabbit, 0, blue_house).

    This is what MySQL's LOAD DATA INFILE does for one row.
*/

csv_animal(_Line, _Animal) :- fail.            % TODO


/*  Exercise 14.6 ★★★  house_report(?House, ?Line)

    Mr. Owl's noticeboard has one line per house: the house, its residents
    in fact order separated by ", ", and how many there are.  An empty
    house says nobody:

        red_house: tom, benny, bella (3)
        yellow_house: nobody (0)

    Line is an atom.  You will need findall/3 (lesson 12), an if-then-else
    (lesson 11) and this lesson's joining and formatting.
*/

house_report(_House, _Line) :- fail.           % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
