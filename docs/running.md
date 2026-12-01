# Running Prolog (and the SQL side)

Everything in this course runs on **SWI-Prolog**, the most widely used free Prolog. All commands
below are run from the **repository root**.

- [1. Install](#1-install)
- [2. The interactive prompt](#2-the-interactive-prompt)
- [3. Loading files](#3-loading-files)
- [4. Asking questions and reading answers](#4-asking-questions-and-reading-answers)
- [5. Running without the prompt](#5-running-without-the-prompt)
- [6. Working through a lesson](#6-working-through-a-lesson)
- [7. Debugging](#7-debugging)
- [8. Running the SQL side](#8-running-the-sql-side)
- [9. Trying Prolog in the browser](#9-trying-prolog-in-the-browser)
- [10. Troubleshooting](#10-troubleshooting)

---

## 1. Install

| System | Command |
| --- | --- |
| macOS | `brew install swi-prolog` |
| Ubuntu / Debian | `sudo add-apt-repository ppa:swi-prolog/stable && sudo apt install swi-prolog` |
| Windows | the installer from <https://www.swi-prolog.org/download/stable> |

Check it works:

```console
$ swipl --version
SWI-Prolog version 11.0.1 for arm64-darwin
```

The course was written and tested with 11.0.1. Any 9.x or later should behave the same.

## 2. The interactive prompt

`swipl` on its own starts the **toplevel**, Prolog's version of the `mysql>` prompt:

```console
$ swipl
?-
```

| You want to | Type | MySQL equivalent |
| --- | --- | --- |
| ask a question | `?- animal(N, rabbit, _, _).` *(end with a full stop!)* | `SELECT … ;` |
| leave | `halt.` or Ctrl-D | `exit` |
| stop a runaway query | Ctrl-C, then `a` (abort) | Ctrl-C |
| see a predicate's code | `?- listing(animal/4).` | `SHOW CREATE VIEW` / `SELECT *` |
| read the manual | `?- help(append/3).` | `HELP 'SELECT'` |
| search the manual | `?- apropos(sort).` | |

The full stop matters. Without it Prolog thinks the query continues on the next line and shows `|`
while it waits. Type `.` and Enter to finish.

## 3. Loading files

A `.pl` file is loaded (**consulted**) into the knowledge base. There are three equivalent ways:

```console
$ swipl village/village.pl                  # load at start-up
```

```prolog
?- [village/village].                       % load from the prompt (.pl is optional)
?- consult('village/village.pl').           % the same, long form
```

You can load several files at once: `swipl village/village.pl lessons/04-rules/lesson.pl`. In
practice each lesson's files load what they need themselves, so one file is enough.

**After editing a file, type `make.`** It reloads every file that changed since it was loaded. This is
the edit, `make.`, query loop you will use all the time.

> Loading a second file that defines the *same* predicate **replaces** it. SWI-Prolog warns:
> `Redefined static procedure animal/4`. That is why you should never load a lesson's
> `exercises.pl` and `solutions.pl` together.

## 4. Asking questions and reading answers

```prolog
?- animal(Name, rabbit, _, _).
Name = rosie ;
Name = tom ;
Name = lily .
```

When Prolog shows an answer and waits, you choose what happens next:

| Key | Action |
| --- | --- |
| `;` (or `n`, `r`, space, Tab) | show the **next** answer (Prolog backtracks, see lesson 06) |
| `.` (or `c`, `a`, Enter) | **stop** here |
| `w` | show the answer in full, without `…` |
| `p` | print it again with the default depth limit |
| `h` | list all the keys |

`true.` means "yes" (no variables to show). `false.` means "no (more) answers". When Prolog *knows*
there are no more answers it ends with `.` itself and does not wait.

Long lists are shortened at the prompt:

```prolog
?- numlist(1, 14, X).
X = [1, 2, 3, 4, 5, 6, 7, 8, 9|…].
```

Press `w` before the answer finishes to see it whole.

## 5. Running without the prompt

### One-off goals: `-g` and `-t`

```console
$ swipl -q -g "forall(animal(N, rabbit, _, _), writeln(N))" -t halt village/village.pl
rosie
tom
lily
benny
bella
coco
```

| Option | Meaning |
| --- | --- |
| `-q` | quiet: no welcome banner |
| `-g Goal` | run `Goal` after loading |
| `-t halt` | then exit, instead of opening the prompt |

> **Options must come before the file name.** Anything after the first file is passed to *your
> program* as arguments, so `swipl village/village.pl -g main -t halt` silently ignores `-g` and `-t`
> and opens the interactive prompt. In a script or pipe that looks like a hang. If that happens,
> press Ctrl-D.

### Scripts

A file can run like a program. [`village/census.pl`](../village/census.pl) does this:

```prolog
#!/usr/bin/env swipl
:- initialization(main, main).    % run main/0 after loading, then exit
:- ensure_loaded(village).

main :- …
```

```console
$ swipl village/census.pl          # or, since it is executable: ./village/census.pl
house           residents
red_house       3
blue_house      3
green_house     2
yellow_house    0
```

## 6. Working through a lesson

Each folder under [`lessons/`](../lessons) has the same files:

| File | What it is | What you do with it |
| --- | --- | --- |
| `README.md` | the lesson | read it, and try every query |
| `lesson.pl` | the rules the lesson builds *(if any)* | `swipl lessons/NN-…/lesson.pl`, then query |
| `queries.sql` | the same ideas in SQL *(if any)* | run it in MySQL or SQLite (section 8) |
| `exercises.pl` | exercises with `TODO` stubs | edit it |
| `tests.pl` | the checks | run them |
| `solutions.pl` | reference answers | compare, *after* trying |

The exercise loop:

```console
$ swipl -g run_tests -t halt lessons/01-facts/exercises.pl
```

Each exercise has tests named after it, for example `ex1_3_coco_has_four_friends`. A failing test
looks like this:

```
% [3/7] lesson01_exercise..co_has_four_friends .... **FAILED (0.000 sec)
ERROR: [Thread main] …/lessons/01-facts/tests.pl:45:
ERROR: [Thread main]     test lesson01_exercises:ex1_3_coco_has_four_friends:
ERROR: [Thread main] wrong "set" answer:
ERROR: [Thread main]     Expected: ['Mr. Owl',bella,benny,teddy]
ERROR: [Thread main]        Found: []
```

`Expected` is what the test wants; `Found` is what your code produced.

The `lessonNN_examples` tests check the examples in the README. They pass from the start.
The `lessonNN_exercises` tests pass once your answers are right. To run only one group:

```console
$ swipl -g "run_tests(lesson01_exercises)" -t halt lessons/01-facts/exercises.pl
```

To play with your answers interactively, load the exercise file without `-g`:

```console
$ swipl lessons/01-facts/exercises.pl
?- toy(bella, T).
```

From the repository root, `make test` checks every lesson's reference solutions and
`make check L=01-facts` checks your own exercises for one lesson.

## 7. Debugging

| Command | What it does |
| --- | --- |
| `?- trace, Goal.` | step through `Goal` port by port (Enter = next step, `s` = skip, `a` = abort) |
| `?- notrace, nodebug.` | turn tracing off again |
| `?- spy(ancestor/2).` | stop the tracer whenever `ancestor/2` is called |
| `?- gtrace, Goal.` | the graphical tracer, if your build includes the GUI |

The official demo [`official/trace.pl`](../official/trace.pl) is written to be traced. Its comment
block has three guided exercises. Lesson 06 explains what the tracer is showing you.

### In VS Code (New-VSC-Prolog)

The repository ships a working setup in [`.vscode/`](../.vscode):

| File | Why it is there |
| --- | --- |
| `launch.json` | asks for the goal to debug, uses the absolute `swipl` path, preloads the fix below |
| `settings.json` | opens `.pl` files as Prolog. VS Code's built-in Perl support also claims `.pl`, and a file opened as Perl gets neither the extension nor breakpoints |
| `swi11_debugger_fix.pl` | makes the extension's debugger pause under SWI-Prolog 11 (without it, a debug run never stops; details in the file) |
| `extensions.json` | recommends New-VSC-Prolog and flags the older `rebornix.prolog`, whose grammar competes with it |

To debug:

1. Open the `.pl` file that defines the predicate, for example `lessons/08-recursion/lesson.pl`. Check that
   the status bar says **Prolog**, not Perl.
2. Click in the gutter to set breakpoints (optional).
3. Press **F5** and type the goal, for example `ancestor(rosie, coco)`.

The goal must be **one call to a predicate defined in a loaded file**, without the final full stop.
Conjunctions such as `a, b`, or calls to built-ins, do not work as the starting goal. Wrap them in a
small rule and debug that rule. Only the first answer is traced.

| VS Code button | Tracer command | Moves to |
| --- | --- | --- |
| Step Into (F11) | creep | the next port, entering calls |
| Step Over (F10) | skip | the end of the current call |
| Step Out (⇧F11) | up | the end of the calling goal |
| Continue (F5) | leap | the next breakpoint |

What you will see:

- **Breakpoints belong to a clause.** SWI-Prolog stops when the clause containing the marked line is
  entered, at its first call. Continue then stops every time that clause is entered again.
- **Exit ports are hidden** to keep stepping short. The Variables pane shows the bindings.
- `No clause matches parent(benny,_), so this call will fail`, followed by
  `Start debugging from the file where … locates`: the call is about to fail. That is normal
  backtracking, not a setup problem.

| Problem | Cause | Fix |
| --- | --- | --- |
| `Start debugging from the file where 'start' locates` | the goal `start` does not exist (the extension's default) | type a real goal when F5 asks |
| the debugger runs to the end without stopping | the fix file is not preloaded | keep `runtimeArgs` from `launch.json` |
| clicking the gutter sets no breakpoint | the file is open as Perl | `settings.json` above, or click the language name in the status bar and choose Prolog |
| `spawn … swipl ENOENT` | wrong `runtimeExecutable` | run `which swipl` and use that path |

## 8. Running the SQL side

Every Prolog idea in the course has a SQL twin, so you can compare answers. The village database is
[`village/village.sql`](../village/village.sql), and each lesson's SQL is in its `queries.sql`.
The SQL is portable: it runs on **MySQL 8+** and on **SQLite 3.44+**.

### MySQL

```console
$ mysql -u root -p -e "CREATE DATABASE acorn_village"
$ mysql -u root -p -t acorn_village < village/village.sql
$ mysql -u root -p -t acorn_village < lessons/03-joins/queries.sql
```

`-t` prints the boxed tables you see at the interactive prompt. Or work interactively:

```console
$ mysql -u root -p acorn_village
mysql> source village/village.sql
mysql> SELECT name FROM animals WHERE kind = 'rabbit';
```

### SQLite (no server, no password)

```console
$ sqlite3 village.db ".read village/village.sql"
$ sqlite3 -header -column village.db ".read lessons/03-joins/queries.sql"
```

`village.sql` drops and recreates its tables, so you can reload it at any time to start fresh.

> **Row order.** Prolog answers arrive in the order the facts are written. SQL rows arrive in any
> order the engine likes unless you write `ORDER BY`. The *sets* of answers are the same, but the
> order may differ.

## 9. Trying Prolog in the browser

<https://swish.swi-prolog.org> runs SWI-Prolog in a web page. Paste the contents of
`village/village.pl` into the left pane and type queries (without the `?-`) in the bottom right.
It is handy on a machine without Prolog installed. File loading, `make.` and the exercise tests
are easier locally.

## 10. Troubleshooting

| Symptom | Cause | Fix |
| --- | --- | --- |
| The prompt shows `\|` and waits | the query has no full stop | type `.` and Enter |
| `swipl` "hangs" in a script | options after the file name, so it opened the prompt | put `-g … -t halt` **before** the file |
| `Unknown procedure: foo/2` | not loaded, a typo, or the wrong number of arguments | check the name *and* the arity; the message lists near matches |
| `Unknown procedure: (:-)/2` … `Rules must be loaded from a file` | you typed a rule at `?-`, which only takes questions | put the rule in a `.pl` file, then `make.` (lesson 04) |
| `Singleton variables: [X]` | a variable used once: usually a typo or a capitalised name | fix it, or write `_X` if intended |
| `Clauses of foo/2 are not together` | facts of one predicate are scattered in the file | keep them in one block |
| `Redefined static procedure foo/2` | two loaded files define the same predicate | load only one of them |
| `No permission to modify static procedure` | `assertz`/`retract` on a predicate not declared `:- dynamic` | declare it dynamic (lesson 13) |
| `Arguments are not sufficiently instantiated` | arithmetic or a built-in got an unbound variable | bind it first (lessons 07, 10) |
| a query never answers | infinite recursion | Ctrl-C then `a`; see lessons 06 and 08 |
