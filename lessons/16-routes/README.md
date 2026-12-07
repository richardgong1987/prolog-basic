# Lesson 16 — Capstone: finding routes

> **Part IV · Reinforcement** — lesson 16 of 22
> **SQL you already know:** `WITH RECURSIVE`, `UNION` vs `UNION ALL`, `MIN … GROUP BY`, `ORDER BY … LIMIT`
> **From Java / JS / Go / Python:** depth-first search with a `visited` set; memoization
> **You will learn:** how to model a map as a weighted graph, why naive recursion never stops on a
> map with circles in it, two ways to fix that (tabling, and a visited list), how to list every route,
> pick the shortest, and compute shortest distances with a single table directive.

This capstone pulls the course together. You will use joins (03), views (04), recursion and tabling
(08), lists (09), negation (10) and aggregation (12). The exercises add text output from lesson 14.

---

## The story

Benny lives in the red house. His best friend Teddy lives in the green house, on the other side of
the village. Little lanes run between the houses, the well, the bakery, the pond and the bridge.
Every lane can be walked both ways, and Benny knows how many minutes each one takes. There is also a
tiny **island** in the river. It is on the map, but no lane goes there, and nobody owns a boat.

<a id="story-illustration"></a>

### Benny studies the route across the village to Teddy

![Benny studies the route across the village to Teddy](images/walking-routes-map.webp)

```
    red_house ---2--- blue_house
        |                 |
        3                 4
        |                 |
      well -----2----- bakery
        |                 |
        5                 6
        |                 |
      pond -----2----- bridge ---2--- green_house
        |                                  |
        7                                  1
        |                                  |
        +----------- yellow_house ---------+

    island   (no lanes at all)
```


Benny's questions: *Can I get to Teddy's house? Which ways are there? Which way is quickest?*

```console
$ swipl lessons/16-routes/lesson.pl
```

---

## 1. The map is a graph

Each lane is one fact, stored once ([`lesson.pl`](lesson.pl)):

```prolog
lane(red_house,   blue_house,   2).
lane(red_house,   well,         3).
lane(well,        pond,         5).
...
```

A lane can be walked **both ways**, so `connected/3` reads the table in both directions. It is a
two-clause rule: a `UNION ALL` view (lesson 04).

```prolog
connected(Here, There, Minutes) :- lane(Here, There, Minutes).
connected(Here, There, Minutes) :- lane(There, Here, Minutes).
```

```prolog
?- findall(Place-Minutes, connected(well, Place, Minutes), Neighbours).
Neighbours = [bakery-2, pond-5, red_house-3].
```

```sql
CREATE VIEW connected AS
    SELECT here, there, minutes FROM lanes
    UNION ALL
    SELECT there, here, minutes FROM lanes;
```

The same tables in SQL are in [`queries.sql`](queries.sql).

> **Formally.** The map is a weighted undirected graph. `lane/3` stores each edge once and `connected/3` is its symmetric closure:
> $$G = (V, E, w) \qquad E \subseteq V \times V, \;\; (a, b) \in E \iff (b, a) \in E \qquad w : E \to \mathbb{N}_{>0}$$

## 2. Can I get there? Naive recursion walks in circles

Lesson 08's `ancestor/2` pattern looks like exactly what we need: *you can reach a place if it is
next door, or if a neighbour can reach it*.

```prolog
reachable_naive(From, To) :- connected(From, To, _).
reachable_naive(From, To) :- connected(From, Next, _), reachable_naive(Next, To).
```

When the answer is yes, it may get lucky:

```prolog
?- reachable_naive(red_house, green_house).
true
```

(Press Enter at that point. If you press `;` for more answers, it never comes back.) Now ask about
the island:

```prolog
?- reachable_naive(red_house, island).
ERROR: Stack limit (1.0Gb) exceeded
ERROR:   Stack sizes: local: 0.9Gb, global: 50.2Mb, trail: 62.7Mb
ERROR:   Stack depth: 3,286,377, last-call: 0%, Choice points: 4,107,960
ERROR:   Possible non-terminating recursion:
ERROR:     [3,286,375] user:reachable_naive(bridge, island)
ERROR:     [3,286,374] user:reachable_naive(pond, island)
```

Prolog walked bridge, pond, bridge, pond… three million times. The family tree in lesson 08 had no
circles: you can never be your own grandparent. A map has plenty of them. Depth-first search without
memory goes round a circle forever.

The same thing happens elsewhere:

- **SQL**: a recursive CTE with `UNION ALL` over a cyclic graph keeps producing rows. MySQL stops it
  with an error once it passes `cte_max_recursion_depth` iterations (1000 by default).
- **Python**: a recursive DFS without a `visited` set ends in `RecursionError`.

> **Formally.** Reachability is the transitive closure of $E$. The naive rule enumerates *walks*, which may repeat vertices. Once $G$ has a cycle there are infinitely many walks, so the search for a "no" never ends:
> $$E^{+} = \textstyle\bigcup_{k \ge 1} E^{k} \qquad\qquad \text{cycle in } G \;\Rightarrow\; \lvert \lbrace \text{walks} \rbrace \rvert = \infty$$

## 3. Fix 1: tabling remembers what it has seen

Add one directive and write the rule with the recursion on the left (lesson 08):

```prolog
:- table reachable/2.

reachable(From, To) :- connected(From, To, _).
reachable(From, To) :- reachable(From, Next), connected(Next, To, _).
```

```prolog
?- reachable(red_house, island).
false.

?- reachable(red_house, green_house).
true.
```

A tabled predicate records every answer it finds and stops when a round produces **nothing new**.
That is the difference between `UNION` and `UNION ALL` in a recursive CTE: with `UNION`, a row
already found is not added again, so the recursion runs out of new rows and stops.

```sql
WITH RECURSIVE reachable (place) AS (
    SELECT CAST('red_house' AS CHAR(20))
    UNION                                           -- not UNION ALL
    SELECT c.there FROM reachable r JOIN connected c ON c.here = r.place
)
SELECT place FROM reachable;
```

In Python terms, tabling is a `visited` set the language keeps for you. It is *not* the same as
`@functools.cache`. A cache only helps once a call has *finished*, and on a cycle the call never
finishes. Tabling also handles a call that is still in progress.

> **Formally.** Tabling computes the least fixpoint. $V \times V$ is finite and each round only adds pairs, so the fixpoint is reached after finitely many rounds:
> $$T_0 = E, \quad T_{k+1} = T_k \cup (T_k \circ E) \qquad\qquad E^{+} = T_n \text{ for the first } n \text{ with } T_{n+1} = T_n$$

## 4. Fix 2: carry the route with you

Tabling answers *yes* or *no*. Benny also wants **the route** and **the minutes**. So carry a list of
the places already visited (lesson 09) and refuse to step onto one of them again (lesson 10):

```prolog
route(From, To, [From | Route], Minutes) :-
    walk(From, To, [From], Route, Minutes).

walk(To, To, _Visited, [], 0).
walk(Here, To, Visited, [Next | Route], Minutes) :-
    connected(Here, Next, Step),
    \+ memberchk(Next, Visited),                  % never go back
    walk(Next, To, [Next | Visited], Route, Rest),
    Minutes is Step + Rest.
```

This shape comes straight from SWI-Prolog's own demo, [`official/trace.pl`](../../official/trace.pl),
a route planner for Dutch cities. The route is built **on the way down**: each step puts `Next` in
front of the rest of the route. The minutes are added **on the way back up**:
`Minutes is Step + Rest` runs only after the recursive call has returned `Rest`.

```python
def walk(here, to, visited):                      # the same search in Python
    if here == to:
        yield [], 0
    for nxt, step in connected(here):
        if nxt not in visited:
            for route, rest in walk(nxt, to, visited | {nxt}):
                yield [nxt] + route, step + rest
```

```prolog
?- route(red_house, green_house, Route, Minutes).
Route = [red_house, blue_house, bakery, bridge, green_house],
Minutes = 14 ;
Route = [red_house, blue_house, bakery, bridge, pond, yellow_house, green_house],
Minutes = 22 ;
Route = [red_house, blue_house, bakery, well, pond, bridge, green_house],
Minutes = 17 ;
...
```

There are 8 routes in all, and the search always ends, because every route gets one place longer
and there are only 9 places. In SQL the visited list becomes a string that travels with each row,
and `INSTR` does the `memberchk/2` check:

```sql
WITH RECURSIVE routes (place, path, minutes) AS (
    SELECT CAST('red_house' AS CHAR(20)), CAST('red_house' AS CHAR(200)), 0
    UNION ALL
    SELECT c.there, CONCAT(r.path, ',', c.there), r.minutes + c.minutes
    FROM routes r JOIN connected c ON c.here = r.place
    WHERE INSTR(CONCAT(',', r.path, ','), CONCAT(',', c.there, ',')) = 0   -- \+ memberchk
)
SELECT path, minutes FROM routes WHERE place = 'green_house';
```

Prolog's list is a real list; SQL's “list” is text you must search with string functions. That is
why the SQL needs commas around both sides of `INSTR`: so that `well` cannot match inside a longer
name.

> **Formally.** A route is a *simple path*: no place appears twice. Its cost is the sum of its edge weights:
> $$p = (v_0, v_1, \dots, v_k), \quad (v_{i-1}, v_i) \in E, \quad i \ne j \Rightarrow v_i \ne v_j \qquad\qquad \operatorname{cost}(p) = \textstyle\sum_{i=1}^{k} w(v_{i-1}, v_i)$$

## 5. The quickest route

Now it is lesson 12. Collect the routes and keep the smallest:

```prolog
?- aggregate_all(min(M, R), route(red_house, green_house, R, M), min(Minutes, Route)).
Minutes = 12,
Route = [red_house, well, pond, bridge, green_house].
```

`min(M, R)` means *“the smallest M, together with its R”*: SQL's `ORDER BY minutes LIMIT 1`, without
sorting everything. For the top three, sort and cut:

```prolog
?- limit(3, order_by([asc(M)], route(red_house, green_house, R, M))).
M = 12,
R = [red_house, well, pond, bridge, green_house] ;
M = 13,
R = [red_house, well, bakery, bridge, green_house] ;
M = 14,
R = [red_house, blue_house, bakery, bridge, green_house].
```

```sql
SELECT path, minutes FROM routes WHERE place = 'green_house' ORDER BY minutes LIMIT 3;
```

**A word of warning.** Listing *every* route and keeping the best works for a village. On a city map
the number of routes explodes. Real route planners use **Dijkstra's algorithm**: in Python, a
`heapq` of “closest unvisited place first”. That is beyond this course, but the next section gets
the same *distances* with almost no code.

> **Formally.** The distance between two places is the cheapest route between them. Every route is enumerated, so this costs time exponential in $\lvert V \rvert$:
> $$d(s, t) = \min \lbrace \operatorname{cost}(p) \mid p \text{ a simple path from } s \text{ to } t \rbrace \qquad d(\mathsf{redHouse}, \mathsf{greenHouse}) = 3 + 5 + 2 + 2 = 12$$

## 6. Shortest distances with one table directive

SWI-Prolog can table *with an aggregate*. Write `min` in the table directive, and for each
`(From, To)` pair the table keeps only the **smallest** `Minutes` found so far. A longer way round a
circle is simply not stored, so even this left-recursive rule terminates:

```prolog
:- table distance(_, _, min).

distance(From, To, Minutes) :-
    connected(From, To, Minutes).
distance(From, To, Minutes) :-
    distance(From, Via, ToVia),
    connected(Via, To, Step),
    Minutes is ToVia + Step.
```

```prolog
?- findall(P-M, distance(red_house, P, M), L), msort(L, Sorted).
...
Sorted = [bakery-5, blue_house-2, bridge-10, green_house-12, pond-8, red_house-4, well-3, yellow_house-13].
```

`red_house-4` is not a mistake. The shortest way from the red house *back to itself* is a round trip
to the blue house and back, 2 + 2 minutes. Filter it out with `P \== red_house` when you mean other
places. In SQL the same table is `MIN(minutes) … GROUP BY place` over all the routes (last query in
[`queries.sql`](queries.sql)).

> **Formally.** Distances satisfy the Bellman equation. The `min` table iterates it to a fixpoint:
> $$d(s, t) = \min \Bigl( w(s, t),\; \min_{v} \bigl( d(s, v) + w(v, t) \bigr) \Bigr)$$

## 7. Places you can never reach

Combine a table of places with negation (lesson 10). The negation is safe because `place(P)` binds
`P` first:

```prolog
?- place(P), \+ reachable(red_house, P).
P = island.
```

```sql
SELECT name FROM places WHERE name NOT IN (SELECT place FROM reachable);   -- inside the CTE
```

> **Formally.** The unreachable places are the complement of the closure's image. The closed-world assumption makes $\notin$ decidable here:
> $$U(s) = V \setminus \lbrace t \mid (s, t) \in E^{+} \rbrace \qquad U(\mathsf{redHouse}) = \lbrace \mathsf{island} \rbrace$$

## 8. How the whole course fits together

| What this lesson does | Technique | Lesson |
| --- | --- | --- |
| store the map | facts as rows | [01](../01-facts/README.md) |
| find a neighbour's neighbour | shared variables = joins | [03](../03-joins/README.md) |
| walk lanes both ways | a two-clause rule = `UNION ALL` view | [04](../04-rules/README.md) |
| try every lane in turn | backtracking | [06](../06-search/README.md) |
| add up minutes | `is/2` | [07](../07-arithmetic/README.md) |
| go any number of steps | recursion, tabling | [08](../08-recursion/README.md) |
| remember the route | lists, `[Next \| Route]` | [09](../09-lists/README.md) |
| never go back | `\+ memberchk/2` | [10](../10-negation/README.md) |
| quickest route, top three | `aggregate_all(min)`, `order_by`, `limit` | [12](../12-aggregation/README.md) |
| print an itinerary (exercise) | `format/2`, `atomic_list_concat/3` | [14](../14-text/README.md) |

To *watch* a route search happen, run the official demo's exercises with the tracer (lesson 06):

```console
$ swipl official/trace.pl
?- trace, route(amsterdam, arnhem, Route, Km).
```

---

## Common mistakes

- **Naive recursion on a graph with cycles.** Fine on a family tree, endless on a map. Table it, or
  carry a visited list.
- **Testing `\+ memberchk(Next, Visited)` before `Next` is known.** Negation needs bound values
  (lesson 10). Call `connected/3` first.
- **Forgetting the lanes go both ways.** Searching `lane/3` directly finds only half the routes.
- **Expecting `@functools.cache`-style memoization to stop cycles.** It does not. Tabling does.
- **Using all-routes search on a big map.** It is exponential. Use `distance/3`-style tabling, or
  Dijkstra.
- **SQL string paths without delimiters.** `INSTR(path, 'well')` would wrongly match a place called
  `wellington`. Wrap both sides in commas.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| the map | `lanes` table + `UNION ALL` view | `lane/3`, `connected/3` | $G = (V, E, w)$ |
| can I get there? | `WITH RECURSIVE … UNION` | `:- table reachable/2.` | $E^{+}$, least fixpoint |
| naive recursion on cycles | `UNION ALL` never stops | stack overflow | infinitely many walks |
| one route | CTE with a path string and `INSTR` | `route/4` with a visited list | simple path $p$ |
| route length | `r.minutes + c.minutes` | `Minutes is Step + Rest` | $\sum w$ |
| quickest route | `ORDER BY minutes LIMIT 1` | `aggregate_all(min(M, R), …)` | $\min \operatorname{cost}(p)$ |
| all shortest distances | `MIN(minutes) GROUP BY place` | `:- table distance(_, _, min).` | Bellman equation |
| unreachable places | `NOT IN (…)` | `place(P), \+ reachable(s, P)` | $V \setminus E^{+}(s)$ |

---

## Exercises

### The bridge is being repainted

Benny unfolds his map beside the wet paint. In exercise 16.2, trace a walk that avoids the bridge. Which lanes are still available to him?

![Benny checks his map beside the freshly painted stone bridge](images/bridge-repainting.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/16-routes/exercises.pl
```

`exercises.pl` loads [`lesson.pl`](lesson.pl): `connected/3`, `reachable/2`, `route/4` and
`distance/3` are ready to use. Stuck? Compare with [`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 16.1 | ★ | `walk_time/2`: how many minutes does a given list of places take? |
| 16.2 | ★★ | `route_avoiding/4`: every route that does not pass a given place. |
| 16.3 | ★★ | `shortest_route/4`: the quickest route between any two places. |
| 16.4 | ★★ | `unreachable_from/2`: the places you can never walk to. |
| 16.5 | ★★ | `within_minutes/3`: every place you can reach in a given time. |
| 16.6 | ★★★ | `itinerary/3`: the quickest route as one line of text. |

You have finished the core course. Part V takes Prolog out into the world: it reads and writes
files, talks to the keyboard, understands sentences and runs two small programs from start to end.

**Next:** [Lesson 17 — Operators: your own syntax](../17-operators/README.md)
