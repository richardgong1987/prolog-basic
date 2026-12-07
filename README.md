# Prolog for SQL people

A step-by-step Prolog course for programmers who already know **SQL** (and Java, JS, Go or Python).
Prolog and SQL are both **declarative**: you describe *what* you want, not *how* to loop for it.
So most Prolog ideas have a SQL twin you already understand:

| You know (MySQL) | Prolog |
| --- | --- |
| a table with rows | a predicate with facts |
| `SELECT … WHERE` | a query |
| `JOIN` | a shared variable |
| `CREATE VIEW` | a rule |
| `WITH RECURSIVE` | a recursive rule |
| `NOT EXISTS` | `\+` |
| `GROUP BY`, `COUNT` | `aggregate_all/3`, `bagof/3` |
| `UNION`, `INTERSECT`, `EXCEPT` | `union/3`, `intersection/3`, `subtract/3` |
| `LOAD DATA INFILE`, `INTO OUTFILE` | `read/2` + `assertz/1`, `open/3` + `portray_clause/2` |
| `REPEAT … UNTIL` | `repeat`, a cut, a failure-driven loop |

Where SQL has no twin (unification, backtracking, lists, cut), the lessons use Java / JS / Go /
Python instead. Every concept ends with a short **math** statement, the most compact way to
remember it. The full mapping is on one page: **[docs/cheatsheet.md](docs/cheatsheet.md)**.

All examples use one small, story-like dataset: **Acorn Village**, where a family of rabbits and a
family of bears live in four houses and like various snacks.

Read it as a website, with a sidebar, search and rendered formulas:
**<https://richardgong1987.github.io/prolog-basic/>**

What's new: **[the changelog](https://github.com/richardgong1987/prolog-basic/blob/main/CHANGELOG.md)**
lists what each update added. The latest added Part V, lessons 17–22.

---

## Quick start

```console
$ brew install swi-prolog                       # or see docs/running.md for Linux / Windows
$ swipl village/village.pl                      # load the village
?- animal(Name, rabbit, Age, House).            # ask: which rabbits are there?
Name = rosie,
Age = 70,
House = blue_house ;                            # press ; for the next answer
Name = tom,
Age = 40,
House = red_house .                             # press Enter to stop
?- halt.
```

Then open **[Lesson 01](lessons/01-facts/README.md)**. How to run everything (the prompt, scripts,
tests, debugging, the MySQL/SQLite side) is in **[docs/running.md](docs/running.md)**.

## How each lesson works

1. **Read** the lesson's `README.md` and type its queries into `swipl`.
2. **Compare** with the SQL twin in `queries.sql`, if the lesson has one.
3. **Practise**: fill in the `TODO`s in `exercises.pl`. Exercises are graded ★ (apply the lesson),
   ★★ (combine ideas) and ★★★ (stretch, using earlier lessons too).
4. **Check** your answers: `swipl -g run_tests -t halt lessons/NN-…/exercises.pl`
5. **Compare** with `solutions.pl`, after a real attempt.

## Course map

The course goes from easy to deep, then on to practice.

### Part I · The relational core: Prolog as a database

| # | Lesson | You already know |
| --- | --- | --- |
| 01 | [Facts: the knowledge base](lessons/01-facts/README.md) | `CREATE TABLE`, `INSERT` |
| 02 | [Asking questions](lessons/02-queries/README.md) | `SELECT … WHERE` |
| 03 | [Joins: combining facts](lessons/03-joins/README.md) | `JOIN`, `OR` |
| 04 | [Rules: saved queries](lessons/04-rules/README.md) | `CREATE VIEW`, `UNION ALL` |

### Part II · How Prolog thinks: the parts SQL hides

| # | Lesson | You already know |
| --- | --- | --- |
| 05 | [Terms and unification](lessons/05-unification/README.md) | structs, destructuring, pattern matching |
| 06 | [How Prolog searches: backtracking](lessons/06-search/README.md) | nested loops, generators, `EXPLAIN` |
| 07 | [Arithmetic](lessons/07-arithmetic/README.md) | expressions in `SELECT` |
| 08 | [Recursion](lessons/08-recursion/README.md) | `WITH RECURSIVE`, memoization |
| 09 | [Lists](lessons/09-lists/README.md) | arrays, `map` / `reduce`, `GROUP_CONCAT` |

### Part III · Working with knowledge

| # | Lesson | You already know |
| --- | --- | --- |
| 10 | [Negation and the closed world](lessons/10-negation/README.md) | `NOT EXISTS`, `NULL` |
| 11 | [Control: cut, if-then-else, errors](lessons/11-control/README.md) | `CASE WHEN`, `LIMIT 1`, `try`/`catch` |
| 12 | [Collecting answers](lessons/12-aggregation/README.md) | `GROUP BY`, `COUNT`, `ORDER BY` |
| 13 | [Changing the database](lessons/13-updates/README.md) | `INSERT`/`UPDATE`/`DELETE`, transactions |
| 14 | [Text: atoms, strings and output](lessons/14-text/README.md) | `CONCAT`, `LIKE`, `printf` |

### Part IV · Reinforcement: put it all together

| # | Lesson | You already know |
| --- | --- | --- |
| 15 | [Capstone: a logic puzzle](lessons/15-puzzle/README.md) | `CROSS JOIN` + `WHERE` |
| 16 | [Capstone: finding routes](lessons/16-routes/README.md) | recursive CTE with a path |

### Part V · Talking to the world: programs that read, write and talk back

| # | Lesson | You already know |
| --- | --- | --- |
| 17 | [Operators: your own syntax](lessons/17-operators/README.md) | operator precedence, `UNION`/`INTERSECT`/`EXCEPT` |
| 18 | [Input and output: keyboard, screen and files](lessons/18-io/README.md) | `LOAD DATA INFILE`, `INTO OUTFILE`, cursors |
| 19 | [Loops: repeat, fail and menus](lessons/19-loops/README.md) | `REPEAT … UNTIL`, cursor loops |
| 20 | [Grammar rules: reading sentences (DCG)](lessons/20-grammars/README.md) | the SQL parser, regex, EBNF |
| 21 | [Capstone: a robot that obeys commands](lessons/21-robot/README.md) | dynamic SQL with an allow-list, `SUM() OVER` |
| 22 | [Capstone: a quiz shell](lessons/22-quiz-shell/README.md) | content in tables, `JOIN … BETWEEN` |

## What is in this repository

```
README.md                 this page: the course map
docs/
  running.md              install, the prompt, loading, scripts, tests, debugging, SQL side
  cheatsheet.md           SQL ↔ Prolog ↔ code ↔ math, on one page
village/
  village.pl              Acorn Village: the knowledge base every lesson uses
  village.sql             the same village as a MySQL / SQLite database
  census.pl               a tiny Prolog script (run it: swipl village/census.pl)
lessons/NN-topic/
  README.md               the lesson
  lesson.pl               the rules the lesson builds (when it builds any)
  queries.sql             the SQL twin (when there is one)
  exercises.pl            exercises with TODO stubs: your work goes here
  tests.pl                checks for the README examples and the exercises
  solutions.pl            reference answers
  images/                 the story and exercise illustrations
  data/, quizzes/         small text files the lesson reads (lessons 18 and 22)
official/
  likes.pl, trace.pl      demos shipped with SWI-Prolog (public domain), used in lessons 01 and 06
mkdocs.yml, book/         the website: these same pages with a sidebar and search (make book)
Makefile                  make test · make check L=01-facts · make sql · make book
CHANGELOG.md              what each update to the course added
```

## Checking the whole course

```console
$ make test     # every lesson's solutions pass its tests
$ make sql      # every queries.sql runs on a fresh SQLite village
```

## Beyond this course

The 22 lessons cover the core language thoroughly. These topics build on it and were left out on
purpose:

| Topic | What it is | You already know |
| --- | --- | --- |
| Modules | `:- module(name, [exports])`, private predicates | Java/Go packages, MySQL schemas |
| CLP(FD) | constraints over integers, `#=`, `label/1` (glimpsed in 07 and 15) | a constraint solver, OR-tools |
| Grammars over characters | `library(dcg/basics)`, parsing CSV or JSON with DCGs (lesson 20 parses words) | a lexer, `pyparsing` |
| Dicts | `_{name: rosie, age: 70}` | JSON objects, Python dicts |
| Advanced tabling | well-founded negation, answer subsumption | Datalog engines |
| Shortest paths at scale | Dijkstra, A* instead of enumerating every route (lesson 16) | graph algorithms |

## Credits and further reading

- `official/likes.pl` and `official/trace.pl` are the demo programs bundled with SWI-Prolog
  (`lib/swipl/demo/`, public domain), copied unchanged.
- [SWI-Prolog manual](https://www.swi-prolog.org/pldoc/doc_for?object=manual): the reference.
- [Learn Prolog Now!](https://lpn.swi-prolog.org/): the classic free textbook.
- [The Power of Prolog](https://www.metalevel.at/prolog): modern, declarative Prolog in depth.
- [SWISH](https://swish.swi-prolog.org): SWI-Prolog in the browser.
