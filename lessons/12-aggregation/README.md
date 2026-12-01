# Lesson 12 — Collecting answers (≈ GROUP BY)

> **Part III · Working with knowledge** — lesson 12 of 16
> **SQL you already know:** `COUNT`, `SUM`, `MAX`, `AVG`, `GROUP BY`, `HAVING`, `DISTINCT`,
> `ORDER BY`, `LIMIT`, `OFFSET`, `GROUP_CONCAT`
> **From Java / JS / Go / Python:** list comprehensions, `collections.Counter`, `itertools.groupby`,
> `sorted(set(...))`, `islice`
> **You will learn:** how to turn many answers into one list, how to group, count, sum and find
> the oldest, how to sort and page through answers, and how to build answers that are lists and trees.

---

## The story

So far Prolog has answered one animal at a time: `Name = rosie ;`, `Name = tom ;`, … That is fine
for a chat. But the mayor of Acorn Village wants a **report**: *How many animals live here? How old
are the rabbits all together? Who is the oldest? How many live in each house? Which houses are
crowded?*

A report needs all the answers **at once**: gathered into a list, counted, added up, grouped. In SQL,
aggregate functions and `GROUP BY` do this. In Prolog, a handful of built-in predicates do.


<a id="story-illustration"></a>

### Grandma Rosie prepares a census of the four cottages

![Grandma Rosie prepares a census of the four cottages](images/village-census-report.webp)

The rules are in [`lesson.pl`](lesson.pl), and the SQL twins are in [`queries.sql`](queries.sql).

```console
$ swipl lessons/12-aggregation/lesson.pl
```

---

## 1. `findall/3`: collect every answer into a list

`findall(Template, Goal, List)` runs `Goal` to the end and puts one copy of `Template` per answer
into `List`:

```prolog
?- findall(Name, animal(Name, rabbit, _, _), Names).
Names = [rosie, tom, lily, benny, bella, coco].

?- findall(Name-Age, (animal(Name, _, Age, _), Age < 12), Kids).
Kids = [benny-11, bella-9, coco-6, teddy-7].
```

It is a Python list comprehension, with the `Goal` playing the `for … if …` part:

```python
names = [a.name for a in animals if a.kind == "rabbit"]
```

The template can be any term. `Name-Age` builds a pair: `-` here is just a two-argument term (lesson 05),
not subtraction.

Three things to remember:

- **No answers gives `[]`**, not failure: `findall(N, animal(N, cat, _, _), L)` gives `L = []`.
- **Duplicates stay** and the order is the order Prolog found them, like `SELECT` without
  `DISTINCT` or `ORDER BY`:

  ```prolog
  ?- findall(Food, likes(_, Food), Foods).
  Foods = [carrot, carrot, strawberry, carrot, apple, strawberry, apple, strawberry, honey, honey, apple].
  ```

- Variables that are not in the template (`_`, `Age` above) are **forgotten**. `findall` never groups.

> **Formally.** If $G$ has the answers $\theta_1, \dots, \theta_n$ in order, then:
> $$\mathit{findall}(T, G, L) \;\Longrightarrow\; L = [\,T\theta_1, \dots, T\theta_n\,], \qquad n = 0 \Rightarrow L = [\,]$$

## 2. `bagof/3` and `^`: GROUP BY

`bagof/3` looks like `findall/3`, but it treats every **free** variable, one that is neither in
the template nor marked with `^`, as a **GROUP BY column**. It gives one answer per group:

```prolog
?- bagof(Name, Kind^Age^animal(Name, Kind, Age, House), Names).
House = blue_house,
Names = [rosie, lily, coco] ;
House = green_house,
Names = [bruno, teddy] ;
House = red_house,
Names = [tom, benny, bella].
```

```sql
SELECT house, GROUP_CONCAT(name) FROM animals GROUP BY house;
```

Read `Kind^Age^Goal` as *“there exists some `Kind` and some `Age` such that `Goal`”*, or in SQL terms,
*“don't group by `Kind` or `Age`”*. Change which variables are marked and the groups change:

| Query | Grouped by | Groups |
| --- | --- | --- |
| `bagof(Name, Kind^Age^animal(Name, Kind, Age, House), L)` | `House` | 3 |
| `bagof(Name, Age^animal(Name, Kind, Age, House), L)` | `Kind`, `House` | 3: bear/green, rabbit/blue, rabbit/red |
| `bagof(Name, animal(Name, Kind, Age, House), L)` | `Kind`, `Age`, `House` | 8, one per animal: almost never what you want |

Unlike `findall`, **`bagof` fails when there are no answers**, the way `GROUP BY` over an empty
table returns no groups:

```prolog
?- bagof(Name, animal(Name, cat, _, _), Names).
false.
```

> **Formally.** Let $W$ be the free variables of the goal. `bagof` partitions the answers by the
> values of $W$, and yields one list per non-empty block:
> $$\mathit{bagof}(T, G, L) \;\Longrightarrow\; \text{for each } w : \; L_w = [\,T\theta \mid \theta \in \mathit{Ans}(G),\, W\theta = w\,] \neq [\,]$$

## 3. `setof/3`: DISTINCT + ORDER BY

`setof/3` is `bagof/3` followed by sorting and removing duplicates:

```prolog
?- setof(Food, Name^likes(Name, Food), Foods).
Foods = [apple, carrot, honey, strawberry].

?- setof(Kind, Name^Age^House^animal(Name, Kind, Age, House), Kinds).
Kinds = [bear, rabbit].
```

```sql
SELECT DISTINCT food FROM likes ORDER BY food;
```

```python
sorted({food for (_, food) in likes})
```

A neat trick: sort by age by putting the age **first** in a pair. Terms sort by their first argument,
then the next:

```prolog
?- setof(Age-Name, Kind^House^animal(Name, Kind, Age, House), ByAge).
ByAge = [6-coco, 7-teddy, 9-bella, 11-benny, 38-lily, 40-tom, 45-bruno, 70-rosie].
```

And grouping works as in `bagof`. Fans of each food, each list sorted:

```prolog
?- setof(Name, likes(Name, Food), Fans).
Food = apple,
Fans = [benny, coco, teddy] ;
Food = carrot,
Fans = [benny, lily, rosie] ;
Food = honey,
Fans = [bruno, teddy] ;
Food = strawberry,
Fans = [bella, coco, lily].
```

> **Formally.** With $\operatorname{sort}$ the standard order of terms:
> $$\mathit{setof}(T, G, L) \;\Longrightarrow\; L_w = \operatorname{sort}\big(\lbrace T\theta \mid \theta \in \mathit{Ans}(G),\, W\theta = w \rbrace\big)$$

## 4. `aggregate_all/3`: COUNT, SUM, MAX …

For a single number, `aggregate_all(Spec, Goal, Result)` is the direct translation of SQL's aggregate
functions. It never groups: it uses all the answers.

| Prolog | SQL | Village answer |
| --- | --- | --- |
| `aggregate_all(count, animal(_, _, _, _), N)` | `SELECT COUNT(*) FROM animals` | `N = 8` |
| `aggregate_all(sum(A), animal(_, rabbit, A, _), S)` | `SELECT SUM(age) … WHERE kind = 'rabbit'` | `S = 174` |
| `aggregate_all(max(A), animal(_, _, A, _), M)` | `SELECT MAX(age) FROM animals` | `M = 70` |
| `aggregate_all(min(A), animal(_, _, A, _), M)` | `SELECT MIN(age) FROM animals` | `M = 6` |
| `aggregate_all(bag(F), likes(lily, F), L)` | `SELECT food … WHERE animal = 'lily'` | `L = [carrot, strawberry]` |
| `aggregate_all(set(F), likes(_, F), L)` | `SELECT DISTINCT food … ORDER BY food` | `L = [apple, carrot, honey, strawberry]` |

`max(X, Witness)` also tells you **who** has the maximum, which SQL can only do with
`ORDER BY … LIMIT 1` or a subquery:

```prolog
?- aggregate_all(max(Age, Name), animal(Name, _, Age, _), max(Age, Name)).
Age = 70,
Name = rosie.
```

```sql
SELECT age, name FROM animals ORDER BY age DESC LIMIT 1;
```

**When there are no rows**, Prolog and SQL disagree. There are no cats in the village:

| | Prolog `aggregate_all` | SQL |
| --- | --- | --- |
| count | `0` | `COUNT(*)` = `0` |
| sum | `0` | `SUM(age)` = `NULL` |
| max / min | **fails** | `MAX(age)` = `NULL` |

```prolog
?- aggregate_all(sum(Age), animal(_, cat, Age, _), Sum).
Sum = 0.

?- aggregate_all(max(Age), animal(_, cat, Age, _), Max).
false.
```

There is no `avg`: compute it from `count` and `sum` (section 5).

> **Formally.** With $A = \mathit{Ans}(G)$ counted with repetitions (a bag):
> $$\mathrm{count} = \lvert A \rvert, \qquad \mathrm{sum}(X) = \textstyle\sum_{\theta \in A} X\theta, \qquad \mathrm{max}(X, W) = (X\theta^{*}, W\theta^{*}) \text{ with } \theta^{*} = \operatorname{argmax}_{\theta \in A} X\theta$$

## 5. `aggregate/3`: aggregates per group, and the empty-group question

`aggregate/3` is to `aggregate_all/3` what `bagof/3` is to `findall/3`: free variables become groups,
and `^` hides variables from grouping.

```prolog
?- aggregate(count, Name^likes(Name, Food), Fans).
Food = apple,
Fans = 3 ;
Food = carrot,
Fans = 3 ;
Food = honey,
Fans = 2 ;
Food = strawberry,
Fans = 3.
```

```sql
SELECT food, COUNT(*) FROM likes GROUP BY food;
```

Broccoli is missing. A plain `GROUP BY` over `likes` can't see a food with no rows in `likes`.
That's the same in both languages. So there are **two ways to group**, and you choose by asking
*“must empty groups appear?”*

**Plain GROUP BY: empty groups vanish.** Use `aggregate/3`. Several aggregates at once are written
as a term, e.g. `count-sum(Age)`:

```prolog
average_age(House, Average) :-
    aggregate(count-sum(Age), Name^Kind^animal(Name, Kind, Age, House),
              Residents-TotalAge),
    Average is TotalAge / Residents.

?- average_age(House, Avg).
House = blue_house,
Avg = 38 ;
House = green_house,
Avg = 26 ;
House = red_house,
Avg = 20.
```

**LEFT JOIN + GROUP BY: every group appears, empty ones with 0.** Let a *driver* goal produce the
groups, then call `aggregate_all/3` once per group:

```prolog
house_size(House, Residents) :-
    house(House, _),                                     % the driver: every house
    aggregate_all(count, animal(_, _, _, House), Residents).

?- house_size(House, N).
House = red_house,
N = 3 ;
House = blue_house,
N = 3 ;
House = green_house,
N = 2 ;
House = yellow_house,
N = 0.
```

```sql
SELECT h.name, COUNT(a.name)
FROM houses h LEFT JOIN animals a ON a.house = h.name
GROUP BY h.name;
```

**HAVING** is just one more goal after the aggregate:

```prolog
crowded_house(House) :-
    house_size(House, Residents),
    Residents >= 3.

?- crowded_house(House).
House = red_house ;
House = blue_house.
```

> **Formally.** With $\gamma_{g;\,f}(R)$ the grouping operator (group $R$ by $g$, apply $f$ to each group)
> and $\mathit{Houses} = \pi_{1}(\mathit{house})$:
> $$\mathit{averageAge} = \gamma_{\mathit{house};\,\mathrm{avg}(\mathit{age})}(\mathit{animal}), \qquad \mathit{houseSize}(h) = \big\lvert \lbrace a \mid \exists k, y : (a, k, y, h) \in \mathit{animal} \rbrace \big\rvert \;\; \forall h \in \mathit{Houses}$$
> $$\mathit{crowdedHouse} = \sigma_{\mathit{size} \ge 3}(\mathit{houseSize})$$

## 6. DISTINCT, ORDER BY, LIMIT, OFFSET on the answer stream

`library(solution_sequences)` (loaded automatically) wraps any goal and changes the **stream** of
answers it produces, *without* collecting them into a list first. Think of Python's generator tools:

| Prolog | SQL | Python |
| --- | --- | --- |
| `distinct(X, Goal)` | `SELECT DISTINCT` | skip already-seen values |
| `order_by([desc(X)], Goal)` | `ORDER BY x DESC` | `sorted(gen, key=..., reverse=True)` |
| `limit(N, Goal)` | `LIMIT n` | `islice(gen, n)` |
| `offset(K, Goal)` | `OFFSET k` | `islice(gen, k, None)` |

```prolog
?- distinct(Food, likes(_, Food)).
Food = carrot ;
Food = strawberry ;
Food = apple ;
Food = honey.

?- limit(3, order_by([desc(Age)], animal(Name, _, Age, _))).
Age = 70,
Name = rosie ;
Age = 45,
Name = bruno ;
Age = 40,
Name = tom.
```

`distinct` keeps the first-seen order. It does not sort, just like `SELECT DISTINCT` without `ORDER BY`.
Several sort keys go in the list, as in SQL: `order_by([asc(Kind), desc(Age)], animal(Name, Kind, Age, _))`.

**The wrapping order matters.** The outer wrapper sees what the inner one produces. SQL's
`LIMIT 2 OFFSET 1` (skip one, then take two) is `limit` *outside* `offset`:

```prolog
?- limit(2, offset(1, order_by([desc(Age)], animal(Name, _, Age, _)))).
Age = 45,
Name = bruno ;
Age = 40,
Name = tom.

?- offset(1, limit(2, order_by([desc(Age)], animal(Name, _, Age, _)))).
Age = 45,
Name = bruno.
```

The second query takes two (rosie, bruno), *then* skips one, so only bruno is left.

> **Formally.** For an answer sequence $\langle \theta_1, \theta_2, \dots \rangle$:
> $$\mathit{limit}(n) = \langle \theta_1, \dots, \theta_n \rangle, \qquad \mathit{offset}(k) = \langle \theta_{k+1}, \theta_{k+2}, \dots \rangle, \qquad \mathit{limit}(n) \circ \mathit{offset}(k) \neq \mathit{offset}(k) \circ \mathit{limit}(n)$$

## 7. Answers that are lists and trees

A SQL result is always a flat table. A Prolog answer can be **any term**, including a list or a
whole tree. This is where Prolog leaves SQL behind.

`children/2` gives one sorted list per parent:

```prolog
children(Parent, Children) :-
    setof(Child, parent(Parent, Child), Children).

?- children(Parent, Kids).
Parent = bruno,
Kids = [teddy] ;
Parent = lily,
Kids = [coco] ;
Parent = rosie,
Kids = [lily, tom] ;
Parent = tom,
Kids = [bella, benny].
```

```sql
SELECT parent, GROUP_CONCAT(child ORDER BY child) FROM parents GROUP BY parent;   -- a string, not a list
```

`family_tree/2` calls itself (recursion, lesson 08) and collects each level with `findall/3`. The
result is a **nested** term, like a JSON object, all in one answer:

```prolog
family_tree(Name, node(Name, Subtrees)) :-
    findall(Subtree,
            ( parent(Name, Child),
              family_tree(Child, Subtree)
            ),
            Subtrees).

?- family_tree(rosie, Tree).
Tree = node(rosie, [node(tom, [node(benny, []), node(bella, [])]), node(lily, [node(coco, [])])]).
```

```
            rosie
           /     \
         tom     lily
        /   \      |
    benny  bella  coco
```

In Python this would be nested dictionaries. In plain SQL there is no way to return it as a single
value.

> **Formally.** A tree is a term built by the recursive equation below, and it is one element of the
> answer set, where SQL would need one row per edge:
> $$\mathit{tree}(x) = \mathit{node}\big(x,\, [\,\mathit{tree}(c) \mid (x, c) \in \mathit{parent}\,]\big)$$

---

## Common mistakes

- **Forgetting `^` in `bagof`/`setof`.** Every unmarked variable becomes a group, so you get many
  tiny lists instead of one big one. If you want one list with no grouping at all, use `findall/3`.
- **Expecting `findall` to fail on no answers.** It gives `[]`. `bagof` and `setof` fail.
- **Expecting `max` on nothing to be `NULL`.** `aggregate_all(max(X), …)` fails when there are no
  answers. Check for that case, or use `count` first.
- **Losing empty groups.** `aggregate/3` and `bagof/3` skip groups with no rows. Drive the
  grouping from the “parent” table (`house/2`) and use `aggregate_all/3` per group.
- **Wrapping `limit` and `offset` the wrong way round.** `LIMIT n OFFSET k` is `limit(n, offset(k, G))`.
- **Reading `Name-Age` as arithmetic.** In a template, `-` just builds a pair.

## Summary

| Idea | SQL | Prolog | Python | Math |
| --- | --- | --- | --- | --- |
| all answers into a list | `SELECT x` (as an array) | `findall(X, G, L)` | `[x for … if …]` | $[T\theta_1, \dots, T\theta_n]$ |
| per group, fails if none | `GROUP BY` | `bagof(X, V^G, L)` | `itertools.groupby` | partition by $W$ |
| distinct and sorted | `SELECT DISTINCT … ORDER BY` | `setof(X, V^G, L)` | `sorted(set(...))` | $\operatorname{sort}(\lbrace T\theta \rbrace)$ |
| count | `COUNT(*)` | `aggregate_all(count, G, N)` | `len(...)` | $\lvert A \rvert$ |
| sum | `SUM(x)` | `aggregate_all(sum(X), G, S)` | `sum(...)` | $\sum X\theta$ |
| max / min | `MAX(x)` / `MIN(x)` | `aggregate_all(max(X), G, M)` | `max(...)` | $\max_{\theta} X\theta$ |
| who has the max | `ORDER BY x DESC LIMIT 1` | `aggregate_all(max(X, W), G, max(X, W))` | `max(..., key=...)` | $\operatorname{argmax}$ |
| aggregate per group | `GROUP BY` + aggregate | `aggregate(count, V^G, N)` | `Counter(...)` | $\gamma_{g;\,f}(R)$ |
| keep empty groups | `LEFT JOIN … GROUP BY` | driver goal + `aggregate_all` | loop over all keys | $\forall h \in \mathit{Houses}$ |
| filter groups | `HAVING` | a goal after the aggregate | `if` after counting | $\sigma(\gamma(R))$ |
| distinct stream | `DISTINCT` | `distinct(X, G)` | skip seen | first occurrences |
| sort stream | `ORDER BY` | `order_by([asc(X)], G)` | `sorted(...)` | permutation |
| page | `LIMIT n OFFSET k` | `limit(n, offset(k, G))` | `islice(gen, k, k+n)` | $\langle\theta_{k+1..k+n}\rangle$ |
| nested result | `GROUP_CONCAT`, `JSON_ARRAYAGG` | any term: lists, trees | nested dicts | recursive term |

---

## Exercises

<a id="exercise-12-2"></a>

### Counting fans of each food

Rosie sets out every food before counting its fans. In exercise 12.2, what should she enter if she reaches the end of the village list without finding a single fan for a food?

![Five foods laid out beside the blank census book](images/tally.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/12-aggregation/exercises.pl
```

The exercises can use everything in [`lesson.pl`](lesson.pl). Stuck? Compare with
[`solutions.pl`](solutions.pl), but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 12.1 | ★ | `rabbit_names/1`: all rabbit names in one list. |
| 12.2 | ★ | `food_fan_count/2`: fans per food, broccoli included with 0. |
| 12.3 | ★★ | `house_members/2`: sorted residents per house, using `^`. |
| 12.4 | ★★ | `street_population/2`: animals per street, each street once. |
| 12.5 | ★★ | `second_oldest/1`: `ORDER BY … LIMIT 1 OFFSET 1`. |
| 12.6 | ★★★ | `descendant_count/2`: how many descendants each animal has, using recursion from lesson 08. |

**Next:** [Lesson 13 — Changing the database (≈ INSERT / UPDATE / DELETE)](../13-updates/README.md)
