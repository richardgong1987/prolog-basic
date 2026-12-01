/*  Lesson 04 exercises -- Rules: saved queries (≈ CREATE VIEW).

    Replace every TODO with real clauses.  lesson.pl is loaded, so you may
    use its rules: lives_on/2, grandparent/2, sibling/2, age_next_year/2,
    apple_party_guest/1, birthday_guest/1.

    Check your work from the repository root:

        swipl -g run_tests -t halt lessons/04-rules/exercises.pl

    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded('../../village/village').
:- ensure_loaded(lesson).


/*  Exercise 4.1 ★  rabbit(?Name)

    A view of the rabbits' names.

        CREATE VIEW rabbits AS SELECT name FROM animals WHERE kind = 'rabbit';
*/

rabbit(_Name) :- fail.                         % TODO


/*  Exercise 4.2 ★  age_in_ten_years(?Name, ?Age)

    Every animal with the age it will be in ten years.

        CREATE VIEW age_in_ten_years AS SELECT name, age + 10 FROM animals;
*/

age_in_ten_years(_Name, _Age) :- fail.         % TODO


/*  Exercise 4.3 ★★  aunt_or_uncle(?Who, ?Child)

    Who is an aunt or uncle of Child: a sibling of one of Child's parents.
    Build it on sibling/2 from lesson.pl -- a view on a view.
    In the village: Lily is Benny's and Bella's aunt, Tom is Coco's uncle.
*/

aunt_or_uncle(_Who, _Child) :- fail.           % TODO


/*  Exercise 4.4 ★★  party_guest(?Name)

    Illustration: [README.md#exercise-4-4](README.md#exercise-4-4).

    Benny's birthday party.  He invites Grandma Rosie by name, and every
    child (younger than 12) except himself.  Write it as one fact plus
    one rule.
*/

party_guest(_Name) :- fail.                    % TODO


/*  Exercise 4.5 ★★  snack_friend(?Name, ?Other)

    Two different animals who like the same food.  (Two animals who share
    two foods may appear twice -- that is fine.)
*/

snack_friend(_Name, _Other) :- fail.           % TODO


/*  Exercise 4.6 ★★★  older_sibling(?Older, ?Younger)

    Older and Younger are siblings and Older is older than Younger.
    In the village: tom is older than lily, benny is older than bella.
    Combine sibling/2, animal/4 and a comparison.
*/

older_sibling(_Older, _Younger) :- fail.       % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
