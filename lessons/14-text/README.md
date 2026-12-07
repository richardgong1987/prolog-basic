# Lesson 14 — Text: atoms, strings and output

> **Part III · Working with knowledge** — lesson 14 of 22
> **SQL you already know:** `CONCAT`, `SUBSTRING`, `INSTR`, `LIKE`, `UPPER`, `LENGTH`, `CONCAT_WS`
> **From Java / JS / Go / Python:** interned strings and symbols, `split` / `join`, `printf`, f-strings
> **You will learn:** the four ways Prolog holds text, how to measure, cut, search, split and join it,
> how to convert between text and numbers, and how to print neat, aligned output with `format/2`.

---

## The story

It is the day of the **Acorn Village fair**. Grandma Rosie is in charge of the name tags. Every animal
needs one that says *“Rosie the rabbit (70)”*. Mr. Owl will pin a list of everyone on the
noticeboard, with the columns lined up neatly. Benny wants to know which names have a letter *b* in
them, because he thinks *b* names are the best.


<a id="story-illustration"></a>

### Rosie makes name tags while Mr. Owl fills the noticeboard

![Rosie makes name tags while Mr. Owl fills the noticeboard](images/fair-name-tags-noticeboard.webp)

Everything in this lesson is about **text**: building it, taking it apart, and printing it.
The rules are in [`lesson.pl`](lesson.pl). Load them with:

```console
$ swipl lessons/14-text/lesson.pl
```

---

## 1. Four ways to hold text

Prolog has four ways to hold the word *rosie*:

| Kind | You write | Prolog stores | Test | Cousin in other languages |
| --- | --- | --- | --- | --- |
| **atom** | `rosie`, `'Mr. Owl'` | one symbol | `atom/1` | Java `String.intern()`, JS `Symbol`, an enum constant |
| **string** | `"rosie"` | a text object | `string/1` | Java `String`, JS string, Go `string`, Python `str` |
| **code list** | `` `rosie` `` | `[114,111,115,105,101]` | `is_list/1` | Python `[ord(c) for c in s]`, Go `[]rune(s)` |
| **char list** | `[r,o,s,i,e]` | a list of one-letter atoms | `is_list/1` | Python `list("rosie")` |

```prolog
?- X = "rosie".
X = "rosie".

?- X = `rosie`.
X = [114, 111, 115, 105, 101].

?- atom_chars(rosie, X).
X = [r, o, s, i, e].
```

**Which one should I use?**

- **Atoms for names and identifiers**: everything that would be a key in SQL. All of `village.pl`
  uses atoms. Two equal atoms are *the same object*, so comparing them is instant, as with interned
  strings in Java.
- **Strings for text you build or take apart**: messages, file lines, user input.
- **Code and char lists** when you want to walk through the letters one by one with list recursion
  (lesson 09).

An atom and a string with the same letters are **not equal**:

```prolog
?- rosie == "rosie".
false.

?- atom_string(rosie, S), S == "rosie".
S = "rosie".
```

**What does `"..."` mean?** Since SWI-Prolog 7, double quotes make a string. Older Prolog books
use double quotes for code lists. The `double_quotes` flag controls this. If a file says
`:- set_prolog_flag(double_quotes, codes).`, then in that file `"hi"` means `[104, 105]`. The flag
belongs to the module, and a plain file loads into module `user`. That module is also your `?-`
prompt, so the prompt changes too. If an old book's examples behave strangely, check this flag first.

> **Formally.** Let $\Sigma$ be the alphabet (Unicode characters). A piece of text is a word
> $s \in \Sigma^{*}$. The four kinds are four encodings of the same word, connected by bijections:
> $$\mathit{Atom} \;\cong\; \mathit{String} \;\cong\; \Sigma^{*} \;\cong\; \mathbb{N}^{*} \quad\text{(char lists }\cong\text{ code lists via } c \mapsto \operatorname{code}(c)\text{)}$$

## 2. Length and joining, forwards and backwards

```prolog
?- atom_length(rosie, N).
N = 5.

?- atom_concat(rosie, '_rabbit', A).
A = rosie_rabbit.

?- upcase_atom(rosie, U).
U = 'ROSIE'.
```

```sql
SELECT LENGTH('rosie');               -- 5
SELECT CONCAT('rosie', '_rabbit');    -- rosie_rabbit
SELECT UPPER('rosie');                -- ROSIE
```

Here Prolog can do something no SQL function and no Python method can: **run `atom_concat/3`
backwards**. Give it the result and ask for the pieces:

```prolog
?- atom_concat(X, house, red_house).
X = red_.

?- atom_concat(X, Y, abc).
X = '',
Y = abc ;
X = a,
Y = bc ;
X = ab,
Y = c ;
X = abc,
Y = ''.
```

The second query enumerates every way to cut `abc` in two, one answer per `;`. In Python you
would write a loop: `[(s[:i], s[i:]) for i in range(len(s) + 1)]`. In Prolog the relation *is*
the loop (lesson 06).

`atom_length/2` cannot run backwards, though. There are infinitely many atoms of length 3:

```prolog
?- atom_length(X, 3).
ERROR: Arguments are not sufficiently instantiated
```

> **Formally.** $(\Sigma^{*}, \cdot, \varepsilon)$ is a monoid: concatenation is associative and the empty word
> $\varepsilon$ (`''`) is its identity. Length turns concatenation into addition. Running `atom_concat(X, Y, s)`
> backwards enumerates the finite set of cuts of $s$, which has $\lvert s \rvert + 1$ elements:
> $$\lvert s \cdot t \rvert = \lvert s \rvert + \lvert t \rvert \qquad\qquad \mathit{cuts}(s) = \lbrace (u, v) \mid u \cdot v = s \rbrace$$

## 3. Finding pieces: `sub_atom/5` (≈ `SUBSTRING`, `INSTR`, `LIKE`)

One predicate covers `SUBSTRING`, `INSTR`, `LEFT`, `RIGHT` and `LIKE`:

```
sub_atom(Atom, Before, Length, After, Sub)

      r  e  d  _  h  o  u  s  e
      └── Before=4 ──┘└ Length=5 ┘   After=0
                       Sub = house
```

`Before + Length + After` is always the length of `Atom`. Fix whichever parts you know and Prolog
finds the rest:

| What you want | SQL | Prolog |
| --- | --- | --- |
| 3 letters starting at the 2nd | `SUBSTRING('hello', 2, 3)` | `sub_atom(hello, 1, 3, _, S)` gives `ell` |
| starts with b | `name LIKE 'b%'` | `sub_atom(Name, 0, _, _, b)` |
| ends with y | `name LIKE '%y'` | `sub_atom(Name, _, _, 0, y)` |
| contains b | `name LIKE '%b%'` | `sub_atom(Name, _, _, _, b)` |
| where is b? | `INSTR('rabbit', 'b')` gives 3 | `sub_atom(rabbit, B, 1, _, b)` gives `B = 2` |

```prolog
?- animal(Name, _, _, _), sub_atom(Name, _, 1, 0, y).
Name = lily ;
Name = benny ;
Name = teddy.
```

Note the off-by-one: SQL positions start at **1**, `Before` counts the letters *before* the match,
so it starts at **0**, as Python and Go slices do.

**Duplicates.** `INSTR` stops at the first match. `sub_atom/5` finds *every* match, one answer per
`;`. `rabbit` contains two b's, so you get two answers:

```prolog
?- sub_atom(rabbit, Before, 1, After, b).
Before = 2,
After = 3 ;
Before = 3,
After = 2.
```

To ask *“does it contain b at all?”*, wrap the test in `once/1` (lesson 11). That is how
`name_contains/2` in `lesson.pl` behaves like `LIKE '%b%'`:

```prolog
name_contains(Name, Part) :-
    animal(Name, _, _, _),
    once(sub_atom(Name, _, _, _, Part)).
```

```prolog
?- findall(N, name_contains(N, b), Ns).
Ns = [benny, bella, bruno].
```

**Case.** In MySQL and SQLite, `LIKE` ignores case by default. `sub_atom/5` never does:
`sub_atom(benny, _, _, _, 'B')` fails. Lower-case both sides first with `downcase_atom/2` if
that is what you want.

> **Formally.** $t$ is a sub-word of $s$ when $s$ can be cut around it. `sub_atom(s, B, L, A, t)` enumerates
> every such cut $(u, t, v)$ and reports the three lengths:
> $$t \sqsubseteq s \iff \exists u, v \in \Sigma^{*} : s = u \cdot t \cdot v \qquad\qquad B = \lvert u \rvert, \;\; L = \lvert t \rvert, \;\; A = \lvert v \rvert, \;\; B + L + A = \lvert s \rvert$$

## 4. Split and join: `atomic_list_concat/3`

With a separator, `atomic_list_concat/3` joins in one direction and **splits** in the other:

```prolog
?- atomic_list_concat([rosie, the, rabbit], ' ', A).      % join
A = 'rosie the rabbit'.

?- atomic_list_concat(Parts, '_', blue_house).             % split
Parts = [blue, house].
```

| | Python | Go | MySQL | Prolog |
| --- | --- | --- | --- | --- |
| join | `" ".join(xs)` | `strings.Join(xs, " ")` | `CONCAT_WS(' ', a, b, c)` | `atomic_list_concat(Xs, ' ', A)` |
| split | `s.split("_")` | `strings.Split(s, "_")` | *(no portable function)* | `atomic_list_concat(Xs, '_', s)` |
| join, no separator | `"".join(xs)` | `strings.Join(xs, "")` | `CONCAT(a, b, c)` | `atomic_list_concat(Xs, A)` |

Split, transform each piece with `maplist/3` (lesson 09), join again. That is `pretty_place/2`:

```prolog
pretty_place(Atom, Pretty) :-
    atomic_list_concat(Words, '_', Atom),       % blue_house -> [blue, house]
    maplist(capitalised, Words, Capitalised),   % -> ['Blue', 'House']
    atomic_list_concat(Capitalised, ' ', Pretty).
```

```prolog
?- pretty_place(blue_house, P).
P = 'Blue House'.
```

For strings, `split_string/4` does the same and can also strip padding characters, like Python's
`strip()`. Its third argument is the separators and its fourth is the padding to remove:

```prolog
?- split_string("rosie,rabbit,70,blue_house", ",", "", Parts).
Parts = ["rosie", "rabbit", "70", "blue_house"].

?- split_string("  hello  ", "", " ", Parts).
Parts = ["hello"].
```

> **Formally.** Joining with a separator $\sigma$ is a fold. Splitting is its inverse, as long as no piece contains $\sigma$:
> $$\operatorname{join}_{\sigma}([w_1, \dots, w_n]) = w_1 \cdot \sigma \cdot w_2 \cdots \sigma \cdot w_n \qquad \operatorname{split}_{\sigma}(\operatorname{join}_{\sigma}(\vec w)) = \vec w \;\text{ if } \forall i:\, \sigma \not\sqsubseteq w_i$$

## 5. Converting between text and numbers

| From → to | Prolog | Python | MySQL |
| --- | --- | --- | --- |
| atom → number | `atom_number('70', N)` | `int("70")` | `CAST('70' AS SIGNED)` |
| atom ↔ string | `atom_string(A, S)` | (same type) | (same type) |
| codes → number | `number_codes(N, "42")` | | |
| term → text | `term_to_atom(T, A)` | `repr(x)` | |
| text → term | `term_to_atom(T, 'animal(X, bear, A, H)')` | `ast.literal_eval(s)` | |

```prolog
?- atom_number('70', N).
N = 70.

?- atom_number(seventy, N).
false.

?- term_to_atom(T, 'animal(teddy, bear, 7, green_house)').
T = animal(teddy, bear, 7, green_house).
```

Each language treats bad input differently. Python `int("seventy")` **raises**. JS `Number("seventy")`
gives `NaN`. MySQL `CAST('seventy' AS SIGNED)` quietly gives **0** with a warning. Prolog **fails**:
there is no number for that atom, so the answer is “no”.

The classic trap is to do arithmetic on text:

```prolog
?- X is "7" + 1.
X = 56.
```

That is not 8. A one-letter string inside `is` counts as its **character code**: `"7"` is code 55,
and 55 + 1 = 56. Convert first with `atom_number/2` or `number_string/2`.

> **Formally.** Parsing is a *partial* function that inverts printing. `atom_number(s, N)` succeeds exactly
> on its domain and fails outside it, instead of raising:
> $$\operatorname{parse} : \Sigma^{*} \rightharpoonup \mathbb{Z} \qquad\qquad \operatorname{parse}(\operatorname{show}(n)) = n \qquad\qquad s \notin \operatorname{dom}(\operatorname{parse}) \Rightarrow \text{fail}$$

## 6. Strings: the same tools for another type

Every atom predicate has a string twin. The predicates accept *any* kind of text as input. The
**name decides the type of the output**:

| Atom version | String version | Example |
| --- | --- | --- |
| `atom_length/2` | `string_length/2` | `string_length("Rosie", N)` gives `5` |
| `atom_concat/3` | `string_concat/3` | `string_concat("Rosie", " Rabbit", S)` gives `"Rosie Rabbit"` |
| `sub_atom/5` | `sub_string/5` | `sub_string("blue_house", 0, 4, _, S)` gives `"blue"` |
| `upcase_atom/2` | `string_upper/2` | `string_upper("rosie", S)` gives `"ROSIE"` |
| `atomic_list_concat/3` | `split_string/4` | see section 4 |
| `atom_chars/2` | `string_chars/2` | `string_chars(S, [h, i])` gives `"hi"` |

> **Formally.** Same operations on the same words, with a different carrier type for the result. The name
> picks the type: `sub_atom` returns into $\mathit{Atom}$, `sub_string` into $\mathit{String}$.
> $$\mathit{subAtom}(s, B, L) \in \mathit{Atom} \qquad \mathit{subString}(s, B, L) \in \mathit{String} \qquad \text{both encode the same word } t \in \Sigma^{*}$$

## 7. Printing: `format/2` (≈ `printf`, `fmt.Printf`, f-strings)

`format(Template, Arguments)` works like C `printf`. Directives start with `~` instead of `%`:

| Directive | Prints | `printf` cousin | Example | Output |
| --- | --- | --- | --- | --- |
| `~w` | any term | `%v` (Go) | `format("~w", [rosie])` | `rosie` |
| `~a` | an atom only | `%s` | `format("~a", [rosie])` | `rosie` |
| `~q` | a term, **quoted** so it can be read back | `%q` (Go) | `format("~q", ['Mr. Owl'])` | `'Mr. Owl'` |
| `~p` | a term through `print/1` (quoted by default) | | `format("~p", ['Mr. Owl'])` | `'Mr. Owl'` |
| `~d` | an **integer** | `%d` | `format("~d", [12])` | `12` |
| `~D` | an integer with thousands separators | | `format("~D", [1234567])` | `1,234,567` |
| `~2f` | a float with 2 decimals | `%.2f` | `format("~2f", [3.14159])` | `3.14` |
| `~e` | a float in exponent form | `%e` | `format("~e", [3.14159])` | `3.141590e+00` |
| `~s` | a code list or a string | `%s` | `format("~s", [[104,105]])` | `hi` |
| `~c` | the character with this code | `%c` | `format("~c", [65])` | `A` |
| `~n` | a newline | `\n` | | |
| `~t` | fill (spaces) up to the next column stop | | | |
| `~N\|` | column stop at character N | `%-10s`, `%10s` | | |
| `~N+` | column stop N characters after the previous one | | | |

```prolog
?- format("~w and ~q~n", ['Mr. Owl', 'Mr. Owl']).
Mr. Owl and 'Mr. Owl'
true.

?- format("~a has ~d coins~n", [rosie, 12]).
rosie has 12 coins
true.
```

**Columns.** A column stop `~N|` pads the text since the previous stop to width N. Where you put
the fill `~t` decides the alignment: after the value means left-aligned, before it means
right-aligned. This is how `print_village/0` in `lesson.pl` makes the noticeboard:

```prolog
print_village :-
    format("~w~t~8|~w~t~16|~t~w~21|  ~w~n", [name, kind, age, house]),
    forall(animal(Name, Kind, Age, House),
           format("~w~t~8|~w~t~16|~t~d~21|  ~w~n", [Name, Kind, Age, House])).
```

```text
?- print_village.
name    kind      age  house
rosie   rabbit     70  blue_house
tom     rabbit     40  red_house
lily    rabbit     38  blue_house
benny   rabbit     11  red_house
bella   rabbit      9  red_house
coco    rabbit      6  blue_house
bruno   bear       45  green_house
teddy   bear        7  green_house
true.
```

In Python that is `f"{name:<8}{kind:<8}{age:>5}  {house}"`. In Go it is
`fmt.Printf("%-8s%-8s%5d  %s\n", ...)`.

**Printing into a value, not the screen.** Give `format/3` a sink as its first argument. That is
`sprintf`, `fmt.Sprintf` or an f-string:

```prolog
?- format(atom(A), "~w the ~w (~d)", ['Rosie', rabbit, 70]).
A = 'Rosie the rabbit (70)'.
```

`format(string(S), ...)` gives a string instead. To capture the output of *any* goal, use
`with_output_to/2`, Prolog's `contextlib.redirect_stdout`:

```prolog
?- with_output_to(string(S), (write(hello), write(' '), write(42))).
S = "hello 42".
```

The name tags combine all of this:

```prolog
name_tag(Name, Tag) :-
    animal(Name, Kind, Age, _),
    capitalised(Name, Pretty),
    format(atom(Tag), "~w the ~w (~d)", [Pretty, Kind, Age]).
```

```prolog
?- name_tag(rosie, T).
T = 'Rosie the rabbit (70)'.
```

`name_tag/2` is still a *relation*. `?- name_tag(Name, Tag).` lists every animal's tag, the same as
the SQL in [`queries.sql`](queries.sql).

**Printing is a side effect.** Once text is on the screen, backtracking cannot take it back.
Keep the logic in pure predicates like `name_tag/2`, and print only at the edges, in one small
predicate like `print_village/0`.

> **Formally.** `format/3` into a sink is a pure function from a template and arguments to a word.
> `format/2` to the screen is that function followed by an output effect that backtracking cannot undo:
> $$\operatorname{fmt} : \mathit{Template} \times \mathit{Term}^{*} \to \Sigma^{*} \qquad \texttt{format}(\mathit{atom}(A), \tau, \vec x) \iff A = \operatorname{fmt}(\tau, \vec x)$$

---

## Common mistakes

- **Comparing an atom with a string.** `rosie == "rosie"` is `false`. Convert with `atom_string/2`.
- **Arithmetic on text.** `X is "7" + 1` gives `56`, not `8`. Use `atom_number/2`.
- **`~d` with a float.** `format("~d", [7.5])` raises `Illegal argument to format sequence ~d`.
  Use `~w` or `~2f`.
- **Forgetting the list.** `format("~w", rosie)` works only by accident. Always pass `[rosie]`.
- **Expecting `LIKE`'s case-insensitivity.** `sub_atom/5` matches case exactly.
- **Duplicate answers from `sub_atom/5`.** One answer per occurrence; wrap it in `once/1` for a yes/no.
- **Off by one.** `Before` starts at 0; SQL `SUBSTRING` and `INSTR` positions start at 1.
- **Old books.** If `"abc"` gives a list of numbers, someone set `double_quotes` to `codes`.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| a name / identifier | `'rosie'` | atom `rosie` | $a \in \mathit{Atom}$ |
| a piece of text | `'Rosie the rabbit'` | string `"Rosie the rabbit"` | $s \in \Sigma^{*}$ |
| length | `LENGTH(s)` | `atom_length(S, N)` | $\lvert s \rvert$ |
| concatenate | `CONCAT(a, b)` | `atom_concat(A, B, C)` (also backwards) | $c = a \cdot b$ |
| substring / search | `SUBSTRING`, `INSTR`, `LIKE` | `sub_atom(S, B, L, A, Sub)` | $s = u \cdot t \cdot v$ |
| join / split | `CONCAT_WS(', ', …)` | `atomic_list_concat(Xs, Sep, A)` | $\operatorname{join}_{\sigma}$, $\operatorname{split}_{\sigma}$ |
| upper case | `UPPER(s)` | `upcase_atom(S, U)`, `string_upper(S, U)` | |
| text → number | `CAST(s AS SIGNED)` | `atom_number(S, N)` (fails if not a number) | $\operatorname{parse} : \Sigma^{*} \rightharpoonup \mathbb{Z}$ |
| print | client output | `format("~w~t~8\|…~n", Args)` | effect |
| print into a value | `CONCAT(…)` in a `SELECT` | `format(atom(A), Template, Args)` | $A = \operatorname{fmt}(\tau, \vec x)$ |

---

## Exercises

<a id="exercise-14-5"></a>

### Registering Daisy at the fair

Daisy arrives at the registration desk. Her slip reads `daisy, rabbit, 0, blue_house`. Which field will the clerk need to read as a number?

![A registration slip changes hands beside baby Daisy’s pram](images/registration.webp)

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/14-text/exercises.pl
```

`exercises.pl` also loads [`lesson.pl`](lesson.pl), so you can use `capitalised/2` and
`pretty_place/2`. Stuck? Compare with [`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 14.1 | ★ | `shout/2`: turn `rosie` into `'ROSIE!'`. |
| 14.2 | ★ | `short_name/1`: the animals whose names have at most 4 letters. |
| 14.3 | ★★ | `starts_with/2`: the first letter of a name, in both directions. |
| 14.4 | ★★ | `address/2`: `'Rosie, Blue House, Meadow Lane'`, a join plus text. |
| 14.5 | ★★ | `csv_animal/2`: parse a CSV line into an `animal/4` term (`LOAD DATA`, by hand). |
| 14.6 | ★★★ | `house_report/2`: `'red_house: tom, benny, bella (3)'`, with collecting, if-then-else and text. |

**Next:** [Lesson 15 — Capstone: a logic puzzle](../15-puzzle/README.md)
