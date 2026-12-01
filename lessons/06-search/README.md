# Lesson 06 — How Prolog searches: backtracking

> **Part II · How Prolog thinks** — lesson 6 of 16
> **SQL you already know:** `EXPLAIN`, join order, `STRAIGHT_JOIN`, a cursor
> **From Java / JS / Go / Python:** nested `for` loops, generators and `yield`, `next()`
> **You will learn:** the exact order in which Prolog tries things, what backtracking is, the
> four-port box model, how to watch a query run with the tracer, and why the order of your clauses
> and goals decides the order of answers, the speed and even whether a query ever finishes.

---

## The story

Teddy wants an apple-eating friend from his own family. He does not think hard. He just goes
through his list: *“Bears… first bear is Papa Bruno. Does Bruno like apples? No. **Go back.** Next
bear: me, Teddy. Do I like apples? Yes!”*

That *“go back and try the next one”* is **backtracking**, and it is the whole engine of Prolog. A SQL
database hides how it finds rows: the optimizer picks a plan and you never see it. Prolog shows you
everything, and **the plan is the order in which you wrote your code**.


<a id="story-illustration"></a>

### Teddy checks the bears for an apple-loving friend

![Teddy checks the bears for an apple-loving friend](images/teddy-searches-for-a-snack.webp)

Load the lesson's rules (they also load the village):

```console
$ swipl lessons/06-search/lesson.pl
```

---

## 1. The search rule: left to right, top to bottom, depth first

Prolog follows three simple rules, always:

1. **Goals left to right.** In `?- A, B, C.` it solves `A` first, then `B`, then `C`.
2. **Clauses top to bottom.** To solve a goal it tries the matching facts and rules in the order
   they appear in the file.
3. **Depth first.** It follows one choice all the way down before trying the next choice.

So this query

```prolog
?- animal(N, bear, _, _), likes(N, apple).
N = teddy.
```

runs like two nested loops. In Python:

```python
for (n, kind, age, house) in animals:        # goal 1, rows top to bottom
    if kind != "bear":
        continue
    for (who, food) in likes:                # goal 2, only reached with n bound
        if who == n and food == "apple":
            print(n)
```

In SQL terms, Prolog always runs as if you had written MySQL's `STRAIGHT_JOIN`: *join the tables in
exactly the order I listed them*. The optimizer never reorders anything.

> **Formally.** One step of SLD resolution: take the *leftmost* goal, find a clause whose head
> unifies with it (top to bottom), and replace the goal by that clause's body.
> $$\frac{\leftarrow G_1, G_2, \dots, G_n \qquad H \leftarrow B_1, \dots, B_m \qquad \theta = \operatorname{mgu}(G_1, H)}{\leftarrow (B_1, \dots, B_m, G_2, \dots, G_n)\,\theta}$$
> Here $\theta$ is the variable binding that makes $G_1$ and $H$ equal (lesson 05). A fact is a
> clause with $m = 0$, so it simply removes $G_1$.

## 2. Choice points and backtracking

When a goal has *more than one* matching clause, Prolog takes the first and leaves a bookmark
behind, called a **choice point**. If something later fails, Prolog **backtracks**: it goes back to
the most recent bookmark, undoes the bindings made since then, and tries the next clause.

When you press `;` at the prompt, you ask for exactly that: *pretend this answer failed, and
backtrack for another one*.

```prolog
?- parent(rosie, X).
X = tom ;
X = lily.
```

Prolog printed `X = lily.` with a full stop and did not wait. It knew there were no more `rosie`
rows, so no choice point was left.

The best analogy is a **generator**. A Prolog query behaves like a Python generator or a JS
`function*`. Each answer is a `yield`, and `;` is `next()`:

```python
def grandchildren_of_rosie():
    for (p, c) in parents:            # parent(rosie, C)
        if p == "rosie":
            for (p2, g) in parents:   # parent(C, G)
                if p2 == c:
                    yield (c, g)      # an answer; ';' resumes right here

gen = grandchildren_of_rosie()
next(gen)    # ('tom', 'benny')
next(gen)    # ('tom', 'bella')
```

SQL's nearest cousin is a **cursor**: rows are produced one at a time, on demand, and you fetch the
next one when you want it.

Where the analogy breaks: when a Python loop moves on, it does not undo anything. When Prolog
backtracks, it **un-binds** every variable bound since the choice point, as if those bindings never
happened.

> **Formally.** A query denotes a *lazy sequence* of answer substitutions, produced in search order:
> $$\texttt{?- } Q \;\mapsto\; \langle \theta_1, \theta_2, \theta_3, \dots \rangle, \qquad \texttt{;} \;\equiv\; \text{demand } \theta_{k+1}$$

## 3. Drawing the search tree

Every query has a **search tree**. Each node is “the goals still to solve”. Each branch is one
clause that matched. Prolog walks the tree **depth first, left branch first**:

```
?- animal(N, bear, _, _), likes(N, apple).
│
├── row 7 matches:  N = bruno
│     └── ?- likes(bruno, apple).     no such row  →  ✘ fail, go back up
│
└── row 8 matches:  N = teddy
      └── ?- likes(teddy, apple).     row found    →  ✔ answer N = teddy
```

A tree with more than one answer, the grandchildren of Rosie:

```
?- parent(rosie, C), parent(C, G).
│
├── C = tom
│     └── ?- parent(tom, G).
│           ├── G = benny   ✔ 1st answer
│           └── G = bella   ✔ 2nd answer
│
└── C = lily
      └── ?- parent(lily, G).
            └── G = coco    ✔ 3rd answer
```

> **Formally.** Prolog performs a depth-first, left-to-right (pre-order) traversal of the search tree.
> The answers are the success leaves, in left-to-right order:
> $$\mathit{answers}(Q) = \langle\, \ell \mid \ell \text{ a success leaf of } T_Q,\ \text{in pre-order} \,\rangle$$

## 4. The box model: four ports

To follow a run, picture every goal as a **box with four doors**, called *ports*:

```
            +----------------------+
   Call --->|                      |---> Exit
            |   likes(N, apple)    |
   Fail <---|                      |<--- Redo
            +----------------------+
```

| Port | Meaning | Generator cousin |
| --- | --- | --- |
| **Call** | Prolog enters the goal for the first time | the first `next(gen)` |
| **Exit** | the goal succeeded, maybe with new bindings | a `yield` |
| **Redo** | backtracking came back: “give me another answer” | a later `next(gen)` |
| **Fail** | no (more) answers | `StopIteration` |

> **Formally.** Each box is a little state machine. From Call or Redo, the next port is Exit if
> another answer exists and Fail otherwise:
> $$\text{Call},\ \text{Redo} \;\longrightarrow\; \begin{cases} \text{Exit} & \text{if another answer exists} \\ \text{Fail} & \text{otherwise} \end{cases}$$

## 5. Watching it run: the tracer

`trace.` switches on the tracer for the next query. Interactively it stops at every port and waits.
Press **Enter** to *creep* to the next port. To print the whole run without stopping, unleash the
ports first. This output is real:

```prolog
?- leash(-all), trace, (animal(N, bear, _, _), likes(N, apple)).
   Call: (12) animal(_2870, bear, _2874, _2876)
   Exit: (12) animal(bruno, bear, 45, green_house)
   Call: (12) likes(bruno, apple)
   Fail: (12) likes(bruno, apple)
   Redo: (12) animal(_2870, bear, _2874, _2876)
   Exit: (12) animal(teddy, bear, 7, green_house)
   Call: (12) likes(teddy, apple)
   Exit: (12) likes(teddy, apple)
```

Read it as a story: *call `animal`, exit with bruno, call `likes(bruno, apple)`, fail, so redo `animal`,
exit with teddy, call `likes(teddy, apple)`, exit: success.* The `_2870` is Prolog's internal name for
the still-unbound `N`. The `(12)` is the depth, meaning how deeply nested the call is.

Here is the grandchildren query again, asking for *all* answers (the `findall/3` wrapper lines are
left out). Watch the `Redo` lines walk the tree from section 3:

```
   Call: (17) parent(rosie, _2870)
   Exit: (17) parent(rosie, tom)
   Call: (17) parent(tom, _2872)
   Exit: (17) parent(tom, benny)
   Redo: (17) parent(tom, _2872)
   Exit: (17) parent(tom, bella)
   Redo: (17) parent(rosie, _2870)
   Exit: (17) parent(rosie, lily)
   Call: (17) parent(lily, _2872)
   Exit: (17) parent(lily, coco)
```

There is **no** `Redo` of `parent(tom, _)` after `bella`. SWI-Prolog indexes facts (much like a
database index on a column), saw that bella was Tom's last child, and left no choice point.

Tracer keys you will use most:

| Key | Name | Does |
| --- | --- | --- |
| Enter / `c` | creep | go to the next port |
| `s` | skip | run this whole goal without showing its inside |
| `l` | leap | run until the next *spy point* |
| `f` | fail | make this goal fail now |
| `r` | retry | start this goal again |
| `a` | abort | stop the query, back to `?-` |
| `h` | help | list every key |

Switching it off: `notrace.` stops tracing, and `nodebug.` also leaves debug mode. To stop only at
one predicate, `spy(likes/2).` sets a *spy point*, and `nospyall.` removes them all.

**Practise on the official demo.** SWI-Prolog's own tracer tutorial is in
[`official/trace.pl`](../../official/trace.pl): a little route planner with three guided exercises
(the four ports, searching a large trace, the exception port). Run `swipl official/trace.pl` and
follow the comment at the top of the file.

> **Formally.** A trace is the sequence of port events $\langle (p_i, d_i, g_i) \rangle$ with port
> $p_i \in \lbrace \text{Call}, \text{Exit}, \text{Redo}, \text{Fail} \rbrace$, depth $d_i \in \mathbb{N}$
> and goal instance $g_i$. It is the search tree's traversal, written out.

## 6. Clause order decides answer order

`lesson.pl` defines `treat/2` with the bear clause first:

```prolog
treat(Name, honey)  :- animal(Name, bear, _, _).
treat(Name, carrot) :- animal(Name, rabbit, _, _).
```

```prolog
?- treat(Name, Snack).
Name = bruno,
Snack = honey ;
Name = teddy,
Snack = honey ;
Name = rosie,
Snack = carrot ;
...
```

Swap the two clauses and the rabbits come first. SQL makes **no** promise about row order without
`ORDER BY`. Prolog makes a firm one: answers come in search order, and you control it with the
layout of your file. (When you want a *sorted* result, use `order_by/2` or `sort/4`; see lessons 09
and 12.)

> **Formally.** Number each branch by its clause index. Answers come out in *lexicographic* order of
> their branch paths: $\langle i_1, i_2, \dots \rangle \prec \langle j_1, j_2, \dots \rangle$.

## 7. Goal order decides the cost

The same question can be asked in two orders. Both rules below find Rosie's grandchildren:

```prolog
grandparent_slow(G, C) :-              grandparent_fast(G, C) :-
    animal(G, _, _, _),                    parent(G, P),
    animal(C, _, _, _),                    parent(P, C).
    parent(G, P),
    parent(P, C).
```

`grandparent_slow/2` first builds all $8 \times 8 = 64$ pairs of animals and only then checks them. In
SQL, that is a `CROSS JOIN` followed by a `WHERE`. `grandparent_fast/2` follows the links directly.
`lesson.pl` has a helper, `inferences/2`, that counts the work needed to find all answers:

```prolog
?- inferences(grandparent_slow(_, _), N).
N = 125.

?- inferences(grandparent_fast(_, _), N).
N = 10.
```

Same answers, **over 12 times** less work. A SQL database would have found the fast plan by itself
(`EXPLAIN` shows the plan it chose). Prolog will not. Two rules of thumb:

- **Put the most selective goal first**: the one with the fewest answers, or with constants in it.
- **Test as early as possible**: put a check right after the goal that binds its variables, not at
  the end.

> **Formally.** Let $s_i$ be the number of answers goal $G_i$ yields per call, given the bindings to
> its left. The number of calls made by the conjunction $G_1, \dots, G_n$ is
> $$\mathit{calls} = \sum_{k=1}^{n} \prod_{i=1}^{k-1} s_i,$$
> so small $s_i$ early (selective goals, early tests) shrink every later product. Worst case,
> with no indexing: $\prod_i \lvert R_i \rvert$, the full cross product.

## 8. Goal order decides termination

`between(Low, High, N)` generates the integers from `Low` to `High` (lesson 07). `High` may be `inf`.
Here are the same two goals in two orders:

```prolog
?- between(1, 3, N), between(1, inf, N).
N = 1 ;
N = 2 ;
N = 3.
```

```prolog
?- between(1, inf, N), between(1, 3, N).
N = 1 ;
N = 2 ;
N = 3 ;
                 ← waits forever: it tries 4, 5, 6, ... and every one fails
```

The first query finishes: the finite generator runs first, and `between(1, inf, N)` with `N` already
known is just a test. The second query never finishes after the third answer. Depth first means it
keeps walking down an **infinite branch** that contains no more answers. Python would do the same
with `itertools.count()`:

```python
for n in itertools.count(1):    # never ends
    if 1 <= n <= 3:
        yield n
```

When a query hangs, press **Ctrl-C**, then `a` to abort. In code, you can put a time limit on a goal:

```prolog
?- catch(call_with_time_limit(1, findall(N, (between(1, inf, N), N < 3), L)), E, true).
E = time_limit_exceeded.
```

Lesson 08 shows the most common infinite branch of all, a rule that calls itself first (*left
recursion*), and how `:- table` fixes it.

> **Formally.** Depth-first search is *incomplete*: an infinite branch to the left of an answer
> hides that answer forever, and an infinite branch after the last answer means `;` never says
> `false`. Asking for all answers terminates exactly when the search tree is finite:
> $$Q \text{ terminates} \iff \lvert T_Q \rvert < \infty$$

---

## Common mistakes

- **Expecting an optimizer.** Prolog runs your goals exactly in the order written. A slow query
  is usually a badly ordered one.
- **Testing too late.** `animal(A,_,_,_), animal(B,_,_,_), ..., A \== B` checks a condition only after
  building every pair. Move the test up to just after its variables are bound.
- **Unbounded generators first.** `between(1, inf, N)` or any infinite producer before a filter
  makes `;` hang after the last real answer.
- **Relying on SQL habits about order.** In Prolog, answer order is defined by clause order and is
  part of your program's meaning.
- **Forgetting that backtracking undoes bindings.** After `;`, every variable bound since the last
  choice point is unbound again.

## Summary

| Idea | SQL | Prolog | Java / JS / Go / Python | Math |
| --- | --- | --- | --- | --- |
| execution plan | chosen by the optimizer, shown by `EXPLAIN` | the order you wrote the goals | your loop nesting | SLD: leftmost goal, first clause |
| join order | free, unless `STRAIGHT_JOIN` | fixed, left to right | outer loop first | $G_1, \dots, G_n$ in order |
| next row | cursor `FETCH` | `;` / backtracking | `next(gen)` | $\theta_{k+1}$ |
| alternative left | (hidden) | choice point | a paused generator | an unexplored branch |
| result order | undefined without `ORDER BY` | clause order, top to bottom | iteration order | lexicographic in branch paths |
| cost | rows examined | inferences | loop iterations | $\sum_k \prod_{i<k} s_i$ |
| never finishes | (recursion limit) | infinite branch | `while True` | $\lvert T_Q \rvert = \infty$ |

---

## Exercises

<a id="exercise-6-2"></a>

### The bedtime story

The children gather for the first reading. The grown-ups will have their turn afterwards. In exercise 6.2, imagine calling the listeners one by one. What determines the order within each group?

![Grandma Rosie opens her book for Benny, Bella, Coco and Teddy](images/bedtime.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/06-search/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 6.1 | ★ | Predict, without running it, the answer order of `?- likes(Name, carrot).` |
| 6.2 | ★★ | Use clause order to list the children first, then the grown-ups. |
| 6.3 | ★★ | Reorder goals: find honey-loving housemates with at most half the work. |
| 6.4 | ★★ | Count what backtracking really produces, and keep each pair only once. |
| 6.5 | ★★★ | List animals youngest first using a generator, and make sure it **terminates**. |

**Next:** [Lesson 07 — Arithmetic](../07-arithmetic/README.md)
