/*  Lesson 21 exercises -- Capstone: a robot that obeys commands.

    Replace every TODO line, then check your work from the repository root:

        swipl -g run_tests -t halt lessons/21-robot/exercises.pl

    lesson.pl is loaded too: start/1, heading/3, quarter_turns/2,
    rotate/3, step/3, run_programme/3, line_words/2, command//1,
    parse_command/2 and pond/2 are ready to use.
    Stuck?  Compare with solutions.pl -- after a real attempt.

    Story illustration: [README.md#story-illustration](README.md#story-illustration).
    Exercise illustration: [README.md#exercise-illustration](README.md#exercise-illustration).
*/

:- ensure_loaded(lesson).


/*  Exercise 21.1 ★  distance_home(+State, -Steps)

    Robo may only walk along the paving stones, never diagonally.  Steps
    is how many steps he needs to get back to the old oak.

        ?- distance_home(robot(3, -2, east), Steps).
        Steps = 5.

    Hint: abs/1 (lesson 07).
*/

distance_home(_State, _Steps) :- fail.                  % TODO


/*  Exercise 21.2 ★  slide(+Way, +State0, -State)

    Robo learns to slide sideways like a crab: one stone to his left or
    right, without turning.  Way is left or right.

        ?- slide(right, robot(0, 0, north), State).
        State = robot(0, 1, north).
        ?- slide(left, robot(0, 0, east), State).
        State = robot(1, 0, east).

    Hint: which way would Robo face if he turned?  Step that way, but
    keep the old Facing.
*/

slide(_Way, _State0, _State) :- fail.                   % TODO


/*  Exercise 21.3 ★★  run_card(+Lines, -State)

    Teddy writes a whole programme on a card, one command per line, in
    any mix of capitals and small letters.  Blank lines are allowed.
    State is where Robo ends up, starting from start/1.  If any line is
    not a command, run_card/2 fails: Teddy must fix the card first.

        ?- run_card(["Forward 2 steps", "", "TURN right", "forward 1"], State).
        State = robot(2, 1, east).
        ?- run_card(["forward 2", "dance a jig"], State).
        false.

    Hint: line_words/2, then parse_command/2, then run_programme/3.
*/

run_card(_Lines, _State) :- fail.                       % TODO


/*  Exercise 21.4 ★★  parse_line(+Line, -Commands)

    Benny wants to write several commands on one line, joined by "then".
    Commands is the list of command terms, in order.

        ?- parse_line("forward 2 then turn left then forward 1", Commands).
        Commands = [forward(2), turn(left), forward(1)].
        ?- parse_line("turn left then", Commands).
        false.

    Hint: write a grammar rule commands//1 that uses command//1 from
    lesson.pl, and run it with phrase/2.
*/

parse_line(_Line, _Commands) :- fail.                   % TODO


/*  Exercise 21.5 ★★  trail(+Commands, +State0, -Squares)
                      stays_dry(+Commands)

    See README.md#exercise-illustration.  Robo leaves a chalk trail.
    Squares lists every stone he stands on, in order, as square(North,
    East) terms, starting with the stone he starts on.  forward(3) visits
    three new stones, one at a time; turning on the spot adds none.

        ?- trail([forward(2), turn(right), forward(1)], robot(0, 0, north), Squares).
        Squares = [square(0, 0), square(1, 0), square(2, 0), square(2, 1)].

    stays_dry(Commands) is true when Robo, starting from start/1, never
    stands on a pond stone (pond/2).

        ?- stays_dry([forward(3), turn(left), forward(2)]).
        false.
*/

trail(_Commands, _State0, _Squares) :- fail.            % TODO

stays_dry(_Commands) :- fail.                           % TODO


/*  Exercise 21.6 ★★★  run_loops(+Commands, +State0, -State)

    Like run_programme/3, but a command may also be repeat(Times, Body):
    run the list Body, Times times.  A Body may contain repeats too.

        ?- run_loops([repeat(4, [forward(2), turn(right)])], robot(0, 0, north), State).
        State = robot(0, 0, north).
        ?- run_loops([repeat(2, [repeat(3, [forward(1)]), turn(right)])],
                     robot(0, 0, north), State).
        State = robot(3, 3, south).

    Hint: two predicates that call each other (lesson 08): one runs a
    list of commands, the other runs one command.
*/

run_loops(_Commands, _State0, _State) :- fail.          % TODO


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
