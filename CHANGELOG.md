# Changelog

What each update to the course added, newest first.

---

## 2026-12-07 · Part V: talking to the world

This update compares the course with Max Bramer's textbook *Logic Programming with Prolog*
(2nd ed., Springer 2013) and fills every gap it found. The course grows from **16 to 22 lessons**.
The ideas come from the book; every story, example, exercise and picture is new, set in Acorn
Village like the rest of the course.

### At a glance

| | Before | After |
| --- | --- | --- |
| Lessons | 16, in four parts | 22, in five parts |
| New lessons | | 17 to 22: Part V · Talking to the world |
| Extended lessons | | 04, 08 and 11 |
| New illustrations | | 12: a story picture and an exercise picture for each new lesson |

### New lessons

Each new lesson has the usual parts: `README.md`, `lesson.pl`, `exercises.pl`, `solutions.pl` and
`tests.pl`. Most also have a `queries.sql` SQL twin, and two have small data files.

#### [Lesson 17 — Operators: your own syntax](lessons/17-operators/README.md)

*Coco learns that `rosie likes carrot` is the same fact as `likes(rosie, carrot)`, in a nicer coat.*

- Operators are just terms: `write_canonical/1` shows the tree inside `1 + 2 * 3`.
- The third kind of atom: atoms made of symbols, such as `+`, `>=`, `-->` and `=..`.
- `:-`, `,` and `;` are operators too.
- Precedence (1 to 1200; lower holds tighter), `current_op/3`, and a table of the built-in operators.
- The seven operator types `xfx xfy yfx fx fy xf yf`, and what `x` and `y` mean.
  - `a - b - c` means `(a - b) - c`.
  - `1 < 2 < 3` is a syntax error in Prolog, but works in MySQL.
  - `\+ \+ G` works because `\+` is of type `fy`.
- Your own operators with `op/3`.
  - Write facts and rules in operator form: `:- op(700, xfx, likes).` lets you ask
    `?- coco likes Food.` against the village's own facts.
  - Operators do not compute: `- 1` is not `-1`.
- Your own calculator: an evaluator for expression trees.
  - A postfix `!` for factorial and a `++` that joins words.
  - The *evaluate both sides first* bug, the catch-all clause, and redefining `+`.
- Set operators `and` / `or` / `minus` (the duplicate bug first, then the fix), and the built-ins
  `intersection/3`, `union/3`, `subtract/3` and `list_to_set/2`, which match SQL `INTERSECT`,
  `UNION` and `EXCEPT`.
- **SQL twin:** operator precedence in SQLite, plus `INTERSECT` / `UNION` / `EXCEPT` over the
  `likes` table.
- **Exercises:** 17.1 `owns` · 17.2 `parts/4` · 17.3 a prefix and a postfix operator ·
  17.4 `either_but_not_both/3` · 17.5 `age_value/2` · 17.6 `bracketed/2`.
- **Pictures:** Mr. Owl's chalkboard of "two coats"; the picnic blankets of Coco's and Teddy's snacks
  (a Venn diagram).

#### [Lesson 18 — Input and output: keyboard, screen and files](lessons/18-io/README.md)

*Mr. Owl's post office: a sack of letters read one by one until `end_of_file`.*

- Writing terms: `write`, `print`, `writeq`, `write_canonical`, `write_term/2`, `nl`, `tab`.
  This is like Python's `str()` and `repr()`.
- Reading terms with `read/1`.
  - It needs a full stop, shows the `|:` prompt, and returns `end_of_file` at the end.
  - It reads data and never runs it.
  - `read_term/2` can also return the variable names.
- Characters: `char_code/2`, and `get_char`, `put_char` and `peek_char`, the modern names for the
  old `get0`, `get` and `put`.
  - Skipping spaces.
  - Loops that read until a stop character.
  - Counting vowels.
- Streams.
  - The current input and current output.
  - The old style: `see`, `seen`, `seeing`, `tell`, `told`, `telling` and `append/1`, saving and
    restoring the current stream.
  - The ISO style: `open/3,4`, `close/1`, and a stream argument on every predicate.
  - `setup_call_cleanup/3`, like `try/finally` or Python's `with`.
- Loading a file of facts with `assertz` (like `LOAD DATA INFILE`), and saving it back so it loads
  again (like `SELECT … INTO OUTFILE` or `mysqldump`).
- Lines of text: a `read_line` built from characters, then `read_line_to_string/2`, `split_string/4`
  and `term_string/2`.
- Testing input and output without a keyboard: `open_string/2`, `with_output_to/2` and
  `tmp_file_stream/3`. This is why predicates take `In` and `Out` streams.
- **Data:** `data/letters.txt`, `data/news.txt`, `data/parcels.txt`.
- **Exercises:** 18.1 `postcard/3` · 18.2 `count_char/3` · 18.3 `read_until_end/2` ·
  18.4 `load_parcels/1` · 18.5 `log_delivery/2` · 18.6 `copy_letters_for_house/3`.
- **Pictures:** the post office; sorting letters into the houses' pigeonholes.

#### [Lesson 19 — Loops: repeat, fail and menus](lessons/19-loops/README.md)

*Bella's lemonade stand: ask until the answer is yes or no, serve from a menu, thank everyone at
closing time.*

- Prolog has no loop statement. The three ways to loop are recursion, failure-driven loops and
  `repeat`.
- Counting loops by recursion.
  - Printing before or after the recursive call changes the order.
  - The `loop(N-1)` trap.
  - The shortcut `between/3` + `forall/2`.
- Failure-driven loops, like a cursor loop.
  - Why they need a second, catch-all clause.
  - How to stop early.
  - How they relate to `forall/2`.
  - Why they cannot keep a running total.
- `repeat`, like `REPEAT … UNTIL`.
  - It only succeeds again on backtracking.
  - Goals to its left never run again.
  - The loop must end with a cut.
  - Input and output are not undone on backtracking.
- Asking until the answer is valid, with recursion and with `repeat` + cut. Includes the bug from a
  helper with no guards.
- Menus.
- Reading a stream until `end_of_file`.
- Choosing the right loop, and how much memory each one uses.
- **SQL twin:** counting loops with `WITH RECURSIVE`. The MySQL `REPEAT … UNTIL` and cursor loops are
  shown as text.
- **Data:** `data/orders.txt`.
- **Exercises:** 19.1 `print_bears/0` · 19.2 `print_squares/2` · 19.3 `ask_cup_size/3` ·
  19.4 `odd_or_even/2` · 19.5 `sell_from_menu/3` · 19.6 `sum_numbers/2`.
- **Pictures:** the lemonade stand; Teddy's number cards on a washing line, with a stop card.

#### [Lesson 20 — Grammar rules: reading sentences (DCG)](lessons/20-grammars/README.md)

*Coco learns to read and write sentences at Mr. Owl's school, then builds a question machine.*

- Grammar rules with `-->`, terminals and non-terminals, `phrase/2`.
- A grammar checks form, not meaning: silly sentences can still be correct.
- Running a grammar backwards: filling in a blank, or making up every sentence.
- How it works: `listing/1` shows the translation into ordinary clauses with two extra arguments,
  the words before and the words after. Also `phrase/3`.
- Arguments: singular and plural agreement, and building a parse tree.
- `{ }`: ordinary Prolog inside a grammar rule.
  - Words can come from the village knowledge base.
  - Why `assertz` inside `{}` is a trap.
- Recursion: any number of adjectives, *"rosie and lily and coco"*, and why left recursion loops.
- From text to words: splitting on spaces and punctuation, lower case, and checking a homework file
  line by line.
- The question machine.
  - *"does coco like apples ?"*, *"who likes honey ?"* and *"how old is rosie ?"* become goals and
    are answered from the village.
  - Each question is shown next to its SQL twin.
- **Data:** `data/cocos-homework.txt`.
- **Exercises:** 20.1 `adverb_sentence//0` · 20.2 `sentences_only/2` · 20.3 `amount//2` ·
  20.4 `np_tree//1` · 20.5 `homework_score/3` · 20.6 `answer_plus/2`.
- **Pictures:** Mr. Owl's rule book with coloured word cards; the question machine, in five numbered
  steps.

#### [Lesson 21 — Capstone: a robot that obeys commands](lessons/21-robot/README.md)

*Benny's wind-up robot, `robo`, walks the village green and obeys chalked commands.*

- Designing a small command language.
  - A table of commands and what each one does: `forward`, `back`, `turn left/right/round`, `goto`,
    `face`, `report`, `stop`.
  - Some commands are built from others: `back` means turn round, then go forward.
  - Upper and lower case are both accepted; blank lines are skipped.
- The robot's state is a term `robot(North, East, Facing)`.
  - A pure `step(Command, State0, State)` relation does each move.
  - Turning uses `mod`, compared with `rem` and with `%` in other languages.
- Running a whole programme with `foldl/4` and `scanl/4`, like a running total `SUM(…) OVER (ORDER BY
  step)`.
- From a chalked line to a command: split it into words, then parse them with a grammar (lesson 20).
- Two ways to dispatch a command.
  - `=..` + `call/1`, guarded by an allow-list, like dynamic SQL and SQL injection.
  - A grammar.
  - The book's version keeps the state in the database with `retract`/`assertz`, and shows how
    doing the retract first can lose the position.
- The interpreter loop `run_robot(In, Out)`.
  - It reads, parses, checks, runs and reports, until `stop`.
  - Unknown words get a friendly answer instead of a crash.
  - It is tested with string streams.
- Robo learns degrees: angles kept in `mod 360`, `sin`/`cos` after converting to radians, and
  rounding only when reporting.
- How the whole course fits together.
- **SQL twin:** Robo's moves as a table, and his position as a running `SUM(…) OVER (ORDER BY step)`.
- **Data:** `data/slate.txt`.
- **Exercises:** 21.1 `distance_home/2` · 21.2 `slide/3` · 21.3 `run_card/2` · 21.4 `parse_line/2`
  · 21.5 `trail/3` and `stays_dry/1` · 21.6 `run_loops/3`, with nested `repeat` commands.
- **Pictures:** Robo on the village green, with Benny's slate; Robo's chalk trail heading into the
  pond.

#### [Lesson 22 — Capstone: a quiz shell](lessons/22-quiz-shell/README.md)

*Mr. Owl's quiz machine at the village fair plays any quiz you give it, with no code changes.*

- What a shell is: one engine and many content files, in two phases.
  - Setup: read the data file and assert facts.
  - Play: a dialogue built from those facts.
- Designing the facts first: `quiz_title/1`, `question/3` and `feedback/3`.
- Reading a flat file of terms with end markers, using `read/2` with `repeat` and recursion.
  - The question's best score is found while reading (a running maximum).
  - Old facts are cleared before loading (like `TRUNCATE` + `LOAD DATA`).
- Checking the cards before play, like SQL `CHECK` constraints: every question has two answers or
  more, and the score ranges cover every possible score with no gaps.
- Asking one question.
  - The answer is read as a whole line.
  - The question is asked again until the answer is one of those listed.
  - The answers are listed as *"A, B and C"*.
- Keeping the score two ways: a `myscore/2` fact changed with `retract/assertz`, or a running total
  passed along as an argument. The lesson explains why the second is preferred.
- Feedback chosen by score range, like `JOIN … ON score BETWEEN low AND high`.
- A second quiz file runs with no code changes.
- Testing a whole conversation with string streams.
- **SQL twin:** quiz tables; the best points per question; a player's total and feedback.
- **Data:** `quizzes/village.txt`, `quizzes/snacks.txt`, `quizzes/draft.txt` (a draft with errors),
  `quizzes/village-cards.txt`.
- **Exercises:** 22.1 `best_answer/2` · 22.2 `answers_text/2` · 22.3 `load_cards/1` ·
  22.4 `play_numbered/3` · 22.5 `save_quiz/1` · 22.6 `guess/3`, *guess the villager*: a tiny
  expert system.
- **Pictures:** the quiz stand at the fair; the *guess the villager* game.

### Extended lessons

| Lesson | New section | What it teaches | New exercise |
| --- | --- | --- | --- |
| [04 Rules](lessons/04-rules/README.md) | §10 Two ways to read a rule | the declarative reading (*what is true*) and the procedural one (*what Prolog does*), like a query and its query plan; swapping two goals keeps the answers but changes their order | — |
| 04 Rules | Common mistakes | built-ins such as `write/1` cannot be redefined; when two files define the same predicate, loading the second one replaces the first | — |
| [08 Recursion](lessons/08-recursion/README.md) | §9 Two rules that call each other | mutual (indirect) recursion: `is_even/1` ↔ `is_odd/1` on the stepping stones; odd and even generations of the family tree | 8.7 `turn_of/2`: three friends take turns |
| [11 Control](lessons/11-control/README.md) | §5 Cut-fail: the exception to the rule | why a failing clause does not mean *no*; `!, fail` for exceptions (everyone may ride the boat, except Bruno); why cut-fail breaks when the argument is unknown; a table of exceptions with `\+` instead; `\+` is itself built from cut-fail; `not/1` | 11.7 `oak_climber/1` |

### Across the course

- [README.md](README.md): the course map gains Part V, and the opening table gains rows for
  set operations, files and loops. DCGs leave the *Beyond this course* list.
- `mkdocs.yml`: Part V is added to the website's sidebar.
- [docs/cheatsheet.md](docs/cheatsheet.md): new rows and sections for operators, input and output,
  loops and grammars, plus cut-fail, mutual recursion and the two readings of a rule.
- Every lesson header now says *lesson N of 22*. Lesson 16 now leads on to lesson 17; lesson 22 ends
  the course.

### Illustrations

The twelve new pictures are vector drawings (SVG), in the same Acorn Village look as the earlier
pictures. Everything in them is labelled.

- Every animal has a name tag showing its exact atom: `rosie`, `teddy`, ….
- Characters who are not in the knowledge base (Mr. Owl, `robo`) have grey italic tags.
- Every important object, arrow and step has a short yellow caption.

### Where each chapter of the book is covered

| Book chapter | Topic | In this course |
| --- | --- | --- |
| 1 | Getting started: terms, atoms, loading programs | 01, 04; symbol atoms in **17** |
| 2 | Clauses and predicates | 04 (**two readings**, **redefining built-ins**), 05, 08 (**mutual recursion**) |
| 3 | Satisfying goals: unification, backtracking, closed world | 05, 06, 10 |
| 4 | Operators and arithmetic | 07, **17** |
| 5 | Input and output | **18** |
| 6 | Loops | 08, **19** |
| 7 | Preventing backtracking: cut | 11 (**cut-fail**), **19** (`repeat` + cut) |
| 8 | Changing the database | 13, **18** (loading and saving facts), **22** |
| 9 | Lists | 09, 12 |
| 10 | String processing | 14, **18** (reading lines), **20** (splitting text into words) |
| 11 | More advanced features: own operators and evaluators, sets, `=..`, `call/1` | 05, **17**, **21** |
| 12 | Grammar rules (DCG) | **20** |
| 13 | Prolog in action: a command language, an expert-system shell | **21**, **22** |

Bold marks material added in this update.
