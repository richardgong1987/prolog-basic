# Lesson 07 — Arithmetic

> **Part II · How Prolog thinks** — lesson 7 of 16
> **SQL you already know:** expressions in `SELECT` and `WHERE`, `DIV`, `MOD`, `ROUND`
> **From Java / JS / Go / Python:** `eval` vs. an expression tree, `BigInteger` / Python `int`, `range()`
> **You will learn:** why `X = 1+2` does *not* give 3, how `is/2` computes, the comparison
> operators, integer vs. float maths, the four kinds of division, why arithmetic only runs one way,
> and how to count with `between/3`.

---

## The story

It is Grandma Rosie's birthday, and the children have maths questions. *How many months old is
Coco? How many years until Grandma turns 100? How much older is Papa Bruno than Teddy?*


<a id="story-illustration"></a>

### Grandma Rosie shares coins on her birthday

Grandma takes out her coins. In exercise 7.3, imagine giving one coin to each child in turn. When would another complete round be impossible?

![Grandma Rosie shares coins on her birthday](images/rosies-birthday-arithmetic.webp)

So far every answer came from looking things up. Now Prolog has to **compute**. That needs one
new idea, and it surprises everybody at first: in Prolog, `1 + 2` is *not* `3`. It is a little tree
that *describes* a sum. You have to ask for the sum to be worked out.

Load the lesson's rules:

```console
$ swipl lessons/07-arithmetic/lesson.pl
```

---

## 1. `=` builds, `is` computes

```prolog
?- X = 1 + 2.
X = 1+2.

?- X is 1 + 2.
X = 3.
```

`=` is unification (lesson 05). It makes `X` equal to the *term* `1+2`, which is a compound term with
functor `+` and two arguments. Nothing is added. You can even take it apart again:

```prolog
?- X = 1 + 2, X = A + B.
X = 1+2,
A = 1,
B = 2.

?- write_canonical(1 + 2 * 3).
+(1,*(2,3))
true.
```

So `1 + 2` is like an **expression tree** (an AST) in Java or Python. `is/2` is the `eval`: it walks
the tree on its right-hand side, computes the number, and unifies the result with its left side.

```python
import ast
tree = ast.parse("1 + 2", mode="eval")   # X = 1 + 2   -> just a tree
value = eval("1 + 2")                    # X is 1 + 2  -> 3
```

SQL hides this distinction, because every expression in a `SELECT` is evaluated:
`SELECT 1 + 2` gives `3`. In Prolog, *you* decide when evaluation happens, and `is` is the only
place it does (plus the comparison operators of section 2).

> **Formally.** Let $[\![e]\!]$ be the value of the arithmetic expression $e$. Then
> $$X = e \;\Rightarrow\; X \mapsto e \qquad\qquad X \;\texttt{is}\; e \;\Rightarrow\; X \mapsto [\![e]\!] \quad\text{e.g. } [\![1 + 2 \cdot 3]\!] = 7$$

## 2. Comparing numbers

The comparison operators **evaluate both sides** first, like `is` does:

| Prolog | SQL | Java / Python | true when |
| --- | --- | --- | --- |
| `A =:= B` | `A = B` | `a == b` | the values are equal |
| `A =\= B` | `A <> B` | `a != b` | the values differ |
| `A < B` | `A < B` | `a < b` | less |
| `A > B` | `A > B` | `a > b` | greater |
| `A =< B` | `A <= B` | `a <= b` | less or equal (**note the spelling**) |
| `A >= B` | `A >= B` | `a >= b` | greater or equal |

`=<` looks backwards on purpose: `<=` looks like an arrow, and Prolog keeps arrows for other things.
Writing `<=` is a syntax error:

```prolog
?- 1 <= 2.
ERROR: Syntax error: Operator expected
```

Prolog now has **four** different kinds of “equal”. Keep this table close:

| Goal | Question it asks | `1 + 2` vs `3` | `6` vs `6.0` |
| --- | --- | --- | --- |
| `A = B` | can the two terms be made the same? (unify) | `1 + 2 = 3` → false | false |
| `A == B` | are they already the identical term? | `1 + 2 == 3` → false | false |
| `A =:= B` | do they *evaluate* to the same number? | `1 + 2 =:= 3` → **true** | `6 =:= 6.0` → **true** |
| `X is E` | evaluate `E`, then unify with `X` | `3 is 1 + 2` → **true** | |

> **Formally.** Comparisons are tests on values, never on terms:
> $$e_1 < e_2 \iff [\![e_1]\!] < [\![e_2]\!] \qquad e_1 =\!:\!= e_2 \iff [\![e_1]\!] = [\![e_2]\!] \qquad e_1 == e_2 \iff e_1 \equiv e_2 \text{ (syntactically)}$$

## 3. Integers and floats

Prolog integers have **no size limit**, just like Python's `int`:

```prolog
?- X is 2 ** 100.
X = 1267650600228229401496703205376.
```

Java `long` and Go `int64` would overflow and wrap around. JS needs `BigInt` (`2n ** 100n`). MySQL's
`BIGINT` stops at $2^{63}-1$.

Floats are ordinary IEEE 754 doubles, with the usual surprises:

```prolog
?- X is 0.1 + 0.2.
X = 0.30000000000000004.
```

`/` gives an **integer when the division is exact** and a float otherwise:

```prolog
?- X is 10 / 5.
X = 2.

?- X is 10 / 4.
X = 2.5.
```

Mixing in a float makes the result a float: `X is 3 * 1.0` gives `X = 3.0`. An integer and a float
are never `==`, but they can be `=:=`:

```prolog
?- 6 == 6.0.
false.

?- 6 =:= 6.0.
true.
```

> **Formally.** Integers are $\mathbb{Z}$ with no bounds, and floats are IEEE 754 binary64. Division:
> $$a / b = \begin{cases} q \in \mathbb{Z} & \text{if } a, b \in \mathbb{Z} \text{ and } a = q\,b \\ \text{the float } a \div b & \text{otherwise} \end{cases}$$

## 4. Four ways to divide integers

With negative numbers, languages disagree about rounding. Prolog gives you all of the options:

| Prolog | result for −7 and 2 | rounds | same as |
| --- | --- | --- | --- |
| `-7 // 2` | `-3` | toward zero | Java / Go / C `/`, MySQL `DIV`, SQLite `/` |
| `-7 rem 2` | `-1` | sign of the dividend | Java / Go / JS `%`, MySQL `MOD`, SQLite `%` |
| `-7 div 2` | `-4` | toward −∞ (floor) | Python `//`, Java `Math.floorDiv` |
| `-7 mod 2` | `1` | sign of the divisor | Python `%`, Java `Math.floorMod` |

```prolog
?- X is -17 // 5, Y is -17 rem 5.
X = -3,
Y = -2.

?- X is -17 div 5, Y is -17 mod 5.
X = -4,
Y = 3.
```

For non-negative numbers all four agree, so day-to-day you will mostly use `//` and `mod`:
`17 // 5` is `3` and `17 mod 5` is `2`. The pairs always fit together:

> **Formally.** For $b \neq 0$, each quotient has its own remainder:
> $$a = b \cdot (a /\!/ b) + \operatorname{rem}(a, b) \qquad\qquad a = b \cdot \operatorname{div}(a, b) + \operatorname{mod}(a, b)$$
> with $a /\!/ b = \operatorname{trunc}(a/b)$ and $\operatorname{div}(a, b) = \lfloor a/b \rfloor$.

## 5. Powers and functions

| Expression | Value | Note |
| --- | --- | --- |
| `2 ** 3` | `8` | integers in, integer out |
| `2 ** 3.0` | `8.0` | a float in, float out |
| `2 ** -1` | `0.5` | |
| `2 ^ 100` | `1267650600228229401496703205376` | `^` is the integer power |
| `2 ^ 3 ^ 2` | `512` | `^` groups from the right: $2^{(3^2)}$ |
| `2 ** 3 ** 2` | syntax error | `**` does not chain; add brackets |
| `abs(-3)`, `sign(-3)` | `3`, `-1` | |
| `min(3, 7)`, `max(3, 7.0)` | `3`, `7.0` | |
| `sqrt(16)` | `4.0` | always a float |
| `truncate(3.7)`, `truncate(-3.7)` | `3`, `-3` | toward zero |
| `round(3.5)`, `round(2.5)` | `4`, `3` | half away from zero (**Python's `round(2.5)` is `2`**) |
| `ceiling(3.2)`, `floor(-3.2)` | `4`, `-4` | |
| `gcd(12, 18)` | `6` | |
| `pi`, `e` | `3.141592653589793`, `2.718281828459045` | constants |
| `random(10)` | a random integer in $0..9$ | |

Normal precedence applies: `2 + 3 * 4` is `14`, `(2 + 3) * 4` is `20`, and `7 - 3 - 2` is `2`.
An unknown function is an error, not a silent zero:

```prolog
?- X is foo + 1.
ERROR: Arithmetic: `foo/0' is not a function
```

> **Formally.** Evaluation is defined by recursion on the expression tree:
> $$[\![n]\!] = n, \qquad [\![f(e_1, \dots, e_k)]\!] = f^{\mathbb{R}}([\![e_1]\!], \dots, [\![e_k]\!]), \qquad [\![X]\!] = \text{error if } X \text{ is unbound}$$

## 6. Arithmetic only runs one way

`is` needs every variable on its right-hand side to have a value **already**:

```prolog
?- X is Y + 1.
ERROR: Arguments are not sufficiently instantiated

?- 3 is X + 1.
ERROR: Arguments are not sufficiently instantiated
```

Even though $3 = X + 1$ has an obvious solution, `is` does not *solve* equations; it only
*evaluates*. The comparison operators behave the same way: `?- X > 3.` is the same error. SQL is no
different: `SELECT age + 1` works only because `age` comes from a row.

This matters for rules. `years_until/3` in `lesson.pl` computes `Years is Target - Age`:

```prolog
?- years_until(rosie, 100, Y).
Y = 30.

?- years_until(Who, Target, 5).
ERROR: Arguments are not sufficiently instantiated
```

With `Target` unknown there is nothing to subtract from. On the other hand, this works:

```prolog
?- age_in_months(Who, 84).
Who = teddy.
```

`animal/4` produces every animal and age, then `84 is Age * 12` only *checks* the result. A goal that
generates values placed **before** the arithmetic makes a rule usable “backwards”.

Two small built-ins *are* reversible, because they only deal with natural numbers:

```prolog
?- succ(X, 4).          % X + 1 = 4
X = 3.

?- succ(X, 0).          % no natural number before 0
false.

?- plus(2, Y, 5).       % 2 + Y = 5
Y = 3.
```

> **Formally.** `X is e` is defined only when $e$ is ground:
> $$X \;\texttt{is}\; e \;=\; \begin{cases} X \doteq [\![e]\!] & \operatorname{vars}(e) = \emptyset \\ \text{instantiation error} & \text{otherwise} \end{cases}$$
> where $\doteq$ means “unify with”.
> `succ/2` is the relation $\lbrace (n, n+1) \mid n \in \mathbb{N} \rbrace$, which you can query from either side.

## 7. Counting with `between/3`

Prolog has no `for` loop. To go through a range of numbers, you **generate** them by backtracking:

```prolog
?- between(1, 3, X).
X = 1 ;
X = 2 ;
X = 3.
```

It is Python's `range(1, 4)`. Watch out: Python excludes the upper bound, and `between/3` **includes**
it. The upper bound may be `inf`, which never ends (see lesson 06). With `X` given, it is just a test:

```prolog
?- between(1, 10, 5).
true.

?- between(1, 10, 11).
false.
```

SQL has no number generator in the standard. In MySQL you count with a recursive CTE
(see [`queries.sql`](queries.sql)):

```sql
WITH RECURSIVE numbers (x) AS (SELECT 1 UNION ALL SELECT x + 1 FROM numbers WHERE x < 3)
SELECT x FROM numbers;
```

> **Formally.** $\mathit{between}(L, H, X) \iff X \in \lbrace L, L+1, \dots, H \rbrace = [L, H] \cap \mathbb{Z}$, enumerated in increasing order.

## 8. Arithmetic on the village

`lesson.pl` turns the children's questions into rules. Every one is “look up, then compute”:

```prolog
age_in_months(Name, Months) :-              % SELECT name, age * 12 FROM animals
    animal(Name, _, Age, _),
    Months is Age * 12.

years_until(Name, Target, Years) :-         % ... WHERE :target - age >= 0
    animal(Name, _, Age, _),
    Years is Target - Age,
    Years >= 0.

age_gap(Parent, Child, Gap) :-              % a join, then a computed column
    parent(Parent, Child),
    animal(Parent, _, ParentAge, _),
    animal(Child, _, ChildAge, _),
    Gap is ParentAge - ChildAge.
```

```prolog
?- age_in_months(coco, M).
M = 72.

?- years_until(Who, 10, Y).
Who = bella,
Y = 1 ;
Who = coco,
Y = 4 ;
Who = teddy,
Y = 3.

?- age_gap(P, C, G), G > 35.
P = bruno,
C = teddy,
G = 38.
```

The comparison `Years >= 0` plays the part of `WHERE`: answers that fail it are simply never shown.
All three, as SQL, are in [`queries.sql`](queries.sql).

> **Formally.** A computed column is a projection through a function, here $f(a) = 12a$:
> $$\mathit{ageInMonths} = \lbrace (n, 12a) \mid (n, k, a, h) \in R_{\mathit{animal}} \rbrace$$

## 9. Preview: arithmetic that runs both ways

The library `clpfd` (*constraint logic programming over finite domains*) offers `#=`, an equality
that really **solves**:

```prolog
?- use_module(library(clpfd)).
true.

?- X #= Y + 1, Y = 3.
X = 4,
Y = 3.

?- 4 #= Y + 1.
Y = 3.
```

It is the tool for puzzles (lesson 15 has one). For everyday code, `is` and the comparisons are all
you need.

> **Formally.** `#=` posts the constraint $[\![e_1]\!] = [\![e_2]\!]$ over $\mathbb{Z}$ and lets the solver find the
> values. It is a relation, not an evaluation.

---

## Common mistakes

- **`X = A + 1` when you meant `X is A + 1`.** You get the term `5+1`, not `6`.
- **`<=` instead of `=<`.** A syntax error.
- **`==` to compare numbers.** `6 == 6.0` is false. Use `=:=` for numeric equality.
- **Arithmetic before the values exist.** `X is Y * 2, animal(_, _, Y, _)` fails with an
  instantiation error. Look the value up first, then compute.
- **Assuming one rounding rule.** `-7 // 2` is `-3` but `-7 div 2` is `-4`; `round(2.5)` is `3` in
  Prolog and `2` in Python.
- **`/` that is sometimes an integer.** `10 / 5` is `2` but `10 / 4` is `2.5`. Use `//` when you want
  an integer every time.
- **Re-using a variable as a counter.** `X is X + 1` can never be true: a variable gets its value
  once (lesson 05). Use a new variable: `X1 is X + 1`.

## Summary

| Idea | SQL | Prolog | Java / JS / Go / Python | Math |
| --- | --- | --- | --- | --- |
| evaluate | every expression | `X is E` | `eval`, normal expressions | $X = [\![E]\!]$ |
| build, don't evaluate | — | `X = 1 + 2` | an AST / expression tree | the term $+(1, 2)$ |
| numeric equality | `=` | `=:=` | `==` | $[\![a]\!] = [\![b]\!]$ |
| not equal / less-or-equal | `<>`, `<=` | `=\=`, `=<` | `!=`, `<=` | $\neq$, $\le$ |
| big integers | `DECIMAL(65)` at most | unbounded | Python `int`, `BigInteger`, `BigInt` | $\mathbb{Z}$ |
| truncating division | `DIV`, `MOD` | `//`, `rem` | Java `/`, `%` | $\operatorname{trunc}(a/b)$ |
| floor division | `FLOOR(a / b)` | `div`, `mod` | Python `//`, `%` | $\lfloor a/b \rfloor$ |
| a range of numbers | recursive CTE | `between(L, H, X)` | `range(L, H + 1)` | $X \in [L, H] \cap \mathbb{Z}$ |
| solve an equation | — | `library(clpfd)`, `#=` | a solver library | constraints over $\mathbb{Z}$ |

---

## Exercises

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/07-arithmetic/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 7.1 | ★ | `birth_year/2`: the year each animal was born (it is 2026). |
| 7.2 | ★ | `even_age/1`: animals whose age is an even number. |
| 7.3 | ★★ | `split_coins/4`: share coins equally and say how many are left over. |
| 7.4 | ★★ | `twice_as_old_in/3`: in how many years will one animal be exactly twice as old as another? |
| 7.5 | ★★★ | `ages_add_up_to/3`: pairs of animals whose ages add up to a total, each pair once. |
| 7.6 | ★★★ | `multiple_age_year/3`: use `between/3` to find the years when one age divides the other. |

**Next:** [Lesson 08 — Recursion (≈ `WITH RECURSIVE`)](../08-recursion/README.md)
