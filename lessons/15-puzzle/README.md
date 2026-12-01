# Lesson 15 — Capstone: a logic puzzle

> **Part IV · Reinforcement** — lesson 15 of 16
> **SQL you already know:** `CROSS JOIN`, `WHERE`, CTEs, what a query optimizer does
> **From Java / JS / Go / Python:** `itertools.permutations` plus a filter; nested loops with an early `continue`
> **You will learn:** generate-and-test, `permutation/2` and `select/3`, how to turn each clue into a
> goal, how to test early and measure the speed-up, how to prove an answer is unique, and a first look
> at constraint solving with CLP(FD).

This capstone uses terms (05), search and backtracking (06), arithmetic (07), lists (09), `forall/2`
(10) and counting answers (12). If one of those feels shaky, revisit it before you start.

---

## The story

It is a sunny Saturday. Benny, Bella, Coco and Teddy have a picnic by the pond. They sit on a bench
with four seats, numbered **1 to 4 from left to right**, and each brings a **different snack**: a carrot,
an apple, a strawberry or a pot of honey. Later nobody can remember who sat where, but they do remember
five things:

1. Everybody brought a snack they **like**. (The `likes/2` table in `village.pl` knows who likes what.)
2. Teddy sat at **one end** of the bench.
3. Benny and Bella, brother and sister, sat **next to each other**.
4. The apple sat **immediately to the left** of the carrot.
5. The honey sat **somewhere to the right** of the strawberry.

Who sat where, and who brought what? Try it on paper first. Then let Prolog do it.


<a id="story-illustration"></a>

### The four-seat picnic puzzle before anyone sits down

![The four-seat picnic puzzle before anyone sits down](images/picnic-logic-puzzle.webp)

```console
$ swipl lessons/15-puzzle/lesson.pl
```

---

## 1. A solution is a small table

Write the answer down the way a database would: one row per friend.

```prolog
[ picnic(benny, BennySeat, BennySnack),
  picnic(bella, BellaSeat, BellaSnack),
  picnic(coco,  CocoSeat,  CocoSnack),
  picnic(teddy, TeddySeat, TeddySnack) ]
```

| friend | seat | snack |
| --- | --- | --- |
| benny | ? | ? |
| bella | ? | ? |
| coco | ? | ? |
| teddy | ? | ? |

The names are known. The eight question marks are **variables** (lesson 05). Solving the puzzle means
finding values for the variables that make every clue true.

> **Formally.** With $F$ the friends, $S = \lbrace 1,2,3,4 \rbrace$ the seats and $N$ the snacks, a solution is a pair of bijections:
> $$\sigma = (\mathit{seat}, \mathit{snack}) \qquad \mathit{seat} : F \to S, \quad \mathit{snack} : F \to N, \quad \text{both one-to-one and onto}$$

## 2. Generate: every possible answer

`select/3` picks one element from a list and gives back the rest. On backtracking it picks each
element in turn, like a Python generator:

```prolog
?- select(X, [a, b, c], Rest).
X = a,
Rest = [b, c] ;
X = b,
Rest = [a, c] ;
X = c,
Rest = [a, b].
```

Pick one, then pick from what is left, and so on. That is a **permutation**, and it is exactly how
`permutation/2` from the list library works:

```prolog
my_permutation([], []).
my_permutation(List, [X | Xs]) :-
    select(X, List, Rest),
    my_permutation(Rest, Xs).
```

```prolog
?- findall(P, permutation([a, b, c], P), Ps).
Ps = [[a, b, c], [a, c, b], [b, a, c], [b, c, a], [c, a, b], [c, b, a]].
```

`picnic_candidate/1` in [`lesson.pl`](lesson.pl) uses two permutations: one for the seats and one for
the snacks.

```prolog
picnic_candidate([ picnic(benny, BennySeat, BennySnack),
                   picnic(bella, BellaSeat, BellaSnack),
                   picnic(coco,  CocoSeat,  CocoSnack),
                   picnic(teddy, TeddySeat, TeddySnack) ]) :-
    permutation([1, 2, 3, 4], [BennySeat, BellaSeat, CocoSeat, TeddySeat]),
    permutation([carrot, apple, strawberry, honey],
                [BennySnack, BellaSnack, CocoSnack, TeddySnack]).
```

```prolog
?- aggregate_all(count, picnic_candidate(_), N).
N = 576.
```

In Python this is `product(permutations(seats), permutations(snacks))`. In SQL it is a `CROSS JOIN`.
Note that a plain `CROSS JOIN` of the seats table with itself four times gives
$4^4 = 256$ seatings, including ones where two friends share a seat. You must add “all different” to
the `WHERE` clause yourself. `permutation/2` only ever produces the $4! = 24$ seatings that are
already all different.

> **Formally.** There are $n!$ ways to arrange $n$ things, so $k$ independent attributes of $n$ things give $(n!)^{k}$ candidates:
> $$\lvert \mathrm{Sym}(n) \rvert = n! \qquad\qquad \lvert \mathit{candidates} \rvert = (4!)^{2} = 576$$

## 3. Test: every clue is a goal

Each clue becomes one small predicate that **succeeds** if the clue holds for a candidate:

```prolog
clue1(Picnic) :-                                   % everybody likes their snack
    forall(member(picnic(Friend, _, Snack), Picnic),
           likes(Friend, Snack)).

clue2(Picnic) :-                                   % Teddy sits at an end
    member(picnic(teddy, Seat, _), Picnic),
    memberchk(Seat, [1, 4]).

clue3(Picnic) :-                                   % the siblings sit side by side
    member(picnic(benny, BennySeat, _), Picnic),
    member(picnic(bella, BellaSeat, _), Picnic),
    abs(BennySeat - BellaSeat) =:= 1.

clue4(Picnic) :-                                   % apple immediately left of carrot
    member(picnic(_, AppleSeat, apple), Picnic),
    member(picnic(_, CarrotSeat, carrot), Picnic),
    CarrotSeat =:= AppleSeat + 1.

clue5(Picnic) :-                                   % honey right of strawberry
    member(picnic(_, HoneySeat, honey), Picnic),
    member(picnic(_, StrawberrySeat, strawberry), Picnic),
    HoneySeat > StrawberrySeat.
```

Look at `clue4/1`. `member(picnic(_, AppleSeat, apple), Picnic)` means *“find the row whose snack
is apple and tell me its seat”*. You do not know who has the apple. The pattern searches the snack
column. In SQL you would need a `CASE` expression or a self-join to ask the same thing (see
[`queries.sql`](queries.sql)). This is unification working on any argument (lesson 05).

Generate, then test:

```prolog
solve_naive(Picnic) :-
    picnic_candidate(Picnic),
    clue1(Picnic), clue2(Picnic), clue3(Picnic), clue4(Picnic), clue5(Picnic).
```

```prolog
?- once(solve_naive(_P)), print_picnic(_P).
seat 1: coco with the apple
seat 2: benny with the carrot
seat 3: bella with the strawberry
seat 4: teddy with the honey
true.
```

(A variable that starts with `_` is not printed, and `once/1` stops after the first answer.)

`print_picnic/1` sorts the rows by seat with `sort(2, @<, Picnic, BySeat)`, which is
`ORDER BY seat`, and prints them with `format/2` (lesson 14).

> **Formally.** Generate-and-test is relational selection over a Cartesian product. The puzzle is a constraint satisfaction problem:
> $$\mathit{solutions} = \sigma_{C_1 \wedge C_2 \wedge C_3 \wedge C_4 \wedge C_5}(\mathit{Seatings} \times \mathit{Snackings}) \qquad\qquad \text{solvable} \iff \exists \sigma : \textstyle\bigwedge_{i=1}^{5} C_i(\sigma)$$

## 4. Test early: predicate pushdown

`solve_naive/1` builds all 576 candidates and tests each one in full. Clue 1, though, only reads the
**snacks**. Why build 24 seatings for a snack plan that clue 1 already rejects?

A SQL optimizer fixes this for you: it **pushes** a `WHERE` condition down below the join, to the
first table it can filter. Prolog never reorders your goals (lesson 06), so **you** do the pushing:

```prolog
solve(Picnic) :-
    Picnic = [ picnic(benny, BennySeat, BennySnack), ... ],
    permutation([carrot, apple, strawberry, honey], [BennySnack, ...]),
    clue1(Picnic),                                    % snacks only: test now
    permutation([1, 2, 3, 4], [BennySeat, ...]),
    clue2(Picnic), clue3(Picnic), clue4(Picnic), clue5(Picnic).
```

`solve_stepwise/1` goes further. It hands out snacks one friend at a time with `select/3` and checks
`likes/2` **for each friend at once**. Then it seats Teddy first, so clue 2 can reject a bad seat
before anyone else sits down:

```prolog
hand_out_snacks([], []).
hand_out_snacks(Snacks, [picnic(Friend, _, Snack) | Rest]) :-
    select(Snack, Snacks, Left),
    likes(Friend, Snack),
    hand_out_snacks(Left, Rest).
```

In Python the same idea is a nested loop that skips with `continue` at the outermost level possible:

```python
for snacks in permutations(SNACKS):
    if not all(likes(f, s) for f, s in zip(FRIENDS, snacks)):
        continue                       # skip all 24 seatings at once
    for seats in permutations(SEATS):
        ...
```

**Measure, don't guess.** `time/1` reports how many *inferences* (Prolog's unit of work) a goal took.
Finding *all* solutions of each version:

```prolog
?- time(aggregate_all(count, solve_naive(_), _)).
% 10,729 inferences, ...

?- time(aggregate_all(count, solve(_), _)).
% 2,678 inferences, ...

?- time(aggregate_all(count, solve_stepwise(_), _)).
% 2,068 inferences, ...
```

| Version | Where clue 1 is tested | Inferences |
| --- | --- | --- |
| `solve_naive/1` | after the whole candidate is built | 10,729 |
| `solve/1` | after the snacks, before the seats | 2,678 |
| `solve_stepwise/1` | after each friend's snack | 2,068 |

Same clues, same answer, one fifth of the work. Reordering goals changes speed, never the meaning,
*as long as* each test only runs after the values it reads are known. Run a test too early and
arithmetic fails loudly:

```prolog
?- Picnic = [picnic(benny, B, carrot), picnic(bella, E, strawberry),
             picnic(coco, C, apple), picnic(teddy, T, honey)],
   clue4(Picnic).
ERROR: Arguments are not sufficiently instantiated
```

> **Formally.** A filter that reads only one side of a product can move inside it. The number of tests falls from a product to a sum:
> $$\sigma_{C}(A \times B) = \sigma_{C}(A) \times B \quad\text{if } C \text{ reads only } A \qquad\qquad \lvert A \rvert \cdot \lvert B \rvert \;\longrightarrow\; \lvert A \rvert + \lvert \sigma_{C}(A) \rvert \cdot \lvert B \rvert$$

## 5. Is the answer unique?

A good puzzle has **exactly one** answer. Count them (lesson 12):

```prolog
?- aggregate_all(count, solve(_), N).
N = 1.
```

If the count were 2, a clue would be missing. If it were 0, two clues would contradict each other.
Drop clue 5 and you will find **two** answers. That is exercise 15.2. SQL has the same worry: a
scalar subquery must return exactly one row, and MySQL refuses one that returns more.

> **Formally.** Uniqueness is the quantifier $\exists!$, checked by counting:
> $$\exists!\, \sigma : \textstyle\bigwedge_i C_i(\sigma) \iff \bigl\lvert \lbrace \sigma \mid \bigwedge_i C_i(\sigma) \rbrace \bigr\rvert = 1$$

## 6. A glimpse of constraints: CLP(FD)

Generate-and-test **guesses first and checks afterwards**. A constraint solver works the other way
round. You state the clues as constraints on number variables. The solver **shrinks each variable's
possible values** before it guesses anything.

Once clue 1 has fixed the snacks (Benny the carrot, Bella the strawberry, Coco the apple, Teddy the
honey), the seating is pure arithmetic:

```prolog
:- use_module(library(clpfd)).

seating_clpfd([Benny, Bella, Coco, Teddy]) :-
    Seats = [Benny, Bella, Coco, Teddy],
    Seats ins 1..4,
    all_different(Seats),
    Teddy #= 1 #\/ Teddy #= 4,          % clue 2
    abs(Benny - Bella) #= 1,            % clue 3
    Benny #= Coco + 1,                  % clue 4: apple (coco) left of carrot (benny)
    Teddy #> Bella,                     % clue 5: honey (teddy) right of strawberry (bella)
    label(Seats).
```

```prolog
?- seating_clpfd(Seats).
Seats = [2, 3, 1, 4] ;
false.
```

To be honest about it: for four seats this takes **4,351** inferences, more than `solve_stepwise/1`,
because setting up the constraints costs more than the tiny search it saves. On big puzzles (Sudoku,
timetables, *n* queens) propagation wins by orders of magnitude. The `#=` constraints also run in
**every direction**, unlike `is/2` (lesson 07). The SWI-Prolog manual's `library(clpfd)` section is
the place to continue.

> **Formally.** Each variable $v$ has a domain $D_v$. Propagation applies each constraint until no domain shrinks (a fixpoint). Labeling then searches what is left:
> $$D_v \subseteq \lbrace 1, \dots, 4 \rbrace \qquad D_v' = \lbrace x \in D_v \mid \exists \text{ values in the other domains satisfying every } C_i \text{ with } v = x \rbrace$$

## 7. The same puzzle in SQL

[`queries.sql`](queries.sql) solves the puzzle with nothing but `CROSS JOIN` and `WHERE`:

- `snack_plan`: four copies of the snacks, all different, each one liked. That is clue 1, pushed
  down into its own CTE, like `solve/1`. It has 1 row.
- `seat_plan`: four copies of the seats, all different. That is `permutation/2`, 24 rows.
- `plan`: their cross product, with `CASE` expressions to work out where the apple, carrot, honey and
  strawberry sit. That is the job `member(picnic(_, Seat, apple), Picnic)` does in Prolog.
- the final `WHERE`: clues 2 to 5.

```console
$ sqlite3 village.db ".read village/village.sql" ".read lessons/15-puzzle/queries.sql"
```

The result is one row: Benny 2 carrot, Bella 3 strawberry, Coco 1 apple, Teddy 4 honey. SQL can
solve the puzzle, but every clue that says *“whoever has the apple”* needs a `CASE`. In Prolog that
is one pattern.

---

## Common mistakes

- **Testing before the values exist.** `X =:= Y + 1` with `Y` unbound raises
  `Arguments are not sufficiently instantiated`. Generate first, then test.
- **Generating with `member/2` instead of `permutation/2` or `select/3`.** Then two friends can sit
  in the same seat, as in a `CROSS JOIN` without “all different”.
- **Expecting Prolog to optimize.** It runs goals left to right, exactly as written. The pushdown is
  your job.
- **Stopping at the first answer.** Always count. A second answer means a missing clue.
- **Using `;` inside a clue without thinking.** If both branches can succeed, the same candidate
  passes twice and you get duplicate answers. `memberchk/2` succeeds at most once.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| all orders of a list | `CROSS JOIN` + all-different `WHERE` | `permutation/2`, `select/3` | $\mathrm{Sym}(n)$, $n!$ |
| candidate solutions | `CROSS JOIN` of the attribute plans | `picnic_candidate/1` | $(n!)^{k}$ |
| a clue | one `WHERE` condition | one goal, e.g. `clue4/1` | $C_i(\sigma)$ |
| generate and test | `SELECT … FROM A CROSS JOIN B WHERE C` | `generate(X), test(X)` | $\sigma_C(A \times B)$ |
| test early | predicate pushdown (automatic) | move the goal left (by hand) | $\sigma_C(A \times B) = \sigma_C(A) \times B$ |
| cost | `EXPLAIN ANALYZE` | `time/1` (inferences) | |
| uniqueness | the scalar subquery rule | `aggregate_all(count, solve(_), 1)` | $\exists!$ |
| constraints | (none) | `library(clpfd)`: `ins`, `#=`, `all_different`, `label` | domain propagation |

---

## Exercises

<a id="exercise-illustration"></a>

### Exercise illustration: A new village race

Benny, Coco and Teddy gather at the starting line. The picture catches them before the race. Use the three clues in exercise 15.5 to reconstruct the finish.

![Benny, Coco and Teddy line up together before their race begins](images/village-friends-race.webp)


Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/15-puzzle/exercises.pl
```

`exercises.pl` loads [`lesson.pl`](lesson.pl), so `solve/1`, `picnic_candidate/1` and `clue1/1` …
`clue5/1` are ready to use. Stuck? Compare with [`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 15.1 | ★ | `seat_of/2`: read one friend's seat out of the solution. |
| 15.2 | ★★ | `solve_without_clue5/1`: drop a clue and find the two answers it allowed. |
| 15.3 | ★★ | `second_picnic/1`: a new puzzle where clue 5 becomes “Bella sat at one end”. Test early. |
| 15.4 | ★★ | `has_unique_solution/1`: does a goal have exactly one answer? |
| 15.5 | ★★★ | `race/1`: write a second puzzle from scratch, a three-animal running race. |

**Next:** [Lesson 16 — Capstone: finding routes](../16-routes/README.md)
