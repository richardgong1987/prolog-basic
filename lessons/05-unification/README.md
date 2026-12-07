# Lesson 05 — Terms and unification

> **Part II · How Prolog thinks** — lesson 5 of 22
> **SQL you already know:** `WHERE a = b`, `JOIN … ON`, dynamic SQL
> **From Java / JS / Go / Python:** structs and records, destructuring, Python `match`, Java record
> patterns, `final` / `const`, reflection
> **You will learn:** what a compound term really is, what `=` really does, the rules of
> unification, why variables can't change, the six kinds of “equals”, and how to take terms apart.

---

## The story

The Acorn Village post office records every letter: who sent it, who received it, and the date.
A date has three parts, so the clerk writes it as **one value with three parts**: `date(2026, 12, 1)`.
The children have also drawn shapes on the pavement in chalk: a square with side 3, a rectangle 2 by 5.

<a id="story-illustration"></a>

### Letters at the post office and shapes on the pavement

At the counter, the clerk can read the year, month and day on a letter. Outside, Bella’s square needs one side length and Benny’s rectangle needs two. Which parts would you keep together when recording each object?

![Letters at the post office and shapes on the pavement](images/letters-and-chalk-shapes.webp)

```prolog
letter(rosie, coco,  date(2026, 12, 1)).
letter(teddy, benny, date(2026, 11, 28)).
letter(lily,  rosie, date(2026, 12, 1)).
letter(benny, teddy, date(2026, 12, 2)).

chalk_drawing(bella, square(3)).
chalk_drawing(benny, rectangle(2, 5)).
chalk_drawing(coco,  triangle(4, 3)).
chalk_drawing(teddy, square(2)).
```


Finding *“all December letters”* needs Prolog to look **inside** the date. The tool that does this,
**unification**, is the engine under everything you've done so far. This lesson opens it up.

```console
$ swipl lessons/05-unification/lesson.pl
```

---

## 1. Compound terms: values with parts

`date(2026, 12, 1)` is a **compound term**: a name (the **functor**, `date`) and a fixed number of
arguments (the **arity**, 3). Arguments can be any term, including other compound terms, so terms
nest into trees:

```
letter(rosie, coco, date(2026, 12, 1))

            letter/3
          /    |     \
      rosie   coco   date/3
                    /  |   \
                2026   12    1
```

If you know other languages, a compound term is a **struct or record value without field names**:

| Language | The same value |
| --- | --- |
| Prolog | `date(2026, 12, 1)` |
| Go | `Date{2026, 12, 1}` |
| Java | `new Date(2026, 12, 1)` with `record Date(int y, int m, int d)` |
| Python | `Date(2026, 12, 1)` with a `namedtuple` or `@dataclass` |
| JSON | `{"date": [2026, 12, 1]}` |

Two big differences from those languages:

1. **No declaration.** You never declare `date/3`. You just write it.
2. **Nothing is ever evaluated.** `1+2` is not 3: it is the compound term `+(1, 2)`, a tree with
   functor `+`. Only special predicates such as `is` calculate:

```prolog
?- X = 1+2, Y is X.
X = 1+2,
Y = 3.
```

**SQL contrast:** a SQL column holds one simple value (first normal form). To store a date you use
three columns or a special `DATE` type. In Prolog any argument can hold a whole structure, so
`letter/3` keeps its date in one place.

> **Formally.** Terms are trees. A compound term $t = f(t_1, \dots, t_n)$ has functor $f/n$ and
> subterms $t_i$. Two compound terms can only be equal if their functors are equal:
> $f(\vec s) \equiv g(\vec t) \Rightarrow f/n = g/m$.

## 2. `=` is unification: matching in both directions

`=` asks Prolog: **can these two terms be made identical by filling in variables?** If yes, it fills
them in.

```prolog
?- date(Y, M, D) = date(2026, 12, 1).
Y = 2026,
M = 12,
D = 1.
```

So far this looks like destructuring:

```javascript
const [y, m, d] = [2026, 12, 1];          // JavaScript
```

```python
match (2026, 12, 1):                       # Python 3.10+
    case (2026, month, day):
        print(month, day)                   # 12 1
```

```java
if (obj instanceof Date(int y, int m, int d)) { ... }   // Java 21 record pattern
```

But in all of those, the pattern is on the left, the value on the right, and values flow one way.
**Prolog has no sides.** Both terms may contain variables, and information flows both ways:

```prolog
?- point(X, 2) = point(1, Y).
X = 1,
Y = 2.

?- date(2026, M, 1) = date(Y, 12, D).
M = 12,
Y = 2026,
D = 1.
```

When the terms can't be made equal, unification fails:

```prolog
?- date(2026, 12, 1) = date(2026, 11, 1).
false.

?- f(X, X) = f(a, b).            % X can't be a and b at once
false.

?- point(1, 2) = point(1, 2, 3). % point/2 and point/3 are different
false.
```

Two variables can be unified with each other; from then on they are the same variable:

```prolog
?- X = Y.
X = Y.
```

> **Formally.** A **substitution** $\theta = \lbrace X_1 \mapsto t_1, \dots, X_k \mapsto t_k \rbrace$
> replaces variables by terms. $\theta$ is a **unifier** of $s$ and $t$ when
> $$s\theta = t\theta$$
> and `s = t` succeeds exactly when such a $\theta$ exists.

## 3. The rules of unification

Prolog unifies two terms by these rules, applied from the outside in:

| Left | Right | Result |
| --- | --- | --- |
| atom or number | the same atom or number | succeed |
| atom or number | a different atom or number | fail |
| variable | anything | bind the variable to it |
| anything | variable | bind the variable to it |
| `f(a1, …, an)` | `f(b1, …, bn)` (same name, same arity) | unify `a1 = b1`, then `a2 = b2`, … |
| compound | anything else | fail |

Note that `a = 'a'` succeeds: the quotes are only spelling, and both are the same atom. A number
never unifies with an atom: `1 = '1'` fails.

Unification always finds the **most general unifier**: it binds only what it must, and nothing more.

```prolog
?- f(X, Y) = f(a, Z).
X = a,
Y = Z.
```

`Y = b, Z = b` would also make the terms equal, but it guesses a value nobody asked for. Prolog keeps
`Y` and `Z` linked and unknown. Laziness is a virtue here: later goals may still fill them in.

> **Formally.** For terms $s, t$:
> $$\mathrm{unify}(s, t) = \begin{cases} \varnothing & s \equiv t \\ \lbrace X \mapsto t \rbrace & s = X \in \mathit{Vars},\ X \notin \operatorname{vars}(t) \\ \lbrace X \mapsto s \rbrace & t = X \in \mathit{Vars},\ X \notin \operatorname{vars}(s) \\ \theta_n \circ \dots \circ \theta_1 & s = f(s_1..s_n),\ t = f(t_1..t_n),\ \theta_i = \mathrm{unify}(s_i \theta_{<i},\ t_i \theta_{<i}) \\ \bot & \text{otherwise} \end{cases}$$
> where $\theta_{<i} = \theta_{i-1} \circ \dots \circ \theta_1$. The result $\theta$ is the **most
> general unifier** (mgu): every other unifier $\sigma$ factors as $\sigma = \theta\lambda$ for some
> substitution $\lambda$.

## 4. Variables can't change

A Prolog variable is not a box you put values in. It is a **name for an unknown**, like *x* in
algebra. Once it is known, it stays known:

```prolog
?- X = 1, X = 1.
X = 1.

?- X = 1, X = 2.
false.
```

This is not an error. `X = 2` with `X` already 1 is just the question *“is 1 equal to 2?”*, and the
answer is no. Compare:

```java
final int x = 1;   // Java: x = 2 would be a compile error
```

```javascript
const x = 1;       // JS: x = 2 throws TypeError
```

So how do you “add one”? You don't change `X`: you make a **new** variable:

```prolog
?- X = 5, X1 is X + 1.
X = 5,
X1 = 6.
```

`X = X + 1` does not do what a programmer expects at all. It tries to make `X` equal to a tree that
contains `X` itself (see the next section).

> **Formally.** During a proof, the current substitution only ever grows: $\theta_1 \subseteq \theta_2 \subseteq \cdots$.
> A variable, once bound, keeps its value until backtracking undoes the binding (lesson 06).
> $X = 1 \wedge X = 2$ is unsatisfiable.

## 5. The occurs check

What should `X = f(X)` do? No finite term is equal to itself wrapped in `f`, so mathematically
unification should fail. For speed, SWI-Prolog skips that check and builds an infinite, *cyclic* term
instead:

```prolog
?- X = f(X).
X = f(X).

?- X = X + 1.
X = X+1.
```

It's like a Python list that contains itself: `a = []; a.append(a)` prints `[[...]]`. When you want the
mathematically correct behaviour, ask for it:

```prolog
?- unify_with_occurs_check(X, f(X)).
false.
```

You will rarely meet this in practice. Just remember: *if you see a term that contains itself, a
variable was unified with something that contains it*, usually an `X = X + 1` mistake.

> **Formally.** The variable case of $\mathrm{unify}$ requires $X \notin \operatorname{vars}(t)$.
> The equation $X = f(X)$ has no solution over finite terms.

## 6. Six kinds of “equals”

Prolog has several operators that look like equality. They answer different questions:

| Operator | Question it asks | Binds variables? | Calculates? | True | False |
| --- | --- | --- | --- | --- | --- |
| `=` | can they be made identical? | **yes** | no | `X = 1+2` | `1+2 = 3` |
| `\=` | can they *not* be made identical? | no | no | `a \= b` | `X \= a` |
| `==` | are they identical *right now*? | no | no | `X = Y, X == Y` | `X == Y` |
| `\==` | are they different right now? | no | no | `X \== Y` | `a \== a` |
| `=:=` | equal as numbers? | no | **both sides** | `1+2 =:= 3` | `70 =:= 71` |
| `is` | calculate the right, unify with the left | the left side | **right side** | `X is 1+2` | `3 is 1+1` |

```prolog
?- 1+2 = 3.          % a tree +(1,2) is not the number 3
false.

?- 1+2 =:= 3.        % but its value is
true.

?- X == Y.           % two different unknowns: not identical
false.

?- X = Y, X == Y.    % after unifying, they are the same variable
true.

?- X \= a.           % X *could* become a, so "cannot unify" is false
false.
```

Which one to use:

- To **look inside** a term or connect variables: `=`.
- To **test** two known values without binding anything: `==` and `\==` (lesson 02).
- To **compare numbers**: `=:=`, `<`, `=<`, … (lessons 02 and 07).
- To **calculate**: `is` (lesson 07).

SQL's `=` in a `WHERE` clause is closest to `==` or `=:=`, because SQL compares complete values and
never fills in blanks. Nothing in SQL, Java or Python behaves like Prolog's `=`.

> **Formally.**
> $s = t \iff \exists\theta.\ s\theta = t\theta$ (and apply the mgu);
> $s \mathbin{==} t \iff s \equiv t$ (syntactic identity now);
> $s =:= t \iff \mathit{eval}(s) = \mathit{eval}(t)$;
> $X \mathbin{\mathrm{is}} e \iff X = \mathit{eval}(e)$.

## 7. The `WHERE` was unification all along

Every query you have asked since lesson 01 worked by unification. When you ask

```prolog
?- animal(Name, rabbit, Age, blue_house).
```

Prolog tries to unify your question with each `animal/4` fact in turn:

| Fact | Unify with `animal(Name, rabbit, Age, blue_house)` |
| --- | --- |
| `animal(rosie, rabbit, 70, blue_house)` | succeeds: `Name = rosie, Age = 70` |
| `animal(tom, rabbit, 40, red_house)` | fails: `red_house` ≠ `blue_house` |
| `animal(lily, rabbit, 38, blue_house)` | succeeds: `Name = lily, Age = 38` |
| … | … |

A constant in your question “filters” because it must unify with the fact's constant. A variable
“selects” because it unifies with anything and remembers it. A shared variable “joins” because once
bound by the first goal, it must unify with the same value in the second. **Selection, projection and
join are all one operation: unification.**

Because terms nest, unification also reaches *inside* structures, something a SQL `WHERE` can't do
on a single column:

```prolog
?- letter(From, To, date(_, 12, _)).
From = rosie,
To = coco ;
From = lily,
To = rosie ;
From = benny,
To = teddy.

?- letter(From, To, date(2026, 12, Day)), Day > 1.
From = benny,
To = teddy,
Day = 2.
```

```sql
-- SQL needs the date split into columns, or a function call:
SELECT sender, receiver FROM letters WHERE MONTH(sent_on) = 12;
```

> **Formally.** The answers to a one-goal query $q$ over facts $F$ are
> $\lbrace \operatorname{mgu}(q, f) \mid f \in F,\ \operatorname{mgu}(q, f) \ne \bot \rbrace$,
> restricted to the variables of $q$, in the order of $F$.

## 8. Pattern matching in clause heads

Calling a rule unifies your goal with the rule's **head**. That makes clause heads a
pattern-matching switch:

```prolog
area(square(Side), Area) :-
    Area is Side * Side.
area(rectangle(Width, Height), Area) :-
    Area is Width * Height.
area(triangle(Base, Height), Area) :-
    Area is Base * Height / 2.
```

```prolog
?- chalk_drawing(Who, Shape), area(Shape, Area).
Who = bella,
Shape = square(3),
Area = 9 ;
Who = benny,
Shape = rectangle(2, 5),
Area = 10 ;
Who = coco,
Shape = triangle(4, 3),
Area = 6 ;
Who = teddy,
Shape = square(2),
Area = 4.
```

`area(square(3), Area)` unifies with the first head only (`square` ≠ `rectangle` ≠ `triangle`), and
unification binds `Side = 3` in the same step. That is **parameter passing and pattern matching in
one**. The same idea in other languages:

```python
match shape:                                  # Python 3.10+
    case Square(side):           area = side * side
    case Rectangle(w, h):        area = w * h
    case Triangle(b, h):         area = b * h / 2
```

```java
double area = switch (shape) {                // Java 21
    case Square(var side)       -> side * side;
    case Rectangle(var w, var h) -> w * h;
    case Triangle(var b, var h)  -> b * h / 2;
};
```

The Java `switch` throws when no case matches. Prolog quietly fails:

```prolog
?- area(circle(1), Area).
false.
```

Patterns work in queries too: who drew a square, of any size?

```prolog
?- chalk_drawing(Who, square(_)).
Who = bella ;
Who = teddy.
```

> **Formally.** To run goal $G$ with clause $H \leftarrow B$: rename the clause's variables apart,
> compute $\theta = \operatorname{mgu}(G, H)$; if $\theta \ne \bot$, continue with the body $B\theta$.

## 9. Taking terms apart and building them

Sometimes you don't know the functor in advance. Three built-ins look inside any term, as
**reflection** does in Java or Python:

```prolog
?- functor(date(2026, 12, 1), Name, Arity).
Name = date,
Arity = 3.

?- arg(2, date(2026, 12, 1), Month).
Month = 12.

?- date(2026, 12, 1) =.. L.
L = [date, 2026, 12, 1].
```

`[date, 2026, 12, 1]` is a **list** (lesson 09). For now read it like a JS array. `=..` is pronounced
“univ”, and it works both ways: from a list it **builds** a term. Combined with `call/1`, which runs a
term as a goal, you can choose the table at run time:

```prolog
?- Goal =.. [animal, Name, bear, Age, House], call(Goal).
Goal = animal(bruno, bear, 45, green_house),
Name = bruno,
Age = 45,
House = green_house ;
Goal = animal(teddy, bear, 7, green_house),
Name = teddy,
Age = 7,
House = green_house.
```

| Prolog | Python | Java | SQL |
| --- | --- | --- | --- |
| `functor(T, N, A)` | `type(t).__name__` | `t.getClass().getSimpleName()` | |
| `arg(I, T, X)` | `t[i - 1]` on a tuple | a record accessor | the i-th column |
| `T =.. [F \| Args]` | `F(*args)` | `Constructor.newInstance(args)` | |
| `call(Goal)` | `getattr(module, f)(*args)` | `Method.invoke` | dynamic SQL: `PREPARE … EXECUTE` |

`functor/3` can also build a term with fresh variables:

```prolog
?- functor(T, point, 2).
T = point(_, _).
```

> **Formally.** For $t = f(t_1, \dots, t_n)$:
> $\operatorname{functor}(t) = (f, n)$, $\operatorname{arg}(i, t) = t_i$, and
> $t \texttt{ =.. } [f, t_1, \dots, t_n]$ pairs each compound term with exactly one list whose head is an atom and whose length is $n + 1 \ge 2$.

---

## Common mistakes

- **Expecting `=` to calculate.** `X = 1+2` gives the tree `1+2`. Use `X is 1+2`.
- **Expecting `=` to assign.** `X = X + 1` builds a cyclic term. Use a new variable: `X1 is X + 1`.
- **Using `=` as a test on unknowns.** `Colour = red` *binds* `Colour` if it is unknown. Use `==` when
  you mean “is it already red?”.
- **`\=` with unbound variables.** `X \= a` is false because `X` *could* be `a`. Bind first, or use
  `\==`.
- **Different arity.** `point(1, 2)` and `point(1, 2, 3)` never unify; they are different functors.
- **Atoms vs numbers.** `1 = '1'` fails. `'1'` is an atom that happens to look like a number.

## Summary

| Idea | Prolog | Closest cousin | Math |
| --- | --- | --- | --- |
| structured value | `date(2026, 12, 1)` | struct / record / JSON object | $f(t_1,\dots,t_n)$ |
| unification | `S = T` | destructuring, but two-way | $s\theta = t\theta$ |
| best match | most general unifier | — | mgu |
| variables can't change | `X = 1, X = 2` fails | `final` / `const` | $\theta$ only grows |
| occurs check | `unify_with_occurs_check/2` | a list containing itself | $X \notin \operatorname{vars}(t)$ |
| identical now | `==`, `\==` | SQL `=` on known values | $s \equiv t$ |
| numeric equality | `=:=` | SQL `=` on numbers | $\mathit{eval}(s) = \mathit{eval}(t)$ |
| query vs fact | `?- animal(N, rabbit, A, _)` | `WHERE` + `SELECT` | $\operatorname{mgu}(q, f)$ |
| head matching | `area(square(S), A) :- …` | `match` / `switch` patterns | $\operatorname{mgu}(G, H)$ |
| reflection | `functor/3`, `arg/3`, `=../2`, `call/1` | reflection, dynamic SQL | $f(\vec t) \leftrightarrow [f \mid \vec t]$ |

---

## Exercises

Open [`exercises.pl`](exercises.pl) (it loads `lesson.pl`, so `letter/3`, `chalk_drawing/2` and
`area/2` are available), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/05-unification/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 5.1 | ★ | `december_letter/2`: letters sent in December, by matching inside the date. |
| 5.2 | ★ | `swap/2`: one fact that swaps a pair, and works in both directions. |
| 5.3 | ★★ | Predict eight unifications *before* running them. |
| 5.4 | ★★ | `perimeter/2`: pattern matching in clause heads. |
| 5.5 | ★★ | `same_day_senders/2`: join two letters on a whole compound date. |
| 5.6 | ★★★ | `query_table/2`: build and run a query from a table name, like dynamic SQL. |

Stuck? Compare with [`solutions.pl`](solutions.pl), but only after a real attempt.

**Next:** [Lesson 06 — How Prolog searches: backtracking](../06-search/README.md)
