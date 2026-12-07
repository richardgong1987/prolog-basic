# Lesson 21 — Capstone: a robot that obeys commands

> **Part V · Talking to the world** — lesson 21 of 22
> **SQL you already know:** a stored procedure that interprets commands, dynamic SQL (`PREPARE … EXECUTE`) and why it needs an allow-list, a running total `SUM(…) OVER (ORDER BY step)`
> **From Java / JS / Go / Python:** a REPL / interpreter loop, the command pattern, a state machine, `getattr` dispatch with an allow-list, `reduce` over commands
> **You will learn:** how to build a small interpreter as a pipeline (text, words, command, new
> state, answer), how to keep a robot's state as a value and run a whole programme with `foldl/4`,
> why turning words into goals with `=..` needs an allow-list, and how to keep reading and printing
> at the edges so that everything in between can be tested.

This capstone uses `=..` (05), arithmetic and `mod` (07), lists and `foldl` (09), cut (11),
`assert`/`retract` (13) and text (14), and from Part V streams and lines (18), loops (19) and
grammar rules (20). If one of those feels shaky, revisit it before you start.

---

## The story

For his birthday Benny got a wind-up robot. Its name is Robo. Robo lives on the village green,
which is paved with square stones in neat rows. The old oak stands at one corner, and Robo always
starts on the stone at the oak's foot: **0 north, 0 east**, facing north.

Robo cannot hear, but he can read. Benny chalks a command on his slate and holds it up:
`forward 3 steps`. Robo whirrs off. `turn left`. Robo turns. `report`. Robo answers in his tinny
voice: `** I am 3 steps north and 0 east, facing west`. Teddy is less patient. He writes a whole
programme on a card and wants Robo to run all of it at once.

<a id="story-illustration"></a>

### Benny chalks commands for Robo on the village green

![Benny chalks commands for Robo on the village green](images/robo-on-the-green.svg)

The yellow captions point at the old oak and the start stone (`square 0, 0`), the two directions
(`north ↑`, `east →`), the compass, and the three lines of Benny's slate: `1. forward 3 steps` along
the chalk trail, `2. turn left` by the curved arrow, and `3. report` beside Robo's answer. The
numbers along the edges count stones from the oak. `benny` and `teddy` are atoms in the village;
Robo's grey italic tag `robo` means he is not in the knowledge base.

Benny's questions: *How does Robo turn chalk into moves? What should he do with words he does not
know? And how do we keep track of where he is?*

Load the lesson's rules:

```console
$ swipl lessons/21-robot/lesson.pl
```

---

## 1. The plan: from a chalk line to a move

This is Robo's whole language:

| Benny writes | Command term | What Robo does |
| --- | --- | --- |
| `forward 3 steps` | `forward(3)` | walks 3 stones the way he faces |
| `back 2 steps` | `back(2)` | walks 2 stones backwards, still facing the same way |
| `turn left`, `turn right`, `turn round` | `turn(left)` … | a quarter turn, or a half turn |
| `goto 2 north 3 east` | `goto(2, 3)` | is carried to that stone |
| `face east` | `face(east)` | turns to face east |
| `report` | `report` | says where he is |
| `stop` | `stop` | says where he is, says goodbye, and stops listening |

Capitals do not matter (`TURN Left` is `turn left`), the word `steps` may be left out, and a blank
line is ignored. Anything else gets the answer *Robo does not understand*.

Every line travels down the same pipeline:

```
"Forward 3 steps" --line_words--> [forward, 3, steps] --command//1--> forward(3)
                  --step/3------> robot(3, 0, north)  --say/2------> ** whirr! now 3 north, ...
```

Only the two ends touch the world: reading a line and printing the answer. Everything in the middle
is **pure**: it gets values and gives values, and never reads, prints or changes the database. So
every middle stage can be tried at the `?-` prompt and tested without a keyboard.

In SQL you might write all of this as one stored procedure, `CALL robot_do('forward 3 steps')`, that
parses the text, runs an `UPDATE` and returns a message. This lesson cuts that procedure into pieces
that each do one thing. Java and Python programmers know the middle as the **command pattern**: a
command is an object with an `apply(state)` method. Here a command is a term, and `step/3` is the
`apply`.

> **Formally.** Let $T$ be lines of text, $C$ command terms and $S$ robot states. The interpreter is three functions, and only the first one can fail:
> $$\mathit{parse} : T \rightharpoonup C \qquad\quad \delta : C \times S \to S \qquad\quad \mathit{say} : S \to T$$
> $\rightharpoonup$ marks a *partial* function: a line that is not a command has no command term.

## 2. The state is a term

Where is Robo, and which way is he looking? Three values say it all, so the state is one term
([`lesson.pl`](lesson.pl)):

```prolog
start(robot(0, 0, north)).
```

```prolog
?- start(S).
S = robot(0, 0, north).
```

`North` and `East` count stones from the oak. A negative number means the other way: `-2` east is
2 west. Every command is a **transition** from an old state to a new one,
`step(Command, State0, State)`: `State0` goes in, `State` comes out, and nothing is changed in
place. In SQL terms, `step/3` is not `UPDATE robots SET north = north + 3`; it is
`SELECT north + 3, east, facing FROM …`, which computes a new row and leaves the old one alone. In
Java it is a `record`, in Python a `namedtuple` with `_replace`. Section 7 shows the other style,
where the state lives in the database, and what can go wrong there.

> **Formally.** With the compass $D = \lbrace \mathsf{north}, \mathsf{east}, \mathsf{south}, \mathsf{west} \rbrace$, the states are
> $$S = \mathbb{Z} \times \mathbb{Z} \times D \qquad\qquad s_0 = (0, 0, \mathsf{north})$$
> and Robo is a *state machine* with transition function $\delta : C \times S \to S$.

## 3. Turning: counting round the compass with `mod`

Number the compass clockwise, and a turn becomes a sum:

```prolog
direction(0, north).          quarter_turns(right,  1).
direction(1, east).           quarter_turns(round,  2).
direction(2, south).          quarter_turns(left,  -1).
direction(3, west).

rotate(Facing0, Quarters, Facing) :-
    direction(Index0, Facing0),
    Index is (Index0 + Quarters) mod 4,
    direction(Index, Facing).
```

There are three turn commands but only **one** way to turn: left, right and round are different
numbers of quarter turns fed to the same `rotate/3`.

```prolog
?- step(turn(left), robot(0, 0, north), S).
S = robot(0, 0, west).

?- X is (0 - 1) mod 4.
X = 3.

?- X is (0 - 1) rem 4.
X = -1.
```

North is 0 and a left turn is -1, so the sum is -1. `mod` brings it back into `0..3`. `rem` keeps
the sign of the left side, and `direction(-1, F)` would simply fail. Watch out: most languages'
`%` is `rem`, not `mod`. Python's `-1 % 4` is `3`, but Java, JS, Go, C and SQL give `-1` (Java has
`Math.floorMod`; elsewhere write `((x % 4) + 4) % 4`). The first query in
[`queries.sql`](queries.sql) shows SQL doing it.

> **Formally.** Let $i : D \to \lbrace 0, 1, 2, 3 \rbrace$ number the compass clockwise and $q$ be the quarter turns, with $q_{\mathsf{right}} = 1$, $q_{\mathsf{round}} = 2$, $q_{\mathsf{left}} = -1$. Then
> $$\mathit{rotate}(d, q) = i^{-1}\bigl((i(d) + q) \bmod 4\bigr) \qquad\qquad a \bmod n \in \lbrace 0, \dots, n - 1 \rbrace \text{ for } n > 0$$
> while $a \operatorname{rem} n$ takes the sign of $a$.

## 4. Moving: forward, back, goto and face

One small lookup table says where one step forward takes Robo, for each way he can face:

```prolog
heading(north,  1,  0).
heading(east,   0,  1).
heading(south, -1,  0).
heading(west,   0, -1).

step(forward(Steps), robot(North0, East0, Facing), robot(North, East, Facing)) :-
    heading(Facing, DeltaNorth, DeltaEast),
    North is North0 + Steps * DeltaNorth,
    East  is East0  + Steps * DeltaEast.
step(back(Steps), State0, State) :-
    run_programme([turn(round), forward(Steps), turn(round)], State0, State).
step(goto(North, East), robot(_, _, Facing), robot(North, East, Facing)).
step(face(Facing), robot(North, East, _), robot(North, East, Facing)).
```

Look at `back`. It has no arithmetic of its own: walking backwards is *turn round, walk forward,
turn round again*. Like a stored procedure that calls two others, a new command is built from old
ones, so walking is worked out in one place only. (`run_programme/3` comes next.)

```prolog
?- step(forward(3), robot(0, 0, north), S).
S = robot(3, 0, north).

?- step(back(2), robot(3, 0, west), S).
S = robot(3, 2, west).
```

`report` and `stop` do not move Robo at all: `step(report, State, State)`. What they *say* is the
printing layer's job (section 8).

> **Formally.** With $(\Delta_N(d), \Delta_E(d))$ from `heading/3`:
> $$\delta(\mathtt{forward}(n), (N, E, d)) = \bigl(N + n\,\Delta_N(d),\; E + n\,\Delta_E(d),\; d\bigr)$$
> $$\delta(\mathtt{back}(n), s) = \delta\bigl(\mathtt{turn(round)},\; \delta(\mathtt{forward}(n),\; \delta(\mathtt{turn(round)}, s))\bigr)$$

## 5. A whole programme: `foldl/4` is a running total

Teddy's card is a list of commands. Running it means: start, apply the first command, apply the
second to the result, and so on. That is exactly `foldl/4` (lesson 09), and `scanl/4` is its twin
that keeps every state on the way:

```prolog
run_programme(Commands, State0, State) :- foldl(step, Commands, State0, State).
states(Commands, State0, States)       :- scanl(step, Commands, State0, States).
```

```prolog
?- run_programme([forward(3), turn(left), forward(2), turn(round), forward(1)],
                 robot(0, 0, north), S).
S = robot(3, -1, east).

?- states([forward(3), turn(left), forward(2)], robot(0, 0, north), States).
States = [robot(0, 0, north), robot(3, 0, north), robot(3, 0, west), robot(3, -2, west)].
```

In Python, `foldl` is `functools.reduce(step, commands, start)` and `scanl` is
`itertools.accumulate`. In SQL, "every state on the way" is a **running total**. In
[`queries.sql`](queries.sql) a programme is a table of numbered rows; the facing is a running sum of
quarter turns kept in `0..3`, and the position is a running sum of moves:

```sql
WITH facings AS (
    SELECT step, command, amount,
           ((SUM(CASE WHEN command = 'turn' THEN amount ELSE 0 END)
                 OVER (ORDER BY step)) % 4 + 4) % 4 AS facing_idx
    FROM robot_commands
)
SELECT f.step, f.command, f.amount, d.name AS facing,
       SUM(CASE WHEN f.command = 'forward' THEN f.amount * d.d_north ELSE 0 END)
           OVER (ORDER BY f.step) AS north,
       SUM(CASE WHEN f.command = 'forward' THEN f.amount * d.d_east ELSE 0 END)
           OVER (ORDER BY f.step) AS east
FROM facings f
JOIN directions d ON d.idx = f.facing_idx
ORDER BY f.step;
```

```
step  command  amount  facing  north  east
----  -------  ------  ------  -----  ----
1     forward  3       north   3      0
2     turn     -1      west    3      0
3     forward  2       west    3      -2
4     turn     2       east    3      -2
5     forward  1       east    3      -1
```

The last row is `robot(3, -1, east)`, the same answer. SQL needed two running sums and a `CASE`;
Prolog needed one fold, because `step/3` already knows what each command does.

> **Formally.** A programme $c_1, \dots, c_k$ is run by repeated application, as a sum is built by repeated addition:
> $$s_j = \delta(c_j, s_{j-1}) \quad (1 \le j \le k) \qquad\qquad \mathit{run}([c_1, \dots, c_k], s_0) = s_k$$
> `foldl/4` gives $s_k$; `scanl/4` gives the whole list $[s_0, s_1, \dots, s_k]$, like prefix sums.

## 6. From text to a command: words, then grammar

First the line becomes words: lower case, split at spaces, empty pieces dropped, and each piece a
number if it is one (lesson 14):

```prolog
line_words(Line, Words) :-
    string_lower(Line, Lower),
    split_string(Lower, " \t", " \t", Pieces),
    exclude(==(""), Pieces, NonEmpty),
    maplist(piece_word, NonEmpty, Words).
```

```prolog
?- line_words("Forward  3 Steps", W).
W = [forward, 3, steps].
```

Then a grammar (lesson 20) reads the words. Each rule is one row of the command table:

```prolog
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

parse_command(Words, Command) :- once(phrase(command(Command), Words)).
```

```prolog
?- line_words("Goto 2 North 3 East", W), parse_command(W, C).
W = [goto, 2, north, 3, east],
C = goto(2, 3).

?- parse_command([turn, sideways], C).
false.
```

The `{ … }` checks matter. `turn sideways` has the right shape, but `sideways` is not a way to turn;
`forward lots` fails because `lots` is not a whole number. The grammar checks the **words and their
arguments**, so it is also Robo's allow-list: nothing outside the command table gets through.
`once/1` is there because `unit` may match `steps` or nothing, and one reading is enough.

> **Formally.** The grammar defines Robo's language $L$, the word lists it can derive, and `parse_command/2` succeeds exactly on $L$:
> $$\mathit{parse}(w) = c \iff \mathit{command}(c) \Rightarrow^{*} w \qquad\qquad w \notin L \;\Rightarrow\; \text{the call fails}$$

## 7. Two ways to dispatch: `=..` or a grammar

There is a shorter way, and many Prolog programs use it: let the first word *be* the name of a
predicate, and build the goal with `=..` (lesson 05).

```prolog
?- line_words("delete_file notes.txt", Words), Goal =.. Words.
Words = [delete_file, 'notes.txt'],
Goal = delete_file('notes.txt').
```

Stop! `call(Goal)` would now really delete a file, and the line `halt` would switch Prolog off. A
line of text is somebody else's words. **Never call a goal built from text without checking it.**
SQL people know this as **SQL injection**: dynamic SQL glued together with `CONCAT` and run with
`PREPARE … EXECUTE` does whatever the text says, so table names must be checked against a list of
allowed names. Python's `getattr(robot, word)(*args)` has the same danger.

The fix is an **allow-list**. In this style the state lives in the database, as `position/2` and
`facing/1` facts changed with `retract` and `assertz` (lesson 13), and every command is a predicate:
`forward(Steps, steps)`, `turn(Way)`. `initialise` puts Robo back at the oak.

```prolog
allowed(forward/2).
allowed(turn/1).

obey_words([Name | Arguments]) :-
    atom(Name),
    length(Arguments, Arity),
    allowed(Name/Arity),
    !,
    Goal =.. [Name | Arguments],
    call(Goal).
obey_words(Words) :-
    domain_error(robot_command, Words).
```

```prolog
?- initialise, obey_words([forward, 3, steps]), obey_words([turn, left]),
   position(N, E), facing(F).
N = 3,
E = 0,
F = west.

?- obey_words([delete_file, 'notes.txt']).
ERROR: Domain error: `robot_command' expected, found `[delete_file,'notes.txt']'
...
```

The allow-list checks the *name*, not the *arguments*. Watch what a bad argument does:

```prolog
?- initialise, obey_words([forward, lots, steps]).
ERROR: Arithmetic: `lots/0' is not a function
...

?- position(N, E).
false.
```

Robo is nowhere! `forward/2` had already retracted the old position when the arithmetic failed,
and nothing put it back. The pure style cannot have this bug: a failed `step/3` leaves `State0` as
it was.

| | `=..` and the database | grammar and a state term |
| --- | --- | --- |
| who checks the words | `allowed/1`, by hand | the grammar |
| who checks the arguments | nobody: the arithmetic crashes | `count//1` and the `{ … }` tests |
| where the state lives | `position/2`, `facing/1` | the `State` argument |
| testing | reset with `initialise` first | call `step/3` with any state |

> **Formally.** `=..` maps a word list to a goal, $\mathit{goal}([f, a_1, \dots, a_n]) = f(a_1, \dots, a_n)$. With the allowed set $A = \lbrace \mathtt{forward}/2, \mathtt{turn}/1 \rbrace$ it is safe to call only when $f/n \in A$, and that condition says nothing about $a_1, \dots, a_n$.

## 8. The interpreter loop, and words Robo does not know

`respond/4` is the pure core for one line. It decides the new state and the kind of answer
(`moved`, `here`, `puzzled`, `goodbye` or `nothing` for a blank line) but prints nothing. `say/2`
turns an answer into text on a stream `Out`, and is the only predicate that prints. The loop reads a
line from a stream `In`, responds, says, and goes round again with the **new** state:

```prolog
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

robot :- run_robot(user_input, user_output).
```

Why recursion, and not lesson 19's `repeat … fail` loop? Backtracking to `repeat` undoes every
binding, so a state held in a variable would be forgotten after each line; a `repeat` loop must keep
its state in the database, the section 7 style. Recursion simply passes `State` on, like a `while`
loop that updates a variable. And without the `end_of_file` test, a loop that reads past the end of
its input never stops.

Type `?- robot.` to talk to Robo at the keyboard. The same loop can read Benny's whole slate from
[`data/slate.txt`](data/slate.txt), which has a blank line, a silly line and a line after `stop`:

```console
$ swipl -g robot -t halt lessons/21-robot/lesson.pl < lessons/21-robot/data/slate.txt
** I am 0 steps north and 0 east, facing north
** whirr! now 3 north, 0 east, facing north
** whirr! now 3 north, 0 east, facing west
** I am 3 steps north and 0 east, facing west
** Robo does not understand: dance a jig
** whirr! now 3 north, 0 east, facing east
** whirr! now 3 north, -2 east, facing east
** whirr! now 2 north, 3 east, facing east
** whirr! now 2 north, 3 east, facing south
** I am 2 steps north and 3 east, facing south
** Goodbye, Benny!
```

The blank line got no answer, `dance a jig` got a polite one, and `forward 9 steps` after `stop` was
never read. Because `run_robot/2` takes its streams as arguments, a test can feed it a string and
catch what it says (lesson 18):

```prolog
?- open_string("turn right\n\nREPORT\n", In),
   with_output_to(string(Text), run_robot(In, current_output)).
In = <stream>(...),
Text = "** I am 0 steps north and 0 east, facing north\n** whirr! now 0 north, 0 east, facing east\n** I am 0 steps north and 0 east, facing east\n** I am 0 steps north and 0 east, facing east\n** Goodbye, Benny!\n".
```

> **Formally.** For input lines $t_1, t_2, \dots$ the loop computes
> $$s_j = \begin{cases} \delta(c, s_{j-1}) & \text{if } \mathit{parse}(t_j) = c \\ s_{j-1} & \text{if } t_j \text{ is blank or not in } L \end{cases}$$
> and stops at the first $j$ with $\mathit{parse}(t_j) = \mathtt{stop}$, or at the end of the input.

## 9. Robo learns degrees

Mr. Owl oils Robo and fits a finer gear. Now Robo can turn **any number of degrees**:
`turn 30 degrees clockwise`. He can walk at a slant, so his position becomes fractions of a step.
The new state is `at(North, East, Angle)`, with the angle measured the way mathematicians do:
anticlockwise from east, so east is 0, north is 90, west is 180 and south is 270.

```prolog
degrees_start(at(0, 0, 90)).

degrees_step(turn(Degrees, anticlockwise), at(North, East, Angle0), at(North, East, Angle)) :-
    Angle is (Angle0 + Degrees) mod 360.
degrees_step(turn(Degrees, clockwise), State0, State) :-
    Anticlockwise is -Degrees,
    degrees_step(turn(Anticlockwise, anticlockwise), State0, State).
degrees_step(forward(Steps), at(North0, East0, Angle), at(North, East, Angle)) :-
    Radians is Angle * pi / 180,
    North is North0 + Steps * sin(Radians),
    East  is East0  + Steps * cos(Radians).
```

The same ideas again: a clockwise turn is an anticlockwise turn backwards, and `mod 360` keeps the
angle in `0..359` as `mod 4` did. `sin` and `cos` expect **radians**: `sin(90)` is about 0.894,
while `sin(pi / 2)` is 1.0. The grammar grows a `degrees_command//1`, and the words pipeline is
unchanged:

```prolog
?- line_words("Turn 30 degrees CLOCKWISE", W), phrase(degrees_command(C), W).
W = [turn, 30, degrees, clockwise],
C = turn(30, clockwise).
```

Turn 60 degrees clockwise, walk 10 steps, turn round and walk back:

```prolog
?- degrees_start(S0), foldl(degrees_step, [turn(60, clockwise), forward(10),
                                           turn(180, clockwise), forward(10)], S0, S).
S0 = at(0, 0, 90),
S = at(-1.7763568394002505e-15, 1.7763568394002505e-15, 210).
```

Robo is home, but floating-point numbers are not exact, and "home" came out as tiny crumbs.
`degrees_run/2` rounds to 2 decimal places with `round(X * 100) / 100`, once, **at the end**:
rounding after every step would let the small errors pile up.

```prolog
?- degrees_run([turn(60, clockwise), forward(10)], S).
S = at(5, 8.66, 30).

?- degrees_run([turn(60, clockwise), forward(10), turn(180, clockwise), forward(10)], S).
S = at(0, 0, 210).
```

> **Formally.** With the angle $\theta$ in degrees, a turn of $a$ degrees anticlockwise and a walk of $n$ steps:
> $$\theta' = (\theta + a) \bmod 360 \qquad N' = N + n \sin\!\Bigl(\frac{\pi\theta}{180}\Bigr) \qquad E' = E + n \cos\!\Bigl(\frac{\pi\theta}{180}\Bigr) \qquad \mathit{round}_2(x) = \frac{\operatorname{round}(100x)}{100}$$

## 10. How the whole course fits together

| What this lesson does | Technique | Lesson |
| --- | --- | --- |
| words become a goal | `=..`, `call/1` | [05](../05-unification/README.md) |
| move and turn | `is/2`, `mod`, `sin`, `cos` | [07](../07-arithmetic/README.md) |
| a repeat inside a repeat (exercise) | mutual recursion | [08](../08-recursion/README.md) |
| run a programme, keep every state | `foldl/4`, `scanl/4` | [09](../09-lists/README.md) |
| one reading of a line, one reply per command | `once/1`, cut, if-then-else | [11](../11-control/README.md) |
| the database-style robot | `assertz`, `retract` | [13](../13-updates/README.md) |
| lower case, split, numbers from text | `string_lower`, `split_string`, `number_string` | [14](../14-text/README.md) |
| read lines, print answers, test with strings | streams, `open_string`, `with_output_to` | [18](../18-io/README.md) |
| keep going until `stop` | an interpreter loop | [19](../19-loops/README.md) |
| understand a command | grammar rules, `phrase/2` | [20](../20-grammars/README.md) |

---

## Common mistakes

- **Turning with `rem`, or with `%` in Java, JS, Go or SQL.** Left from north gives `-1`, which is
  not a direction. Use `mod`.
- **Calling a goal built from text.** `Goal =.. Words, call(Goal)` runs whatever the text names,
  `halt` and `delete_file` included. Check `Name/Arity` against an allow-list, or parse with a
  grammar.
- **Allow-listing names but not arguments.** `forward lots steps` passes `allowed(forward/2)` and
  then crashes inside the arithmetic.
- **`retract` first, compute second.** If the computation fails, the old fact is gone and nothing
  replaces it. Compute first, then swap the facts, or keep the state as a term.
- **Forgetting that text is not numbers, or not lower case.** `split_string/4` gives the string
  `"3"`, not the number `3`; `Forward` read from a line is the atom `'Forward'`, not `forward`.
- **A loop that ignores `end_of_file`.** It goes round for ever once the input runs out.
- **Degrees into `sin`.** Multiply by `pi / 180` first.

## Summary

| Idea | SQL | Prolog | Java/JS/Go/Python | Math |
| --- | --- | --- | --- | --- |
| the robot's state | one row | `robot(North, East, Facing)` | an immutable record | $s \in \mathbb{Z} \times \mathbb{Z} \times D$ |
| one command | `SELECT north + 3, …` (a new row) | `step(Command, State0, State)` | the command pattern | $\delta : C \times S \to S$ |
| turning | `((x % 4) + 4) % 4` | `(I + Q) mod 4` | `Math.floorMod` | $(i + q) \bmod 4$ |
| a whole programme | `SUM(…) OVER (ORDER BY step)` | `foldl/4`, `scanl/4` | `reduce`, `accumulate` | $s_j = \delta(c_j, s_{j-1})$ |
| text to command | parsing inside a procedure | `line_words/2` + `command//1` | a tokenizer and a parser | $\mathit{parse} : T \rightharpoonup C$ |
| dispatch by name | `PREPARE … EXECUTE` + allow-list | `Goal =.. Words` + `allowed/1` | `getattr` + allow-list | $f/n \in A$ |
| the loop | a `WHILE` loop in a procedure | `listen/3` passing `State` on | a REPL | stop at `stop` or end of input |
| degrees | `SIN(RADIANS(a))` | `sin(A * pi / 180)`, `mod 360` | `Math.sin(Math.toRadians(a))` | $\theta \bmod 360$ |

---

## Exercises

<a id="exercise-illustration"></a>

### Will Robo get his wheels wet?

Teddy's card says `forward 3 steps`, `turn left`, `forward 2 steps`. The little pond covers four
stones north-west of the oak, and Robo must never roll onto one. In exercise 21.5, follow Robo's
chalk trail stone by stone: does it touch the pond?

![Teddy holds up his card while Robo's chalk trail heads for the pond](images/robo-and-the-pond.svg)

The yellow captions number the three lines of Teddy's card along the trail. The white chalk is the
safe part; the red dashes are `3. forward 2 steps`, straight into the pond (`the pond: no entry!`,
the four stones of `pond/2`). The chalk `North,East` on each stone is what `trail/3` lists as
`square(North, East)`, and the paper at the top is the query Teddy wants to ask.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/21-robot/exercises.pl
```

`exercises.pl` loads [`lesson.pl`](lesson.pl): `step/3`, `run_programme/3`, `line_words/2`,
`command//1`, `parse_command/2` and `pond/2` are ready to use. Stuck? Compare with
[`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 21.1 | ★ | `distance_home/2`: how many steps along the stones back to the oak? |
| 21.2 | ★ | `slide/3`: Robo slides one stone left or right, like a crab, without turning. |
| 21.3 | ★★ | `run_card/2`: run Teddy's whole card of text lines from the start. |
| 21.4 | ★★ | `parse_line/2`: several commands on one line, joined by `then`. |
| 21.5 | ★★ | `trail/3` and `stays_dry/1`: every stone Robo stands on, and does he miss the pond? |
| 21.6 | ★★★ | `run_loops/3`: commands with `repeat(Times, Body)`, even a repeat inside a repeat. |

**Next:** [Lesson 22 — Capstone: a quiz shell](../22-quiz-shell/README.md)
