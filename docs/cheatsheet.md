# Cheat sheet: SQL ↔ Prolog ↔ code ↔ math

One page to come back to. Each row names the lesson that explains it. Examples use the Acorn Village
tables from [`village/village.pl`](../village/village.pl).

**Symbols used below.** $R, S$: relations (tables); $\sigma$: selection (WHERE); $\pi$: projection
(the SELECT list); $\bowtie$: natural join; $\theta$: a substitution (variable bindings);
$KB$: the knowledge base; $\vdash$: "can be proved from".

---

## Data

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| table | `CREATE TABLE animals (…)` | predicate `animal/4` | $R \subseteq D_1 \times \cdots \times D_4$ | [01](../lessons/01-facts/README.md) |
| row | `INSERT INTO animals VALUES (…)` | fact `animal(tom, rabbit, 40, red_house).` | $\vec c \in R$ | 01 |
| database | all tables | knowledge base: all loaded clauses | $KB$ | 01 |
| string constant | `'tom'` | atom `tom`, `'Mr. Owl'` | | 01, [14](../lessons/14-text/README.md) |
| NULL | `NULL` | no such thing: leave the fact out | $\vec c \notin R$ | 01, [10](../lessons/10-negation/README.md) |
| schema / types / keys | `PRIMARY KEY`, `FOREIGN KEY`, `INT` | none: enforce in rules | | 01, [13](../lessons/13-updates/README.md) |

## Querying

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| does it exist? | `SELECT EXISTS(… WHERE name='tom')` | `?- animal(tom, _, _, _).` | $\exists \vec y\; R(\mathsf{tom}, \vec y)$ | 01, [02](../lessons/02-queries/README.md) |
| select columns | `SELECT name, age` | variables `Name`, `Age` | $\pi_{name,\,age}$ | 02 |
| ignore a column | leave it out of `SELECT` | `_` | $\exists$ | 02 |
| `WHERE col = 'x'` | `WHERE kind = 'rabbit'` | constant in that position: `animal(N, rabbit, _, _)` | $\sigma_{kind = rabbit}$ | 02 |
| `WHERE age < 12` | `WHERE age < 12` | `animal(N, _, A, _), A < 12` | $\sigma_{age < 12}$ | 02 |
| `AND` | `AND` | `,` | $\wedge$ | 02 |
| `OR` | `OR` / `UNION ALL` | `;` or several clauses | $\vee$, $\cup$ | [03](../lessons/03-joins/README.md), [04](../lessons/04-rules/README.md) |
| `JOIN … ON a.x = b.x` | `JOIN houses h ON h.name = a.house` | shared variable: `animal(N,_,_,H), house(H,S)` | $R \bowtie S$ | 03 |
| cross join | `CROSS JOIN` | two goals sharing no variable | $R \times S$ | 03, [15](../lessons/15-puzzle/README.md) |
| cursor over rows | fetch the next row | `;` at the prompt (backtracking) | | 02, [06](../lessons/06-search/README.md) |
| query plan | the optimizer picks it (`EXPLAIN`) | **your goal order is the plan** | | 06 |

## Views and recursion

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| view | `CREATE VIEW v AS SELECT …` | rule `v(X) :- Body.` | $\forall X\, (\mathit{Body} \Rightarrow v(X))$ | 04 |
| `UNION ALL` | `… UNION ALL …` | two clauses for one predicate | $R \uplus S$ (bag union) | 04 |
| `DISTINCT` | `SELECT DISTINCT` | `distinct(X, Goal)`, `setof/3` | set vs bag | 04, [12](../lessons/12-aggregation/README.md) |
| computed column | `SELECT age + 1` | `Next is Age + 1` | $X = [\![e]\!]$ | 04, [07](../lessons/07-arithmetic/README.md) |
| recursive query | `WITH RECURSIVE` | a rule that calls itself | $T = R \cup (R \circ T)$, $R^{+} = \bigcup_{n \ge 1} R^n$ | [08](../lessons/08-recursion/README.md) |
| CTE fixpoint semantics | (how CTEs are evaluated) | `:- table p/2.` | least fixpoint | 08 |
| two rules calling each other | one CTE + a `depth % 2` column | `is_even/1` ↔ `is_odd/1` (mutual recursion) | $O = P \cup (P \circ E),\ E = P \circ O$ | 08 |
| what vs how | the query vs its plan | declarative vs procedural reading of a rule | $P \models Q\theta$ vs $\mathit{Ans}_P(Q)$ | 04 |

## Negation

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| `NOT EXISTS` | `WHERE NOT EXISTS (SELECT …)` | `\+ Goal` | $\neg \exists \theta\; KB \vdash G\theta$ | 10 |
| anti-join | `LEFT JOIN … WHERE b.id IS NULL` | `animal(N,_,_,_), \+ likes(N,_)` | $R \setminus (R \ltimes S)$ | 10 |
| for all (division) | `NOT EXISTS (… AND NOT EXISTS …)` | `forall(Cond, Action)` | $\forall x\,(C \Rightarrow A) \equiv \neg\exists x\,(C \wedge \neg A)$ | 10 |
| not equal | `<>` | `\==` (terms), `=\=` (numbers), `dif/2` | $\neq$ | 02, [05](../lessons/05-unification/README.md), 10 |
| an exception to a rule | `WHERE name NOT IN (SELECT …)` | `\+ exception(X)`; `p(x) :- !, fail.` only for given arguments | $p(x) \Leftarrow b(x) \wedge x \notin E$ | 11 |

## Aggregation

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| all results as a list | (an array of rows) | `findall(X, Goal, Xs)` | $[\,x \mid G(x)\,]$ | 12 |
| `COUNT(*)` | `SELECT COUNT(*)` | `aggregate_all(count, Goal, N)` | $\lvert \lbrace x \mid G(x) \rbrace \rvert$ | 12 |
| `SUM`, `MAX`, `MIN` | `SUM(age)` | `aggregate_all(sum(A), Goal, S)` | $\sum$, $\max$, $\min$ | 12 |
| …on zero rows | `COUNT` → 0, `SUM`/`MAX` → `NULL` | `count` → 0, `sum` → 0, `max`/`min` **fail** | $\max \varnothing$ undefined | 12 |
| row with the max | `ORDER BY age DESC LIMIT 1` | `aggregate_all(max(A, N), Goal, max(A, N))` | $\arg\max$ | 12 |
| `GROUP BY` | `GROUP BY house` | `bagof/3`, `aggregate/3` (free variables group) | a partition of the rows | 12 |
| `ORDER BY` | `ORDER BY age DESC` | `order_by([desc(A)], Goal)` | | 12 |
| `LIMIT` / `OFFSET` | `LIMIT 3 OFFSET 1` | `limit(3, offset(1, Goal))` (this nesting order) | | 12 |
| `LIMIT 1` | `LIMIT 1` | `once(Goal)` | | [11](../lessons/11-control/README.md) |
| `GROUP_CONCAT` | `GROUP_CONCAT(child)` | `setof(C, parent(P, C), Cs)` | | 12 |

## Changing data

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| writable table | `GRANT INSERT, DELETE` | `:- dynamic animal/4.` | | 13 |
| `INSERT` | `INSERT INTO … VALUES …` | `assertz(Fact)` | $KB' = KB \cup \lbrace f \rbrace$ | 13 |
| `DELETE` one row | `DELETE … WHERE …` (one) | `retract(Fact)` | $KB' = KB \setminus \lbrace f \rbrace$ | 13 |
| `DELETE` all matches | `DELETE … WHERE …` | `retractall(Head)` | | 13 |
| `UPDATE` | `UPDATE … SET …` | `retract` then `assertz` | | 13 |
| transaction | `BEGIN … COMMIT` | `transaction(Goal)` | all or nothing | 13 |
| roll back | `BEGIN … ROLLBACK` | `snapshot(Goal)` | $KB' = KB$ | 13 |

## Text

| Idea | SQL | Prolog | Lesson |
| --- | --- | --- | --- |
| `CONCAT` | `CONCAT(a, b)` | `atom_concat/3`, `atomic_list_concat/2` | 14 |
| `CONCAT_WS` / split | `CONCAT_WS(',', …)` | `atomic_list_concat(Parts, ',', Atom)`, both ways | 14 |
| `SUBSTRING`, `LIKE` | `SUBSTRING(…)`, `LIKE '%b%'` | `sub_atom/5` | 14 |
| `UPPER` | `UPPER(name)` | `upcase_atom/2` | 14 |
| formatting | `FORMAT()`, `printf` | `format/2`, `format(atom(A), …)` | 14 |

## Operators and syntax

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| an expression is a tree | the parser's expression tree | `write_canonical(1+2*3)` prints `+(1,*(2,3))` | $f(t_1, t_2)$ | [17](../lessons/17-operators/README.md) |
| precedence / associativity | `*` before `+`; `10 - 4 - 3` is `3` | `current_op(P, Type, Name)`: lower `P` holds tighter; `yfx` groups left | $a - b - c = (a - b) - c$ | 17 |
| declare an operator | `CREATE OPERATOR` (PostgreSQL) | `:- op(700, xfx, likes).`, then `rosie likes carrot` ≡ `likes(rosie, carrot)` | same term, new spelling | 17 |
| set operations | `INTERSECT` / `UNION` / `EXCEPT` | `intersection/3`, `union/3`, `subtract/3` | $\cap$, $\cup$, $\setminus$ | 17 |

## Input and output

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| print for people / for Prolog | `SELECT name` / `SELECT quote(name)` | `write/1` / `writeq/1`, `~w` / `~q` | $\mathit{read}(\mathit{writeq}(t)) = t$ | [18](../lessons/18-io/README.md) |
| read one term | `FETCH` one row | `read(In, T)`; `T == end_of_file` at the end | $t_1, \dots, t_n$, then eof | 18 |
| a file of facts in | `LOAD DATA INFILE` | `read/2` + `assertz/1` | $KB' = KB \cup \lbrace t_1, \dots, t_n \rbrace$ | 18 |
| a table out | `SELECT … INTO OUTFILE`, `mysqldump` | `format(Out, "~q.~n", [T])`, `portray_clause/2` | $\mathit{load} \circ \mathit{save} = \mathit{id}$ | 18 |
| open, use, always close | (the client does it) | `setup_call_cleanup(open(F, read, In), Use, close(In))` | | 18 |
| a line of text | `LOAD DATA … LINES TERMINATED BY` | `read_line_to_string(In, Line)` | | 18 |

## Loops

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| count from 1 to N | `WITH RECURSIVE n(i) …` | recursion with a counter, or `forall(between(1, N, I), …)` | $i = 1, \dots, N$ | 08, [19](../lessons/19-loops/README.md) |
| for every row | cursor `OPEN / FETCH / CLOSE` | `G, Action, fail.` + `loop.`, or `forall(G, Action)` | $A\theta_1; \dots; A\theta_m$ | 19 |
| loop until | `REPEAT … UNTIL … END REPEAT` | `repeat, Body, Test, !` | stop at the first round where the test holds | 19 |
| ask until valid | `WHILE NOT valid DO … END WHILE` | `repeat, read(In, A), valid(A), !` | | 19 |

## Grammars

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| a grammar rule | EBNF `a ::= b c` in the manual | `a --> b, c.` | $A \to \alpha$ | [20](../lessons/20-grammars/README.md) |
| check a sentence | the parser's "syntax error" | `phrase(sentence, Words)` | $w \in L(G)$ | 20 |
| look a word up while parsing | `WHERE w IN (SELECT name FROM foods)` | `[W], { food(W, _) }` | | 20 |
| text → query | the SQL parser builds a plan | words → grammar → goal → `call/1` | | 20, [21](../lessons/21-robot/README.md) |

## Whole programs

| Idea | SQL | Prolog | Math | Lesson |
| --- | --- | --- | --- | --- |
| run a list of commands | `SUM(…) OVER (ORDER BY step)` | `foldl(step, Commands, S0, S)`, `scanl/4` | $s_j = \delta(c_j, s_{j-1})$ | 21 |
| dispatch by name, safely | `PREPARE … EXECUTE` + an allow-list | `Goal =.. [Name \| Args]` after `allowed(Name/Arity)` | $f/n \in A$ | 21 |
| engine + content | an app whose content lives in tables | a shell that loads facts, then plays them | $\mathit{quiz} = \mathit{play} \circ \mathit{setup}$ | [22](../lessons/22-quiz-shell/README.md) |
| score ranges | `JOIN … ON s BETWEEN low AND high` | `feedback(L, H, M), between(L, H, S)` | $l \le s \le h$ | 22 |

## No SQL twin: think in code instead

| Prolog | Java / JS / Go / Python cousin | Math | Lesson |
| --- | --- | --- | --- |
| compound term `point(1, 2)` | a record / struct / object literal | $f(t_1, \dots, t_n)$ | 05 |
| unification `point(X, 2) = point(1, Y)` | destructuring, `match` patterns, but both sides may have holes | $s\theta = t\theta$ (most general unifier) | 05 |
| a variable, once bound, stays bound | `final` / `const` | single assignment | 05 |
| backtracking | nested `for` loops, generators with `yield` | depth-first search tree | 06 |
| `X is A + B` | `x = a + b`, but only left-to-right | $X = [\![A + B]\!]$ | 07 |
| `between(1, 10, X)` | `range(1, 11)` | $1 \le X \le 10$ | 07 |
| `:- table p/2.` | `@functools.cache` / memoization | least fixpoint | 08 |
| list `[H\|T]` | `head, *tail = xs` / `[h, ...t] = xs` | $L ::= [\,] \mid [H \mid L]$ | [09](../lessons/09-lists/README.md) |
| `maplist/3`, `foldl/4` | `map`, `reduce` | $\operatorname{foldl}(f, a, [x_1..x_n])$ | 09 |
| `findall/3` | a list comprehension | $[\,x \mid G(x)\,]$ | 12 |
| `( C -> T ; E )` | `c ? t : e`, `if/else` | piecewise definition | 11 |
| `!` (cut) | `return` / `break` out of the search | prune the search tree | 11 |
| `catch/3`, `throw/1` | `try` / `catch` / `throw` | | 11 |
| generate and test | `itertools.permutations` + filter | $\exists \sigma\, \bigwedge_i C_i(\sigma)$ | 15 |

## The comparison operators, side by side

| Prolog | Meaning | SQL | Python |
| --- | --- | --- | --- |
| `X = Y` | unify: make them equal, binding variables | (no twin) | destructuring assignment |
| `X == Y` | identical terms, no binding | `=` on values | `==` |
| `X \= Y` | cannot be unified | | |
| `X \== Y` | not identical | `<>` | `!=` |
| `X is E` | evaluate `E`, unify with `X` | `SELECT E` | `x = e` |
| `A =:= B` | numerically equal (both sides evaluated) | `=` on numbers | `==` on numbers |
| `A =\= B` | numerically different | `<>` | `!=` |
| `A < B`, `A > B` | numeric less / greater | `<`, `>` | `<`, `>` |
| `A =< B`, `A >= B` | numeric ≤ / ≥ (**not** `<=`) | `<=`, `>=` | `<=`, `>=` |
| `A @< B` | standard order of terms (atoms alphabetically) | `<` on strings | `<` on strings |

## Where the SQL analogy breaks

- **Columns are positions, not names.** Nothing stops you swapping two arguments by mistake.
- **No schema, no constraints.** Types, keys and referential integrity are your job (lesson 13).
- **Order matters.** SQL's optimizer reorders joins. Prolog runs goals left to right and clauses top to
  bottom, so order affects speed, termination and the order of answers (lesson 06).
- **No NULL and no three-valued logic.** Only *true* and *not provable* (lesson 10).
- **Results are bags, not sets**, unless you ask for `distinct`/`setof`. SQL behaves the same without
  `DISTINCT`.
- **Values can be structured.** A "cell" can hold a list or a nested term (lessons 05, 09, 12). That
  is not 1NF.
- **Relations run in any direction.** `append(X, Y, [a,b,c])` splits a list. SQL lets you query a
  table by any column; Prolog lets you call a *program* with any argument unknown (lesson 05).
- **It is a full programming language.** Recursion, data structures and side effects all live in the
  same place as the queries.
