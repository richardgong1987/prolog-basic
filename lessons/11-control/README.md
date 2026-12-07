# Lesson 11 — Control: cut, if-then-else, errors

> **Part III · Working with knowledge** — lesson 11 of 22
> **SQL you already know:** `CASE WHEN`, `LIMIT 1`, `SIGNAL SQLSTATE`
> **From Java / JS / Go / Python:** `if / else if / else`, the ternary `?:`, `return` from inside a
> loop, `next(generator)`, `Optional`, `try / catch`, `raise / except`
> **You will learn:** how to make a choice, how to stop searching once you have an answer, the cut
> `!` and the bug it causes when used carelessly, how to write an exception to a rule (cut-fail), how
> many answers a predicate gives, and how to throw and catch errors.

---

## The story

Until now, Prolog has been a very patient librarian. Ask a question and it brings you *every*
answer, one after another, for as long as you press `;`.

Sometimes that is not what you want. At the village fair, the ticket seller only needs to know *one*
thing about each visitor: child, adult or elder? When Benny asks for “a snack”, one snack is enough.
And if somebody asks for the age of an animal that does not exist, a polite silence (`false`) is less
helpful than a clear error: *“there is no animal called zed”*.

This lesson is about **control**: choosing, stopping early, and complaining properly.

<a id="story-illustration"></a>

### Visitors meet the ticket seller at the village fair

![Visitors meet the ticket seller at the village fair](images/village-fair-tickets.webp)

The rules are in [`lesson.pl`](lesson.pl):

```console
$ swipl lessons/11-control/lesson.pl
```

---

## 1. If-then-else: `( Condition -> Then ; Else )`

```prolog
age_group(Name, Group) :-
    animal(Name, _, Age, _),
    (   Age < 18
    ->  Group = child
    ;   Age < 60
    ->  Group = adult
    ;   Group = elder
    ).
```

```sql
SELECT name, CASE WHEN age < 18 THEN 'child'
                  WHEN age < 60 THEN 'adult'
                  ELSE 'elder' END
FROM animals;
```

```python
group = "child" if age < 18 else "adult" if age < 60 else "elder"
```

```prolog
?- age_group(tom, G).
G = adult.

?- age_group(N, G).
N = rosie,
G = elder ;
N = tom,
G = adult ;
...
N = teddy,
G = child.
```

How it runs:

1. Prolog tries `Condition`. If it succeeds, Prolog **commits** to its **first** answer, forgets
   any others, and runs `Then`.
2. If `Condition` fails, Prolog runs `Else`.
3. A chain `C1 -> T1 ; C2 -> T2 ; E` is read top to bottom, exactly like `else if`.

Two details that differ from SQL:

```prolog
?- ( likes(coco, F) -> true ; F = none ).      % only the FIRST answer of the condition
F = apple.

?- ( fail -> X = yes ).                         % no Else part: the whole thing fails
false.
```

A `CASE` without `ELSE` returns `NULL`. An if-then without else **fails**. When you mean “otherwise do
nothing”, write `; true`.

Always put brackets around an if-then-else and lay it out as above: `(`, `->` and `;` at the
start of their lines. It is the house style of SWI-Prolog, and it makes the branches easy to see.

> **Formally.** An if-then-else chain is a piecewise definition, and only the condition's first
> answer $\theta_1$ is used:
> $$\mathit{group}(a) = \begin{cases} \mathsf{child} & a < 18 \\ \mathsf{adult} & 18 \le a < 60 \\ \mathsf{elder} & \text{otherwise} \end{cases} \qquad (C \to T \,;\, E) = \begin{cases} T\theta_1 & \text{if } C \text{ has answers } \theta_1, \theta_2, \dots \\ E & \text{if } C \text{ has none} \end{cases}$$

## 2. Just one answer: `once/1`

`once(Goal)` gives the first answer of `Goal` and throws the rest away. It is SQL's `LIMIT 1`, and
Python's `next(...)` on a generator:

```prolog
?- once(likes(benny, F)).
F = carrot.
```

```sql
SELECT food FROM likes WHERE animal = 'benny' LIMIT 1;
```

```python
next(f for (a, f) in likes if a == "benny")
```

“First” means first in fact order. That order is reliable in Prolog. In SQL, without
`ORDER BY`, “first” is whatever the engine finds first.

```prolog
first_favourite(Name, Food) :-
    once(likes(Name, Food)).

?- first_favourite(tom, F).
false.
```

`once(G)` is exactly `( G -> true )`.

### The soft cut `*->` (briefly)

Sometimes you want *all* answers if there are any, and a default otherwise. `->` keeps only the
first answer. `*->` keeps them all:

```prolog
favourite_or_nothing(Name, Food) :-
    (   likes(Name, Liked)
    *-> Food = Liked
    ;   Food = nothing
    ).

?- favourite_or_nothing(coco, F).
F = apple ;
F = strawberry.

?- favourite_or_nothing(tom, F).
F = nothing.
```

> **Formally.** With $\mathit{Ans}(G)$ the ordered sequence of answers of $G$:
> $$\mathit{Ans}(\mathit{once}(G)) = \begin{cases} \langle \theta_1 \rangle & \mathit{Ans}(G) = \langle \theta_1, \dots \rangle \\ \langle\rangle & \mathit{Ans}(G) = \langle\rangle \end{cases} \qquad \mathit{Ans}(C \mathbin{*\!\!\to} T \,;\, E) = \begin{cases} \mathit{Ans}(C, T) & \mathit{Ans}(C) \neq \langle\rangle \\ \mathit{Ans}(E) & \text{otherwise} \end{cases}$$

## 3. The cut `!`

The cut is the low-level tool that `->` and `once` are built on. When Prolog reaches `!` in a rule
body, it **commits**:

- it will not try any **later clauses** of this predicate, and
- it will not look for **other answers** of the goals written to the left of the `!`.

Think of a function that searches and then `return`s from inside the loop: the rest of the loop
never runs.

```prolog
max_of(X, Y, Max) :-
    X >= Y,
    !,              % X is the bigger one: stop, never try the second clause
    Max = X.
max_of(_, Y, Y).
```

```python
def max_of(x, y):
    if x >= y:
        return x        # the cut: don't fall through to the next "clause"
    return y
```

```prolog
?- max_of(5, 3, M).
M = 5.

?- max_of(3, 5, M).
M = 5.
```

Without the cut, `max_of(5, 3, M)` would answer `M = 5` and then, on `;`, also `M = 3`, because the
second clause has no test of its own.

> **Formally.** The search tree has one branch per clause. Let $c_1, \dots, c_n$ be the clauses tried
> for a call, with $c_i$ the one whose body executes `!`. The cut deletes the later branches, and the
> remaining choices of the goals before it:
> $$\mathit{branches}(\mathit{call}) = \lbrace c_1, \dots, c_n \rbrace \;\xrightarrow{\;!\text{ in } c_i\;}\; \lbrace c_1, \dots, c_i \rbrace, \qquad \text{choices}(G_1, \dots, G_k \text{ before } !) := \text{the current ones only}$$

## 4. Green cuts and red cuts

A cut is **green** if deleting it would not change any answer: it only saves work.

```prolog
max_green(X, Y, X) :-
    X >= Y,
    !.
max_green(X, Y, Y) :-
    X < Y.          % the second clause checks for itself
```

A cut is **red** if the program's *meaning* depends on it. Red cuts are where the bugs live.
Here is the most famous one: the output is in the head, *before* the cut.

```prolog
max_buggy(X, Y, X) :-
    X >= Y,
    !.
max_buggy(_, Y, Y).
```

```prolog
?- max_buggy(5, 3, M).
M = 5.

?- max_buggy(5, 3, 3).      % "is 3 the max of 5 and 3?"
true.                       % WRONG
```

Why? With the question `max_buggy(5, 3, 3)`, the first clause's head `max_buggy(X, Y, X)` needs
`X = 5` *and* `X = 3`. That cannot unify, so the first clause is skipped **before the cut is ever
reached**. Prolog falls through to the second clause, which happily says yes. Compare:

```prolog
?- max_of(5, 3, 3).
false.

?- max_green(5, 3, 3).
false.
```

**The rule:** put the test before the cut, and bind the outputs **after** the cut, as `max_of/3`
does. Better still, prefer `( C -> T ; E )`, which cannot have this bug.

> **Formally.** Let $P^{-}$ be program $P$ with its cuts deleted:
> $$\text{green} \iff \mathit{Ans}_{P}(Q) = \mathit{Ans}_{P^{-}}(Q) \;\; \forall Q \qquad \text{red} \iff \exists Q : \mathit{Ans}_{P}(Q) \neq \mathit{Ans}_{P^{-}}(Q)$$

## 5. Cut-fail: the exception to the rule

The village has a little rowing boat on the pond. The rule is simple: **every animal may ride the
boat**. There is one exception: Papa Bruno. He is so big that the boat would sink.

A rule with an exception is very common: *“all birds fly, except penguins”*. The first idea is to
write the exception as a clause that fails:

```prolog
boat_rider_naive(bruno) :- fail.                 % "bruno: no!"
boat_rider_naive(Name) :- animal(Name, _, _, _). % "everybody: yes"
```

```prolog
?- boat_rider_naive(bruno).
true.
```

It does not work. The first clause fails, so Prolog simply **backtracks to the next clause**, and the
general rule says yes. A failing clause does not say *no*. It only says *not this way*.

To say a real *no*, the exception must also stop Prolog from trying the other clauses. That is
**cut-fail**, `!, fail`:

```prolog
boat_rider(bruno) :- !, fail.                    % commit to this clause, then fail
boat_rider(Name) :- animal(Name, _, _, _).
```

```prolog
?- boat_rider(bruno).
false.

?- boat_rider(teddy).
true.
```

Read `!, fail` as *“stop here, and the answer is no”*. The cut throws away the second clause, then
`fail` fails, and nothing is left to try.

**The trap.** Cut-fail is a red cut, and it only works when the name is **given**. Ask *“who may
ride?”* and the first clause's head `boat_rider(bruno)` happily unifies with the unknown `Name`:

```prolog
?- findall(N, boat_rider(N), Riders).
Riders = [].
```

Nobody may ride! `Name = bruno`, cut, fail: the cut has removed the general rule for **everyone**. The
safe, declarative way keeps the exceptions in their own table and uses negation (lesson 10):

```prolog
too_heavy(bruno).

boat_rider_safe(Name) :-
    animal(Name, _, _, _),
    \+ too_heavy(Name).
```

```prolog
?- findall(N, boat_rider_safe(N), Riders).
Riders = [rosie, tom, lily, benny, bella, coco, teddy].
```

```sql
SELECT name FROM animals
WHERE name NOT IN (SELECT name FROM too_heavy);
```

**`\+` is cut-fail in disguise.** Prolog's own negation can be written with exactly this trick:

```prolog
not_provable(Goal) :- call(Goal), !, fail.   % Goal can be proved: commit, then say no
not_provable(_).                             % otherwise: yes
```

```prolog
?- not_provable(likes(tom, _)).
true.

?- not_provable(likes(teddy, honey)).
false.
```

That is why lesson 10's safety rule exists: inside `\+` there is a cut, and a cut does not care which
bindings it throws away. SWI-Prolog also has `not/1`, an older name for `\+` that behaves the same.
Old books write `not dog(fido)`. New code writes `\+ dog(fido)`.

**Which to use?** Prefer the exceptions table with `\+`: it works in every direction and reads like
the sentence it stands for. Use cut-fail only in a predicate that is always called with its argument
given, and say so in its documentation (`boat_rider(+Name)`).

> **Formally.** A default rule with exceptions $E$: $\mathit{rider}(x) \Leftarrow \mathit{animal}(x) \wedge x \notin E$,
> with $E = \lbrace \mathsf{bruno} \rbrace$. Cut-fail computes it only for a call whose argument is
> given; for an unbound $X$ it wrongly answers nobody. Negation as failure is itself cut-fail:
> $$\backslash\!+\, G = \begin{cases} \text{false} & KB \vdash G \quad (\text{commit with } !\text{, then fail}) \\ \text{true} & \text{otherwise} \end{cases} \qquad\qquad \mathit{Ans}(\mathit{boatRider}(X)) = \emptyset$$

## 6. How many answers? Determinism

Every predicate has a promise about how many answers it gives. SWI-Prolog documentation writes it
after `is`, as in `%! age_of(+Name, -Age) is det.` in `lesson.pl`.

| Word | Answers | Java / Python cousin | Village example |
| --- | --- | --- | --- |
| `det` | exactly 1 | a method that returns `T` | `max_of(5, 3, M)` |
| `semidet` | 0 or 1 | returns `Optional<T>` / `T \| None` | `first_favourite(Name, F)` |
| `nondet` | 0, 1 or many | returns an `Iterator<T>` / generator | `likes(Name, F)` |
| `multi` | 1 or many | a generator that never comes back empty | `favourite_or_nothing(Name, F)` |

The prompt shows you which you got. After `M = 5.` (full stop at once) Prolog knows there is
nothing more. After `F = apple` it pauses, because it left a **choice point** and there *might* be
more. Cuts, `->` and `once` remove choice points.

The test library checks this for you. A test that should be deterministic but leaves a choice point
passes with a warning:

```
Warning:     test cp:leaves_choicepoint2: Test succeeded with choicepoint
```

In the argument descriptions, `+` means “must be given”, `-` means “is an output”, and `?` means
“either”.

> **Formally.** With $n = \lvert \mathit{Ans}(G) \rvert$: det $\iff n = 1$, semidet $\iff n \le 1$, multi
> $\iff n \ge 1$, nondet $\iff n \ge 0$.

## 7. Errors: `throw/1` and `catch/3`

Failing is not the same as being wrong. `first_favourite(tom, F)` fails because Tom really has no
favourite. That is a normal answer. Asking for the age of an animal that does not exist, or
dividing by zero, is a **mistake**, and mistakes should be loud. Prolog has exceptions, just like
Java, Python or MySQL's `SIGNAL`.

```prolog
age_of(Name, Age) :-
    must_be(atom, Name),                                % type check, see below
    (   animal(Name, _, Found, _)
    ->  Age = Found
    ;   throw(error(existence_error(animal, Name), _))
    ).
```

```prolog
?- age_of(rosie, A).
A = 70.

?- age_of(zed, A).
ERROR: animal `zed' does not exist
```

```sql
-- MySQL: raise your own error inside a procedure or trigger
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'animal zed does not exist';
```

`catch(Goal, Pattern, Recovery)` runs `Goal`. If it throws something that **unifies** with
`Pattern`, Prolog runs `Recovery` instead. Anything else keeps flying upward, as an exception
whose class doesn't match `catch (NoSuchElementException e)` would:

```prolog
?- catch(age_of(zed, A), error(existence_error(animal, _), _), A = unknown).
A = unknown.

?- catch(X is 1/0, error(E, _), true).
E = evaluation_error(zero_divisor).
```

```python
try:
    a = ages["zed"]
except KeyError:
    a = "unknown"
```

### The standard error terms

By convention every error is `error(Formal, Context)`: `Formal` says what went wrong, and
`Context` (which you usually ignore with `_`) says where. These are the ones you will meet.
Every example below was caught with `catch(Goal, error(E, _), true)`:

| `Formal` | Means | Example goal | `E =` |
| --- | --- | --- | --- |
| `instantiation_error` | an input was unbound | `X is Y + 1` | `instantiation_error` |
| `type_error(Type, Value)` | wrong kind of value | `X is foo + 1` | `type_error(evaluable, foo/0)` |
| `domain_error(Domain, Value)` | right type, bad value | `length(L, -1)` | `domain_error(not_less_than_zero, -1)` |
| `existence_error(Kind, What)` | no such thing | `nope(1)` | `existence_error(procedure, nope/1)` |
| `evaluation_error(What)` | arithmetic failed | `X is 1/0` | `evaluation_error(zero_divisor)` |

### `must_be/2`: guard clauses for free

`must_be(Type, Value)` checks an input and throws the right error if it is wrong. It is the guard
at the top of a Java method, `Objects.requireNonNull(x)` plus a type check:

```prolog
?- catch(age_of(Who, A), error(E, _), true).
E = instantiation_error.

?- catch(age_of(42, A), error(E, _), true).
E = type_error(atom, 42).

?- catch(must_be(positive_integer, 0), error(E, _), true).
E = type_error(positive_integer, 0).
```

Useful types: `atom`, `integer`, `positive_integer`, `nonneg`, `boolean`, `list`,
`oneof([rabbit, bear])`, `between(1, 10)`.

You can throw *any* term, e.g. `throw(oops)`, but stick to `error(Formal, _)`. Then other people's
`catch/3` patterns and SWI-Prolog's message printer understand your errors.

> **Formally.** Write $G \Uparrow e$ for “$G$ throws $e$”, and let $\mathrm{mgu}$ be the most general
> unifier:
> $$\mathit{catch}(G, P, R) = \begin{cases} G & G \text{ throws nothing} \\ R\sigma & G \Uparrow e,\; \sigma = \mathrm{mgu}(e, P) \\ \Uparrow e & G \Uparrow e,\; e \text{ does not unify with } P \end{cases}$$

---

## Common mistakes

- **Output in the head before a cut.** `max_buggy(X, Y, X) :- X >= Y, !.` answers `true` to
  `max_buggy(5, 3, 3)`. Bind outputs after the cut.
- **A failing clause as an exception.** `p(bruno) :- fail.` does not say no: Prolog tries the next
  clause. Use `!, fail`, or better, an exceptions table with `\+`.
- **Cut-fail with an unknown argument.** `boat_rider(X)` binds `X = bruno`, cuts and fails, so it
  answers nobody. Cut-fail only works when the argument is given.
- **If-then without else.** `( C -> T )` fails when `C` fails. Write `( C -> T ; true )` if you mean
  “otherwise nothing”.
- **Expecting `->` to try every answer of the condition.** It commits to the first. Use `*->` or
  plain backtracking if you need them all.
- **Cutting in the wrong clause.** A cut only affects the predicate whose clause it is in, not the
  caller.
- **Catching everything.** `catch(G, _, true)` also swallows typos (`existence_error(procedure, …)`)
  and real bugs. Catch the specific error you expect.
- **Using `fail` for errors.** If the caller did something wrong, throw. Failing should mean
  “the answer is no”.

## Summary

| Idea | SQL | Prolog | Java / Python | Math |
| --- | --- | --- | --- | --- |
| choose | `CASE WHEN … ELSE … END` | `( C -> T ; E )` | `if / else if / else` | piecewise $f(x)$ |
| first answer only | `LIMIT 1` | `once(G)` | `next(gen)` | $\langle\theta_1\rangle$ |
| all answers or a default | `COALESCE` (one value) | `( C *-> T ; E )` | `xs or [default]` | $\mathit{Ans}(C,T)$ or $\mathit{Ans}(E)$ |
| commit / stop searching | — | `!` | `return` inside a loop | prune branches $c_{i+1..n}$ |
| harmless cut | — | green cut | an early `return` that skips useless work | $\mathit{Ans}_P = \mathit{Ans}_{P^-}$ |
| dangerous cut | — | red cut | | $\mathit{Ans}_P \neq \mathit{Ans}_{P^-}$ |
| an exception to a rule | `WHERE name NOT IN (SELECT …)` | `p(x) :- !, fail.` (given args only), or `\+ exception(X)` | `if x in exceptions: return False` | $p(x) \Leftarrow b(x) \wedge x \notin E$ |
| how many answers | — | `det`, `semidet`, `nondet`, `multi` | `T`, `Optional`, `Iterator` | $n = 1$, $\le 1$, $\ge 0$, $\ge 1$ |
| raise an error | `SIGNAL SQLSTATE` | `throw(error(F, _))` | `throw` / `raise` | $G \Uparrow e$ |
| handle an error | `DECLARE … HANDLER` | `catch(G, Pattern, R)` | `try / catch` | $R\sigma$ with $\sigma = \mathrm{mgu}(e, P)$ |
| check an input | `CHECK` constraint | `must_be(Type, X)` | guard clause | $x \in \mathit{Type}$ or $\Uparrow$ |

---

## Exercises

<a id="exercise-illustration"></a>

### Exercise illustration: Teddy shares cookies

Teddy has cookies to share. Every friend should receive the same number, and Teddy keeps any that are left. The exercise asks what happens when there are no friends to share with, too.

![Teddy shares cookies among friends without showing a finished distribution](images/teddy-shares-cookies.webp)


Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/11-control/exercises.pl
```

The exercises can use everything in [`lesson.pl`](lesson.pl). The tests also warn when a predicate
that should be deterministic leaves a choice point. Stuck? Compare with [`solutions.pl`](solutions.pl),
but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 11.1 | ★ | `ticket_price/2`: the village fair charges by age group. |
| 11.2 | ★ | `first_snack/2`: an animal's first favourite food, or `none`. |
| 11.3 | ★★ | `min_of/3`: write the minimum *without* the red-cut bug. |
| 11.4 | ★★ | `share_cookies/4`: share cookies fairly, with proper errors for bad input. |
| 11.5 | ★★★ | `try_age/2`: catch only “no such animal”, and let every other error through. |
| 11.6 | ★★★ | `oldest_in_house/2`: exactly one answer per house, using lesson 10's negation. |
| 11.7 | ★★ | `oak_climber/1`: every child may climb the old oak, except Coco, in every direction. |

**Next:** [Lesson 12 — Collecting answers (≈ GROUP BY)](../12-aggregation/README.md)
