/*  lesson.pl -- Lesson 21: a robot that obeys commands.

    Benny's wind-up toy robot, Robo, lives on the village green: a grid of
    paving stones.  Robo starts on the stone at the foot of the old oak,
    square 0 north, 0 east, facing north, and obeys commands that Benny
    chalks on a slate:

        forward 3 steps      turn left       goto 2 north 3 east
        back 2 steps         turn right      face east
                             turn round      report        stop

    The program is a tiny interpreter, built as a pipeline:

        text line --line_words--> words --command//1--> command term
                  --step/3--> new state --say/2--> Robo's answer

    Everything except the first and last arrow is pure: no input, no
    output, no database.  That is what makes it easy to test.

    Load it with:   swipl lessons/21-robot/lesson.pl
    Talk to Robo:   ?- robot.
*/


/* ---------------------------------------------------------------------
   The state of the robot
   --------------------------------------------------------------------- */

%!  start(-State)
%
%   robot(North, East, Facing): North and East count paving stones from
%   the old oak (negative means south or west); Facing is a compass
%   direction.

start(robot(0, 0, north)).

%!  direction(?Index, ?Facing)
%
%   The compass, numbered clockwise.  Turning is arithmetic on Index.

direction(0, north).
direction(1, east).
direction(2, south).
direction(3, west).

%!  heading(?Facing, ?DeltaNorth, ?DeltaEast)
%
%   Where one step forward takes Robo, for each way it can face.

heading(north,  1,  0).
heading(east,   0,  1).
heading(south, -1,  0).
heading(west,   0, -1).

%!  quarter_turns(?Way, ?Quarters)
%
%   Every turn command is the same general turn: a number of quarter
%   turns clockwise.  Left is one quarter turn the other way.

quarter_turns(right,  1).
quarter_turns(round,  2).
quarter_turns(left,  -1).

%!  rotate(+Facing0, +Quarters, -Facing)
%
%   mod keeps the index in 0..3, even for a negative number of turns:
%   (0 - 1) mod 4 = 3, so north turned left is west.

rotate(Facing0, Quarters, Facing) :-
    direction(Index0, Facing0),
    Index is (Index0 + Quarters) mod 4,
    direction(Index, Facing).


/* ---------------------------------------------------------------------
   One command, one step: a pure state machine
   --------------------------------------------------------------------- */

%!  step(+Command, +State0, -State)
%
%   The transition relation of the robot.  Commands are plain terms:
%   forward(N), back(N), turn(Way), goto(North, East), face(Facing),
%   report and stop.

step(forward(Steps), robot(North0, East0, Facing), robot(North, East, Facing)) :-
    heading(Facing, DeltaNorth, DeltaEast),
    North is North0 + Steps * DeltaNorth,
    East  is East0  + Steps * DeltaEast.
step(back(Steps), State0, State) :-                 % defined by other commands
    run_programme([turn(round), forward(Steps), turn(round)], State0, State).
step(turn(Way), robot(North, East, Facing0), robot(North, East, Facing)) :-
    quarter_turns(Way, Quarters),
    rotate(Facing0, Quarters, Facing).
step(goto(North, East), robot(_, _, Facing), robot(North, East, Facing)).
step(face(Facing), robot(North, East, _), robot(North, East, Facing)).
step(report, State, State).
step(stop, State, State).

%!  run_programme(+Commands, +State0, -State)
%
%   Run a whole list of commands: a fold, like a running total.

run_programme(Commands, State0, State) :-
    foldl(step, Commands, State0, State).

%!  states(+Commands, +State0, -States)
%
%   Every state on the way, starting with State0: SUM(...) OVER (ORDER BY
%   step) in SQL.

states(Commands, State0, States) :-
    scanl(step, Commands, State0, States).


/* ---------------------------------------------------------------------
   From text to a command
   --------------------------------------------------------------------- */

%!  line_words(+Line, -Words)
%
%   Lower-case the line, split it at spaces and tabs, and turn every
%   piece into a number if it is one, else into an atom.  A blank line
%   gives [].

line_words(Line, Words) :-
    string_lower(Line, Lower),
    split_string(Lower, " \t", " \t", Pieces),
    exclude(==(""), Pieces, NonEmpty),
    maplist(piece_word, NonEmpty, Words).

piece_word(Piece, Number) :-
    number_string(Number, Piece),
    !.
piece_word(Piece, Atom) :-
    atom_string(Atom, Piece).

%!  command(-Command)// is semidet.
%
%   The grammar of Robo's language (lesson 20).  It is also the
%   allow-list: words it does not describe are not a command.

command(forward(Steps)) --> [forward], count(Steps), unit.
command(back(Steps))    --> [back], count(Steps), unit.
command(turn(Way))      --> [turn, Way], { quarter_turns(Way, _) }.
command(goto(North, East)) -->
    [goto, North, north, East, east],
    { integer(North), integer(East) }.
command(face(Facing))   --> [face, Facing], { heading(Facing, _, _) }.
command(report)         --> [report].
command(stop)           --> [stop].

count(Steps) --> [Steps], { integer(Steps), Steps >= 0 }.

unit --> [steps].
unit --> [step].
unit --> [].

%!  parse_command(+Words, -Command) is semidet.

parse_command(Words, Command) :-
    once(phrase(command(Command), Words)).


/* ---------------------------------------------------------------------
   The interpreter: a pure core and a thin layer of input and output
   --------------------------------------------------------------------- */

%!  respond(+Words, +State0, -State, -Reply)
%
%   What Robo does with one line.  Reply is one of
%   nothing, moved(State), here(State), puzzled(Words), goodbye(State).

respond([], State, State, nothing).
respond([Word | Words], State0, State, Reply) :-
    (   parse_command([Word | Words], Command)
    ->  step(Command, State0, State),
        reply(Command, State, Reply)
    ;   State = State0,
        Reply = puzzled([Word | Words])
    ).

reply(stop,   State, goodbye(State)) :- !.
reply(report, State, here(State)) :- !.
reply(_,      State, moved(State)).

%!  say(+Out, +Reply)
%
%   The only place that prints.

say(_, nothing).
say(Out, moved(robot(North, East, Facing))) :-
    format(Out, "** whirr! now ~d north, ~d east, facing ~w~n", [North, East, Facing]).
say(Out, here(robot(North, East, Facing))) :-
    format(Out, "** I am ~d steps north and ~d east, facing ~w~n", [North, East, Facing]).
say(Out, puzzled(Words)) :-
    atomic_list_concat(Words, ' ', Text),
    format(Out, "** Robo does not understand: ~w~n", [Text]).
say(Out, goodbye(State)) :-
    say(Out, here(State)),
    format(Out, "** Goodbye, Benny!~n", []).

%!  run_robot(+In, +Out)
%
%   Read lines from In until "stop" or the end of the input, obeying each
%   one and answering on Out.

run_robot(In, Out) :-
    start(State),
    say(Out, here(State)),
    listen(In, Out, State).

listen(In, Out, State0) :-
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  say(Out, goodbye(State0))
    ;   line_words(Line, Words),
        respond(Words, State0, State, Reply),
        say(Out, Reply),
        (   Reply = goodbye(_)
        ->  true
        ;   listen(In, Out, State)
        )
    ).

%!  robot
%
%   Talk to Robo at the keyboard.

robot :-
    run_robot(user_input, user_output).


/* ---------------------------------------------------------------------
   The other way: words become goals, state lives in the database
   --------------------------------------------------------------------- */

%   Here every command word is the name of a predicate, the robot's state
%   is a pair of dynamic facts, and a list of words is turned into a goal
%   with =.. and run with call/1.  Shorter to write, harder to test, and
%   dangerous without the allow-list.

:- dynamic position/2, facing/1.

initialise :-
    retractall(position(_, _)),
    retractall(facing(_)),
    assertz(position(0, 0)),
    assertz(facing(north)).

%   forward/2 retracts before it computes, on purpose: README section 7
%   shows how a bad argument then leaves Robo with no position at all.

forward(Steps, steps) :-
    retract(position(North0, East0)),
    facing(Facing),
    heading(Facing, DeltaNorth, DeltaEast),
    North is North0 + Steps * DeltaNorth,
    East  is East0  + Steps * DeltaEast,
    assertz(position(North, East)).

turn(Way) :-
    quarter_turns(Way, Quarters),
    retract(facing(Facing0)),
    rotate(Facing0, Quarters, Facing),
    assertz(facing(Facing)).

%!  allowed(?Name/Arity)
%
%   The allow-list: the only goals a line of words may become.

allowed(forward/2).
allowed(turn/1).

%!  obey_words(+Words)
%
%   Check the name and arity first, build the goal second.  Anything
%   else is refused loudly, before it can run.

obey_words([Name | Arguments]) :-
    atom(Name),
    length(Arguments, Arity),
    allowed(Name/Arity),
    !,
    Goal =.. [Name | Arguments],
    call(Goal).
obey_words(Words) :-
    domain_error(robot_command, Words).


/* ---------------------------------------------------------------------
   Robo learns degrees
   --------------------------------------------------------------------- */

%   at(North, East, Angle): Angle is in whole degrees, measured
%   anticlockwise from east, the way mathematicians measure it: east is 0,
%   north is 90.  North and East may now be fractions of a step.

degrees_start(at(0, 0, 90)).

%!  degrees_step(+Command, +State0, -State)
%
%   Commands: turn(Degrees, clockwise), turn(Degrees, anticlockwise) and
%   forward(Steps).  A clockwise turn is an anticlockwise turn backwards.

degrees_step(turn(Degrees, anticlockwise), at(North, East, Angle0), at(North, East, Angle)) :-
    Angle is (Angle0 + Degrees) mod 360.
degrees_step(turn(Degrees, clockwise), State0, State) :-
    Anticlockwise is -Degrees,
    degrees_step(turn(Anticlockwise, anticlockwise), State0, State).
degrees_step(forward(Steps), at(North0, East0, Angle), at(North, East, Angle)) :-
    Radians is Angle * pi / 180,
    North is North0 + Steps * sin(Radians),
    East  is East0  + Steps * cos(Radians).

%!  degrees_command(-Command)//
%
%   "turn 30 degrees clockwise" and "forward 2 steps".

degrees_command(turn(Degrees, Way)) -->
    [turn, Degrees, degrees, Way],
    { integer(Degrees), memberchk(Way, [clockwise, anticlockwise]) }.
degrees_command(forward(Steps)) -->
    [forward], count(Steps), unit.

%!  degrees_run(+Commands, -State)
%
%   Run Commands from the start.  The position is rounded once, at the
%   end: rounding after every step would let the small errors pile up.

degrees_run(Commands, at(North, East, Angle)) :-
    degrees_start(State0),
    foldl(degrees_step, Commands, State0, at(North0, East0, Angle)),
    round2(North0, North),
    round2(East0, East).

%!  round2(+X, -Rounded)
%
%   Round to 2 decimal places, so tiny floating-point errors disappear.

round2(X, Rounded) :-
    Rounded is round(X * 100) / 100.


/* ---------------------------------------------------------------------
   The pond (used in the exercises)
   --------------------------------------------------------------------- */

%!  pond(?North, ?East)
%
%   The little pond covers four paving stones north-west of the oak.

pond(2, -1).
pond(2, -2).
pond(3, -1).
pond(3, -2).
