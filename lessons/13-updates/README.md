# Lesson 13 — Changing the database (≈ INSERT / UPDATE / DELETE)

> **Part III · Working with knowledge** — lesson 13 of 16
> **SQL you already know:** `INSERT`, `UPDATE`, `DELETE`, `BEGIN … COMMIT / ROLLBACK`,
> `PRIMARY KEY`, `FOREIGN KEY`, `ON DELETE CASCADE`
> **From Java / JS / Go / Python:** a module-level `dict` you mutate, modifying a list while you loop
> over it
> **You will learn:** which predicates may change, how to add, delete and “update” facts, how to make
> several changes all-or-nothing, why keys and foreign keys are now your job, and what a running
> query sees while the data changes.

---

## The story

Acorn Village does not stand still. A baby rabbit called Daisy is born in the blue house. Teddy has a
birthday. Teddy decides he is bored of apples. One day the bears might even move away.

Up to now the knowledge base was fixed: you loaded `village.pl` and only asked questions. This
lesson changes the story **while the program runs**, the way `INSERT`, `UPDATE` and `DELETE` change a
MySQL database.


<a id="story-illustration"></a>

### Daisy arrives and the bears celebrate at the green cottage

![Daisy arrives and the bears celebrate at the green cottage](images/village-changes.webp)

The rules are in [`lesson.pl`](lesson.pl), and the SQL twins are in [`queries.sql`](queries.sql). The
examples below are **one continuous session**: each change stays until you quit. Restart `swipl` to
get the original village back.

```console
$ swipl lessons/13-updates/lesson.pl
```

---

## 1. Static and dynamic predicates

Most predicates are **static**: they are program code, compiled when the file loads, and Prolog
refuses to change them while it runs:

```prolog
?- assertz(house(purple_house, meadow_lane)).
ERROR: No permission to modify static procedure house/2
```

To make a predicate changeable, declare it **dynamic**. Near the top of `village.pl`:

```prolog
:- dynamic animal/4, likes/2.
```

Think of it as `GRANT INSERT, UPDATE, DELETE ON animals, likes`: those two tables are data that will
change, and the other three (`house/2`, `parent/2`, `food/2`) are fixed. A dynamic predicate with no
facts at all also exists: asking it just answers `false` instead of raising “Unknown procedure”.

> **Formally.** The knowledge base splits into a fixed part and a changeable part, and only the
> second may change:
> $$KB = KB_{\mathrm{static}} \cup KB_{\mathrm{dyn}}, \qquad KB \to KB' \implies KB'_{\mathrm{static}} = KB_{\mathrm{static}}$$

## 2. INSERT: `assertz/1` and `asserta/1`

`assertz(Fact)` adds a fact **at the end** of its predicate. `asserta(Fact)` adds it **at the front**.

```prolog
?- assertz(animal(daisy, rabbit, 0, blue_house)).
true.

?- animal(daisy, Kind, Age, House).
Kind = rabbit,
Age = 0,
House = blue_house.

?- aggregate_all(count, animal(_, _, _, _), N).
N = 9.
```

```sql
INSERT INTO animals (name, kind, age, house) VALUES ('daisy', 'rabbit', 0, 'blue_house');
```

The order is real in Prolog (lesson 06: facts are tried top to bottom), so `asserta` puts the new
fact in front:

```prolog
?- asserta(likes(tom, honey)).
true.

?- likes(Who, honey).
Who = tom ;
Who = bruno ;
Who = teddy.
```

A SQL table has no row order, so it has nothing like `asserta`. Use `assertz` unless the order
matters to you.

> **Formally.** With a dynamic predicate as a sequence of clauses $\langle c_1, \dots, c_n \rangle$:
> $$\mathit{assertz}(f) : \langle c_1, \dots, c_n \rangle \mapsto \langle c_1, \dots, c_n, f \rangle, \qquad \mathit{asserta}(f) : \langle c_1, \dots, c_n \rangle \mapsto \langle f, c_1, \dots, c_n \rangle$$

## 3. DELETE: `retract/1` and `retractall/1`

`retract(Pattern)` removes **the first** fact that unifies with the pattern:

```prolog
?- retract(likes(tom, honey)).
true.

?- likes(tom, F).
false.
```

If the pattern has variables, `retract` tells you what it removed, and **each `;` removes one more**:

```prolog
?- retract(likes(lily, F)).
F = carrot ;
F = strawberry.
```

`retractall(Pattern)` removes **every** matching fact at once and always succeeds, even if nothing
matched. That is exactly `DELETE … WHERE`, which is happy to delete zero rows. Plain `retract` fails
when there is nothing to remove:

```prolog
?- retractall(likes(teddy, _)).
true.

?- likes(teddy, F).
false.

?- retract(likes(nobody, nothing)).
false.

?- retractall(likes(nobody, _)).
true.
```

```sql
DELETE FROM likes WHERE animal = 'teddy';       -- retractall(likes(teddy, _))
```

> **Formally.** With $\mathit{match}(P) = \lbrace f \in KB \mid \exists\theta : f = P\theta \rbrace$, the
> facts that unify with pattern $P$:
> $$\mathit{retract}(P) : KB \mapsto KB \setminus \lbrace f_1 \rbrace \;\; (f_1 \text{ the first of } \mathit{match}(P),\ \text{fails if none}), \qquad \mathit{retractall}(P) : KB \mapsto KB \setminus \mathit{match}(P)$$

## 4. UPDATE, and transactions

Prolog has no UPDATE. A fact cannot be edited in place, only removed and added again. Teddy's
birthday is therefore two steps:

```prolog
birthday(Name) :-
    transaction(( retract(animal(Name, Kind, Age, House)),
                  NewAge is Age + 1,
                  assertz(animal(Name, Kind, NewAge, House))
                )).
```

```prolog
?- birthday(teddy).
true.

?- animal(teddy, K, A, H).
K = bear,
A = 8,
H = green_house.
```

```sql
UPDATE animals SET age = age + 1 WHERE name = 'teddy';
```

What if something went wrong *between* the retract and the assert? Teddy would vanish. That is why
the two steps are wrapped in **`transaction/1`**, Prolog's `BEGIN … COMMIT`. If the goal inside
succeeds, all its changes are kept. If it fails or throws, **all of them are undone**:

```prolog
?- transaction((retract(animal(rosie, _, _, _)), fail)).
false.

?- animal(rosie, K, A, H).        % still here: the retract was rolled back
K = rabbit,
A = 70,
H = blue_house.
```

**`snapshot/1`** is `BEGIN … ROLLBACK`: it runs the goal and then throws **every** change away, even
on success. That makes it perfect for “what if?” questions, and for tests. The tests of this lesson
use it, so the village is never really changed:

```prolog
?- snapshot((retractall(likes(_, _)), aggregate_all(count, likes(_, _), N))).
N = 0.

?- aggregate_all(count, likes(_, _), N).
N = 7.
```

(7, not 11: the earlier steps of this session really did delete four `likes` facts.)

> **Formally.** A transaction is all-or-nothing, and a snapshot is always nothing:
> $$\mathit{transaction}(G) : KB \mapsto \begin{cases} KB_G & G \text{ succeeds} \\ KB & G \text{ fails or throws} \end{cases} \qquad \mathit{snapshot}(G) : KB \mapsto KB$$
> Here $KB_G$ is the knowledge base after all of $G$'s changes.

## 5. Keys and foreign keys are your job

Prolog has no schema, so it does not check anything when you assert. Two Daisies would be accepted,
and so would an animal living in a house that does not exist. If the data needs those rules, the code
that changes it must check them. That is `move_in/4` in `lesson.pl`:

```prolog
move_in(Name, Kind, Age, House) :-
    (   animal(Name, _, _, _)
    ->  throw(error(duplicate_key(animal, Name), _))           % PRIMARY KEY
    ;   \+ house(House, _)
    ->  throw(error(existence_error(house, House), _))         % FOREIGN KEY
    ;   assertz(animal(Name, Kind, Age, House))
    ).
```

```prolog
?- move_in(daisy, rabbit, 0, blue_house).
ERROR: Duplicate entry daisy for key PRIMARY in animal

?- move_in(olly, owl, 3, treehouse).
ERROR: house `treehouse' does not exist
```

The first message imitates MySQL's `ERROR 1062 (23000): Duplicate entry 'daisy' for key 'animals.PRIMARY'`. Four lines
at the bottom of `lesson.pl` teach SWI-Prolog how to print the `duplicate_key` error (a
`prolog:error_message//1` hook).

**Deletes are not checked either.** In MySQL, the `parents` table points at `animals`, so deleting
Teddy is refused. In Prolog it simply happens, and leaves **orphans** behind:

```prolog
?- retract(animal(teddy, _, _, _)).
true.

?- animal(teddy, K, A, H).
false.

?- parent(bruno, Child).          % Bruno's son is gone, but the family tree still says he exists
Child = teddy.
```

```sql
DELETE FROM animals WHERE name = 'teddy';
-- ERROR 1451 (23000): Cannot delete or update a parent row: a foreign key constraint fails ...
```

If you want `ON DELETE CASCADE`, write it: delete the dependent facts in the same transaction
(exercise 13.5).

> **Formally.** A foreign key is an inclusion between projections. Prolog never checks it, so after
> the retract it is broken:
> $$\pi_{\mathit{house}}(\mathit{animal}) \subseteq \pi_{\mathit{name}}(\mathit{house}) \qquad\qquad \pi_{\mathit{child}}(\mathit{parent}) \not\subseteq \pi_{\mathit{name}}(\mathit{animal}) \text{ after deleting teddy}$$

## 6. What a running query sees: the logical update view

What happens if you add animals **while you are looping over the animals**?

```prolog
?- forall(animal(N, K, A, H), assertz(animal(N, K, A, H))), aggregate_all(count, animal(_, _, _, _), C).
C = 16.
```

It copied each of the 8 animals once and stopped. The loop did **not** see the copies it was adding.
A goal that is already running works on the facts as they were **when it started**. This is
SWI-Prolog's **logical update view**.

Python behaves very differently:

```python
for a in animals:
    animals.append(a)     # never ends: the loop keeps meeting the new items
```

(and a `dict` raises `RuntimeError: dictionary changed size during iteration`). SQL behaves like Prolog:
`INSERT INTO t SELECT … FROM t` reads the table as it was when the statement began (statement-level
consistency).

> **Formally.** If a call of $G$ starts at time $t_0$, its answers are computed against the knowledge
> base of that moment, whatever happens to it later:
> $$\mathit{Ans}(G) \text{ is computed over } KB_{t_0}, \quad \text{even if } KB_t \neq KB_{t_0} \text{ for } t > t_0$$

## 7. Changes live in memory only

Everything in this lesson changes Prolog's **memory**. `village.pl` on disk never changes. Type
`halt.`, start again, and Daisy was never born. MySQL writes every committed change to disk; Prolog
does not.

To keep changes, write the facts to a file yourself. `portray_clause/2` prints a term so that
Prolog can read it back:

```prolog
?- setup_call_cleanup(open('animals_saved.pl', write, Out),
                      forall(animal(N, K, A, H), portray_clause(Out, animal(N, K, A, H))),
                      close(Out)).
```

The file then holds lines like `animal(daisy, rabbit, 0, blue_house).` Loading it later replaces
the `animal/4` table, and SWI-Prolog warns that it redefines the procedure. For a real application,
SWI-Prolog's `library(persistency)` keeps a journal file of every assert and retract for you.

**A word of caution.** Dynamic predicates are **global mutable state**, like a module-level `dict`
in Python that every function may change. They are right for the *database* of your program: the
village, a cache, a to-do list. They are the wrong tool for passing a value from one predicate to
the next. Use arguments for that, as in every other lesson.

> **Formally.** With $KB_{\mathrm{file}}$ the facts in the loaded files:
> $$\mathit{halt} \;\Longrightarrow\; KB_{\mathrm{next\ start}} = KB_{\mathrm{file}}$$

---

## Common mistakes

- **Asserting into a static predicate.** `No permission to modify static procedure`: add a
  `:- dynamic name/arity.` declaration in the file that defines it.
- **An UPDATE that is not atomic.** `retract` then `assertz` without `transaction/1` can lose the
  fact if anything fails in between.
- **Using `retract` for “delete all”.** It removes one fact per answer. Use `retractall/1`.
- **Expecting `retract` to succeed on nothing.** It fails. `retractall` succeeds.
- **Trusting Prolog to keep keys unique.** It doesn't. Check before you insert, and cascade or refuse
  on delete.
- **Forgetting that changes vanish at `halt`.** Save them yourself if they matter.
- **Using dynamic predicates as global variables.** Pass values as arguments instead.

## Summary

| Idea | SQL | Prolog | Python | Math |
| --- | --- | --- | --- | --- |
| a changeable table | `GRANT INSERT, UPDATE, DELETE` | `:- dynamic p/n.` | a mutable `dict` | $KB_{\mathrm{dyn}}$ |
| insert a row | `INSERT INTO … VALUES` | `assertz(Fact)` / `asserta(Fact)` | `rows.append(r)` | $KB \cup \lbrace f \rbrace$ |
| delete one row | `DELETE … LIMIT 1` | `retract(Pattern)` | `rows.remove(r)` | $KB \setminus \lbrace f_1 \rbrace$ |
| delete all matching | `DELETE … WHERE` | `retractall(Pattern)` | list filter | $KB \setminus \mathit{match}(P)$ |
| update a row | `UPDATE … SET` | `retract` + `assertz` in `transaction/1` | `rows[i] = r'` | remove then add |
| commit or roll back | `BEGIN … COMMIT` | `transaction(G)` | `with db.transaction():` | all or nothing |
| always roll back | `BEGIN … ROLLBACK` | `snapshot(G)` | work on a copy | $KB \mapsto KB$ |
| primary key | `PRIMARY KEY` | check before `assertz` | check `key in d` | $\lvert\sigma_{k = v}(R)\rvert \le 1$ |
| foreign key | `FOREIGN KEY` | check before `assertz`; cascade by hand | — | $\pi(R) \subseteq \pi(S)$ |
| a running query's view | statement-level consistency | logical update view | (lists: no protection) | answers over $KB_{t_0}$ |
| durable storage | on disk after `COMMIT` | memory only; save it yourself | memory only | lost at `halt` |

---

## Exercises

<a id="exercise-13-3"></a>

### A move to the yellow house

Imagine Tom carrying his belongings from the red house to the yellow one. When he arrives, what should a fresh census say about his address, his age and the number of animals in the village?

![Tom brings his moving box to the yellow cottage on River Road](images/moving.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/13-updates/exercises.pl
```

Every test runs your predicate inside `snapshot/1`, so the village is never really changed. The
exercises can use everything in [`lesson.pl`](lesson.pl). Stuck? Compare with
[`solutions.pl`](solutions.pl), but only after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 13.1 | ★ | `stop_liking/2`: `DELETE` one row, succeeding even if it is not there. |
| 13.2 | ★ | `start_liking/2`: `INSERT IGNORE`: never store the same row twice. |
| 13.3 | ★★ | `move_house/2`: an atomic `UPDATE` with foreign-key checks. |
| 13.4 | ★★ | `everyone_older/1`: `UPDATE animals SET age = age + n` on every row. |
| 13.5 | ★★★ | `move_away/1`: `DELETE … ON DELETE CASCADE`, all or nothing. |

**Next:** [Lesson 14 — Text: atoms, strings and output](../14-text/README.md)
