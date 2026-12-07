# Lesson 09 — Lists

> **Part II · How Prolog thinks** — lesson 9 of 22
> **SQL you already know:** `GROUP_CONCAT`, `JSON_ARRAY`, `JSON_LENGTH`, `MEMBER OF`
> **From Java / JS / Go / Python:** arrays and slices, destructuring `head, *tail = xs`, `map` /
> `filter` / `reduce`, arrow functions, a linked list
> **You will learn:** how to write lists, how `[H|T]` takes them apart, how to walk a list with
> recursion and with an accumulator, the built-in toolbox (`member`, `append`, `length`, `sort`, …),
> `maplist`, `include` and `foldl`, and how `append/3` runs backwards.

---

## The story

It is market day in Acorn Village. Benny writes his shopping list on a piece of paper:
*carrot, apple, carrot*. Teddy's list is *honey, honey, apple, honey* (he is a bear). Tom's list is
empty, because Tom forgot to eat again.


<a id="story-illustration"></a>

### Three market-day shopping lists

![Three market-day shopping lists](images/market-shopping-lists.webp)

A shopping list is not a table. It is **one value** with an order, that can contain the same thing
twice and that you carry around as a whole. SQL has no comfortable home for that (a list in one cell
breaks first normal form). Prolog has one built in: the **list**.

```console
$ swipl lessons/09-lists/lesson.pl
```

`lesson.pl` stores the shopping lists in `shopping_list/2` and defines a few list rules by hand.

---

## 1. Writing lists

```prolog
[carrot, apple, carrot]          % three elements, order matters, duplicates allowed
[]                               % the empty list
[rosie, 70, [carrot], animal(x)] % any terms, even lists and compound terms, can be mixed
```

It looks like a Python list or a JS array. SQL's closest relatives are `JSON_ARRAY('carrot', 'apple')`
in a JSON column, or the comma-separated string that `GROUP_CONCAT` produces.

Where the analogy breaks: a Prolog list is a **linked list**, like Lisp's or Haskell's, not an array.

- Getting the first element is instant. Getting the 1000th means walking past 999 others.
- A list never changes. “Adding” an element builds a new list, as with Java's immutable `List.of`.

> **Formally.** A list is a finite sequence $\langle x_1, \dots, x_n \rangle$ over terms, with
> $n \ge 0$ and $[\,] = \langle \rangle$.

## 2. Head and tail: `[H|T]`

`[H|T]` is a **pattern**. It matches any non-empty list: `H` gets the first element (the *head*), and
`T` gets **the list of everything else** (the *tail*).

```prolog
?- [H|T] = [carrot, apple, honey].
H = carrot,
T = [apple, honey].

?- [A, B | Rest] = [carrot, apple, honey].
A = carrot,
B = apple,
Rest = [honey].

?- [H|T] = [honey].
H = honey,
T = [].

?- [H|T] = [].
false.
```

That is exactly destructuring:

```python
head, *tail = ["carrot", "apple", "honey"]      # Python
```
```js
const [head, ...tail] = ["carrot", "apple", "honey"];   // JS
```

The differences: Prolog's pattern **fails** on an empty list instead of raising an error, and it
works in *both* directions (lesson 05). `[H|T] = X` also *builds* a list when `H` and `T` are known.

Patterns go straight into rule heads, and that is how most list code is written:

```prolog
?- shopping_list(teddy, [First|_]).
First = honey.
```

> **Formally.** `[H|T]` matches $\langle x_1, x_2, \dots, x_n \rangle$ iff $n \ge 1$, binding
> $H = x_1$ and $T = \langle x_2, \dots, x_n \rangle$.

## 3. A list is just a term

There is no special list *type* underneath. `[a, b, c]` is shorthand for a chain of two-argument
compound terms called `'[|]'`, ending in `[]`:

```prolog
?- L = [a|[b|[c|[]]]].
L = [a, b, c].

?- X = '[|]'(a, '[|]'(b, [])).
X = [a, b].
```

```
[a, b, c]  =   '[|]'
              /     \
             a      '[|]'
                   /     \
                  b      '[|]'
                        /     \
                       c       []
```

This is the classic *cons cell* linked list: in Java, `record Node(Object head, Node tail)` with
`null` at the end. A list whose end is still a variable, like `[1, 2|T]`, is a *partial list*. It is
open at the end, and you can fill `T` in later.

> **Formally.** Lists are the smallest set closed under two constructors:
> $$L \;::=\; [\,] \;\mid\; [H \mid L]$$

## 4. Walking a list with recursion

Since a list is either `[]` or `[H|T]`, nearly every list rule has **two clauses**: one for the empty
list (the base case) and one for head-plus-tail (the recursive case, on a shorter list). From
`lesson.pl`:

```prolog
my_length([], 0).
my_length([_|Tail], Length) :-
    my_length(Tail, TailLength),
    Length is TailLength + 1.

my_sum([], 0).
my_sum([Number|Numbers], Sum) :-
    my_sum(Numbers, Rest),
    Sum is Number + Rest.

my_member(Element, [Element|_]).          % it is the head ...
my_member(Element, [_|Tail]) :-           % ... or it is in the tail
    my_member(Element, Tail).

my_last([Last], Last).                    % a one-element list: that is the last one
my_last([_|Tail], Last) :-
    my_last(Tail, Last).
```

```prolog
?- my_length([carrot, apple, honey], N).
N = 3.

?- my_sum([70, 40, 38], S).
S = 148.

?- my_member(X, [carrot, apple]).
X = carrot ;
X = apple ;
false.
```

The same in Python, written recursively so you can compare clause by clause:

```python
def my_length(xs):
    if not xs:                    # my_length([], 0).
        return 0
    head, *tail = xs              # my_length([_|Tail], Length) :-
    return my_length(tail) + 1    #     ..., Length is TailLength + 1.
```

Why it terminates: every recursive call gets the **tail**, which is one element shorter. That is
lesson 08's shrinking measure, and here it is simply the length.

> **Formally.** Structural recursion defines a function by one equation per constructor:
> $$\operatorname{len}([\,]) = 0, \qquad \operatorname{len}([h \mid t]) = 1 + \operatorname{len}(t)$$

## 5. Accumulators: the loop variable

`my_sum/2` adds up *on the way back* from the recursion. Usually you would write a loop with a
running total:

```python
total = 0
for x in numbers:
    total = total + x
```

The Prolog version passes the running total down as an extra argument, an **accumulator**
(you met it with `factorial_acc/2` in lesson 08):

```prolog
sum_acc(Numbers, Sum) :-
    sum_acc(Numbers, 0, Sum).                 % total = 0

sum_acc([], Sum, Sum).                        % loop over: the total is the answer
sum_acc([Number|Numbers], Total0, Sum) :-
    Total is Total0 + Number,                 % total = total + x
    sum_acc(Numbers, Total, Sum).             % next x
```

```prolog
?- sum_acc([70, 40, 38], S).
S = 148.
```

`Total0` and `Total` are the *before* and *after* values of the loop variable. A variable cannot
change, so each step gets a new name. The recursive call is the last goal, so this runs as a real
loop (last-call optimisation).

> **Formally.** With accumulator $a$, the list is folded from the left:
> $$\mathit{acc}([\,], a) = a, \qquad \mathit{acc}([h \mid t], a) = \mathit{acc}(t, a + h), \qquad \operatorname{sum}(xs) = \mathit{acc}(xs, 0)$$

## 6. The built-in toolbox

You will rarely write `my_length` yourself. SWI-Prolog's library has the usual operations, and they
are autoloaded, so no import is needed. All answers below are real:

| Goal | Answer | Python / SQL cousin |
| --- | --- | --- |
| `member(apple, [carrot, apple, honey])` | `true` | `"apple" in xs`; MySQL `'apple' MEMBER OF (json)` |
| `member(F, [carrot, apple, honey])` | `F = carrot ; F = apple ; F = honey` | `for f in xs:` |
| `memberchk(apple, [carrot, apple, honey])` | `true` (once, no choice point) | `"apple" in xs` |
| `length([a, b, c], N)` | `N = 3` | `len(xs)`; `JSON_LENGTH` |
| `nth0(0, [carrot, apple, honey], X)` | `X = carrot` | `xs[0]` |
| `nth1(1, [carrot, apple, honey], X)` | `X = carrot` | SQL counts from 1 |
| `nth1(I, [carrot, apple, honey], apple)` | `I = 2` | `xs.index("apple") + 1` |
| `last([carrot, apple, honey], X)` | `X = honey` | `xs[-1]` |
| `append([a, b], [c], L)` | `L = [a, b, c]` | `xs + ys` |
| `reverse([1, 2, 3], R)` | `R = [3, 2, 1]` | `xs[::-1]` |
| `msort([b, a, c, a], S)` | `S = [a, a, b, c]` | `sorted(xs)` |
| `sort([b, a, c, a], S)` | `S = [a, b, c]` | `sorted(set(xs))`: **drops duplicates!** |
| `sort(0, @>=, [3, 1, 2, 3], S)` | `S = [3, 3, 2, 1]` | `sorted(xs, reverse=True)` |
| `sum_list([70, 40, 38], S)` | `S = 148` | `sum(xs)` |
| `max_list([70, 40, 38], M)` | `M = 70` | `max(xs)` |
| `list_to_set([a, b, a, c, b], S)` | `S = [a, b, c]` | `dict.fromkeys(xs)` (keeps order) |
| `numlist(1, 5, L)` | `L = [1, 2, 3, 4, 5]` | `list(range(1, 6))` |

Watch out for `sort/2`: it **removes duplicates**, which SQL's `ORDER BY` never does. Use `msort/2`
to keep them. `sort/4` is the general version: `sort(Key, Order, List, Sorted)`, where `Key = 0`
means the whole element and `Order` is one of `@<`, `@>`, `@=<`, `@>=`. The `=` versions keep
duplicates.

```prolog
?- shopping_list(teddy, L), msort(L, S).
L = [honey, honey, apple, honey],
S = [apple, honey, honey, honey].

?- shopping_list(teddy, L), sort(L, S).
L = [honey, honey, apple, honey],
S = [apple, honey].
```

> **Formally.** `msort` returns the sorted permutation; `sort/2` returns the sorted *set*:
> $\operatorname{sort}(xs) = \operatorname{msort}(\operatorname{set}(xs))$.

## 7. `append/3` runs backwards

`append(X, Y, Z)` does not mean “append X and Y”. It states a **relation**: *Z is X followed by Y*.
Give it any two and it finds the third. Give it only `Z`, and it finds **every way to cut Z in two**:

```prolog
?- append(X, Y, [a, b, c]).
X = [],
Y = [a, b, c] ;
X = [a],
Y = [b, c] ;
X = [a, b],
Y = [c] ;
X = [a, b, c],
Y = [] ;
false.

?- append(X, [c], [a, b, c]).        % "what comes before the final c?"
X = [a, b] ;
false.
```

No `concat` function in Java or Python can do that. It is lesson 05's unification and lesson 06's
backtracking working together. (Lesson 07's warning still holds: arithmetic like `is` does *not*
run backwards. Only relations built from unification do.)

> **Formally.** $\mathit{append}(X, Y, Z) \iff X \mathbin{+\!\!+} Y = Z$. For a list $Z$ of length $n$
> there are exactly $n + 1$ solutions with $X, Y$ unknown.

## 8. `maplist`, `include`, `foldl`: map, filter, reduce

Instead of writing the recursion each time, pass a goal to a **higher-order** predicate. Short
anonymous goals are written with `>>`. The library is `yall` ("yet another lambda library"), and
it is autoloaded. `[X, Y]>>(Y is X * 12)` is Prolog's version of JS's `(x) => x * 12`.

| Prolog | JS / Python | does |
| --- | --- | --- |
| `maplist(G, Xs, Ys)` | `xs.map(g)` | apply `G` to each pair of elements |
| `maplist(G, Xs)` | `xs.every(g)`, `all(...)` | check `G` for every element |
| `include(G, Xs, Ys)` | `xs.filter(g)` | keep the elements where `G` succeeds |
| `exclude(G, Xs, Ys)` | `xs.filter(x => !g(x))` | drop them |
| `partition(G, Xs, In, Out)` | — | both at once |
| `foldl(G, Xs, V0, V)` | `xs.reduce(g, v0)` | carry an accumulator through the list |

```prolog
?- maplist([X, Y]>>(Y is X * 12), [1, 2, 3], L).
L = [12, 24, 36].

?- maplist(atom, [a, 1, c]).
false.

?- include([F]>>food(F, red), [carrot, apple, honey, strawberry], Red).
Red = [apple, strawberry].

?- partition([X]>>(X < 12), [70, 6, 11, 40], Kids, Grown).
Kids = [6, 11],
Grown = [70, 40].

?- foldl([X, A0, A]>>(A is A0 + X), [1, 2, 3], 0, Sum).
Sum = 6.
```

The goal can look things up in the village, which is where Prolog's version beats a plain `map`.
Here are the colours of everything on Benny's list:

```prolog
?- shopping_list(benny, L), maplist([F, C]>>food(F, C), L, Colours).
L = [carrot, apple, carrot],
Colours = [orange, red, orange].
```

> **Formally.**
> $$\operatorname{map}(f, \langle x_i \rangle) = \langle f(x_i) \rangle, \qquad \operatorname{filter}(p, xs) = \langle x \in xs \mid p(x) \rangle, \qquad \operatorname{foldl}(g, \langle x_1, \dots, x_n \rangle, v_0) = g(x_n, \dots g(x_2, g(x_1, v_0)))$$
> `foldl/4` calls `G(X, V0, V)` with the element first and the old accumulator second.

## 9. Lists from the village (a preview)

Facts are rows, and a list is one value. `findall/3` collects all answers of a query into one list,
like `GROUP_CONCAT` or `JSON_ARRAYAGG` in MySQL:

```prolog
?- findall(N, animal(N, rabbit, _, _), Rabbits), length(Rabbits, Count).
Rabbits = [rosie, tom, lily, benny, bella, coco],
Count = 6.
```

Lesson 12 covers this family (`findall`, `bagof`, `setof`, `aggregate_all`) and how they map to
`GROUP BY`.

> **Formally.** `findall(T, G, L)` turns the answer *sequence* of `G` into one list value:
> $L = \langle T\theta_1, T\theta_2, \dots \rangle$.

---

## Common mistakes

- **`[H, T]` instead of `[H|T]`.** `[H, T]` matches only lists of exactly two elements, and `T` is
  then an element, not the tail.
- **Forgetting the `[]` clause.** The recursion has no base case and simply fails at the end.
- **`sort/2` when duplicates matter.** It removes them. Use `msort/2` or `sort/4` with `@=<`/`@>=`.
- **Mixing up `nth0` and `nth1`.** `nth0` counts from 0 (Python), `nth1` from 1 (SQL).
- **Using `member/2` as a test inside a loop and getting extra answers.** `member` leaves a choice
  point and may succeed several times; for a yes/no test use `memberchk/2`.
- **Appending to the end inside a loop.** `append(Acc, [X], Acc1)` copies the whole list every
  time. Build the list in reverse with `[X|Acc]` and `reverse/2` once at the end, or collect with
  `findall/3`.
- **Expecting `is/2` to run backwards through a list rule.** `my_length(L, 3)` finds `L`, but
  `my_sum(L, 10)` cannot invent the numbers.

## Summary

| Idea | SQL | Prolog | Java / JS / Go / Python | Math |
| --- | --- | --- | --- | --- |
| a list value | `JSON_ARRAY(...)`, a `GROUP_CONCAT` string | `[a, b, c]` | array / slice / list | $\langle x_1, \dots, x_n \rangle$ |
| empty list | `'[]'` | `[]` | `[]` | $\langle \rangle$ |
| head and tail | `JSON_EXTRACT` at index 0 | `[H\|T]` | `head, *tail = xs` | $[h \mid t]$ |
| membership | `MEMBER OF` | `member/2`, `memberchk/2` | `x in xs` | $x \in xs$ |
| length | `JSON_LENGTH` | `length/2` | `len(xs)` | $\lvert xs \rvert$ |
| concatenation | `JSON_MERGE_PRESERVE` | `append/3` (both ways) | `xs + ys` | $X \mathbin{+\!\!+} Y = Z$ |
| sort keeping duplicates | `ORDER BY` | `msort/2` | `sorted(xs)` | sorted permutation |
| map / filter / reduce | expressions / `WHERE` / aggregates | `maplist`, `include`, `foldl` | `map`, `filter`, `reduce` | $f^{*}$, $\sigma_p$, fold |
| rows into one list | `GROUP_CONCAT`, `JSON_ARRAYAGG` | `findall/3` | list comprehension | $\langle T\theta_i \rangle$ |

---

## Exercises

<a id="exercise-9-4"></a>

### Choosing food by colour

Read the four foods on the counter from left to right. In exercise 9.4, move only the foods of the requested colour into the basket, keeping their order.

![A carrot, an apple, a honey jar and a strawberry wait beside an empty basket](images/sorting.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/09-lists/exercises.pl
```

| # | Level | Task |
| --- | --- | --- |
| 9.1 | ★ | `second/2`: the second element of a list, using only a pattern. |
| 9.2 | ★★ | `count_of/3`: how many times does Teddy have honey on his list? |
| 9.3 | ★★ | `my_reverse/2`: reverse a list with an accumulator. |
| 9.4 | ★★ | `foods_of_colour/3`: keep only the foods of a given colour. |
| 9.5 | ★★ | `ages_of/2`: names to ages with `maplist`, and then backwards. |
| 9.6 | ★★★ | `family_line/3`: the list of animals from an ancestor down to a descendant. |

**Next:** [Lesson 10 — Negation and the closed world (≈ `NOT EXISTS`)](../10-negation/README.md)
