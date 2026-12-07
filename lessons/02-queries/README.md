# Lesson 02 — Asking questions (≈ SELECT … WHERE)

> **Part I · The relational core** — lesson 2 of 22
> **SQL you already know:** `SELECT`, `WHERE`, `AND`, comparison operators, a cursor
> **From Java / JS / Go / Python:** iterators, destructuring with blanks
> **You will learn:** how variables fill in columns, how to step through many answers, how to
> ignore columns with `_`, and how to filter with comparisons.

---

## The story

Grandma Rosie keeps a notebook of questions about the village: *Who are the rabbits? How old is
Teddy? Which of the animals are still children?* In lesson 01 she could only ask yes/no questions
(“is this row in the table?”). Today she learns to ask *who*, *what* and *which*, and Prolog fills in
the blanks for her.

There is one new little table for this lesson. On picnic day everybody borrowed Rosie's camera, and
the village wrote down who took a picture of whom. It lives in [`lesson.pl`](lesson.pl):

<a id="story-illustration"></a>

### The picnic camera and five photographs

Grandma’s camera changes paws during the picnic. For each photograph, ask two questions in order: who was holding the camera, and who appeared in the picture? Sometimes the same animal did both.

![The picnic camera and five photographs](images/picnic-photographs.webp)

```prolog
photo(benny, teddy).      % Benny took a photo of Teddy
photo(coco,  coco).       % Coco took a selfie
photo(bella, benny).
photo(teddy, teddy).      % so did Teddy
photo(lily,  coco).
```


Start Prolog with this lesson loaded (it loads the whole village too):

```console
$ swipl lessons/02-queries/lesson.pl
```

---

## 1. A variable is a blank for Prolog to fill in

Put a **variable** (a name starting with a capital letter) where you want an answer, and a
**constant** where you already know the value:

```prolog
?- animal(teddy, Kind, Age, House).
Kind = bear,
Age = 7,
House = green_house.
```

```sql
SELECT kind, age, house FROM animals WHERE name = 'teddy';
```

The rule of thumb:

| In the Prolog query | In SQL |
| --- | --- |
| a constant in a position (`teddy`) | `WHERE name = 'teddy'` |
| a variable in a position (`Kind`) | `kind` appears in the `SELECT` list |

Prolog matches your question against every `animal/4` fact. Wherever the constants agree, the
variables get the values from that fact.

> **Formally.** A query with constants $\vec c$ in some positions and variables $\vec X$ in the
> others asks for the set
> $$\lbrace \vec X \mid (\vec c, \vec X) \in R \rbrace$$
> which is a selection $\sigma$ on the constant positions followed by a projection $\pi$ onto the
> variable positions.

## 2. Many answers: `;` and Enter

Most questions have more than one answer:

```prolog
?- animal(Name, rabbit, Age, House).
Name = rosie,
Age = 70,
House = blue_house ;
Name = tom,
Age = 40,
House = red_house ;
Name = lily,
Age = 38,
House = blue_house ;
Name = benny,
Age = 11,
House = red_house ;
Name = bella,
Age = 9,
House = red_house ;
Name = coco,
Age = 6,
House = blue_house.
```

```sql
SELECT name, age, house FROM animals WHERE kind = 'rabbit';
```

Prolog shows **one answer at a time**. Press `;` (or space) to ask for the next one, or Enter to stop.
Two endings to recognise:

- The answer ends with **`.`**: Prolog *knows* there are no more answers.
- You press `;` and Prolog prints **`false.`**: it looked for another answer and found none.

```prolog
?- photo(Who, Who).
Who = coco ;
Who = teddy ;
false.
```

Both mean “that's all”. The `false.` only tells you Prolog had to look before it could be sure.

**The answers come in the order the facts are written in the file.** This is different from SQL,
where row order is undefined unless you say `ORDER BY`. In Prolog the order is always the same:
top to bottom.

If you know databases, this is a **cursor**: each `;` is a `FETCH NEXT`. If you know Python or JS,
it is an **iterator** or generator, and each `;` is a call to `next()`:

```python
answers = (a for a in animals if a.kind == "rabbit")   # nothing computed yet
next(answers)   # rosie
next(answers)   # tom ... and so on, one at a time
```

Lesson 06 opens the machine up and shows exactly how Prolog finds the next answer.

> **Formally.** A query produces a *sequence* of answers, not a set:
> $\langle \theta_1, \theta_2, \dots, \theta_k \rangle$, ordered by the clause order of the program.
> Each $\theta_i$ is a **substitution**, a mapping from variables to values,
> e.g. $\theta_1 = \lbrace \mathit{Name} \mapsto \mathsf{rosie},\ \mathit{Age} \mapsto 70 \rbrace$.

## 3. Columns you don't care about: `_`

To see only the names of the bears, you still must write all four positions, because `animal/4`
always has four. Use `_`, the **anonymous variable**, for the ones you don't want:

```prolog
?- animal(Name, bear, _, _).
Name = bruno ;
Name = teddy.
```

```sql
SELECT name FROM animals WHERE kind = 'bear';
```

`_` means “anything goes here, and don't show it to me”. It is the column you leave out of the
`SELECT` list. Python and JS programmers know the idea from destructuring:

```javascript
const [name, , , house] = ["teddy", "bear", 7, "green_house"];   // skip kind and age
```

Two details:

- **Every `_` is a different variable.** `animal(_, _, _, _)` matches every row; the four `_` do not
  have to be equal.
- A variable that *starts* with an underscore, like `_Age`, is also hidden from the answer, but it
  has a name, so two `_Age` in one query are the same variable. Use this when the name helps the
  reader:

```prolog
?- animal(Name, _, _Age, green_house).
Name = bruno ;
Name = teddy.
```

If every position is a constant or `_`, the answer is simply `true` or `false`, a yes/no question:

```prolog
?- animal(teddy, _, _, _).
true.
```

```sql
SELECT EXISTS (SELECT 1 FROM animals WHERE name = 'teddy');
```

> **Formally.** `_` is an existentially quantified variable that is projected away:
> $$\texttt{?- } \mathit{animal}(N, \mathsf{bear}, \_, \_) \;\mapsto\; \pi_{1}\big(\sigma_{2 = \mathsf{bear}}(\mathit{animal})\big) = \lbrace N \mid \exists a, h.\ (N, \mathsf{bear}, a, h) \in \mathit{animal} \rbrace$$

## 4. The same variable twice: `WHERE column1 = column2`

Who took a selfie? A selfie is a photo whose taker **is** its subject. Use the *same* variable in
both positions:

```prolog
?- photo(Who, Who).
Who = coco ;
Who = teddy ;
false.
```

```sql
SELECT taker FROM photos WHERE taker = subject;
```

A variable can only have one value at a time, so writing it twice forces the two positions to be
equal. Nobody in the village is their own parent:

```prolog
?- parent(X, X).
false.
```

> **Formally.** A repeated variable is an equality between positions:
> $$\texttt{?- } \mathit{photo}(W, W) \;\mapsto\; \lbrace w \mid (w, w) \in \mathit{photo} \rbrace = \pi_1\big(\sigma_{1 = 2}(\mathit{photo})\big)$$

## 5. Several conditions: `,` means AND

A comma between goals means **and**. Here are the rabbits older than 10 but younger than 50:

```prolog
?- animal(Name, rabbit, Age, _), Age > 10, Age < 50.
Name = tom,
Age = 40 ;
Name = lily,
Age = 38 ;
Name = benny,
Age = 11 ;
false.
```

```sql
SELECT name, age FROM animals WHERE kind = 'rabbit' AND age > 10 AND age < 50;
```

Read it left to right as a little story: *find a rabbit and call its age Age; then check that
Age > 10; then check that Age < 50.* If a check fails, Prolog quietly moves on to the next rabbit.

**Order matters for comparisons.** `Age < 50` can only be checked once `Age` has a value:

```prolog
?- X < 3.
ERROR: Arguments are not sufficiently instantiated
```

SQL never has this problem because a `WHERE` clause always sees complete rows. In Prolog, put the
goal that *finds* the value (`animal(...)`) before the goal that *tests* it (`Age < 50`). Python
gives a similar complaint if you test a variable before assigning it (`NameError`).

> **Formally.** A conjunction filters with every condition at once:
> $$\sigma_{p \wedge q}(R) = \sigma_p(\sigma_q(R)) = \sigma_p(R) \cap \sigma_q(R)$$
> Operationally, each test runs on the bindings produced by the goals to its left.

## 6. The comparison operators

| Meaning | SQL | Prolog | Example | Notes |
| --- | --- | --- | --- | --- |
| less than | `<` | `<` | `Age < 12` | numbers only |
| greater than | `>` | `>` | `Age > 10` | |
| less or equal | `<=` | **`=<`** | `Age =< 12` | the arrow points *away* from `=` |
| greater or equal | `>=` | `>=` | `Age >= 40` | |
| numbers equal | `=` | `=:=` | `Age =:= 9` | evaluates both sides: `70 =:= 70.0` is true |
| numbers not equal | `<>` | `=\=` | `Age =\= 9` | |
| same term | `=` | `==` | `Colour == red` | no evaluation: `70 == 70.0` is false |
| different term | `<>` | `\==` | `Colour \== red` | |
| alphabetical order | `'a' < 'b'` | `@<` `@>` `@=<` `@>=` | `Name @< c` | works on atoms (any terms) |

The one everyone trips on:

```prolog
?- 3 <= 5.
ERROR: Syntax error: Operator expected

?- 3 =< 5.
true.
```

The arithmetic operators (`<`, `=:=`, …) are for **numbers**. To compare **names**, use `==`, `\==`,
or the `@` family, which uses the alphabetical order of atoms:

```prolog
?- food(Food, Colour), Colour \== red.
Food = carrot,
Colour = orange ;
Food = honey,
Colour = yellow ;
Food = broccoli,
Colour = green.

?- animal(Name, _, _, _), Name @< c.
Name = benny ;
Name = bella ;
Name = bruno ;
false.
```

```sql
SELECT name, colour FROM foods WHERE colour <> 'red';
SELECT name FROM animals WHERE name < 'c';
```

(Why is `coco` missing? Because `c` comes before `coco`, the same way `'c' < 'coco'` in SQL.)

There is also a plain `=`. It is the most important operator in Prolog, and it is *not* a comparison.
It is **unification**, the subject of lesson 05. Until then, to test whether a bound value equals a
constant, either put the constant straight into the argument position (`animal(Name, rabbit, ...)`)
or use `==`.

> **Formally.** The arithmetic tests evaluate first: $s < t \iff \mathit{eval}(s) < \mathit{eval}(t)$.
> The `@` tests use the *standard order of terms*, a total order:
> $$\mathit{Var} \prec \mathit{Number} \prec \mathit{Atom} \prec \mathit{String} \prec \mathit{Compound}$$
> with atoms compared alphabetically.

---

## Common mistakes

- **`<=` instead of `=<`.** A syntax error, every time: `<=` is simply not an operator in Prolog.
  Remember that in `=<` the equals sign comes *first*, the opposite of SQL.
- **A capital letter where you meant a constant.** You wanted “the bears”, but wrote `Bear`:

  ```prolog
  ?- animal(Name, Bear, _, _).
  Name = rosie,
  Bear = rabbit ;
  ...
  ```

  `Bear` is a variable, so it matches *every* kind. No error, just wrong answers.
- **Testing before finding.** `Age < 12, animal(Name, _, Age, _)` raises
  `Arguments are not sufficiently instantiated`. Find first, then test.
- **Using `<` on names.** `Name < c` stops with ``Arithmetic: `rosie/0' is not a function``:
  `<` tries to *calculate* both sides, and a name cannot be calculated. Use `@<`.
- **Expecting two `_` to be equal.** They are independent. Use a named variable (`X ... X`) to force
  equality.
- **Expecting SQL's random row order.** Prolog's order is the file order, every time.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| choose columns | `SELECT name, age` | variables `Name`, `Age` | $\pi$ |
| filter by value | `WHERE kind = 'rabbit'` | constant in the position: `animal(N, rabbit, A, H)` | $\sigma_{2 = \mathsf{rabbit}}$ |
| skip a column | leave it out of `SELECT` | `_` or `_Name` | $\exists$ |
| equal columns | `WHERE taker = subject` | same variable twice: `photo(W, W)` | $\sigma_{1 = 2}$ |
| AND | `AND` | `,` | $\wedge$, $\cap$ |
| numeric test | `age <= 12` | `Age =< 12` | $\le$ |
| text test | `name < 'c'` | `Name @< c` | $\prec$ |
| next row | `FETCH NEXT` / `next(it)` | `;` | $\theta_{i+1}$ |
| row exists? | `SELECT EXISTS (...)` | all constants or `_` → `true` / `false` | $\vec c \in R$ |

The SQL for this lesson is in [`queries.sql`](queries.sql).

---

## Exercises

Each exercise asks you to write a query, but saves it under a name so the tests can run it. Write
the query in the body of the rule, after the `:-` (in place of `fail`), **exactly as you would type
it after `?-`**. Lesson 04 explains why that works.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/02-queries/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 2.1 | ★ | The names of all the bears. |
| 2.2 | ★ | Who lives in the blue house, and how old they are. |
| 2.3 | ★ | The grown-ups: everyone aged 18 or more. |
| 2.4 | ★★ | Photos of *someone else*: no selfies. |
| 2.5 | ★★ | Rabbits strictly between 8 and 40 years old. |
| 2.6 | ★★★ | Children (under 12) whose names come before `c` in the alphabet. |

Stuck? Compare with [`solutions.pl`](solutions.pl), but only after a real attempt.

**Next:** [Lesson 03 — Joins: combining facts (≈ JOIN)](../03-joins/README.md)
