# Lesson 03 — Joins: combining facts (≈ JOIN)

> **Part I · The relational core** — lesson 3 of 16
> **SQL you already know:** `JOIN … ON`, self-joins, `OR`, `CROSS JOIN`, `SELECT` without `DISTINCT`
> **You will learn:** how one shared variable joins two tables, how to chain three or four tables,
> how to join a table with itself, how to say OR, and what the query optimiser no longer does for you.

---

## The story

Grandma Rosie wants to send every animal a postcard. The `animal/4` table tells her which **house**
each animal lives in, but the postman needs the **street**, and streets live in a different table,
`house/2`. In SQL she would write a `JOIN`. In Prolog she writes the two questions side by side and
lets one variable connect them.


<a id="story-illustration"></a>

### The post carrier matches each home to its street

![The post carrier matches each home to its street](images/postcard-delivery.webp)

All examples use only the village:

```console
$ swipl village/village.pl
```

---

## 1. A shared variable is a join

```prolog
?- animal(Name, _, _, House), house(House, Street).
Name = rosie,
House = blue_house,
Street = meadow_lane ;
Name = tom,
House = red_house,
Street = meadow_lane ;
...
Name = teddy,
House = green_house,
Street = river_road.
```

```sql
SELECT a.name, a.house, h.street
FROM animals a JOIN houses h ON h.name = a.house;
```

There is no `ON` and no `JOIN` keyword. The variable `House` appears in **both** goals. When
`animal/4` gives `House` a value, say `blue_house`, the second goal becomes
`house(blue_house, Street)`, and only the matching house row can answer it. **Writing the same
variable twice *is* the join condition.**

Read it as a story: *“find an animal and call its house House; then find the house called House and
tell me its Street.”*

> **Formally.** A shared variable is an equi-join on the positions where it appears:
> $$\texttt{?- } a(N,\_,\_,H),\ h(H,S) \;\mapsto\; \pi_{N,H,S}\big(\mathit{animal} \bowtie_{\mathit{animal}.4 = \mathit{house}.1} \mathit{house}\big)$$

## 2. Join and filter at once

A constant in a joined goal filters. Who lives on Meadow Lane?

```prolog
?- animal(Name, _, _, House), house(House, meadow_lane).
Name = rosie,
House = blue_house ;
Name = tom,
House = red_house ;
Name = lily,
House = blue_house ;
Name = benny,
House = red_house ;
Name = bella,
House = red_house ;
Name = coco,
House = blue_house ;
false.
```

```sql
SELECT a.name, a.house
FROM animals a JOIN houses h ON h.name = a.house
WHERE h.street = 'meadow_lane';
```

Who likes a red food? `likes/2` knows *who likes what*, `food/2` knows *what colour it is*:

```prolog
?- likes(Name, Food), food(Food, red).
Name = lily,
Food = strawberry ;
Name = benny,
Food = apple ;
Name = bella,
Food = strawberry ;
Name = coco,
Food = apple ;
Name = coco,
Food = strawberry ;
Name = teddy,
Food = apple.
```

```sql
SELECT l.animal, l.food
FROM likes l JOIN foods f ON f.name = l.food
WHERE f.colour = 'red';
```

> **Formally.** $\sigma_{\mathit{colour} = \mathsf{red}}(\mathit{likes} \bowtie \mathit{food})$, or as a set
> comprehension: $\lbrace (n, f) \mid (n, f) \in \mathit{likes} \wedge (f, \mathsf{red}) \in \mathit{food} \rbrace$.

## 3. Three and four tables

Keep chaining goals; each shared variable is one more join. Which foods do the animals on River Road
like?

```prolog
?- house(House, river_road), animal(Name, _, _, House), likes(Name, Food).
House = green_house,
Name = bruno,
Food = honey ;
House = green_house,
Name = teddy,
Food = honey ;
House = green_house,
Name = teddy,
Food = apple ;
false.
```

```sql
SELECT h.name, a.name, l.food
FROM houses h
JOIN animals a ON a.house = h.name
JOIN likes   l ON l.animal = a.name
WHERE h.street = 'river_road';
```

Four tables: red foods liked by rabbits who live on Meadow Lane:

```prolog
?- animal(Name, rabbit, _, House), house(House, meadow_lane),
   likes(Name, Food), food(Food, red).
Name = lily,
House = blue_house,
Food = strawberry ;
Name = benny,
House = red_house,
Food = apple ;
Name = bella,
House = red_house,
Food = strawberry ;
Name = coco,
House = blue_house,
Food = apple ;
Name = coco,
House = blue_house,
Food = strawberry.
```

A query may span several lines. Prolog waits until it sees the full stop.

> **Formally.** Joins chain:
> $\mathit{house} \bowtie \mathit{animal} \bowtie \mathit{likes} \bowtie \mathit{food}$,
> and since $\bowtie$ is associative and commutative (on sets), the result does not depend on how you
> bracket it.

## 4. A table joined with itself

Who lives in the same house as Benny? Use `animal/4` **twice**, with different variables for the two
animals and the same variable for the house:

```prolog
?- animal(benny, _, _, House), animal(Other, _, _, House), Other \== benny.
House = red_house,
Other = tom ;
House = red_house,
Other = bella.
```

```sql
SELECT b.house, o.name
FROM animals b JOIN animals o ON o.house = b.house
WHERE b.name = 'benny' AND o.name <> 'benny';
```

SQL needs the aliases `b` and `o` to tell the two copies apart. Prolog doesn't need aliases: the two
goals are already separate, and the variables say which values must match.

Who is Coco's grandparent? A parent of a parent, so `parent/2` joined with itself:

```prolog
?- parent(Grandma, Parent), parent(Parent, coco).
Grandma = rosie,
Parent = lily ;
false.
```

```sql
SELECT p1.parent, p1.child
FROM parents p1 JOIN parents p2 ON p2.parent = p1.child
WHERE p2.child = 'coco';
```

> **Formally.** A self-join uses two renamed copies of one relation:
> $\rho_{p_1}(\mathit{parent}) \bowtie_{p_1.2 = p_2.1} \rho_{p_2}(\mathit{parent})$.
> In Prolog, renaming is free: every goal gets its own variables.

## 5. OR: the semicolon `;`

A comma means AND. A **semicolon** means OR. Who lives in the red house *or* the green house?

```prolog
?- animal(Name, _, _, House), (House = red_house ; House = green_house).
Name = tom,
House = red_house ;
Name = benny,
House = red_house ;
Name = bella,
House = red_house ;
Name = bruno,
House = green_house ;
Name = teddy,
House = green_house.
```

```sql
SELECT name, house FROM animals WHERE house = 'red_house' OR house = 'green_house';
```

(`House = red_house` uses `=`, unification. With `House` already bound it acts as a test, like
`==`. Lesson 05 explains `=` fully.)

**The brackets matter.** `,` binds tighter than `;`, exactly as `AND` binds tighter than `OR` in SQL.
Without brackets the query means something else:

```prolog
?- animal(Name, _, _, House), House = red_house ; House = green_house.
Name = tom,
House = red_house ;
Name = benny,
House = red_house ;
Name = bella,
House = red_house ;
House = green_house.
```

Prolog read it as `(animal(...), House = red_house) ; (House = green_house)`. The last answer comes
from the right-hand side alone, which never looks at `animal/4`, so `Name` is left empty. SQL has the
same trap: `WHERE a AND b OR c` means `(a AND b) OR c`.

> **Formally.** $\sigma_{p \vee q}(R) = \sigma_p(R) \cup \sigma_q(R)$, and precedence is
> $\wedge$ before $\vee$: $a \wedge b \vee c \equiv (a \wedge b) \vee c$.

## 6. No shared variable: a cross join

If two goals share **no** variable, every answer of the first is combined with every answer of the
second, which is SQL's `CROSS JOIN`:

```prolog
?- house(House, meadow_lane), food(Food, red).
House = red_house,
Food = apple ;
House = red_house,
Food = strawberry ;
House = blue_house,
Food = apple ;
House = blue_house,
Food = strawberry.
```

```sql
SELECT h.name, f.name FROM houses h CROSS JOIN foods f
WHERE h.street = 'meadow_lane' AND f.colour = 'red';
```

Sometimes that is what you want (lesson 15 builds a puzzle solver on it). More often it is a
**typo**: you meant to share a variable but spelled it two ways (`House` and `Huose`). In a file,
Prolog then warns `Singleton variables: [Huose]`. Read that warning as “you probably forgot a join”.

> **Formally.** $R \times S$, with $\lvert R \times S \rvert = \lvert R \rvert \cdot \lvert S \rvert$. Here $2 \cdot 2 = 4$.

## 7. Joins repeat answers

Hide the food and ask only *who* likes something red. A variable starting with `_` is hidden from the
answer:

```prolog
?- likes(Name, _Food), food(_Food, red).
Name = lily ;
Name = benny ;
Name = bella ;
Name = coco ;
Name = coco ;
Name = teddy.
```

Coco appears **twice**, because she likes two red foods: there are two ways to prove the query for her.
SQL does exactly the same without `DISTINCT`:

```sql
SELECT l.animal FROM likes l JOIN foods f ON f.name = l.food WHERE f.colour = 'red';
-- coco appears twice here too
```

Prolog gives you **one answer per proof**, not one answer per distinct value. Lesson 12 shows
`distinct/2` and `setof/3`, the Prolog versions of `SELECT DISTINCT`.

> **Formally.** Prolog and SQL both use **bag** (multiset) semantics: projection keeps multiplicities.
> $\pi_{\mathit{Name}}$ of the 6 rows above is the bag
> $\lbrace\!\lbrace \mathsf{lily}, \mathsf{benny}, \mathsf{bella}, \mathsf{coco}, \mathsf{coco}, \mathsf{teddy} \rbrace\!\rbrace$, not a set.

## 8. Goal order: same answers, different work

These two queries give the same answers, in a different order:

```prolog
?- animal(Name, _, _, House), house(House, river_road).
Name = bruno,
House = green_house ;
Name = teddy,
House = green_house.

?- house(House, river_road), animal(Name, _, _, House).
House = green_house,
Name = bruno ;
House = green_house,
Name = teddy ;
false.
```

The first visits all 8 animals and checks each one's street. The second finds the 2 houses on River
Road first, then looks up only their residents. Counting the work with `statistics(inferences, N)`,
the first takes 20 inferences and the second 14.

In SQL, the **query optimiser** chooses the join order for you. **Prolog has no optimiser: it runs
the goals left to right, exactly as written.** So:

- For pure lookups like these, the order never changes *which* answers you get, only their order and
  the amount of work. Put the most selective goal (the one with the most constants) first.
- For goals that *test* rather than *look up* (`<`, `\==`, …), order also decides whether the query
  works at all. That was lesson 02's `Arguments are not sufficiently instantiated`.

Lesson 06 shows exactly how Prolog walks through the goals.

> **Formally.** For pure goals, conjunction is commutative in meaning, so the answer *sets* agree:
> $\lbrace\theta \mid A \wedge B\rbrace = \lbrace\theta \mid B \wedge A\rbrace$.
> The answer *sequence* and the cost follow the text, left to right.

## 9. Variables that only connect

In the River Road query above, `House` is shown in the answer, but you didn't really want it: it
only connects `house/2` to `animal/4`. Logically it is an **“there exists”** variable: *Name lives on
River Road if there exists a House such that Name lives in House and House is on River Road.*
This matters in lesson 04, where rules hide such variables automatically.

```prolog
?- house(_House, river_road), animal(Name, _, _, _House).
Name = bruno ;
Name = teddy ;
false.
```

That query prints only `Name`. In SQL this is a joined column you didn't put in the `SELECT` list.

> **Formally.** Writing $r$ for the atom `river_road`:
> $\lbrace n \mid \exists h.\ \mathit{house}(h, r) \wedge \mathit{animal}(n, \_, \_, h) \rbrace$.

---

## Common mistakes

- **Two spellings of one variable.** `animal(N, _, _, House), house(Houes, S)` is a cross join, not
  a join. Watch for singleton warnings.
- **Missing brackets around `;`.** `A, B ; C` means `(A, B) ; C`. When in doubt, bracket the OR.
- **Forgetting `Other \== benny` in a self-join.** Benny is in his own house, so he matches himself.
- **Surprised by duplicates.** One answer per proof. Use `distinct/2` (lesson 12) when you want
  distinct values.
- **Expecting an optimiser.** Put the goal with the most constants first.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| inner join | `JOIN h ON h.name = a.house` | share a variable: `animal(N,_,_,H), house(H,S)` | $R \bowtie S$ |
| join + filter | `... WHERE h.street = 'x'` | a constant in a joined goal | $\sigma(R \bowtie S)$ |
| many tables | `JOIN … JOIN … JOIN` | more goals, more shared variables | $R \bowtie S \bowtie T$ |
| self-join | aliases `p1`, `p2` | the same predicate twice, different variables | $\rho_1(R) \bowtie \rho_2(R)$ |
| OR | `OR` | `;` inside brackets | $\vee$, $\cup$ |
| cross join | `CROSS JOIN` | goals with no shared variable | $R \times S$ |
| duplicates | no `DISTINCT` | one answer per proof | bag semantics |
| join order | optimiser decides | you decide: left to right | |
| connecting column | joined but not selected | `_House` or a body-only variable | $\exists$ |

The SQL for this lesson is in [`queries.sql`](queries.sql).

---

## Exercises

<a id="exercise-3-6"></a>

### Across the garden fence

Tom and Benny wave from the red house. Rosie waves back from the blue house. For exercises 3.3 and 3.6, look at what each pair shares. Which question needs the house, and which also needs the street?

![Tom and Benny greet Rosie across two gardens on Meadow Lane](images/neighbours.webp)

As in lesson 02, write each query in the body of the rule, in place of `fail`.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/03-joins/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 3.1 | ★ | Every animal with the street it lives on. |
| 3.2 | ★ | Who likes carrots, and in which house they live. |
| 3.3 | ★★ | Housemates: two *different* animals in the same house. |
| 3.4 | ★★ | The foods liked on River Road, duplicates and all. |
| 3.5 | ★★★ | Cousins: children of two different siblings. |
| 3.6 | ★★★ | Street neighbours: same street, different house. |

Stuck? Compare with [`solutions.pl`](solutions.pl), but only after a real attempt.

**Next:** [Lesson 04 — Rules: saved queries (≈ CREATE VIEW)](../04-rules/README.md)
