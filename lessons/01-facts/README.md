# Lesson 01 — Facts: the knowledge base

> **Part I · The relational core** — lesson 1 of 16
> **SQL you already know:** `CREATE TABLE`, `INSERT`, a database dump
> **You will learn:** what a fact is, how a Prolog program stores data, the four kinds of
> term, how to load a file and ask your first yes/no question.

---

## The story

Welcome to **Acorn Village**. Four little houses stand on two streets. A family of rabbits and a family
of bears live there. Grandma Rosie Rabbit is 70. Her son Tom lives in the red house with his two
children, Benny and Bella. Papa Bruno Bear lives in the green house with his son Teddy. Nobody lives in
the yellow house yet.

<a id="story-illustration"></a>

### The families and four houses of Acorn Village

![The families and four houses of Acorn Village](images/acorn-village.webp)

Every name tag in the pictures is the atom the knowledge base uses, so the tag `rosie` is the `rosie`
in `animal(rosie, rabbit, 70, blue_house)`. Grey tags in italics mark characters who are not in the
knowledge base, such as the post carrier.


```
    Meadow Lane                          River Road
    +-----------+  +-----------+         +-----------+  +------------+
    | red_house |  | blue_house|         |green_house|  |yellow_house|
    | tom       |  | rosie     |         | bruno     |  |  (empty)   |
    | benny     |  | lily      |         | teddy     |  |            |
    | bella     |  | coco      |         |           |  |            |
    +-----------+  +-----------+         +-----------+  +------------+
```

If you wanted a computer to *remember* this story, in MySQL you would make tables and insert rows.
In Prolog you write **facts**. The whole village is in [`village/village.pl`](../../village/village.pl);
the same village as SQL is in [`village/village.sql`](../../village/village.sql). Open them side by side.
You will use them in every lesson.

---

## 0. Warm-up: run the official demo

SWI-Prolog ships a tiny demo about a person called Sam and the food Sam likes. A copy is in
[`official/likes.pl`](../../official/likes.pl). Run it from the repository root:

```console
$ swipl official/likes.pl
?- likes(sam, chips).
true.

?- likes(sam, Food).
Food = dahl ;
Food = tandoori ;
...
```

Type the query after `?-`, **end it with a full stop**, press Enter. When Prolog shows an answer and
waits, press `;` for the next answer or Enter to stop. Type `halt.` to leave.
(The file contains some lines with `:-`; those are *rules*, the subject of lesson 04. For now just
notice that you can ask questions.)

Full instructions, including installation: [`docs/running.md`](../../docs/running.md).

---

## 1. A fact is a row

Here is one row of the `animals` table in SQL, and the same thing as a Prolog fact:

```sql
INSERT INTO animals (name, kind, age, house) VALUES ('rosie', 'rabbit', 70, 'blue_house');
```

```prolog
animal(rosie, rabbit, 70, blue_house).
```

Read the fact aloud as a sentence: *“There is an animal rosie, a rabbit, aged 70, living in the blue
house.”* That is all a fact is: a sentence the computer takes as true.

> **Formally.** A fact asserts that a tuple belongs to a relation:
> `parent(rosie, tom).` $\;\equiv\;$ $(\mathsf{rosie}, \mathsf{tom}) \in \mathit{parent}$.

The parts have names:

```
animal(rosie, rabbit, 70, blue_house).
└─┬──┘ └──────────┬───────────────┘ └ the full stop ends the fact (like ; ends a SQL statement)
  │               └ the arguments (the column values of this row)
  └ the predicate name (the table name)
```

## 2. A predicate is a table

All the facts with the same name **and the same number of arguments** form one *predicate*. The number
of arguments is the **arity**. Prolog writes a predicate as `name/arity`:

| Prolog predicate | SQL table | rows |
| --- | --- | --- |
| `house/2` | `houses (name, street)` | 4 |
| `animal/4` | `animals (name, kind, age, house)` | 8 |
| `parent/2` | `parents (parent, child)` | 6 |
| `food/2` | `foods (name, colour)` | 5 |
| `likes/2` | `likes (animal, food)` | 11 |

In maths terms, a predicate with arity $n$ is a **relation**: a set of $n$-tuples,
$\mathit{animal} \subseteq \mathit{Names} \times \mathit{Kinds} \times \mathbb{N} \times \mathit{Houses}$.
Each fact is one tuple in the set. A SQL table is exactly the same idea, which is why the two languages
feel alike.

Two differences matter from day one:

1. **Columns have no names, only positions.** SQL says `age`; Prolog says “the third argument”. That
   is why `village.pl` has a comment above each predicate, like `%! animal(?Name, ?Kind, ?Age, ?House)`.
   That comment is your `CREATE TABLE`: it is documentation, and Prolog does not read it.
2. **There is no schema.** No types, no `PRIMARY KEY`, no `NOT NULL`, no `FOREIGN KEY`. Prolog will
   happily accept `animal(rosie, 42, banana, purple)`. Keeping the data sensible is your job
   (lesson 13 shows how).

`animal/4` and `animal/2` would be **two different predicates**, as unrelated as two tables with
different names. Prolog tells you so if you get the count wrong (see section 6).

> **Formally.** A predicate is identified by its name *and* arity, and denotes a relation of that arity:
> $$p/n \;\mapsto\; R_p \subseteq D_1 \times \cdots \times D_n, \qquad p/n = q/m \iff p = q \,\wedge\, n = m.$$

## 3. The knowledge base is the database

Every fact Prolog has loaded, together, is the **knowledge base**, the same thing MySQL calls the
database. A `.pl` file full of facts is like a SQL dump: loading the file fills the database.

| MySQL | Prolog |
| --- | --- |
| database | knowledge base (everything loaded) |
| table | predicate, `name/arity` |
| row | fact (a *clause* with no body) |
| column | argument position |
| `mysql < dump.sql` | `swipl file.pl`, or `?- [file].` at the prompt |
| `SELECT * FROM houses;` | `?- listing(house/2).` |

> **Formally.** A knowledge base of facts is a finite set of ground atoms. Grouped by predicate, it is
> a database instance, one relation per table:
> $$KB = \lbrace f_1, \dots, f_k \rbrace \;\cong\; (R_{\mathit{house}},\, R_{\mathit{animal}},\, R_{\mathit{parent}},\, R_{\mathit{food}},\, R_{\mathit{likes}}).$$

## 4. The four kinds of term

Everything you write in Prolog is a **term**. There are only four kinds, and the first letter tells
you which one you are looking at.

| Kind | Looks like | Example | SQL cousin | Java / JS / Go / Python cousin |
| --- | --- | --- | --- | --- |
| **atom** | starts lowercase, or is in single quotes | `rosie`, `blue_house`, `'Mr. Owl'` | a string constant `'rosie'` | an enum constant or JS `Symbol`: a name compared by identity, never parsed |
| **number** | digits | `70`, `3.5`, `-2` | `INT`, `DOUBLE` | `int`, `float64` |
| **variable** | starts **Uppercase** or `_` | `Name`, `House`, `_` | a column you want filled in | a blank in a destructuring pattern: `[name, , age] = row` |
| **compound term** | a name followed by `(` arguments `)` | `animal(rosie, rabbit, 70, blue_house)` | a whole row | a record / struct value: `Animal("rosie", "rabbit", 70, "blue_house")` |

If you think in Python, the whole of `village.pl` is just data:

```python
animals = [Animal("rosie", "rabbit", 70, "blue_house"), Animal("tom", "rabbit", 40, "red_house"), ...]
```

The difference is what comes next. In Python you write loops to search that list. In Prolog you
*ask a question*, and the language does the searching.

Points that catch everyone:

- `rosie` is a constant (an atom). `Rosie` is a **variable**: an unknown that Prolog will try to fill in.
  One capital letter changes the meaning completely. This is the opposite of Go, where a capital
  letter only means “exported”.
- An atom with spaces, capitals or punctuation needs single quotes: `'Mr. Owl'`, `'Acorn Village'`.
  Without them, `Mr` would be a variable.
- Double quotes, `"hello"`, make a **string**, which is different from an atom. Use atoms for
  names and identifiers. Lesson 14 covers text properly.
- There must be **no space** between a predicate name and `(`: `animal(...)`, never `animal (...)`.

You can ask Prolog what kind of term something is:

```prolog
?- atom(rosie).
true.

?- atom(Rosie).       % Rosie is a variable, not an atom
false.

?- X = 'Mr. Owl'.
X = 'Mr. Owl'.
```

Comments are `% to the end of the line` or `/* a block */`, the same as `--` and `/* */` in SQL.

> **Formally.** Terms are defined by one grammar rule. A term with no variables is *ground*, and every
> fact in `village.pl` is ground:
> $$T \;::=\; a \;\mid\; n \;\mid\; X \;\mid\; f(T_1, \dots, T_k) \qquad a \in \mathit{Atoms},\; n \in \mathit{Numbers},\; X \in \mathit{Vars},\; k \ge 1$$
> $$\operatorname{ground}(t) \iff \operatorname{vars}(t) = \emptyset$$

## 5. Load the village and ask your first questions

From the repository root:

```console
$ swipl village/village.pl
```

A question whose arguments are all constants is a **yes/no question**: *is this row in the table?*

```prolog
?- house(red_house, meadow_lane).
true.

?- house(red_house, river_road).
false.
```

```sql
SELECT EXISTS (SELECT 1 FROM houses WHERE name = 'red_house' AND street = 'meadow_lane');   -- 1
SELECT EXISTS (SELECT 1 FROM houses WHERE name = 'red_house' AND street = 'river_road');    -- 0
```

`false` means *“I cannot find that in my knowledge base”*. It does not mean the claim is false in
the real world. This is the **closed-world assumption**: what is not stored is taken as not true.
SQL behaves the same way: a row that is not in the table does not exist as far as `SELECT` is concerned.

Put a variable in a position and Prolog fills it in for you. This is a preview of lesson 02:

```prolog
?- animal(rosie, Kind, Age, House).
Kind = rabbit,
Age = 70,
House = blue_house.
```

> **Formally.** A ground query is a membership test, read under the closed-world assumption (CWA).
> A query with variables asks for the set of values that make it true:
> $$\texttt{?- } p(\vec c) \;\mapsto\; \begin{cases} \text{true} & \vec c \in R_p \\ \text{false} & \vec c \notin R_p \end{cases}$$
> $$\texttt{?- } \mathit{animal}(\mathsf{rosie}, K, A, H) \;\mapsto\; \lbrace (K, A, H) \mid (\mathsf{rosie}, K, A, H) \in R_{\mathit{animal}} \rbrace$$

To see a whole table, use `listing/1`:

```prolog
?- listing(house/2).
house(red_house, meadow_lane).
house(blue_house, meadow_lane).
house(green_house, river_road).
house(yellow_house, river_road).
```

## 6. When you get it wrong

Prolog's error messages look a lot like MySQL's:

```prolog
?- animals(X).
ERROR: Unknown procedure: animals/1
ERROR:     However, there are definitions for:
ERROR:         animal/4 [user]
```

That is MySQL's `ERROR 1146: Table 'animals' doesn't exist`, plus a helpful hint. Asking with the
wrong number of arguments gives the same error, because `animal/2` is a different predicate from
`animal/4`:

```prolog
?- animal(rosie, rabbit).
ERROR: Unknown procedure: animal/2
ERROR:     However, there are definitions for:
ERROR:         animal/4 [user]
```

Mistakes in a **file** show up when you load it:

| You wrote | Prolog says | Why |
| --- | --- | --- |
| `friend (coco, benny).` | `Syntax error: Operator expected` | space before `(` |
| `friend(coco, benny)` *(no full stop)* | `Syntax error: Operator expected` on the *next* line | the fact never ended |
| `friend(coco, Teddy).` | `Warning: Singleton variables: [Teddy]` | `Teddy` is a variable, not a name |

A **singleton variable** warning means a variable appears only once in a clause. It is almost always a
typo or a capitalised name. Take it seriously.

## 7. Keep facts of one predicate together

Write all the `animal/4` facts in one block. If you scatter them, mixing `animal` and `house` lines,
SWI-Prolog warns `Clauses of animal/4 are not together in the source-file`. SQL never had this
problem because rows live inside their table. In Prolog, the file *is* the table.

---

## Common mistakes

- **Capitalised constants.** `animal(Rosie, ...)` stores a variable, not the name rosie.
- **Forgetting the full stop.** The error appears on the *following* line, which is confusing.
- **Space before the bracket.** `animal (rosie, ...)` is a syntax error.
- **Expecting a schema.** Prolog will not stop `animal(rosie, 42)` from existing next to `animal/4`.
  It is simply another predicate.
- **Reading `false` as “wrong”.** It means “not in the knowledge base”.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| a table | `CREATE TABLE houses (name, street)` | predicate `house/2` (documented in a `%!` comment) | $R \subseteq D_1 \times D_2$ |
| a row | `INSERT INTO houses VALUES ('red_house','meadow_lane')` | `house(red_house, meadow_lane).` | $(a, b) \in R$ |
| the database | all tables | knowledge base: everything loaded | $KB = \lbrace f_1, \dots, f_k \rbrace$ |
| a string constant | `'red_house'` | atom `red_house` (or `'Red House'`) | $a \in \mathit{Atoms}$ |
| a missing table | `ERROR 1146` | `Unknown procedure: name/arity` | $p/n \notin \operatorname{dom}(KB)$ |
| does this row exist? | `SELECT EXISTS (...)` | `?- house(red_house, meadow_lane).` | $\vec c \in R$ ? |
| show the table | `SELECT * FROM houses` | `?- listing(house/2).` | $R$ |
| load a dump | `mysql db < dump.sql` | `swipl file.pl` | |

---

## Exercises

<a id="exercise-illustration"></a>

### Exercise illustration: Toys, trees and Coco's friends

Benny brings his kite, Bella brings her doll and ball, Teddy brings his drum, and Coco brings her own ball. Mr. Owl is one of the friends on Coco’s list. Look for the old oak, the tall pine and the little apple tree behind them.

![Benny, Bella, Teddy and Coco with their toys, the village trees and Mr. Owl](images/toys-trees-and-friends.webp)


Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/01-facts/exercises.pl
```

Every exercise has tests. A test that fails names the exercise. Stuck? Compare with
[`solutions.pl`](solutions.pl), but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 1.1 | ★ | Turn a story paragraph about toys into `toy/2` facts. |
| 1.2 | ★ | Translate a SQL `INSERT` statement into `tree/3` facts. |
| 1.3 | ★★ | Fix Coco's homework: four broken facts, four different mistakes. |
| 1.4 | ★★ | Two predicates with one name: `weather/1` and `weather/2`. |
| 1.5 | ★★★ | A nullable SQL column without NULL: model “unknown” the Prolog way. |

<a id="exercise-1-4"></a>

### Three days on Meadow Lane

On Monday, rain fell on the cottage. On Tuesday, wind blew the leaves across the lane. Today the sun is out. Which observations need a day as well as a description of the weather?

![One cottage in Monday’s rain, Tuesday’s wind and today’s sunshine](images/weather.webp)

**Next:** [Lesson 02 — Asking questions (≈ `SELECT … WHERE`)](../02-queries/README.md)
