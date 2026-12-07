# Lesson 04 — Rules: saved queries (≈ CREATE VIEW)

> **Part I · The relational core** — lesson 4 of 22
> **SQL you already know:** `CREATE VIEW`, views built on views, `UNION ALL`
> **From Java / JS / Go / Python:** functions, generators (`yield`)
> **You will learn:** how to give a query a name with `:-`, how rules use other rules, how several
> clauses add up, how to load and reload a file of rules, why a rule works in every direction, and
> the two ways to read every rule.

---

## The story

Every week Grandma Rosie asks the same questions: *Which street does Teddy live on? Who are my
grandchildren?* Typing the whole join each time is tiring. She would like to write the question
down **once**, give it a name, and from then on ask it like any other table.

In MySQL that is a **view**. In Prolog it is a **rule**. The rules for this lesson are in
[`lesson.pl`](lesson.pl). Load them (the village comes with them):

```console
$ swipl lessons/04-rules/lesson.pl
```

---

## 1. A rule is a saved query

In lesson 03 you joined animals to houses by hand. Here is the same join, saved under the name
`lives_on`:

```prolog
lives_on(Name, Street) :-
    animal(Name, _, _, House),
    house(House, Street).
```

```sql
CREATE VIEW lives_on AS
    SELECT a.name, h.street FROM animals a JOIN houses h ON h.name = a.house;
```

Read `:-` as **“if”**: *Name lives on Street **if** Name lives in some House **and** that House is on
Street.* The body after `:-` is exactly the query you would have typed after `?-`.

Now `lives_on/2` can be asked like a table:

```prolog
?- lives_on(Name, river_road).
Name = bruno ;
Name = teddy.

?- lives_on(teddy, Street).
Street = river_road.
```

```sql
SELECT name FROM lives_on WHERE street = 'river_road';
SELECT street FROM lives_on WHERE name = 'teddy';
```

Prolog does not store the answers of a rule anywhere. Every time you ask, it runs the body again,
just as MySQL runs a view's `SELECT` again on every query. (The SQL world has materialised views that
*do* store answers; the Prolog cousin is called *tabling*, in lesson 08.)

> **Formally.** A rule is a logical implication, true for all values of its variables:
> $$\forall N, S, H.\ \big(\mathit{animal}(N,\_,\_,H) \wedge \mathit{house}(H,S)\big) \Rightarrow \mathit{livesOn}(N,S)$$
> and the relation it defines is a relational-algebra expression:
> $\mathit{livesOn} = \pi_{N,S}(\mathit{animal} \bowtie \mathit{house})$.

## 2. The parts of a rule

```
grandparent(Grandparent, Grandchild) :-     ← head  :-  (read "if")
    parent(Grandparent, Parent),            ← body: goals joined by , (and)
    parent(Parent, Grandchild).             ← the full stop ends the whole rule
```

- The **head** is what the rule defines: its name, its arity, and the “columns” it returns.
- The **body** is a query: goals separated by `,` (and) or `;` (or).
- Facts and rules are both called **clauses**. A fact is just a rule with nothing to check:
  `house(red_house, meadow_lane).` means the same as `house(red_house, meadow_lane) :- true.`

Logicians call this shape a **Horn clause**: *one* conclusion, *if* all of several conditions hold.
Every Prolog program is a list of Horn clauses. That's the whole language.

> **Formally.** A clause $H \leftarrow B_1 \wedge \dots \wedge B_n$ is a Horn clause. A fact is the
> case $n = 0$: $H \leftarrow \top$.

## 3. Variables in a rule

Variables in a rule work like a function's parameters and local variables:

- **Each clause has its own variables.** `Name` in one rule and `Name` in another rule are unrelated,
  like two local variables in two different functions.
- **Head variables are the output columns.** `Name` and `Street` in `lives_on(Name, Street)`.
- **Body-only variables are hidden.** `House` in `lives_on/2` only connects the two goals and never
  appears in the answer. It reads as *“there exists a House such that …”*. Lesson 03 had to hide it
  with `_House`; a rule hides it automatically.

> **Formally.** Moving the body-only variables inside the implication turns $\forall$ into $\exists$:
> $$\forall N, S.\ \big(\exists H.\ \mathit{animal}(N,\_,\_,H) \wedge \mathit{house}(H,S)\big) \Rightarrow \mathit{livesOn}(N,S)$$

## 4. Loading, listing and reloading rules

You **cannot type a rule at the `?-` prompt**. The prompt is for questions only:

```prolog
?- foo(X) :- animal(X, _, _, _).
ERROR: Unknown procedure: (:-)/2
ERROR:   Rules must be loaded from a file
```

Rules live in files. The workflow:

1. Write rules in a `.pl` file (like `lesson.pl`).
2. Load it: `swipl lessons/04-rules/lesson.pl`, or at the prompt `?- ['lessons/04-rules/lesson'].`
3. Ask questions.
4. Edit the file in your editor, then type **`make.`** at the prompt. Prolog reloads every file that
   changed. No need to restart.

To see what Prolog has loaded, use `listing/1`, Prolog's `SHOW CREATE VIEW`:

```prolog
?- listing(grandparent).
grandparent(Grandparent, Grandchild) :-
    parent(Grandparent, Parent),
    parent(Parent, Grandchild).

true.
```

More on running and reloading: [`docs/running.md`](../../docs/running.md).

## 5. Rules built on rules: views on views

A rule's body can use other rules, just as a view can select from another view. A rule defined
anywhere in the loaded files can be used; the order of definitions in the file does not matter.

```prolog
grandparent(Grandparent, Grandchild) :-
    parent(Grandparent, Parent),
    parent(Parent, Grandchild).
```

```prolog
?- grandparent(rosie, Grandchild).
Grandchild = benny ;
Grandchild = bella ;
Grandchild = coco.
```

```sql
CREATE VIEW grandparents AS
    SELECT p1.parent AS grandparent, p2.child AS grandchild
    FROM parents p1 JOIN parents p2 ON p2.parent = p1.child;
```

Siblings are two *different* children of the same parent, a self-join plus a test:

```prolog
sibling(Name, Other) :-
    parent(Parent, Name),
    parent(Parent, Other),
    Name \== Other.
```

```prolog
?- sibling(Name, Other).
Name = tom,
Other = lily ;
Name = lily,
Other = tom ;
Name = benny,
Other = bella ;
Name = bella,
Other = benny ;
false.
```

Once `sibling/2` exists, new rules can use it without repeating the join (exercise 4.3 does).

> **Formally.** Rules compose like functions: if $\mathit{gp} = \pi_{1,3}(\mathit{parent} \bowtie_{2=1} \mathit{parent})$,
> then any rule using $\mathit{gp}$ is an expression over $\mathit{parent}$ with $\mathit{gp}$ substituted in.

## 6. Several clauses: UNION ALL

Teddy throws an apple party. He invites his neighbours on River Road **and** everyone who likes
apples. Two clauses with the same head mean *either one is enough*:


<a id="story-illustration"></a>

### Teddy's apple party

![Teddy's apple party](images/apple-party.webp)

```prolog
apple_party_guest(Name) :-
    lives_on(Name, river_road).
apple_party_guest(Name) :-
    likes(Name, apple).
```

```prolog
?- apple_party_guest(Name).
Name = bruno ;
Name = teddy ;
Name = benny ;
Name = coco ;
Name = teddy.
```

```sql
CREATE VIEW apple_party_guests AS
    SELECT name FROM lives_on WHERE street = 'river_road'
    UNION ALL
    SELECT animal FROM likes WHERE food = 'apple';
```

Teddy appears **twice**: once because he lives on River Road, once because he likes apples. Prolog
tries the clauses top to bottom and reports every proof, which is `UNION ALL`, not `UNION`. To drop
the duplicates, wrap the goal in `distinct/2` (more in lesson 12):

```prolog
?- distinct(Name, apple_party_guest(Name)).
Name = bruno ;
Name = teddy ;
Name = benny ;
Name = coco ;
false.
```

Several clauses are also how Prolog says **OR** across whole rules. Inside one body you'd use `;`
(lesson 03). Separate clauses are usually easier to read.

> **Formally.** A predicate is the union of its clauses:
> $$\mathit{guest} = \pi(\sigma_{S = r}(\mathit{livesOn})) \;\uplus\; \pi(\sigma_{F = a}(\mathit{likes}))$$
> where $\uplus$ is bag union (`UNION ALL`), $r$ is `river_road` and $a$ is `apple`.

## 7. Facts and rules in one predicate

A predicate may mix facts and rules freely. Grandma Rosie's birthday party: she invites Bruno by name,
and everyone else who lives in her house:

```prolog
birthday_guest(bruno).
birthday_guest(Name) :-
    animal(Name, _, _, blue_house),
    Name \== rosie.
```

```prolog
?- birthday_guest(Name).
Name = bruno ;
Name = lily ;
Name = coco.
```

SQL can't put rows and a query into one table. It needs a `UNION` of a constant row and a `SELECT`:

```sql
SELECT 'bruno' AS name
UNION ALL
SELECT name FROM animals WHERE house = 'blue_house' AND name <> 'rosie';
```

In Prolog, *data and queries are made of the same stuff*: clauses. This is why the knowledge base is
called a *knowledge* base and not just a database.

> **Formally.** $\mathit{guest} = \lbrace \mathsf{bruno} \rbrace \uplus \lbrace n \mid \mathit{animal}(n,\_,\_,b) \wedge n \ne \mathsf{rosie} \rbrace$, with $b$ = `blue_house`.

## 8. A computed column

The head can return a value the facts don't contain, computed with `is` (lesson 07 covers arithmetic
properly):

```prolog
age_next_year(Name, NextAge) :-
    animal(Name, _, Age, _),
    NextAge is Age + 1.
```

```prolog
?- age_next_year(Name, Age).
Name = rosie,
Age = 71 ;
Name = tom,
Age = 41 ;
...
Name = teddy,
Age = 8.
```

```sql
CREATE VIEW age_next_year AS SELECT name, age + 1 AS next_age FROM animals;
```

> **Formally.** An extended projection: $\pi_{N,\ A+1}(\mathit{animal})$.

## 9. Rules work in every direction

A Python function has inputs and an output. A Prolog rule is a **relation**: any argument can be the
input, and any can be the output. The same `grandparent/2` answers four different questions:

```prolog
?- grandparent(rosie, Grandchild).     % who are Rosie's grandchildren?
Grandchild = benny ;
Grandchild = bella ;
Grandchild = coco.

?- grandparent(Grandparent, coco).     % who is Coco's grandparent?
Grandparent = rosie ;
false.

?- grandparent(rosie, coco).           % is Rosie Coco's grandparent?
true.

?- grandparent(G, C).                  % every grandparent pair
G = rosie,
C = benny ;
G = rosie,
C = bella ;
G = rosie,
C = coco ;
false.
```

In Python you would write a generator and then need extra code for each direction:

```python
def grandparent(g=None, c=None):
    for (gp, p) in parents:
        for (p2, ch) in parents:
            if p == p2 and (g is None or g == gp) and (c is None or c == ch):
                yield (gp, ch)
```

Prolog gives you all of that from two lines. A SQL view behaves the same way: you can put a `WHERE`
on *any* of its columns.

Even the computed column works backwards here, because `animal/4` runs first and supplies every
`Age`. Who will be 10 next year?

```prolog
?- age_next_year(Who, 10).
Who = bella ;
false.
```

(Lesson 07 shows where this stops working: `is` itself only computes left from right.)

> **Formally.** A rule defines a relation $R \subseteq A \times B$, not a function $A \to B$. Any
> pattern of bound and free arguments is a selection on it:
> $\sigma_{1=\mathsf{rosie}}(R)$, $\sigma_{2=\mathsf{coco}}(R)$, $\sigma_{1=\mathsf{rosie} \wedge 2=\mathsf{coco}}(R)$, $R$.

## 10. Two ways to read a rule

Every rule can be read in two ways, and a Prolog programmer uses both.

**The declarative reading** says *what is true*. It is a sentence about the village:

> Name lives on Street **if** Name lives in some House **and** that House is on Street.

**The procedural reading** says *what Prolog does*. It is a recipe:

> To find out whether Name lives on Street: **first** look up an animal and its House, **then** look
> up that House's street. If the second step fails, go back and try the next animal.

The declarative reading tells you whether the rule is **right**. The procedural reading tells you
how fast it is, and in which **order** the answers come. SQL works the same way: you write *what*
you want (`SELECT … JOIN …`), and the query planner decides *how*, for example which table to scan
first. In Prolog **you** are the planner: goals run left to right, clauses top to bottom.

Swap the two goals and the meaning stays the same:

```prolog
lives_on_by_house(Name, Street) :-
    house(House, Street),              % first the houses ...
    animal(Name, _, _, House).         % ... then who lives in each one
```

```prolog
?- findall(N-S, lives_on(N, S), Pairs).
Pairs = [rosie-meadow_lane, tom-meadow_lane, lily-meadow_lane, benny-meadow_lane,
         bella-meadow_lane, coco-meadow_lane, bruno-river_road, teddy-river_road].

?- findall(N-S, lives_on_by_house(N, S), Pairs).
Pairs = [tom-meadow_lane, benny-meadow_lane, bella-meadow_lane, rosie-meadow_lane,
         lily-meadow_lane, coco-meadow_lane, bruno-river_road, teddy-river_road].
```

The same eight answers, in a different order. The first rule walks the `animal` table, the second
walks the `house` table, just like two query plans for one `JOIN`.

Read every rule declaratively first: *is this sentence true?* Then read it procedurally: *does it
finish, and is it quick?* Lesson 07 (`is` needs its inputs first) and lesson 08 (a rule that calls
itself first loops forever) show where the procedural reading matters.

> **Formally.** Let $P$ be the program and $Q$ a question. The declarative meaning is the set of
> answers that follow logically; the procedural meaning is the sequence Prolog's search produces.
> For a program without cuts, side effects or `is` whose search terminates, they agree as sets:
> $$\lbrace \theta \mid P \models Q\theta \rbrace = \operatorname{set}\big(\mathit{Ans}_P(Q)\big), \qquad \text{goal and clause order change only the order of } \mathit{Ans}_P(Q)$$

---

## Common mistakes

- **Typing a rule at `?-`.** `Rules must be loaded from a file`. Put it in a `.pl` file and load it.
- **Forgetting to reload.** You edited the file but Prolog still runs the old rule. Type `make.`
- **A full stop in the middle of a body.** `a :- b. c.` ends the rule after `b` and turns `c` into a
  separate fact.
- **Singleton variables.** `lives_on(Name, Street) :- animal(Name, Kind, _, House), house(House, Street).`
  warns `Singleton variables: [Kind]`. Use `_` for columns you don't need.
- **A head variable missing from the body.** `everybody_likes(Food).` is true for *any* `Food`,
  even `everybody_likes(spaceships)`. A head variable must be tied down by the body.
- **Redefining a built-in.** A file with `write(X) :- …` or `length(teddy, 7).` stops loading
  with `No permission to modify static procedure write/1`. Built-ins are part of the language; pick
  another name.
- **The same predicate in two files.** If `rosie_snacks.pl` and `bruno_snacks.pl` both define
  `snack/1`, loading the second one **replaces** the first: Prolog warns
  `Redefined static procedure snack/1` and Rosie's snacks are gone. Keep each predicate in one file.
- **Scattering clauses.** Keep all clauses of one predicate together, or Prolog warns
  `Clauses of … are not together in the source-file`.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| a view | `CREATE VIEW v AS SELECT …` | `v(X, Y) :- Body.` | $\forall \vec X.\ B \Rightarrow H$ |
| the query inside | `SELECT … FROM … JOIN …` | the body: goals with `,` | $\pi\sigma\bowtie$ |
| a fact | `INSERT` | a clause with no body | $H \leftarrow \top$ |
| hidden join column | not in the `SELECT` list | a body-only variable | $\exists$ |
| view on a view | `FROM other_view` | call another rule in the body | composition |
| `UNION ALL` | `SELECT … UNION ALL SELECT …` | several clauses | $\uplus$ |
| `UNION` (distinct) | `UNION` | `distinct/2` (lesson 12) | $\cup$ |
| computed column | `SELECT age + 1` | `X is Age + 1` in the body | $\pi_{A+1}$ |
| show definition | `SHOW CREATE VIEW` | `listing(name)` | |
| reload | `CREATE OR REPLACE VIEW` | edit the file, `make.` | |
| what vs how | the query vs the query plan | declarative vs procedural reading | $P \models Q\theta$ vs $\mathit{Ans}_P(Q)$ |

The SQL for this lesson is in [`queries.sql`](queries.sql).

---

## Exercises

<a id="exercise-illustration"></a>

<a id="exercise-4-4"></a>

### Writing the invitations

Benny has two reasons to send an invitation. Grandma Rosie gets one by name. The other invitations are for children under twelve, except for the host himself. Who should be on his list?

![Benny works on his birthday invitations before addressing the envelopes](images/invitations.webp)

<details markdown>
<summary>After exercise 4.4, visit the party and check your guest list</summary>

![Benny hosts his birthday party for Grandma Rosie, Bella, Coco and Teddy](images/bennys-birthday-party.webp)

</details>

Now you write real rules. Open [`exercises.pl`](exercises.pl) (it loads `lesson.pl`, so you can use
`sibling/2`, `lives_on/2` and the others), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/04-rules/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 4.1 | ★ | `rabbit/1`: a view of the rabbits' names. |
| 4.2 | ★ | `age_in_ten_years/2`: a computed column. |
| 4.3 | ★★ | `aunt_or_uncle/2`: a rule built on `sibling/2`. |
| 4.4 | ★★ | `party_guest/1`: Benny's party, mixing a fact and a rule. |
| 4.5 | ★★ | `snack_friend/2`: two different animals who like the same food. |
| 4.6 | ★★★ | `older_sibling/2`: siblings, ages and a comparison together. |

Stuck? Compare with [`solutions.pl`](solutions.pl), but only after a real attempt.

**Next:** [Lesson 05 — Terms and unification](../05-unification/README.md)
