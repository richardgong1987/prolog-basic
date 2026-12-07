# Lesson 19 — Loops: repeat, fail and menus (≈ REPEAT … UNTIL)

> **Part V · Talking to the world** — lesson 19 of 22
> **SQL you already know:** stored-procedure loops — `REPEAT … UNTIL … END REPEAT`, `WHILE … DO`,
> `LOOP … LEAVE`, the cursor loop `OPEN / FETCH / CLOSE` with `DECLARE CONTINUE HANDLER FOR NOT FOUND`
> — and the counting `WITH RECURSIVE`
> **From Java / JS / Go / Python:** `for i in range(…)`, `while True: … break`, `do { … } while (…)`,
> an input-validation loop, a text menu
> **You will learn:** the three ways Prolog loops — recursion, failure-driven loops and `repeat` —
> counting up and down, doing something for every answer, asking until the answer is valid, menus,
> reading until the end of the input, and how to pick the right loop.

This lesson puts together pieces you already have: recursion (lesson 08), `forall/2` (lesson 10),
the cut and if-then-else (lesson 11), totals with `aggregate_all/3` (lesson 12), and reading terms
from a stream with `read/2` (lesson 18).

---

## The story

Bella is nine, and this year she has her very own lemonade stand at the village fair. A queue forms.
To every customer she asks the same question: *“Lemonade? (yes/no)”*. Coco, who is six, says
*“maybe!”*. Bella smiles and asks again. She keeps asking until she hears a `yes` or a `no`.

Next to the stand hangs a menu board: **a.** lemonade, **b.** cookie, **c.** close the stand.
Customers choose, Bella serves, and the menu comes back again — until somebody chooses **c**. At the
end of the day Bella opens her sales book and thanks every customer in it, one by one. Then she counts
down from ten, and the stand is closed.

Bella's day is full of **loops**: ask until the answer is good, show the menu until closing time, go
through every row of the sales book, count down. In SQL you would write them in a stored procedure.
Prolog has no `for` and no `while` at all — and still it has three ways to loop.

<a id="story-illustration"></a>

### Bella's lemonade stand

![Bella's lemonade stand](images/lemonade-stand.svg)

The name tags show the atoms: `bella` behind the counter, and `coco`, `teddy`, `benny` and `rosie` in
the queue. The yellow labels point at the lemonade jug, the cookies, the menu board, the queue, and
the sales book (`sold/2`), which Bella reads at closing time. The paper on the left is Prolog running
Bella's question as a loop; the red arrow labelled *not yes/no: ask again* is where the loop goes round.

The rules are in [`lesson.pl`](lesson.pl). It adds Bella's sales book, one fact per sale — think of a
`sales` table with one row per sale:

```prolog
sold(coco,  lemonade).
sold(teddy, lemonade).
sold(benny, cookie).
sold(rosie, lemonade).
sold(teddy, cookie).
```

```console
$ swipl lessons/19-loops/lesson.pl
```

---

## 1. Three ways to loop

In Python you choose between `for` and `while`. In Prolog the choice is between three *shapes*:

| Shape | What makes it go round | Can it keep a total? | SQL cousin | Python cousin |
| --- | --- | --- | --- | --- |
| **recursion** | the rule calls itself on a smaller problem | yes, in its arguments | `WITH RECURSIVE` | `for` / `while` with a variable |
| **failure-driven loop** | `fail` asks a query for its next answer | no | cursor loop `FETCH … LEAVE` | `for row in rows: print(row)` |
| **`repeat` loop** | `repeat` hands out a new round on every backtrack | no | `REPEAT … UNTIL` | `while True: … break` |

You already know the first one from lesson 08. The other two use **backtracking** — the engine that
finds the next answer — as the motor of the loop. That is why they cannot keep a total: backtracking
throws away the variable bindings of each round. Section 8 shows how to pick.

> **Formally.** Let $G$ be a goal with answers $\theta_1, \theta_2, \dots$ (substitutions), $A$ an action,
> and $T$ a test. The three shapes are:
> $$\begin{aligned} \text{recursion:}\quad & p(n) = \mathit{step}(n);\ p(n-1), \qquad p(0) = \mathit{done} \\ \text{failure-driven:}\quad & A\theta_1;\ A\theta_2;\ \dots;\ A\theta_m \quad \text{for every answer } \theta_i \text{ of } G \\ \text{repeat:}\quad & \text{rounds } r = 1, 2, 3, \dots \text{ until } T \text{ holds in round } r \end{aligned}$$

## 2. Counting loops: recursion with a counter

At closing time Bella counts down. A counting loop is a recursion on a number:

```prolog
closing_countdown(0) :-
    format("The stand is closed!~n").
closing_countdown(N) :-
    N > 0,
    format("~d~n", [N]),
    N1 is N - 1,
    closing_countdown(N1).
```

```prolog
?- closing_countdown(3).
3
2
1
The stand is closed!
true ;
false.
```

In Python it is `for n in range(3, 0, -1)`. In SQL it is a recursive common table expression (it is
in [`queries.sql`](queries.sql) and prints 10, 9, …, 1):

```sql
WITH RECURSIVE countdown(n) AS (
    SELECT 10
    UNION ALL
    SELECT n - 1 FROM countdown WHERE n > 1
)
SELECT n FROM countdown;
```

### Before or after the recursive call?

Move the `format` *after* the recursive call, and the numbers come out the other way round:

```prolog
count_up(0).
count_up(N) :-
    N > 0,
    N1 is N - 1,
    count_up(N1),
    format("~d~n", [N]).
```

```prolog
?- count_up(3).
1
2
3
true ;
false.
```

`count_up(3)` first calls `count_up(2)`, which first calls `count_up(1)` … and only on the way
**back** does each call print its number. Print before the call: going down. Print after: coming back.

A loop can also **compute** something. The result travels back through an argument:

```prolog
sum_to(0, 0).
sum_to(N, Sum) :-
    N > 0,
    N1 is N - 1,
    sum_to(N1, Sum1),
    Sum is Sum1 + N.
```

```prolog
?- sum_to(100, S).
S = 5050 ;
false.
```

### The `N-1` trap

Here is a countdown with one tiny change — `N-1` is passed straight to the next call:

```prolog
broken_countdown(0) :-
    format("The stand is closed!~n").
broken_countdown(N) :-
    N > 0,
    format("~w~n", [N]),
    broken_countdown(N-1).
```

```prolog
?- broken_countdown(3).
3
3-1
3-1-1
false.
```

Remember lesson 07: `N-1` is not a number, it is a **term** — a little tree with `-` at the top.
Only `is` works it out. The term `3-1-1-1` is not `0`, so the stop clause never matches; after three
rounds `3-1-1-1 > 0` is false, and the whole loop fails.

```prolog
?- X = 3-1, Y is 3-1.
X = 3-1,
Y = 2.
```

### The shortcut: `between/3` and `forall/2`

For “do this for every number from 1 to N”, SWI-Prolog has a ready-made generator, `between/3`.
Combine it with `forall/2` from lesson 10 and you have Python's `for i in range(1, n + 1)`:

```prolog
countdown_with_between(N) :-
    forall(between(1, N, I),
           ( Left is N + 1 - I,
             format("~d~n", [Left]) )),
    format("The stand is closed!~n").
```

```prolog
?- countdown_with_between(3).
3
2
1
The stand is closed!
true.
```

> **Formally.** For $n \in \mathbb{N}$, the countdown prints the sequence $c(n)$ and `sum_to` computes
> $s(n)$:
> $$c(n) = \begin{cases} \langle\, \mathsf{closed} \,\rangle & n = 0 \\ \langle\, n \,\rangle \frown c(n-1) & n > 0 \end{cases} \qquad s(n) = \begin{cases} 0 & n = 0 \\ s(n-1) + n & n > 0 \end{cases} \qquad s(100) = \tfrac{100 \cdot 101}{2} = 5050$$
> where $\frown$ joins two sequences. Printing after the call gives $\langle 1, 2, \dots, n \rangle$
> instead. And as terms, $3-1 \neq 2$; only its **value** is $2$.

## 3. Failure-driven loops (≈ a cursor loop)

At closing time Bella thanks every customer in her sales book:

```prolog
thank_customers :-
    sold(Name, Item),
    format("Thank you, ~w, for the ~w!~n", [Name, Item]),
    fail.
thank_customers.
```

```prolog
?- thank_customers.
Thank you, coco, for the lemonade!
Thank you, teddy, for the lemonade!
Thank you, benny, for the cookie!
Thank you, rosie, for the lemonade!
Thank you, teddy, for the cookie!
true.
```

How it runs:

1. `sold(Name, Item)` gives its first answer: `coco`, `lemonade`.
2. `format` prints the line.
3. `fail` says “no good”. Prolog backtracks. `format` has no second answer, so Prolog goes back
   to `sold/2`, which hands out the **next** row — and steps 2 and 3 run again.
4. When `sold/2` has no rows left, the first clause has failed for good. Prolog tries the second
   clause, `thank_customers.`, which simply succeeds.

That is exactly a **cursor loop** in a MySQL stored procedure:

```sql
CREATE PROCEDURE thank_customers()
BEGIN
  DECLARE done INT DEFAULT FALSE;
  DECLARE who, what VARCHAR(20);
  DECLARE sales_cursor CURSOR FOR SELECT customer, item FROM sales;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
  OPEN sales_cursor;
  read_loop: LOOP
    FETCH sales_cursor INTO who, what;
    IF done THEN LEAVE read_loop; END IF;
    SELECT CONCAT('Thank you, ', who, ', for the ', what, '!');
  END LOOP;
  CLOSE sales_cursor;
END
```

| Cursor loop | Failure-driven loop |
| --- | --- |
| `OPEN sales_cursor` + first `FETCH` | the first call of `sold(Name, Item)` |
| the next `FETCH` | `fail`, which backtracks into `sold/2` |
| `NOT FOUND` | `sold/2` has no more answers |
| `LEAVE read_loop` and carry on | the second clause `thank_customers.` |

Without the second clause, the work is still done — but the loop ends with `false`, and a caller
would think it went wrong:

```prolog
?- thank_customers_no_end.
Thank you, coco, for the lemonade!
...
Thank you, teddy, for the cookie!
false.
```

**A filter inside the loop.** Any goal that fails skips the row, like `WHERE`. Any query can drive
the loop — this one joins Bella's sales book with the village's `animal/4`:

```prolog
big_customers :-
    sold(Name, _),
    animal(Name, _, Age, _),
    Age > 10,
    format("~w is ~d~n", [Name, Age]),
    fail.
big_customers.
```

```prolog
?- big_customers.
benny is 11
rosie is 70
true.
```

**Stopping early.** Put a test at the end and a cut after it. While the test fails, the loop goes
on; the first time it succeeds, the cut throws the remaining rows away — `LEAVE`, or Python's `break`:

```prolog
thank_up_to(Stop) :-
    sold(Name, _),
    format("Thank you, ~w!~n", [Name]),
    Name == Stop,
    !.
```

```prolog
?- thank_up_to(benny).
Thank you, coco!
Thank you, teddy!
Thank you, benny!
true.
```

**The tidy version is `forall/2`.** Lesson 10 showed that `forall(C, A)` is the same as `\+ (C, \+ A)`: “there is no
`C` for which `A` fails”. Proving that walks through every answer of `C` — it *is* a failure-driven
loop, with the second clause built in:

```prolog
thank_with_forall :-
    forall(sold(Name, Item),
           format("Thank you, ~w, for the ~w!~n", [Name, Item])).
```

```prolog
?- thank_with_forall.
Thank you, coco, for the lemonade!
...
Thank you, teddy, for the cookie!
true.
```

**What it cannot do: keep a total.** Bella tries to count her lemonades with a failure-driven loop:

```prolog
count_lemonades_badly(Count) :-
    Total = 0,
    (   sold(_, lemonade),
        Total1 is Total + 1,
        format("so far: ~d~n", [Total1]),
        fail
    ;   Count = Total
    ).
```

```prolog
?- count_lemonades_badly(C).
so far: 1
so far: 1
so far: 1
C = 0.
```

Every `fail` undoes **all** the bindings of its round, `Total1` included. Each round starts again
from `Total = 0`. Printing stays printed — the screen is outside Prolog — but no value survives. For
totals, use an aggregate (lesson 12), or a recursion with an accumulator (lesson 08):

```prolog
count_lemonades(Count) :-
    aggregate_all(count, sold(_, lemonade), Count).
```

```prolog
?- count_lemonades(C).
C = 3.
```

> **Formally.** If $G$ has the answers $\theta_1, \dots, \theta_m$ in order, the failure-driven loop
> runs $A\theta_1, \dots, A\theta_m$ and then succeeds, with **no** bindings left: every backtrack
> restores the substitution to the one before $G$. `forall/2` is the same loop, read as logic:
> $$\texttt{forall}(C, A) \iff \neg\,\exists\theta\ \bigl(C\theta \wedge \neg A\theta\bigr)$$

## 4. `repeat`: a loop that never runs out (≈ REPEAT … UNTIL)

A failure-driven loop stops when its query runs out of answers. Sometimes there is no query — Bella
just wants to go on *until something happens*. For that, Prolog has `repeat/0`: a goal with an
endless supply of answers. You could write it yourself:

```prolog
my_repeat.
my_repeat :-
    my_repeat.
```

The first clause succeeds at once. On backtracking, the second clause calls `my_repeat` again,
which succeeds again … for ever. `limit/2` lets us peek at the first three rounds:

```prolog
?- limit(3, my_repeat), writeln(round), fail.
round
round
round
false.
```

The built-in `repeat` does the same. Put a goal that **reads** after it, and a test that **stops**:

```prolog
?- repeat, read(X), writeln(got(X)), X == close, !.
|: lemonade.
got(lemonade)
|: cookie.
got(cookie)
|: close.
got(close)
X = close.
```

| Part | Job | SQL `REPEAT` | Python |
| --- | --- | --- | --- |
| `repeat` | start a new round | `REPEAT` | `while True:` |
| `read(X), writeln(got(X))` | the body | the statements | the body |
| `X == close` | the test: fail goes back to `repeat` | `UNTIL x = 'close'` | `if x == "close":` |
| `!` | no more rounds, ever | `END REPEAT` | `break` |

Here is a counting `REPEAT` loop inside a MySQL stored procedure. Like `repeat` in Prolog, the
body always runs at least once, and the test comes at the end:

```sql
DECLARE n INT DEFAULT 10;
REPEAT
  SELECT n;
  SET n = n - 1;
UNTIL n = 0
END REPEAT;
```

Why does the Prolog loop not read `lemonade` for ever? Because `read/1` is a **side effect**: it
takes the next term out of the input, and backtracking cannot put it back. Printing is the same:

```prolog
?- write(hello), nl, fail.
hello
false.
```

The `fail` undid nothing on the screen. So between `repeat` and the test there must be something
that changes the world each round — usually a read. A loop like `repeat, X = 1, X == 2` changes
nothing and never stops. (If you try it, press `Ctrl-C` and then `a` to abort.)

**Goals to the left of `repeat` run only once.** Backtracking stops at `repeat`; it never goes
further back:

```prolog
?- writeln(start), repeat, read(X), X == close, !.
start
|: hello.
|: close.

X = close.
```

> **Formally.** `repeat` has the answers $\varepsilon, \varepsilon, \varepsilon, \dots$ (the empty
> substitution, infinitely often). The loop `repeat, B, T, !` runs the body $B$ in rounds and stops in
> the first round $r^*$ in which the test holds:
> $$r^* = \min\,\lbrace\, r \ge 1 \mid T \text{ holds after the } r\text{-th run of } B \,\rbrace$$
> so $B$ runs exactly $r^*$ times — at least once, like `do { B } while (!T)`.

## 5. Ask until the answer is valid

Back to Coco and her *“maybe!”*. Bella's question can be a recursion: ask once; if the reply is no
good, complain and ask again.

```prolog
valid_reply(yes).
valid_reply(no).

ask_lemonade(In, Out, Answer) :-
    format(Out, "Lemonade? (yes/no) ", []),
    read(In, Reply),
    (   valid_reply(Reply)
    ->  Answer = Reply
    ;   format(Out, "Please answer yes or no.~n", []),
        ask_lemonade(In, Out, Answer)
    ).

ask_lemonade(Answer) :-
    ask_lemonade(user_input, user_output, Answer).
```

The last two lines are the keyboard version. You can also pipe the “typing” in from the shell:

```console
$ printf 'maybe.\nyes.\n' | swipl -q -g "ask_lemonade(A), format('~nBella hears: ~w~n', [A])" -t halt lessons/19-loops/lesson.pl
Lemonade? (yes/no) Please answer yes or no.
Lemonade? (yes/no) 
Bella hears: yes
```

**Why `In` and `Out`?** The question does not care *where* the words come from. Passed as arguments,
the streams can be the keyboard, a file, or a string — which is how the tests feed it answers without
anybody typing. It is the same idea as `def ask(inp=sys.stdin, out=sys.stdout)` in Python. Lesson 18's
`open_string/2` turns a string into an input stream:

```prolog
?- open_string("maybe. yes.", In), ask_lemonade_repeat(In, user_output, A).
Lemonade? (yes/no) Lemonade? (yes/no) 
In = <stream>(0x79c72ace00),
A = yes.
```

That query used the **repeat version** of the same question. The whole loop lives between `repeat`
and the final cut:

```prolog
ask_lemonade_repeat(In, Out, Answer) :-
    repeat,
    format(Out, "Lemonade? (yes/no) ", []),
    read(In, Answer),
    valid_reply(Answer),
    !.
```

**Forget the final cut, and the loop is still open.** It answers — but ask for another answer with
`;`, and Prolog backtracks into `repeat` and asks the customer again:

```prolog
?- open_string("maybe. yes. no.", In), ask_lemonade_no_cut(In, user_output, A).
Lemonade? (yes/no) Lemonade? (yes/no) 
In = <stream>(0x74e9290700),
A = yes ;
Lemonade? (yes/no) 
In = <stream>(0x74e9290700),
A = no .
```

Inside a bigger program, that `;` happens by itself: whenever a later goal fails, Prolog comes back
here and Bella asks Coco for the third time.

### A helper with a spare answer breaks the loop

Bella also asks how many cups a customer wants. She sorts numbers with a helper — but the last
clause of this helper “catches everything”:

```prolog
cup_kind_buggy(0, zero).
cup_kind_buggy(N, negative) :- N < 0.
cup_kind_buggy(_, positive).

ask_cups_buggy(In, Out, N) :-
    repeat,
    format(Out, "How many cups? ", []),
    read(In, N),
    cup_kind_buggy(N, Kind),
    Kind == positive,
    !.
```

```prolog
?- cup_kind_buggy(-3, K).
K = negative ;
K = positive.

?- open_string("-3. 4.", In), ask_cups_buggy(In, user_output, N).
How many cups? 
In = <stream>(0x74e9290600),
N = -3.
```

Minus three cups! Here is what happened. The helper said `negative`, so `Kind == positive` failed.
Prolog backtracked — not to `repeat`, but to the **nearest** goal with a spare answer, which was the
helper's last clause. It said `positive`, the test passed, and the loop accepted `-3`.

The fix is to make every clause say when it applies, so the helper has exactly one answer:

```prolog
cup_kind(0, zero).
cup_kind(N, negative) :- N < 0.
cup_kind(N, positive) :- N > 0.
```

```prolog
?- cup_kind(-3, K).
K = negative ;
false.

?- open_string("-3. 0. 4.", In), ask_cups(In, user_output, N).
How many cups? How many cups? How many cups? 
In = <stream>(0x79c72acd00),
N = 4.
```

(`ask_cups/3` is `ask_cups_buggy/3` with `cup_kind/2` in place of the buggy helper.) The rule:
**between `repeat` and the test, every goal should have at most one answer.** Then the only place
to backtrack to is `repeat` itself.

> **Formally.** Let $V = \lbrace \mathsf{yes}, \mathsf{no} \rbrace$ and let the replies be
> $r_1, r_2, \dots$. Both versions return $r_k$ with $k = \min\lbrace i \mid r_i \in V \rbrace$, and
> print the question $k$ times. The repeat version is only correct when every goal $g$ between
> `repeat` and the test has $|\mathit{Ans}(g)| \le 1$.

## 6. Menus

A menu is a loop too: show the board, read a choice, act, and come back to the board — unless the
choice was **c**. By recursion:

```prolog
show_menu(Out) :-
    format(Out, "Menu: a. lemonade  b. cookie  c. close the stand~n", []).

lemonade_menu(In, Out) :-
    show_menu(Out),
    read(In, Choice),
    menu_choice(Choice, In, Out).

menu_choice(a, In, Out) :- !,
    format(Out, "One lemonade, coming up!~n", []),
    lemonade_menu(In, Out).
menu_choice(b, In, Out) :- !,
    format(Out, "One cookie, here you are!~n", []),
    lemonade_menu(In, Out).
menu_choice(c, _, Out) :- !,
    format(Out, "Goodbye! The stand is closed.~n", []).
menu_choice(end_of_file, _, Out) :- !,
    format(Out, "Nobody is left. The stand is closed.~n", []).
menu_choice(_, In, Out) :-
    format(Out, "Please choose a, b or c.~n", []),
    lemonade_menu(In, Out).
```

```console
$ printf 'a.\nx.\nb.\nc.\n' | swipl -q -g lemonade_menu -t halt lessons/19-loops/lesson.pl
Menu: a. lemonade  b. cookie  c. close the stand
One lemonade, coming up!
Menu: a. lemonade  b. cookie  c. close the stand
Please choose a, b or c.
Menu: a. lemonade  b. cookie  c. close the stand
One cookie, here you are!
Menu: a. lemonade  b. cookie  c. close the stand
Goodbye! The stand is closed.
```

Two details matter. The `end_of_file` clause closes the stand when the input runs out, so a menu fed
from a file cannot loop for ever. And the last clause catches every wrong choice, like `x`.

The same menu with `repeat` — act, then fail back unless the choice closes the stand:

```prolog
lemonade_menu_repeat(In, Out) :-
    repeat,
    show_menu(Out),
    read(In, Choice),
    act_on(Choice, Out),
    closes_the_stand(Choice),
    !.

act_on(a, Out) :- !, format(Out, "One lemonade, coming up!~n", []).
act_on(b, Out) :- !, format(Out, "One cookie, here you are!~n", []).
act_on(c, Out) :- !, format(Out, "Goodbye! The stand is closed.~n", []).
act_on(end_of_file, Out) :- !, format(Out, "Nobody is left. The stand is closed.~n", []).
act_on(_, Out) :- format(Out, "Please choose a, b or c.~n", []).

closes_the_stand(c).
closes_the_stand(end_of_file).
```

Fed the same choices, it prints exactly the same lines as `lemonade_menu/2` (a test checks this).
The cuts in `act_on/2` are section 5's rule at work: each choice gets exactly one action, so a failing
`closes_the_stand/1` goes straight back to `repeat`, and `a` is never served twice. In Python both
versions are a `while True:` with a `break` on `"c"`.

> **Formally.** The menu is a small state machine. With states $\lbrace \mathsf{open}, \mathsf{closed} \rbrace$,
> the choice $x$ read in each round, and $\mathit{eof}$ standing for the atom `end_of_file`:
> $$\delta(\mathsf{open}, x) = \begin{cases} \mathsf{closed} & x \in \lbrace \texttt{c}, \mathit{eof} \rbrace \\ \mathsf{open} & \text{otherwise (after serving } x \text{ or complaining)} \end{cases}$$
> The loop runs until the state is $\mathsf{closed}$.

## 7. Reading until the end

Orders also come on paper. A loop can read terms until a stop word — here `close` — or until the
input runs out. By recursion:

```prolog
echo_orders(In, Out) :-
    read(In, Order),
    format(Out, "Order: ~w~n", [Order]),
    (   memberchk(Order, [close, end_of_file])
    ->  true
    ;   echo_orders(In, Out)
    ).
```

```prolog
?- open_string("lemonade. cookie. close. hello.", In), echo_orders(In, user_output).
Order: lemonade
Order: cookie
Order: close
In = <stream>(0x7822000000).
```

`hello` was never read: the loop stopped at `close`.

At the end of the input, `read/2` returns the atom `end_of_file` — and keeps returning it, as often
as you ask:

```prolog
?- open_string("close.", In), forall(limit(4, (repeat, read(In, X))), writeln(X)).
close
end_of_file
end_of_file
end_of_file
In = <stream>(0x79af2b0800).
```

So a `repeat` loop over a file **must** test for `end_of_file`, or it spins for ever at the end. Here
is the standard shape: one round per term, the cut leaves at the end, `fail` asks for the next round:

```prolog
print_orders(In, Out) :-
    repeat,
    read(In, Term),
    (   Term == end_of_file
    ->  !
    ;   Term = order(Name, Item),
        format(Out, "~w wants a ~w~n", [Name, Item]),
        fail
    ).
```

The file [`data/orders.txt`](data/orders.txt) holds three orders, each a term with a full stop:

```prolog
order(coco, lemonade).
order(teddy, cookie).
order('Mr. Owl', lemonade).
```

```prolog
?- print_orders_file.
coco wants a lemonade
teddy wants a cookie
Mr. Owl wants a lemonade
true.
```

`print_orders_file/0` opens the file, runs `print_orders/2` on it and closes it again — the cursor's
`OPEN`, `FETCH … UNTIL NOT FOUND` and `CLOSE`, or Python's `for line in f:`.

To **keep** what you read — a list of orders — the loop must carry it forward, so it is a recursion,
like lesson 18's `read_terms/2`:

```prolog
read_orders(In, Orders) :-
    read(In, Term),
    (   Term == end_of_file
    ->  Orders = []
    ;   Orders = [Term|Rest],
        read_orders(In, Rest)
    ).
```

```prolog
?- open_string("order(coco, lemonade). order(teddy, cookie).", In), read_orders(In, Orders).
In = <stream>(0x7822000100),
Orders = [order(coco, lemonade), order(teddy, cookie)].
```

> **Formally.** If the input holds the terms $t_1, \dots, t_n$, the $i$-th call of `read/2` returns
> ($\mathit{eof}$ is the atom `end_of_file`)
> $$\mathit{read}_i = \begin{cases} t_i & i \le n \\ \mathit{eof} & i > n \end{cases}$$
> `read_orders` returns the list $[t_1, \dots, t_n]$; `print_orders` prints them and keeps nothing.

## 8. Choosing the right loop

| You want to … | Use | Why |
| --- | --- | --- |
| do something N times, or from A to B | recursion on a counter, or `forall(between(A, B, I), …)` | the counter is an argument |
| do something for every answer of a query | `forall/2`, or a failure-driven loop | the query already lists the answers |
| compute a total, a list or a maximum | recursion with an accumulator, or `aggregate_all/3`, `findall/3` | only arguments survive a round |
| ask until the answer is valid | `repeat … !`, or recursion | both are fine; `repeat` reads like `do … while` |
| read until a stop word or the end, just printing | `repeat`, with an `end_of_file` test | one round per term |
| read until the end and keep what you read | recursion | the list is built in an argument |

Three facts sit behind that table:

- **Input and output have exactly one answer.** `read/2`, `write/1`, `format/2` and `nl/0` succeed
  once; on backtracking Prolog goes straight past them, back to the last goal with a spare answer.
- **Their effects are never undone.** A term read is gone from the input, and a line printed stays on
  the screen — which is why `repeat` loops end at all.
- **Failure-driven and `repeat` loops use no extra memory per round**: every `fail` gives the round's
  memory back, so a menu can run all day. A recursive loop keeps one frame per round — unless the
  recursive call is the **last** goal and no choice point is left, when SWI-Prolog reuses the frame
  (last-call optimisation). `closing_countdown/1` has its call last; `count_up/1` does not.

> **Formally.** With $n$ rounds, the memory a loop holds at the end is
> $$\mathit{mem} = \begin{cases} O(1) & \text{failure-driven or } \texttt{repeat} \\ O(1) & \text{recursion, last call, no choice point left} \\ O(n) & \text{recursion otherwise} \end{cases}$$
> and only recursion can return a value computed from all $n$ rounds.

---

## Common mistakes

- **No second clause on a failure-driven loop.** The work is done, then the loop says `false`. Add
  `loop.` at the end, or use `forall/2`.
- **`loop(N-1)`.** Passes a term, not a number. Write `N1 is N - 1, loop(N1)`.
- **Expecting a failure-driven or `repeat` loop to keep a total.** `fail` undoes every binding. Use
  `aggregate_all/3`, `findall/3`, or recursion with an accumulator.
- **A `repeat` loop where nothing changes.** If no goal reads (or changes something outside Prolog),
  every round is the same, and the loop never ends.
- **Forgetting the final cut after `repeat`.** The loop seems to work, but a later failure re-enters
  it and asks again.
- **A helper with spare answers between `repeat` and the test.** Backtracking takes the spare answer
  instead of a new round (`cup_kind_buggy/2`). Give every clause a guard, or cut.
- **Putting the prompt before `repeat`.** `format("Lemonade? "), repeat, read(X), …` shows the
  question only once: goals to the left of `repeat` never run again.
- **No `end_of_file` test.** At the end of a file or string, `read/2` returns `end_of_file` for ever;
  a `repeat` loop without the test never stops.

## Summary

| Idea | SQL | Prolog | Java / Python | Math |
| --- | --- | --- | --- | --- |
| counting loop | `WITH RECURSIVE` | `loop(N) :- …, N1 is N - 1, loop(N1).` | `for i in range(…)` | $c(n) = \langle n \rangle \frown c(n-1)$ |
| loop over numbers | `WITH RECURSIVE` | `forall(between(A, B, I), Action)` | `for i in range(a, b + 1)` | $\forall i \in [a, b]$ |
| for every row | cursor `OPEN / FETCH / CLOSE` | `G, Action, fail.` + `loop.` | `for row in rows:` | $A\theta_1; \dots; A\theta_m$ |
| for every row, tidy | — | `forall(G, Action)` | `for row in rows:` | $\neg\exists\theta\,(G\theta \wedge \neg A\theta)$ |
| stop early | `LEAVE` | test, then `!` | `break` | first $\theta_i$ that passes |
| loop until | `REPEAT … UNTIL … END REPEAT` | `repeat, Body, Test, !` | `while True: … break` | $r^* = \min\lbrace r \mid T_r \rbrace$ |
| ask until valid | `REPEAT … UNTIL x IN (…)` | `repeat, read(In, X), valid(X), !` | input-validation loop | $r_k$, $k = \min\lbrace i \mid r_i \in V \rbrace$ |
| menu | `LOOP … CASE … LEAVE` | recursion, or `repeat` + `act_on` + `!` | `while True:` + `if/elif` | state machine $\delta$ |
| read to the end | `FETCH` until `NOT FOUND` | `read(In, T)` until `T == end_of_file` | `for line in f:` | $t_1, \dots, t_n$, then eof |
| keep a total | variable in the procedure | recursion with an accumulator | `total += x` | $s(n) = s(n-1) + x_n$ |

---

## Exercises

<a id="exercise-illustration"></a>

### Teddy's number cards

Teddy has pinned number cards on a line: 23, −4, 13, 24, 100 and 7. Bella reads them one by one and
calls out *odd* or *even*. The card 100 is the stop card. Will Bella ever read the 7?

![Teddy's number cards](images/number-cards.svg)

The name tags show `teddy`, pointing at the cards, and `bella`, calling out the answers. The yellow
labels point at the number cards (the input), the arrow (*read one card per round*), the red-edged
*stop card: 100*, and the pale 7 that is *never read*. The paper *Prolog prints:* shows the first two
answers and leaves the rest for you — exercise 19.4.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/19-loops/exercises.pl
```

The exercises can use everything in [`lesson.pl`](lesson.pl), including `show_menu/1`. The tests
never touch your keyboard: they feed your loops a string such as `"huge. big."` and catch what they
print. Stuck? Compare with [`solutions.pl`](solutions.pl), but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 19.1 | ★ | `print_bears/0`: a failure-driven loop that prints every bear. |
| 19.2 | ★ | `print_squares/2`: print `N * N = Square` from `First` to `Last`, smallest first, by recursion. |
| 19.3 | ★★ | `ask_cup_size/3`: ask “small or big?” with `repeat` and a final cut, until the answer is valid or the input runs out. |
| 19.4 | ★★ | `odd_or_even/2`: read numbers and say odd or even, until the card 100 or the end of the input. |
| 19.5 | ★★ | `sell_from_menu/3`: Bella's menu, which also returns the list of things sold. |
| 19.6 | ★★★ | `sum_numbers/2`: add up every number in the input — and first explain why `repeat` + `fail` cannot. |

**Next:** [Lesson 20 — Grammar rules: reading sentences (DCG)](../20-grammars/README.md)
