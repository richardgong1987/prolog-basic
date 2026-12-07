# Lesson 17 — Operators: your own syntax

> **Part V · Talking to the world** — lesson 17 of 22
> **SQL you already know:** operator precedence (`*` before `+`, `AND` before `OR`), PostgreSQL `CREATE OPERATOR`, `UNION` / `INTERSECT` / `EXCEPT`
> **From Java / JS / Go / Python:** operator overloading (Python `__add__`, Kotlin `infix fun`), precedence tables, expression trees (Python `ast`)
> **You will learn:** that `+`, `,` and even `:-` are just names of compound terms; how precedence and
> associativity decide the shape of the tree; how to declare your own operators with `op/3` and write
> facts and rules that read like sentences (`rosie likes carrot`); and how to build small evaluators of
> your own: a calculator that knows `5!`, and picnic-basket set operators.

This lesson builds on lesson 05 (terms and `=..`) and lesson 07 (`is` walks an expression tree). Part V
is about talking to the world. Before Prolog listens to the keyboard (lesson 18), we teach it to read
*our* way of writing.

---

## The story

It is a rainy afternoon in the Acorn Village schoolhouse. Coco copies facts into her notebook:
`likes(rosie, carrot).` `likes(coco, apple).` She frowns. *"It looks like a shopping list. Nobody
talks like that."* Mr. Owl smiles. He writes one magic line at the top of the chalkboard,
`:- op(700, xfx, likes).`, and under it: `rosie likes carrot.` *"The same fact,"* he says, *"in a
nicer coat."*

At the back of the room, Benny has his own slate. He is building a calculator. He wants a key that
answers *"how many ways can five friends line up for the slide?"* (he writes it `5!`), and a key that
glues words together: `rosie ++ ' is ' ++ 70`. And on Saturday there is a picnic. Which snacks go in
the shared basket? Coco says: *"Everything that I like **and** Teddy likes."* Benny wants to write
that down, too, exactly as she said it.

<a id="story-illustration"></a>

### Mr. Owl shows Coco the same fact in two coats

![Mr. Owl points at a chalkboard that shows likes(rosie, carrot) and rosie likes carrot side by side, joined by an arrow labelled "same term"; Coco asks a question and Benny points at his slate](images/two-coats-chalkboard.svg)

Read the yellow labels on the **chalkboard** in order: **1. the magic line** is the `op/3` directive,
**2. same term** is the arrow between the plain coat and the nicer coat, and **3. the tree inside
both** points at the term `likes` with its two branches. **Benny's slate: new keys** shows the two
keys he wants, and the **picnic basket** waits for Saturday. The bubbles say who is talking. Name tags
are atoms: `coco` and `benny` are in the knowledge base. Mr. Owl's grey italic tag means he lives
outside it.

The rules are in [`lesson.pl`](lesson.pl). Load them with:

```console
$ swipl lessons/17-operators/lesson.pl
```

---

## 1. Operators are just terms

You met this tree in lesson 07: `1 + 2 * 3` is not a sum. It is the term `+(1, *(2, 3))`. That is the
whole secret of this lesson. **An operator is just a nicer way to write a compound term.** The operator
is the functor; the things around it are the arguments.

```prolog
?- 1 + 2 * 3 = +(1, *(2, 3)).
true.

?- X = 1 + 2 * 3, X =.. [Op, Left, Right].
X = 1+2*3,
Op = (+),
Left = 1,
Right = 2*3.
```

```
        +            the operator that is used last sits on top (the root)
       / \
      1   *
         / \
        2   3
```

Python's `ast.parse("1 + 2 * 3")` builds the same tree: a `BinOp(Add)` whose right side is a `BinOp(Mult)`.

**Operator names are atoms.** An atom can be made of letters (`rosie`), or entirely of *symbol
characters* `+ - * / \ ^ < > = ~ : . ? @ # & $`. Symbol atoms need no quotes:

```prolog
?- atom(+), atom(=..), atom(-->), atom(\==).
true.
```

**Even Prolog's own punctuation is operators.** `:-` joins a head and a body, `,` means *and*, `;`
means *or*. A whole rule is one term:

```prolog
?- write_canonical((grandparent(G, C) :- parent(G, P), parent(P, C))).
:-(grandparent(A,B),','(parent(A,C),parent(C,B)))
true.
```

The functor of a rule is `:-`. Its body is a `','` term. This is why Prolog programs can read and
build other Prolog programs: to Prolog, a program is just data (more of that in lesson 20).

> **Formally.** A term is a constant, a variable, or $f(t_1, \dots, t_n)$. An operator adds new
> *spellings* for terms of arity 1 or 2, and nothing else. For an operator $\mathit{op}$:
> $$a \;\mathit{op}\; b \;\equiv\; \mathit{op}(a, b) \qquad\quad \mathit{op}\; a \;\equiv\; \mathit{op}(a) \qquad\quad a \;\mathit{op} \;\equiv\; \mathit{op}(a)$$
> (infix, prefix, postfix). The set of terms is the same with or without operators.

## 2. Precedence: who holds on tighter

In SQL, `SELECT 1 + 2 * 3` gives `7`, because `*` goes first. Prolog decides the same thing with a
number. Every operator has a **priority** between 1 and 1200.

Think of priority as **glue**. A *low* number is *strong* glue: `*` (400) holds `2` and `3` together
before `+` (500) can grab anything. The operator with the *highest* number is the weakest glue. It is
used last, so it becomes the root of the tree. Brackets are the strongest glue of all: a term in
brackets has priority 0.

```prolog
?- X is 1 + 2 * 3.
X = 7.

?- X is (1 + 2) * 3.
X = 9.

?- current_op(P, T, *).
P = 400,
T = yfx.
```

`current_op(Priority, Type, Name)` looks an operator up, like a page in a precedence table. Some names
are listed twice: `current_op(P, T, -)` answers `200 fy` (the sign in `- 1`) and `500 yfx` (subtract
in `5 - 1`). These are the built-in operators you meet most often (lower number = holds on tighter):

| Priority | Type | Operators | What they do |
| --- | --- | --- | --- |
| 1200 | `xfx` | `:-` `-->` | rule, grammar rule (lesson 20) |
| 1200 | `fx` | `:-` `?-` | directive, query |
| 1100 | `xfy` | `;` | or |
| 1050 | `xfy` | `->` | if-then (lesson 11) |
| 1000 | `xfy` | `,` | and |
| 900 | `fy` | `\+` | not provable (lesson 10) |
| 700 | `xfx` | `=` `\=` `==` `\==` `@<` `=..` `is` `=:=` `=\=` `<` `>` `=<` `>=` | compare, unify, compute |
| 500 | `yfx` | `+` `-` | add, subtract |
| 400 | `yfx` | `*` `/` `//` `mod` `rem` | multiply, divide |
| 200 | `xfy` | `^` | power |
| 200 | `xfx` | `**` | power |
| 200 | `fy` | `-` `+` | sign |

SQL has a table just like it (MySQL calls it *operator precedence*): `*` before `+`, comparisons after
that, then `NOT`, then `AND`, then `OR`. Prolog's `,` (1000) before `;` (1100) is the same idea as
`AND` before `OR`, the trap from lesson 03.

> **Formally.** Let $\operatorname{pri}(t)$ be the priority of a term $t$:
> $$\operatorname{pri}(t) = \begin{cases} p & t \text{ is written with an operator of priority } p \text{ at its root} \\ 0 & t \text{ is atomic, a variable, written } f(\dots) \text{, or in brackets} \end{cases}$$
> The reader builds the tree whose root is the operator with the largest $p$. Lower $p$ means deeper
> in the tree, so it is applied first.

## 3. Associativity: the seven types

What is `10 - 4 - 3`? It could be `(10 - 4) - 3 = 3` or `10 - (4 - 3) = 9`. SQL says `3`: it reads
left to right. Prolog says `3` too, but for a reason you can look up: the operator's **type**.

A type is a tiny picture of the operator. `f` is the operator itself; `x` and `y` are its arguments:

- **`x`**: this argument must have a priority *strictly lower* than the operator's.
- **`y`**: this argument may have a priority *lower or equal*.

`-` is `yfx`. Its left side may hold another `-`, so the tree grows to the left:

```prolog
?- X is 10 - 4 - 3.
X = 3.

?- write_canonical(10 - 4 - 3).
-(-(10,4),3)
true.

?- X is 2 ^ 3 ^ 2.
X = 512.
```

`^` is `xfy`, so the tree grows to the right: `2 ^ (3 ^ 2)` is `2 ^ 9`. Here are all seven types:

| Type | Kind | Built-in examples | So … |
| --- | --- | --- | --- |
| `xfx` | infix, no chains | `=` `<` `is` `:-` | `a = b = c` is a syntax error |
| `xfy` | infix, groups to the right | `,` `;` `^` | `a ^ b ^ c` is `a ^ (b ^ c)` |
| `yfx` | infix, groups to the left | `+` `-` `*` `/` | `a - b - c` is `(a - b) - c` |
| `fy` | prefix, may repeat | `\+` `-` | `\+ \+ G` and `- - 1` are fine |
| `fx` | prefix, no repeats | `:-` `?-` | `:- :- a` is a syntax error |
| `xf` | postfix, no repeats | (Benny's `!` in section 6) | `3 ! !` is a syntax error |
| `yf` | postfix, may repeat | (none built in) | `3 ! !` would be `(3 !) !` |

There is no `yfy`: with a `y` on both sides, `a - b - c` would have two trees, and Prolog never
guesses.

**No chains for `xfx`.** SQL happily chains comparisons, and quietly compares a 0/1 result:

```sql
SELECT 1 < 2 < 3;     -- 1
SELECT 3 > 2 > 1;     -- 0  (3 > 2 is 1, and 1 > 1 is false!)
```

Prolog refuses, because `<` is `xfx`:

```prolog
?- X = (1 < 2 < 3).
ERROR: Syntax error: Operator priority clash
```

Write what you mean: `1 < 2, 2 < 3`.

**Prefix repeats need `fy`.** `\+` is `fy`, so a double negation reads fine. It is the classic trick
"is this provable?" without keeping any bindings:

```prolog
?- \+ \+ likes(coco, apple).
true.

?- X = (- - 1), write_canonical(X).
-(-(1))
X = - - 1.
```

Older books write `not not G`. In SWI-Prolog `not` is an ordinary predicate, not an operator, so
`?- not not true.` is `Syntax error: Operator expected`. Write `\+ \+ G` or `not(not(G))`.

> **Formally.** For an infix operator of priority $p$, its arguments $a$ and $b$ must satisfy
> $$\mathit{xfx}: \operatorname{pri}(a) < p \wedge \operatorname{pri}(b) < p \qquad \mathit{xfy}: \operatorname{pri}(a) < p \wedge \operatorname{pri}(b) \le p \qquad \mathit{yfx}: \operatorname{pri}(a) \le p \wedge \operatorname{pri}(b) < p$$
> and the same for prefix and postfix. Hence `10 - 4 - 3` $= (10 - 4) - 3$ (left associative),
> `2 ^ 3 ^ 2` $= 2^{(3^2)}$ (right associative), and `1 < 2 < 3` has no tree at all.

## 4. Your own operators: `op/3`

Mr. Owl's magic line is a **directive**, a goal that runs while the file is being read:

```prolog
:- op(700, xfx, likes).
```

It says: *from now on, read `A likes B` as `likes(A, B)`.* He picked `700 xfx` because `likes` is a
statement *between two things*, like `=` and `<`, and because `rosie likes carrot likes honey` would
be nonsense.

The directive does **not** create a predicate or a table. `likes/2` already lives in `village.pl`,
unchanged. Only the *reader* learned a new spelling. So both coats find the same facts:

```prolog
?- coco likes Food.
Food = apple ;
Food = strawberry.

?- rosie likes carrot.
true.

?- likes(rosie, carrot) == (rosie likes carrot).
true.
```

**Rules can wear the coat, too.** You can even mix both spellings in one body:

```prolog
:- op(700, xfx, shares_a_snack_with).

A shares_a_snack_with B :-
    A likes Food,
    likes(B, Food),
    A \== B.
```

```prolog
?- coco shares_a_snack_with Who.
Who = benny ;
Who = teddy ;
Who = lily ;
Who = bella ;
false.
```

**A postfix operator** puts the name *after* its argument:

```prolog
:- op(200, xf, is_little).

Name is_little :-
    animal(Name, _, Age, _),
    Age < 10.
```

```prolog
?- Who is_little.
Who = bella ;
Who = coco ;
Who = teddy.
```

Four rules for your own operators:

1. **The directive comes first.** Prolog reads a file from top to bottom. A line that uses `likes`
   before the `op/3` line is a syntax error.
2. **Pick a free name.** `?- current_op(P, T, likes).` should say `false` first. Never re-declare `+`
   or `=`: every file read after that would change meaning.
3. **Pick the priority by its neighbours.** Between two things, like `=`: 700. Tighter than `+`: below
   500. Inside arguments and lists, standard Prolog wants at most 999 (the `,` there is 1000).
4. **Brackets settle clashes.** `X = rosie likes carrot` puts two `700 xfx` operators side by side:

   ```prolog
   ?- X = rosie likes carrot.
   ERROR: Syntax error: Operator priority clash

   ?- X = (rosie likes carrot).
   X = (rosie likes carrot).
   ```

   That is also why Prolog *prints* the answer with brackets.

How other languages do it:

| Language | Declaring an operator | Gives it meaning? |
| --- | --- | --- |
| Prolog | `:- op(700, xfx, likes).` | No: syntax only. The meaning is your predicate. |
| Haskell | `infixl 6 +++` | No: the meaning is a separate function. |
| Kotlin | `infix fun likes(food: Food)` | Yes, one name only; no new precedence. |
| Python | `def __add__(self, other)` | Yes, but only for the existing symbols. |
| PostgreSQL | `CREATE OPERATOR <~> (FUNCTION = …)` | Yes: it names the function at once. |

> **Formally.** Let $O$ be the operator table, a set of triples $(\mathit{name}, p, \tau)$. The reader is
> a function $\operatorname{read}_O : \Sigma^{*} \to \mathit{Term}$. The directive changes only $O$:
> $$O' = O \cup \lbrace (\texttt{likes}, 700, \mathit{xfx}) \rbrace \qquad \operatorname{read}_{O'}(\texttt{"rosie likes carrot"}) = \texttt{likes(rosie, carrot)}$$
> The program $P$ and its answers stay the same. `op(0, xfx, likes)` removes the triple again.

## 5. Operators do not compute

An operator only changes how a term is *written*. It never makes anything *happen*. You saw this in
lesson 07: `X = 1 + 2` gives `X = 1+2`, and `1 + 2 = 3` is `false`. `is` and `=:=` evaluate, but only
the functions they know. `likes` is a fine operator, yet `is` has no idea how to calculate with it:

```prolog
?- X is (3 likes 4).
ERROR: Arithmetic: `(likes)/2' is not a function
```

**A minus sign or a minus operator?** `-1` with no space is a *number*. `- 1` with a space is the
*term* `-(1)`: the prefix operator applied to `1`. `X is - 1` turns it into the number `-1`, but `=`
only sees the tree:

```prolog
?- X = -1, integer(X).
X = -1.

?- X = - 1, integer(X).
false.

?- X = - 1, write_canonical(X).
-(1)
X = - 1.
```

SQL makes no difference between the two. In Prolog it matters whenever you *compare terms*: `- 1 == -1`
is `false`.

> **Formally.** Let $F$ be the set of evaluable functors ($+, -, *, /, \operatorname{sqrt}, \dots$).
> `is` computes $[\![e]\!]$ only for terms built from numbers and $F$. `op/3` changes the reader's
> table $O$, never $F$:
> $$\texttt{likes} \notin F \;\Rightarrow\; X \;\texttt{is}\; (3 \;\texttt{likes}\; 4) \text{ raises a type error}$$

## 6. Benny's chalkboard calculator: your own evaluator

Benny wants two new keys. `5!` (say *five factorial*) is the number of ways five friends can stand in
a line: $5 \times 4 \times 3 \times 2 \times 1 = 120$. `++` glues words. `is` knows neither, so Benny
writes his own `is`. He calls it `means`:

```prolog
:- op(700, xfx, means).     % Value means Expression
:- op(200, xf,  !).         % 5!  is  5 * 4 * 3 * 2 * 1
:- op(500, yfx, ++).        % rosie ++ ' and ' ++ tom  glues words together
```

Yes, `!` is also the cut. That is fine: a lone `!` in a rule body is still the cut, and `5!` is the
term `!(5)`. `500 yfx` puts `++` next to `+`, so it chains to the left.

**Benny's first try** knows `!` only when it sits at the very top of the tree:

```prolog
first_try_means(Value, N !) :- !,
    factorial(N, Value).
first_try_means(Value, Expression) :-
    Value is Expression.
```

```prolog
?- first_try_means(X, 5!).
X = 120.

?- first_try_means(X, 5! + 6!).
ERROR: Arithmetic: `(!)/1' is not a function
```

Why? The root of `5! + 6!` is `+`, not `!`. The first clause does not match, so the second hands the
whole tree to `is`, which finds `!` deep inside and gives up:

```
        +          <- root: the first clause wanted ! here
       / \
      !   !        <- is/2 meets these and gives up
      |   |
      5   6
```

**The fix: work out both sides first, then combine.** Each operator gets its own clause. Each clause
calls `means` on its pieces, which are smaller trees, so the recursion always ends (lesson 08):

```prolog
Value means Number :-
    number(Number), !,
    Value = Number.
% ... and an atom means itself
Value means A + B :- !,
    X means A,
    Y means B,
    Value is X + Y.
% ... the same for -, * and /
Value means N ! :- !,
    M means N,
    factorial(M, Value).
Value means A ++ B :- !,
    X means A,
    Y means B,
    atomic_list_concat([X, Y], Value).
Value means Expression :-           % anything else: sqrt(16), max(3, 7), ...
    Value is Expression.
```

The cut after each head means *"this is the right clause; never try the catch-all at the bottom"*
(lesson 11). The last clause is the **catch-all**: whatever Benny has no key for, he passes to `is`.

```prolog
?- X means 5! + 6!.
X = 840.

?- X means (2 + 1)!.
X = 6.

?- X means 2 + 1!.
X = 3.

?- X means rosie ++ ' is ' ++ 7 * 10.
X = 'rosie is 70'.

?- X means sqrt(16).
X = 4.0.
```

Read the third one with the glue rule: `!` (200) holds tighter than `+` (500), so it is `2 + (1!)`.
In the fourth one, `*` (400) holds tighter than `++` (500), and `++` groups to the left. So it is
`(rosie ++ ' is ') ++ (7 * 10)`. `atomic_list_concat/2` turns the number `70` into text on the way.

**`+` means what you say it means.** Inside `means`, the `+` clause could do anything: join lists,
add up apples, print a picture. Prolog's own `is` is not affected. That is operator overloading, like
Python's `def __add__(self, other)` or Kotlin's `operator fun plus`.

SQL can name a function (`CREATE FUNCTION`), but it cannot add new syntax. PostgreSQL once had exactly
Benny's key, `SELECT 5 !;`. Version 14 removed postfix operators, and today it is `factorial(5)`.

> **Formally.** `means` defines a value function $v$ by structural recursion on the tree, with
> $n! = \prod_{i=1}^{n} i$ and $\cdot$ joining text:
> $$v(e) = \begin{cases} e & e \text{ is a number or an atom} \\ v(a) + v(b) & e = a + b \quad (\text{also } -, *, /) \\ v(n)! & e = n\,! \\ v(a) \cdot v(b) & e = a \mathbin{+\!\!+} b \\ [\![e]\!] & \text{otherwise (the catch-all)} \end{cases}$$
> Every recursive call is on a proper subterm, so $v$ terminates on every finite tree.

## 7. Picnic baskets: set operators

Saturday is picnic day. A basket is a list of snacks, and an animal's name stands for the snacks it
likes (from `likes/2`). Coco wants to say *coco **and** teddy* and mean *the snacks both of us like*.
Three new operators, with SQL's names in the comments:

```prolog
:- op(700, xfx, holds).     % Basket holds SetExpression
:- op(400, yfx, and).       % in both baskets       (SQL INTERSECT)
:- op(500, yfx, or).        % in either basket      (SQL UNION)
:- op(500, yfx, minus).     % in the first one only (SQL EXCEPT)
```

`and` (400) holds tighter than `or` (500), just as `*` holds tighter than `+`, and just as standard SQL
does `INTERSECT` before `UNION`.

```prolog
?- X holds coco.
X = [apple, strawberry].

?- X holds teddy.
X = [honey, apple].
```

**The first try at *or*** pours both baskets into one:

```prolog
?- first_try_or([apple, strawberry], [honey, apple], X).
X = [apple, strawberry, honey, apple].
```

Two apples! That is SQL's `UNION ALL`. The real `or` skips a snack that is already in the first
basket, like `UNION`. Like `means`, every clause works out both sides first, so expressions nest:

```prolog
% a list stands for itself (first clause, not shown)
Basket holds Name :-
    atom(Name), !,
    findall(Food, Name likes Food, Basket).
Basket holds A and B :- !,
    X holds A,
    Y holds B,
    findall(Food, (member(Food, X), memberchk(Food, Y)), Basket).
Basket holds A or B :- !,
    X holds A,
    Y holds B,
    findall(Food,
            (   member(Food, X)
            ;   member(Food, Y), \+ memberchk(Food, X)    % no second apple
            ),
            Basket).
% minus: member(Food, X), \+ memberchk(Food, Y)
```

```prolog
?- X holds coco and teddy.
X = [apple].

?- X holds coco or teddy.
X = [apple, strawberry, honey].

?- X holds lily minus coco.
X = [carrot].

?- X holds coco and teddy or lily.
X = [apple, carrot, strawberry].

?- X holds coco and (teddy or lily).
X = [apple, strawberry].
```

The fourth line is `(coco and teddy) or lily`, because `and` is stronger glue. The SQL twin of
`coco and teddy`:

```sql
SELECT food FROM likes WHERE animal = 'coco'
INTERSECT
SELECT food FROM likes WHERE animal = 'teddy';
-- apple
```

Careful: SQLite reads `UNION`, `INTERSECT` and `EXCEPT` strictly left to right, with no priorities.
`coco and teddy or lily` happens to be left to right anyway. For `coco and (teddy or lily)` SQLite
needs a subquery (see [`queries.sql`](queries.sql)).

SWI-Prolog already has these three as plain predicates on lists:

| Set idea | Our operator | Built-in | SQL |
| --- | --- | --- | --- |
| both | `A and B` | `intersection(A, B, C)` | `INTERSECT` |
| either | `A or B` | `union(A, B, C)` | `UNION` |
| first only | `A minus B` | `subtract(A, B, C)` | `EXCEPT` |
| drop repeats | | `list_to_set(L, S)` | `DISTINCT` |

```prolog
?- intersection([apple, strawberry], [honey, apple], X).
X = [apple].

?- union([apple, strawberry], [honey, apple], X).
X = [strawberry, honey, apple].

?- subtract([apple, strawberry], [honey, apple], X).
X = [strawberry].
```

`union/3` keeps a different order from ours: first what only the first list has, then the whole second
list. As sets, the answers are equal.

> **Formally.** Let $S(a) = \lbrace f \mid \texttt{likes}(a, f) \rbrace$ be the snacks of animal $a$, and let a
> list stand for the set of its elements. `holds` computes the value $[\![e]\!]$ of a set expression:
> $$[\![a]\!] = S(a) \qquad [\![A \;\texttt{and}\; B]\!] = [\![A]\!] \cap [\![B]\!] \qquad [\![A \;\texttt{or}\; B]\!] = [\![A]\!] \cup [\![B]\!] \qquad [\![A \;\texttt{minus}\; B]\!] = [\![A]\!] \setminus [\![B]\!]$$
> With $\texttt{and}$ at 400 and $\texttt{or}$ at 500: $A \cap B \cup C = (A \cap B) \cup C$.

---

## Common mistakes

- **Using an operator before its `op/3` line.** `Syntax error: Operator expected`. Put the directives
  at the top of the file.
- **Expecting `op/3` to give meaning.** It only teaches the reader. `X is (3 likes 4)` is an error;
  the meaning comes from the predicate you write.
- **Two `700` operators side by side.** `X = rosie likes carrot` is a priority clash. Add brackets:
  `X = (rosie likes carrot)`.
- **Chaining an `xfx` operator.** `1 < 2 < 3` is a syntax error. Write `1 < 2, 2 < 3`.
- **Symbol characters glue together.** `X=-1` reads `=-` as one atom, and `3--1` reads `--`: both are
  syntax errors. Put spaces around operators: `X = -1`, `3 - -1`. But `- 1` (with a space) is the
  term `-(1)`, not a number.
- **`not not G`.** Not an operator in SWI-Prolog. Use `\+ \+ G`.
- **Evaluating only the top of the tree.** Benny's first try: `5! + 6!` fails because `is` meets `!`
  inside. Work out both sides first, then combine.
- **Trusting the catch-all too far.** `X means sqrt(3!)` hands the whole term to `is`, which meets `!`
  again. A function your evaluator should see inside needs its own clause.
- **Re-declaring a built-in operator.** `:- op(…, …, +)` changes how every later file reads `+`. Choose
  fresh names.

## Summary

| Idea | SQL | Prolog | Java/JS/Go/Python | Math |
| --- | --- | --- | --- | --- |
| an operator is a term | parse tree of `1 + 2 * 3` | `1+2*3 = +(1, *(2,3))` | Python `ast.BinOp` | $a \;\mathit{op}\; b \equiv \mathit{op}(a, b)$ |
| precedence | `*` before `+`, `AND` before `OR` | priority 1..1200, lower holds tighter | precedence table | root $= \arg\max p$ |
| associativity | `10 - 4 - 3` is `3` | types `xfx` `xfy` `yfx` `fy` `fx` `xf` `yf` | left / right associative | $(a - b) - c$, $a^{(b^c)}$ |
| look one up | the manual | `current_op(P, T, Name)` | | $(\mathit{name}, p, \tau) \in O$ |
| declare one | `CREATE OPERATOR` | `:- op(700, xfx, likes).` | Haskell `infixl`, Kotlin `infix fun` | $O' = O \cup \lbrace (\mathit{name}, p, \tau) \rbrace$ |
| your own evaluator | `CREATE FUNCTION` | `Value means A + B :- …` | Python `__add__` | $v(a + b) = v(a) + v(b)$ |
| set operators | `INTERSECT` `UNION` `EXCEPT` | `intersection/3`, `union/3`, `subtract/3` | Python `&`, `\|`, `-` on sets | $\cap$, $\cup$, $\setminus$ |
| show the tree | | `write_canonical(T)` | `ast.dump(…)` | |

---

## Exercises

<a id="exercise-illustration"></a>

### Coco's and Teddy's picnic blankets overlap

Coco and Teddy spread their picnic blankets, and the blankets overlap. Each snack lies where it
belongs: on Coco's side, on Teddy's side, or in the middle, because both of them like it. Benny holds
up a sign. Which snacks does **only one** of them like, but not both?

![Two picnic blankets overlap: a strawberry on Coco's side, honey on Teddy's side, an apple in the overlap; Benny's sign asks which snacks only one of them likes](images/picnic-blankets.svg)

The labels name both blankets and every snack. Under the blankets, each part has two labels: what it
is (*only coco's*, *in both*, *only teddy's*) and its basket expression (`coco minus teddy`,
`coco and teddy`, `teddy minus coco`). The sign labelled **Benny asks:** is exercise 17.4.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/17-operators/exercises.pl
```

`exercises.pl` also loads [`lesson.pl`](lesson.pl), so `likes`, `means`, `holds`, `and`, `or` and
`minus` are ready to use. Stuck? Compare with [`solutions.pl`](solutions.pl), after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 17.1 | ★ | `owns`: declare the operator, then write four toy facts like `benny owns kite`. |
| 17.2 | ★ | `parts/4`: cut an expression at its root. Which operator is used last in `10 - 4 - 3`? |
| 17.3 | ★★ | `grown_up` (prefix) and `has_grandkids` (postfix): two operators, two rules. |
| 17.4 | ★★ | `either_but_not_both/3`: nest the basket operators (≈ `(A EXCEPT B) UNION (B EXCEPT A)`). |
| 17.5 | ★★ | `age_value/2`: a calculator that looks up `age_of rosie` and knows `avg`. |
| 17.6 | ★★★ | `bracketed/2`: write any expression with all its brackets showing: `'((10 - 4) - 3)'`. |

**Next:** [Lesson 18 — Input and output: keyboard, screen and files](../18-io/README.md)
