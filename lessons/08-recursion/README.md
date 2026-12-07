# Lesson 08 — Recursion (≈ `WITH RECURSIVE`)

> **Part II · How Prolog thinks** — lesson 8 of 22
> **SQL you already know:** `WITH RECURSIVE`, `UNION` vs `UNION ALL`, a depth column
> **From Java / JS / Go / Python:** recursive functions, `yield from`, `@functools.cache`, `for` loops
> **You will learn:** how a rule can use itself, why every recursion needs a base case and a
> shrinking step, why *left* recursion loops, how `:- table` fixes it and handles cycles, how to
> count while recursing, how two rules can call each other, and how recursion replaces loops.

---

## The story

Little Coco asks: *“Who are my ancestors? My mum, and my mum's mum, and **her** mum…”* Grandma Rosie
smiles: *“An ancestor is your parent, or an ancestor of your parent.”*

Rosie has just defined a word **using the word itself**. That is not a trick. It works because each
time you use the definition you move one generation up, and the family tree does not go up forever.
Defining something in terms of a smaller version of itself is **recursion**. Prolog has no loops,
so recursion is how it repeats things.


<a id="story-illustration"></a>

### Coco follows her family story and a secret goes around

Coco can follow two kinds of connection here. In the family album, she goes from herself to her mum Lily, then to Grandma Rosie. Later, in the gossip example, a secret can travel back to an animal who has already heard it.

![Coco follows her family story and a secret goes around](images/coco-family-and-gossip.webp)

```console
$ swipl lessons/08-recursion/lesson.pl
```

---

## 1. A rule that calls itself

Rosie's sentence, word for word, is two clauses:

```prolog
ancestor(Ancestor, Descendant) :-          % an ancestor is your parent ...
    parent(Ancestor, Descendant).
ancestor(Ancestor, Descendant) :-          % ... or an ancestor of your parent
    parent(Ancestor, Child),
    ancestor(Child, Descendant).
```

- The first clause is the **base case**. It answers directly, without recursion.
- The second clause is the **recursive case**. It does one step (`parent`) and hands the rest of the
  problem to `ancestor` again.

```prolog
?- ancestor(Who, coco).
Who = lily ;
Who = rosie ;
false.

?- ancestor(rosie, Who).
Who = tom ;
Who = lily ;
Who = benny ;
Who = bella ;
Who = coco ;
false.
```

SQL needs a special form for this, `WITH RECURSIVE`, and it has exactly the same two parts:

```sql
WITH RECURSIVE ancestors (ancestor, descendant) AS (
    SELECT parent, child FROM parents                    -- base case
    UNION ALL
    SELECT p.parent, a.descendant                        -- recursive case
    FROM parents p JOIN ancestors a ON a.ancestor = p.child
)
SELECT ancestor FROM ancestors WHERE descendant = 'coco';
```

In Python, a recursive generator behaves the same way. It even gives the answers in the same order,
because it tries clause 1 for every row before clause 2:

```python
def descendants(a):
    for (p, c) in parents:              # clause 1: my children
        if p == a:
            yield c
    for (p, c) in parents:              # clause 2: my children's descendants
        if p == a:
            yield from descendants(c)
```

> **Formally.** `ancestor` is the *transitive closure* $R^{+}$ of the parent relation $R$, which is all
> chains of one or more parent steps. The two clauses are its defining equation:
> $$R^{+} = \bigcup_{n \ge 1} R^{n}, \qquad\qquad T = R \,\cup\, (R \circ T)$$
> where $(a, d) \in R \circ T \iff \exists c\, \big( (a, c) \in R \wedge (c, d) \in T \big)$.

## 2. How the search unfolds

Ask `?- ancestor(rosie, coco).` and Prolog walks down the tree, one generation per level:

```
?- ancestor(rosie, coco).
├── clause 1: parent(rosie, coco)?                         no  ✘
└── clause 2: parent(rosie, C), ancestor(C, coco)
      ├── C = tom:   ancestor(tom, coco)
      │     ├── clause 1: parent(tom, coco)?               no  ✘
      │     └── clause 2: parent(tom, C2), ancestor(C2, coco)
      │           ├── C2 = benny: ... benny has no children  ✘
      │           └── C2 = bella: ... bella has no children  ✘
      └── C = lily:  ancestor(lily, coco)
            └── clause 1: parent(lily, coco)?              yes ✔
```

```prolog
?- ancestor(rosie, coco).
true ;
false.
```

(`true ;` then `false`: after the success Prolog still had unexplored branches, so it waited. When
you pressed `;` it checked them and found nothing more. Lesson 11 shows how to tell Prolog to stop
after the first answer.)

> **Formally.** Each recursive call goes one level deeper. A proof of $(a, d) \in R^{+}$ is a chain
> $a = x_0 \mathrel{R} x_1 \mathrel{R} \cdots \mathrel{R} x_n = d$, and the search tree tries every
> such chain from left to right.

## 3. Why it stops: something must shrink

A recursive rule finishes when every recursive call works on a **smaller** problem, and the base
case catches the smallest one. In `ancestor/2`, every call moves one generation down the family
tree. The tree is finite and has no loops (nobody is their own grandparent), so you always reach a
childless animal, where nothing more can be tried.

It is the same argument as mathematical induction: prove the base case, prove that each step
shrinks the problem, and you have covered every case.

> **Formally.** Find a *measure* $\mu$ from calls to $\mathbb{N}$ that strictly decreases on every
> recursive call, $\mu(\text{call}') < \mu(\text{call})$. Then there is no infinite chain of calls,
> because $\mathbb{N}$ has no infinite descending sequence. For `ancestor/2`:
> $\mu = $ the height of the family tree below `Ancestor`.

## 4. Left recursion loops forever

Swap the goals of the recursive case, so the rule calls itself **before** doing anything else:

```prolog
ancestor_left(Ancestor, Descendant) :-
    ancestor_left(Ancestor, Child),         % calls itself first ...
    parent(Child, Descendant).
ancestor_left(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).
```

Logically it means the same thing. But remember lesson 06: goals run left to right, depth first. To
solve `ancestor_left(rosie, X)` Prolog first calls `ancestor_left(rosie, Child)`, which first calls
`ancestor_left(rosie, Child2)`, which… never reaches a fact:

```prolog
?- ancestor_left(rosie, Who).
ERROR: Stack limit (1.0Gb) exceeded
ERROR:   Stack sizes: local: 0.9Gb, global: 48.4Mb, trail: 0Kb
ERROR:   Stack depth: 6,339,762, last-call: 0%, Choice points: 6,339,754
ERROR:   Probable infinite recursion (cycle):
ERROR:     [6,339,762] user:ancestor_left(rosie, _12698938)
ERROR:     [6,339,761] user:ancestor_left(rosie, _12698958)
```

The measure from section 3 never shrinks: every call is exactly `ancestor_left(rosie, _)` again. It is
the Python function `def f(x): return f(x)`, which ends in `RecursionError`, or Java's
`StackOverflowError`.

**Rule of thumb:** in a recursive clause, put a goal that *consumes* data (a fact lookup like
`parent/2`) **before** the recursive call. Putting the base case first does not help. You get the
answers first, but `;` after the last one loops just the same.

> **Formally.** With left recursion the leftmost goal of the new resolvent is a variant of the goal
> just resolved, $G \leadsto (G', \dots)$ with $G' \sim G$, so the search tree has an infinite
> leftmost branch and $\lvert T_Q \rvert = \infty$.

## 5. Tabling: `:- table` fixes it

Add **one line** in front of the left-recursive rule:

```prolog
:- table ancestor_tabled/2.

ancestor_tabled(Ancestor, Descendant) :-
    ancestor_tabled(Ancestor, Child),
    parent(Child, Descendant).
ancestor_tabled(Ancestor, Descendant) :-
    parent(Ancestor, Descendant).
```

```prolog
?- ancestor_tabled(rosie, Who).
Who = tom ;
Who = lily ;
Who = coco ;
Who = benny ;
Who = bella.
```

A **tabled** predicate keeps a table of the calls it has seen and the answers found for them. When a
call meets a call that is *already being worked on*, it does not dive in again. It waits for that
call's answers to arrive. Prolog keeps feeding new answers round until **no new answer appears**.
This is precisely how a database evaluates `WITH RECURSIVE`: repeat the recursive `SELECT` until it
adds no new rows.

The nearest everyday tool is memoisation, Python's `@functools.cache`. Where that analogy breaks:
a cache only helps *after* a call has returned. Python would still recurse forever on
`def f(x): return f(x)`. Tabling also handles calls that are still in progress, and that is what
makes left recursion terminate.

Two side effects to know about:

- **No duplicates.** A table is a set, like `UNION` rather than `UNION ALL`.
- **Order is not guaranteed.** Answers come from the table, not in clause order (above: `coco`
  before `benny`). Sort them yourself if order matters (lesson 12).

> **Formally.** Tabling computes the *least fixpoint* of the rule's operator $F(T) = R \cup (T \circ R)$
> by iteration from the empty set:
> $$T_0 = \emptyset, \qquad T_{k+1} = F(T_k), \qquad \text{stop when } T_{k+1} = T_k = \operatorname{lfp}(F) = R^{+}$$

## 6. Cycles: the village gossip

In the family tree nobody is their own ancestor, but many real relations have **cycles**.
`lesson.pl` records who passes secrets to whom:

```
   rosie ──▶ lily ──▶ coco ──▶ teddy ──▶ bruno
     ▲                  │
     └──────────────────┘          (coco tells rosie: a cycle)
```

The ordinary, right-recursive rule `hears_untabled/2` is perfect on a tree, but here it goes round
and round the cycle:

```prolog
?- hears_untabled(rosie, Who).
Who = lily ;
Who = coco ;
Who = rosie ;
Who = teddy ;
Who = lily ;
Who = coco ;
Who = rosie ;
Who = teddy ;
...                 (forever, and bruno never appears)
```

Bruno is reachable, but he is behind an infinite branch: depth first, Prolog keeps exploring the
rosie → lily → coco → rosie loop and never gets back to the `teddy → bruno` road. The same rule
**tabled** gives every answer exactly once and stops:

```prolog
?- hears(rosie, Who).
Who = lily ;
Who = coco ;
Who = rosie ;
Who = teddy ;
Who = bruno.
```

SQL has the same choice. A recursive CTE with `UNION ALL` on this data never ends (MySQL stops it
when it hits `cte_max_recursion_depth`). With `UNION`, already-seen rows are dropped and the query
finishes. See [`queries.sql`](queries.sql).

> **Formally.** On a cyclic relation there are infinitely many *paths* but only finitely many
> *pairs*: $\lvert \text{paths} \rvert = \infty$ while $R^{+} \subseteq V \times V$ is finite. Plain
> recursion enumerates paths, and tabling enumerates pairs.

## 7. Counting while you recurse

Add an argument that grows by one per step and you know how far apart two animals are:

```prolog
ancestor_at(Ancestor, Descendant, 1) :-
    parent(Ancestor, Descendant).
ancestor_at(Ancestor, Descendant, Generations) :-
    parent(Ancestor, Child),
    ancestor_at(Child, Descendant, Below),
    Generations is Below + 1.
```

```prolog
?- ancestor_at(A, D, 2).
A = rosie,
D = benny ;
A = rosie,
D = bella ;
A = rosie,
D = coco ;
false.
```

Note the order inside the recursive clause: `Below` must be known before `is` can add 1 (lesson 07),
so the arithmetic comes *after* the recursive call. In SQL this is the familiar depth column,
`a.generations + 1`, in the recursive part of the CTE.

> **Formally.** `ancestor_at` is the graded relation $\lbrace (a, d, n) \mid (a, d) \in R^{n} \rbrace$,
> with $R^{1} = R$ and $R^{n+1} = R \circ R^{n}$.

## 8. Recursion over numbers

Recursion is not only for relations. Here is the factorial, $5! = 1 \cdot 2 \cdot 3 \cdot 4 \cdot 5$:

```prolog
factorial(0, 1).                 % base case
factorial(N, F) :-               % recursive case
    N > 0,                       % only count down towards 0
    N1 is N - 1,
    factorial(N1, F1),
    F is N * F1.
```

```prolog
?- factorial(5, F).
F = 120 ;
false.

?- factorial(30, F).
F = 265252859812191058636308480000000 ;
false.
```

The `N > 0` guard keeps the measure shrinking towards the base case. Without it, `factorial(0, F)`
would also try the second clause and count down through −1, −2, … forever. The function is
one-way, because of `is`:

```prolog
?- factorial(N, 120).
ERROR: Arguments are not sufficiently instantiated
```

In Python or Java you would write a loop:

```python
def factorial(n):
    f = 1
    for i in range(1, n + 1):
        f = f * i
    return f
```

Prolog has no `for`, and no variable can change its value. The loop variable `f` becomes an extra
argument, an **accumulator**, that carries the running product down the recursion:

```prolog
factorial_acc(N, F) :- factorial_acc(N, 1, F).

factorial_acc(0, F, F).                    % done: the accumulator is the answer
factorial_acc(N, Acc, F) :-
    N > 0,
    Acc1 is Acc * N,                       % f = f * i
    N1 is N - 1,                           % next i
    factorial_acc(N1, Acc1, F).            % loop again: the LAST goal
```

Because the recursive call is the **last** goal of the clause, Prolog does not need to come back to
this clause afterwards, so it reuses the stack frame. This is *last-call optimisation*, and it turns
tail recursion into a real loop. Java and Python do not do this, which is why deep recursion there
overflows the stack.

Here is a loop with side effects, written as recursion:

```prolog
?- countdown(3).
3
2
1
lift-off!
true ;
false.
```

> **Formally.** Recursion over $\mathbb{N}$ is a recurrence. The accumulator version computes the same
> function as a fold:
> $$0! = 1, \qquad n! = n \cdot (n-1)! \quad (n > 0) \qquad\qquad \mathit{acc}(n, a) = \begin{cases} a & n = 0 \\ \mathit{acc}(n-1,\, a \cdot n) & n > 0 \end{cases}, \quad n! = \mathit{acc}(n, 1)$$

## 9. Two rules that call each other

A rule does not have to call **itself** directly. Rule `a` may call rule `b`, and `b` may call `a`
again. That is still recursion, just with a detour. It is called **mutual** (or **indirect**)
recursion.

Bella and Benny play a game on the stepping stones across the pond. Bella hops on the **even**
stones, Benny on the **odd** ones, and stone `0` is the bank where Bella starts. How do you know
whose stone number `7` is? Step back one stone and ask the other player:

```prolog
is_even(0).                  % the bank is Bella's
is_even(N) :-
    N > 0,
    M is N - 1,
    is_odd(M).               % N is even if the stone before it is odd

is_odd(N) :-
    N > 0,
    M is N - 1,
    is_even(M).              % N is odd if the stone before it is even
```

```prolog
?- is_even(4).
true ;
false.

?- is_odd(7).
true ;
false.

?- is_odd(4).
false.
```

The `false` after `;` is Prolog trying the second clause of `is_even(0)` as well, where `0 > 0`
fails, just like `factorial/2` above.

Neither rule makes sense alone, but together they always reach the bank, `is_even(0)`. The measure
still shrinks: every call, to either rule, is one stone closer to `0`. Only **one** of the two
needs a base case, because every path through them ends in it.

```python
def is_even(n):
    return n == 0 or is_odd(n - 1)

def is_odd(n):
    return n > 0 and is_even(n - 1)
```

The same idea works on the family tree. Coco is two generations below Rosie, Tom is one:

```prolog
odd_generation(A, D) :-  parent(A, D).
odd_generation(A, D) :-  parent(A, M), even_generation(M, D).
even_generation(A, D) :- parent(A, M), odd_generation(M, D).
```

```prolog
?- findall(D, odd_generation(rosie, D), Ds).
Ds = [tom, lily].

?- findall(D, even_generation(rosie, D), Ds).
Ds = [benny, bella, coco].
```

SQL can do this with **one** recursive CTE and a parity column, `generations % 2`. Prolog does not
need the column: the rule you are *in* remembers whether you are on an odd or an even step.

> **Formally.** Mutual recursion is a system of equations solved together. With $P$ the parent
> relation, $O$ odd generations and $E$ even ones:
> $$\begin{aligned} O &= P \;\cup\; (P \circ E) \\ E &= P \circ O \end{aligned} \qquad\Longrightarrow\qquad O = \bigcup_{k \ge 0} P^{2k+1}, \quad E = \bigcup_{k \ge 1} P^{2k}$$

## 10. Recursion replaces loops

| You want to … | Java / Python | Prolog |
| --- | --- | --- |
| go through all rows | `for row in rows:` | backtracking over a fact (lesson 06) |
| repeat until a condition | `while cond:` | recursion with a base case |
| count from 1 to n | `for i in range(1, n+1)` | `between(1, N, I)` (lesson 07) or recursion |
| keep a running total | `total += x` | an accumulator argument |
| walk a tree or graph | recursive function | recursive rule; `:- table` if it may have cycles |
| walk a list | `for x in xs:` | recursion on `[H\|T]` (lesson 09) |

> **Formally.** Every loop `while c(s): s = f(s)` is the tail-recursive relation
> $\mathit{loop}(s) = \begin{cases} s & \neg c(s) \\ \mathit{loop}(f(s)) & c(s) \end{cases}$.

---

## Common mistakes

- **No base case.** The recursion never stops.
- **A base case that is never reached.** For example, counting *up* towards `0`, or forgetting the
  `N > 0` guard.
- **Left recursion.** `p(X) :- p(Y), ...` as the first goal loops forever. Consume data first, or
  use `:- table`.
- **Recursion over a cyclic graph without tabling.** You get endless repeated answers, and answers
  hidden behind the cycle are never found.
- **Arithmetic before the recursive call** on values that only the call produces, such as
  `Generations is Below + 1` before `Below` is known. That is an instantiation error.
- **Expecting a variable to change.** `N is N - 1` is always false. Use `N1 is N - 1`.

## Summary

| Idea | SQL | Prolog | Java / JS / Go / Python | Math |
| --- | --- | --- | --- | --- |
| recursive definition | `WITH RECURSIVE` | a rule that calls itself | a recursive function | $T = R \cup (R \circ T)$ |
| base case | the non-recursive `SELECT` | the clause without self-call | `if n == 0: return …` | $R^{1} = R$ |
| recursive case | the `SELECT … JOIN` the CTE | the clause with the self-call | the recursive call | $R^{n+1} = R \circ R^{n}$ |
| all reachable pairs | the whole CTE | `ancestor/2` | DFS / BFS | $R^{+} = \bigcup_{n \ge 1} R^{n}$ |
| termination | recursion depth limit | a shrinking measure | a shrinking argument | $\mu(\text{call}') < \mu(\text{call})$ |
| fixpoint, no duplicates | `UNION` | `:- table` | memoisation (`@cache`) | $\operatorname{lfp}(F)$ |
| depth column | `depth + 1` | counter argument | a `depth` parameter | $(a, d) \in R^{n}$ |
| loop with a running total | — | accumulator + last call | `for` + `total += x` | a fold |
| two rules calling each other | one CTE + a `depth % 2` column | `is_even/1` ↔ `is_odd/1` | mutually recursive functions | $O = P \cup (P \circ E),\; E = P \circ O$ |

---

## Exercises

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/08-recursion/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 8.1 | ★ | `descendant/2`: everybody below an animal in the family tree, written recursively. |
| 8.2 | ★ | `sum_to/2`: $1 + 2 + \dots + N$ by recursion. |
| 8.3 | ★★ | `power/3`: $B^E$ by recursion, without `**` or `^`. |
| 8.4 | ★★ | `digit_sum/2`: add up the decimal digits of a number with `//` and `mod`. |
| 8.5 | ★★ | `same_generation/2`: two animals at the same level of the same family tree. |
| 8.6 | ★★★ | `relative/2`: connected through parent links in *any* direction, which needs tabling. |
| 8.7 | ★★ | `turn_of/2`: two rules that call each other decide whose turn it is in a game of three. |

**Next:** [Lesson 09 — Lists](../09-lists/README.md)
