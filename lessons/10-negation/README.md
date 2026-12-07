# Lesson 10 — Negation and the closed world (≈ NOT EXISTS)

> **Part III · Working with knowledge** — lesson 10 of 22
> **SQL you already know:** `NOT EXISTS`, `LEFT JOIN … IS NULL`, `NOT IN`, `NULL`
> **From Java / JS / Go / Python:** `not any(...)`, `all(...)`
> **You will learn:** how to ask about what is *missing*, why Prolog has no `NULL`, the one ordering
> rule that makes negation safe, the three kinds of “not equal”, and how to say “for every”.

---

## The story

Some of the most interesting things in Acorn Village are about what is **not** there. The yellow
house is empty. Tom is too busy to eat any snack. Nobody, of course, likes broccoli. And Grandma
Rosie's parents live far away, so they are not in the family tree.

But a knowledge base only stores what **is** true. There is no fact that says “Tom likes nothing”.
So how can Prolog answer a question about something that was never written down? The same way SQL
does: it looks, finds nothing, and treats “nothing found” as the answer.


<a id="story-illustration"></a>

### The empty yellow cottage and what nobody has chosen

The yellow cottage has an address even while it has no residents. Broccoli has a colour even while it has no fans. What would Rosie have to look through to check each claim?

![The empty yellow cottage and what nobody has chosen](images/what-is-missing-in-the-village.webp)

The rules of this lesson are in [`lesson.pl`](lesson.pl), and the SQL twins are in
[`queries.sql`](queries.sql).

```console
$ swipl lessons/10-negation/lesson.pl
```

---

## 1. `\+` means “cannot be proved”

Put `\+` in front of a goal to ask *“is there no way to prove this?”*. Read it as “not provable”.

```prolog
?- \+ likes(tom, _).          % is there no food Tom likes?
true.

?- \+ likes(benny, _).        % is there no food Benny likes?
false.
```

`\+ G` runs `G`. If `G` finds even one answer, `\+ G` fails. If `G` finds none, `\+ G` succeeds.
That is precisely SQL's `NOT EXISTS` and Python's `not any(...)`:

```sql
SELECT NOT EXISTS (SELECT 1 FROM likes WHERE animal = 'tom');      -- 1
```

```python
not any(l.animal == "tom" for l in likes)                          # True
```

The name for this is **negation as failure**: “not” is computed by *failing* to find a proof.

> **Formally.** With $\theta$ ranging over substitutions (ways of filling in variables):
> $$\backslash\!+\, G \text{ succeeds} \iff \neg\exists\theta : KB \vdash G\theta$$

## 2. Negation in rules: the anti-join

Combine a positive goal that *chooses* a row with a negated goal that *checks* it, and you have the
anti-join every SQL programmer knows. Here are the four rules in `lesson.pl`:

```prolog
empty_house(House) :-            % houses where no animal lives
    house(House, _),
    \+ animal(_, _, _, House).

likes_nothing(Name) :-           % animals with no favourite food
    animal(Name, _, _, _),
    \+ likes(Name, _).

unloved_food(Food) :-            % foods nobody likes
    food(Food, _),
    \+ likes(_, Food).

oldest_generation(Name) :-       % animals whose parents are not in the village
    animal(Name, _, _, _),
    \+ parent(_, Name).
```

```sql
SELECT h.name FROM houses h
WHERE NOT EXISTS (SELECT 1 FROM animals a WHERE a.house = h.name);

SELECT a.name FROM animals a LEFT JOIN likes l ON l.animal = a.name
WHERE l.animal IS NULL;                       -- the same idea, LEFT JOIN style
```

```prolog
?- empty_house(H).
H = yellow_house.

?- likes_nothing(N).
N = tom.

?- unloved_food(F).
F = broccoli.

?- oldest_generation(N).
N = rosie ;
N = bruno.
```

`oldest_generation/1` is worth a second look. In SQL you would probably give every animal a
`parent_id` column and look for `parent_id IS NULL`. In Prolog the missing parent is simply a missing
fact, and the question is *“is there no `parent(_, Name)` fact?”*.

> **Formally.** With $\triangleright$ the anti-join (rows of $R$ that have no partner in $S$):
> $$R \triangleright S = R \setminus \pi_{R}(R \bowtie S) \qquad \mathit{emptyHouse} = \pi_{1}(\mathit{house}) \setminus \pi_{4}(\mathit{animal})$$

## 3. The closed world, and why Prolog has no NULL

Prolog makes one big assumption: **everything it cannot prove is false**. This is the
**closed-world assumption** (CWA), and you met it in lesson 01. A row missing from a SQL table works
the same way: `SELECT` does not find it, so as far as the query cares it does not exist.

There is a catch. `\+ likes(tom, honey)` does not mean *“Tom hates honey”*. It means *“nobody told
me Tom likes honey”*. If Tom secretly loves honey but nobody wrote the fact down, Prolog will still
say he doesn't. Negation as failure is about **the knowledge base**, not about the real world.

SQL has the CWA too, but it adds `NULL` with **three-valued logic**: every comparison is `TRUE`,
`FALSE` or `UNKNOWN`. That gives SQL a famous trap:

```sql
SELECT name FROM foods WHERE name NOT IN (SELECT food FROM likes);
-- broccoli

SELECT name FROM foods WHERE name NOT IN (SELECT food FROM likes UNION ALL SELECT NULL);
-- (no rows at all!)
```

One `NULL` in the list and `NOT IN` returns nothing, because `'broccoli' <> NULL` is `UNKNOWN`, and
`UNKNOWN` is not `TRUE`. Prolog has only two truth values, so this trap cannot happen. The price is
that Prolog cannot store “unknown” at all: if you need it, write it as data, e.g. `colour(tom, unknown)`,
or leave the fact out and accept that “unknown” reads as “no”.

| | SQL | Prolog |
| --- | --- | --- |
| missing row | not found by `SELECT` | not provable, so `false` |
| unknown value | `NULL`, with `UNKNOWN` truth | no such thing: a missing fact, or an atom you choose |
| truth values | `TRUE`, `FALSE`, `UNKNOWN` | `true`, `false` |

> **Formally.** The CWA, then SQL's three-valued `NOT IN`, with $u$ for `UNKNOWN`:
> $$KB \nvdash A \;\Longrightarrow\; \neg A$$
> $$x \;\texttt{NOT IN}\; S \;=\; \textstyle\bigwedge_{s \in S} (x \neq s), \qquad (x \neq \texttt{NULL}) = u, \qquad \text{true} \wedge u = u$$

## 4. The safety rule: bind first, then negate

Watch what happens if the negated goal comes **first**:

```prolog
?- animal(N, _, _, _), \+ likes(N, _).     % right
N = tom.

?- \+ likes(N, _), animal(N, _, _, _).     % wrong
false.
```

In the wrong version, `\+ likes(N, _)` runs while `N` is still unknown. So it asks *“is there no
animal that likes any food?”*. There obviously is, so it fails, and the whole query fails. It never
got a chance to look at Tom.

In SQL this is the difference between a **correlated** and an **uncorrelated** subquery:

```sql
-- correlated: checks each animal          -- uncorrelated: checks the whole table once
WHERE NOT EXISTS (SELECT 1 FROM likes      WHERE NOT EXISTS (SELECT 1 FROM likes)
                  WHERE animal = a.name)    -- "is likes empty?"  -> no rows
```

**The rule:** every variable in a negated goal must already have a value, except the `_`
don't-care ones that belong only to that goal. Put the goals that *choose* first, and the `\+` that
*checks* last.

SWI-Prolog can sometimes spot this for you. If a variable first appears inside `\+` in a file,
loading the file prints:

```
Warning: wrong.pl:2:
Warning:    Singleton variable in \+: Name
```

Treat that warning as “you negated before you chose”.

A second consequence: **`\+` never gives a variable a value.** It can only say yes or no.

```prolog
?- \+ likes(X, broccoli).
true.
```

`true`, but `X` has no value: there is nobody to name, because the answer is “nobody”. Python's
`not any(...)` is the same: it returns a `bool`, never *which* element.

> **Formally.** Let $\mathit{bound}$ be the variables that already have values when the goal runs, and
> $\mathit{local}(G)$ the anonymous variables used only inside $G$. Then:
> $$\backslash\!+\, G \text{ is safe} \iff \operatorname{vars}(G) \setminus \mathit{local}(G) \subseteq \mathit{bound}, \qquad \operatorname{vars}(G\theta_{\text{after}}) = \operatorname{vars}(G\theta_{\text{before}})$$

## 5. Three ways to say “not equal”

| Goal | Meaning | `tom` vs `rosie` | unbound `X` vs `rosie` |
| --- | --- | --- | --- |
| `A \= B` | “`A` and `B` **cannot** be made equal” (same as `\+ A = B`) | `true` | `false`: `X` *could* become `rosie` |
| `A \== B` | “`A` and `B` are not **identical right now**” (lesson 05) | `true` | `true`: `X` is not yet `rosie` |
| `dif(A, B)` | “`A` and `B` must **never** become equal”: a constraint that waits | `true` | waits, then checks when `X` gets a value |

```prolog
?- tom \= rosie.
true.

?- X \= rosie.
false.

?- dif(X, rosie), X = tom.
X = tom.

?- dif(X, rosie), X = rosie.
false.
```

`X \= rosie` fails because `X` and `rosie` *can* be unified, so by the safety rule it is the
wrong tool for an unbound `X`. `dif/2` is the declarative choice: it is remembered like a pending
`CHECK` constraint (or a JavaScript promise callback) and fires the moment `X` gets a value. In this
course you will mostly use `\==` after both sides are bound, as `sibling/2` did in lesson 04.

> **Formally.**
> $$A \mathbin{\backslash=} B \iff \neg\exists\theta : A\theta = B\theta \qquad\qquad \operatorname{dif}(A, B) \;\leadsto\; \text{constraint } A\theta_{\text{final}} \neq B\theta_{\text{final}}$$

## 6. “For every”: `forall/2`

*Which animals like every red food?* SQL has no `FOR ALL`, so it uses two `NOT EXISTS`, one
inside the other: *“there is no red food that this animal does not like”*. Prolog has `forall/2`:

```prolog
?- forall(food(F, red), likes(coco, F)).     % every red food, Coco likes it
true.

?- forall(food(F, red), likes(benny, F)).    % Benny doesn't like strawberries
false.
```

`forall(Condition, Action)` means: *for every way `Condition` can be true, `Action` is true too*.
It is Python's `all(...)`:

```python
all(likes("coco", f) for f in foods if f.colour == "red")
```

As a rule, from `lesson.pl`:

```prolog
likes_every_red_food(Name) :-
    animal(Name, _, _, _),
    forall(food(Food, red), likes(Name, Food)).
```

```prolog
?- likes_every_red_food(N).
N = coco.
```

```sql
SELECT a.name FROM animals a WHERE NOT EXISTS (
    SELECT 1 FROM foods f WHERE f.colour = 'red' AND NOT EXISTS (
        SELECT 1 FROM likes l WHERE l.animal = a.name AND l.food = f.name));
```

This query shape is called **relational division**: animals ÷ red foods.

**Vacuous truth.** If the condition never holds, `forall` is true, because there is nothing to
check:

```prolog
?- forall(food(F, purple), likes(tom, F)).   % there are no purple foods
true.
```

Tom “likes every purple food”, even though he likes nothing. Python agrees (`all([])` is `True`),
and so does the double `NOT EXISTS` in SQL. It surprises people, so keep it in mind whenever the
condition might be empty.

`forall/2` is itself built from negation, and like `\+` it never binds variables:
`forall(C, A)` is the same as `\+ (C, \+ A)`.

> **Formally.** With $\div$ the relational division:
> $$\forall x\,\big(C(x) \Rightarrow A(x)\big) \;\equiv\; \neg\exists x\,\big(C(x) \wedge \neg A(x)\big), \qquad \forall x \in \emptyset : A(x) \equiv \text{true}$$
> $$\mathit{likesEveryRedFood} = \mathit{likes} \div \pi_{1}\big(\sigma_{2 = \mathsf{red}}(\mathit{food})\big)$$

---

## Common mistakes

- **Negating too early.** `\+ likes(N, _), animal(N, ...)` asks about everyone at once. Choose first,
  negate last. The warning `Singleton variable in \+` is the compiler telling you this.
- **Expecting `\+` to name someone.** `\+ likes(X, broccoli)` succeeds without giving `X` a value.
- **Using `\=` with an unbound variable.** `X \= rosie` is `false` whenever `X` is unbound. Bind `X`
  first, or use `dif/2`.
- **Reading `\+` as “false in the world”.** It means “not in the knowledge base”.
- **Forgetting vacuous truth.** `forall` over an empty condition is `true`.
- **Translating SQL `NULL` literally.** Don't invent a `null` atom for every missing value. Leave the fact out.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| no such row | `NOT EXISTS (SELECT …)` | `\+ Goal` | $\neg\exists\theta : KB \vdash G\theta$ |
| anti-join | `LEFT JOIN … WHERE x IS NULL` | `R(X), \+ S(X)` | $R \triangleright S$ |
| unknown | `NULL`, three-valued logic | a missing fact (CWA) | $KB \nvdash A \Rightarrow \neg A$ |
| uncorrelated subquery | `NOT EXISTS (SELECT 1 FROM likes)` | `\+ likes(N, _)` with `N` unbound | unsafe: free variables |
| cannot unify | `a <> b` (sort of) | `A \= B` | $\neg\exists\theta : A\theta = B\theta$ |
| must differ | `CHECK (a <> b)` | `dif(A, B)` | constraint $A \neq B$ |
| for all | double `NOT EXISTS` | `forall(C, A)` | $\forall x\,(C \Rightarrow A)$ |
| relational division | double `NOT EXISTS` | `R(X), forall(S(Y), T(X, Y))` | $T \div S$ |

---

## Exercises

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/10-negation/exercises.pl
```

The exercises can use everything in [`lesson.pl`](lesson.pl). Stuck? Compare with
[`solutions.pl`](solutions.pl), but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 10.1 | ★ | `childless/1`: animals with no children. |
| 10.2 | ★ | `skips_carrots/1`: animals who do not like carrots. |
| 10.3 | ★★ | `no_red_food/1`: animals who like no red food. Negate a whole conjunction. |
| 10.4 | ★★ | `only_child/1`: has a parent here, but no brother or sister. |
| 10.5 | ★★★ | `food_only_children_like/1`: liked by someone, but by no grown-up. |
| 10.6 | ★★★ | `likes_all_parent_foods/1`: likes every food their parent likes. Watch out for vacuous truth. |

**Next:** [Lesson 11 — Control: cut, if-then-else, errors](../11-control/README.md)
