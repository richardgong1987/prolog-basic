/*  Lesson 21 solutions -- Capstone: a robot that obeys commands.

    Check them:  swipl -g run_tests -t halt lessons/21-robot/solutions.pl
*/

:- ensure_loaded(lesson).


%   Exercise 21.1 -- one step per stone north or south, plus one per stone
%   east or west.  abs/1 turns "3 west" (-3) into 3 steps.

distance_home(robot(North, East, _Facing), Steps) :-
    Steps is abs(North) + abs(East).


%   Exercise 21.2 -- the side Robo slides to is the way he would face after
%   the turn.  memberchk/2 comes first so that slide(round, ...) fails
%   instead of sliding backwards.

slide(Way, robot(North0, East0, Facing), robot(North, East, Facing)) :-
    memberchk(Way, [left, right]),
    quarter_turns(Way, Quarters),
    rotate(Facing, Quarters, Side),
    heading(Side, DeltaNorth, DeltaEast),
    North is North0 + DeltaNorth,
    East  is East0  + DeltaEast.


%   Exercise 21.3 -- the lesson's pipeline, one stage per line: text ->
%   words -> (drop blank lines) -> command terms -> fold from the start.
%   maplist(parse_command, ...) fails as soon as one line is not a
%   command, so the whole card is refused.

run_card(Lines, State) :-
    maplist(line_words, Lines, WordLists),
    exclude(==([]), WordLists, CommandWordLists),
    maplist(parse_command, CommandWordLists, Commands),
    start(State0),
    run_programme(Commands, State0, State).


%   Exercise 21.4 -- one command, or one command, "then", and the rest.
%   once/1: unit//0 may match "steps" or nothing, so there can be more
%   than one way to read a line; the first is the one we want.

parse_line(Line, Commands) :-
    line_words(Line, Words),
    once(phrase(commands(Commands), Words)).

commands([Command]) -->
    command(Command).
commands([Command | Commands]) -->
    command(Command), [then], commands(Commands).


%   Exercise 21.5 -- break every move into one-stone moves, collect every
%   state on the way with scanl/4, keep the squares, and drop the repeats
%   that turning on the spot leaves behind (clumped/2 groups equal
%   neighbours: [a, a, b] -> [a-2, b-1]).

trail(Commands, State0, Squares) :-
    maplist(one_stone_moves, Commands, MoveLists),
    append(MoveLists, Moves),
    scanl(step, Moves, State0, States),
    maplist(square_of, States, AllSquares),
    clumped(AllSquares, Runs),
    pairs_keys(Runs, Squares).

one_stone_moves(forward(Steps), Moves) :-
    !,
    length(Moves, Steps),
    maplist(=(forward(1)), Moves).
one_stone_moves(back(Steps), Moves) :-
    !,
    length(Moves, Steps),
    maplist(=(back(1)), Moves).
one_stone_moves(Command, [Command]).

square_of(robot(North, East, _Facing), square(North, East)).

stays_dry(Commands) :-
    start(State0),
    trail(Commands, State0, Squares),
    \+ ( member(square(North, East), Squares),
         pond(North, East) ).


%   Exercise 21.6 -- mutual recursion: run_loops/3 runs a list,
%   run_loop_command/3 runs one command.  A repeat counts down to 0, and
%   its Body is run with run_loops/3, so a repeat inside a repeat works too.

run_loops(Commands, State0, State) :-
    foldl(run_loop_command, Commands, State0, State).

run_loop_command(repeat(0, _Body), State, State) :-
    !.
run_loop_command(repeat(Times, Body), State0, State) :-
    !,
    Times > 0,
    run_loops(Body, State0, State1),
    Left is Times - 1,
    run_loop_command(repeat(Left, Body), State1, State).
run_loop_command(Command, State0, State) :-
    step(Command, State0, State).


% ---- tests: do not edit below this line ----------------------------------
:- use_module(library(plunit)).   % must be loaded here, before the include
:- include(tests).
