/*  Lesson 01 exercises -- Facts: the knowledge base.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/01-facts/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').


/*  Exercise 1.1 ★  toy(?Owner, ?Toy)

    Turn this story into facts, one fact per toy:

        "Benny has a kite.  Bella has a doll and a ball.
         Teddy has a drum.  Coco has a ball too."
*/

toy(_Owner, _Toy) :- fail.        % TODO: replace this line with five facts


/*  Exercise 1.2 ★  tree(?Name, ?Kind, ?HeightInMetres)

    Translate this SQL into Prolog facts:

        INSERT INTO trees (name, kind, height) VALUES
            ('old_oak',      'oak',   30),
            ('tall_pine',    'pine',  25),
            ('little_apple', 'apple',  4);
*/

tree(_Name, _Kind, _Height) :- fail.   % TODO: replace this line with three facts


/*  Exercise 1.3 ★★  friend(?Animal, ?Friend)

    Coco wrote down her friends, but every line has a different mistake.
    They are commented out so this file still loads.  Write the corrected
    facts below.  Coco's four friends are bella, teddy, benny and an owl
    whose name is exactly  Mr. Owl  (capital M, full stop, space).

        Friend(coco, bella).
        friend(coco, Teddy).
        friend (coco, benny).
        friend(coco, Mr. Owl)
*/

friend(_Animal, _Friend) :- fail.  % TODO: replace this line with four facts


/*  Exercise 1.4 ★★  weather/1 and weather/2

    Illustration: [README.md#exercise-1-4](README.md#exercise-1-4).

    Write two different predicates that share the name weather:

      - weather/1 says what the weather is today:  it is sunny.
      - weather/2 says what it was on a day:  monday was rainy,
        tuesday was windy.

    Afterwards, try  ?- listing(weather).  at the prompt and see both.
*/

weather(_Today) :- fail.           % TODO: replace with one weather/1 fact
weather(_Day, _Weather) :- fail.   % TODO: replace with two weather/2 facts


/*  Exercise 1.5 ★★★  favourite_colour(?Animal, ?Colour)

    In SQL this table has a nullable column:

        CREATE TABLE favourite_colours (animal VARCHAR(20) PRIMARY KEY,
                                        colour VARCHAR(20) NULL);
        INSERT INTO favourite_colours VALUES
            ('rosie', 'blue'), ('tom', NULL), ('lily', 'pink');

    Tom's favourite colour is unknown.  Prolog has no NULL.  Write the
    facts so that asking about Rosie or Lily gives her colour, and asking
    about Tom gives no answer at all.  Hint: how many facts do you need?
*/

favourite_colour(_Animal, _Colour) :- fail.   % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
