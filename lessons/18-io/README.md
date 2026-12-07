# Lesson 18 — Input and output: keyboard, screen and files

> **Part V · Talking to the world** — lesson 18 of 22
> **SQL you already know:** `LOAD DATA INFILE`, `SELECT … INTO OUTFILE`, `mysql < script.sql` / `source`,
> a cursor that `FETCH`es until "no more rows", `mysqldump`
> **From Java / JS / Go / Python:** `print` vs `repr`, `input()`, `open()` / `with`, file handles,
> `bufio.Scanner`, `try`/`finally`, `io.StringIO`
> **You will learn:** how to write a term for animals and for Prolog, how to read terms, characters
> and lines from the keyboard or a file, what a stream is, how to load a file of facts into the
> database and save it back, and how to test all of it without touching a keyboard.

So far Prolog has only talked through the `?-` prompt: you ask, it answers. Lesson 13 saved facts
with `portray_clause/2`, and lesson 14 printed neat columns with `format/2`. This lesson opens the
other doors: the keyboard, the screen and files.

---

## The story

Acorn Village has a little **post office**, and Mr. Owl is the postmaster. Every morning a sack of
letters arrives. Mr. Owl takes the letters out **one at a time** and reads each address. At the
bottom of the sack there is always a little card that says **`end_of_file`**. It means: no more
letters today.

Little Coco is learning to use the post office typewriter. She presses one key at a time: *c*, *o*,
*c*, *o*. Grandma Rosie is busy too. She writes the village newsletter, *Acorn Village News*, into
a file. Then she reads it back to check her spelling.

<a id="story-illustration"></a>

### Mr. Owl reads the letter sack while Coco types and Rosie writes the news

![Mr. Owl reads the letter sack while Coco types and Rosie writes the news](images/post-office.svg)

The labels point at the three ways of talking to the world. The **typewriter (user_input)** gives
one character per key: `get_char`. The **letter sack (In)** gives one term per letter, `read/2`,
until the card **`end_of_file`**. The newsletter **news_today.txt (Out)** is written, then read
back. The steps are numbered. Name tags are atoms (`coco`, `rosie`); Mr. Owl's tag is grey and
italic because he is not in the knowledge base.

The rules are in [`lesson.pl`](lesson.pl), and the sack of letters is
[`data/letters.txt`](data/letters.txt). Start Prolog **from the repository root**, so that the file
names in this lesson work:

```console
$ swipl lessons/18-io/lesson.pl
```

---

## 1. Writing terms: for animals or for Prolog (≈ `print` vs `repr`)

`write/1` writes a term for animals to read. `writeq/1` writes it so that **Prolog can read it
back**: it adds quotes wherever they are needed. `nl/0` starts a new line.

```prolog
?- write('Mr. Owl'), nl, writeq('Mr. Owl'), nl.
Mr. Owl
'Mr. Owl'
true.
```

Why does that matter? Look at a whole letter:

```prolog
?- Letter = letter(coco, 'Mr. Owl', 'Dear Granny!'), write(Letter), nl, writeq(Letter), nl.
letter(coco,Mr. Owl,Dear Granny!)
letter(coco,'Mr. Owl','Dear Granny!')
Letter = letter(coco, 'Mr. Owl', 'Dear Granny!').
```

The first line is **no longer Prolog**: `Mr` would be read as a variable, and the full stop after it
would end the term. The second line can be read back exactly. It is the same with Python's `str`
and `repr`: `print("Mr. Owl")` shows `Mr. Owl`, but `print(repr("Mr. Owl"))` shows `'Mr. Owl'`. SQLite
has a twin too ([`queries.sql`](queries.sql)): `SELECT quote(addressee)` gives `'Mr. Owl'`.

Prolog has a whole family of writers:

| Predicate | Quotes? | `1+2*3` comes out as | Use it for | Cousin |
| --- | --- | --- | --- | --- |
| `write/1` | no | `1+2*3` | messages for animals | Python `str()`, Java `toString()` |
| `print/1` | yes | `1+2*3` | debugging; the toplevel prints answers this way | Python's REPL output |
| `writeq/1` | yes | `1+2*3` | data that will be read back | Python `repr()` |
| `write_canonical/1` | yes | `+(1,*(2,3))` | data for *any* Prolog, operators spelled out | a plain dump format |
| `write_term/2` | you choose | you choose | fine control: `quoted(true)`, `max_depth(N)` | `json.dumps(…, indent=…)` |

```prolog
?- print([rosie, 'Mr. Owl', "a string", 1+2]), nl.
[rosie,'Mr. Owl',"a string",1+2]
true.

?- write_canonical(1+2*3), nl, write_canonical(f(X, Y, X)), nl.
+(1,*(2,3))
f(A,_,A)
true.

?- write_term('Mr. Owl', [quoted(true)]), nl, write_term([1,2,3,4,5,6,7,8,9], [max_depth(4)]), nl.
'Mr. Owl'
[1,2,3|…]
true.
```

`write_canonical/1` names the variables too: `X` appears twice, so both copies become `A`; `Y`
appears once, so it is just `_`.

For spacing there is `tab(N)`, which writes `N` spaces:

```prolog
?- write(name), tab(4), write(age), nl, write(rosie), tab(3), write(70), nl.
name    age
rosie   70
true.
```

For real columns use `format/2` from lesson 14. Its directives map to the writers above: `~w` is
`write`, `~q` is `writeq` and `~p` is `print`.

> **Formally.** Let $T$ be the set of terms and $\Sigma^{*}$ the set of texts. Writing gives two
> functions $w, q : T \to \Sigma^{*}$ (`write` and `writeq`), and reading gives a partial function
> $\operatorname{parse} : \Sigma^{*} \rightharpoonup T$. Only $q$ is a round trip: for every term
> $t$ without variables, $\operatorname{parse}(q(t)) = t$. For $w$ this can fail:
> $w(\texttt{'Mr. Owl'}) = \texttt{Mr. Owl}$, which parses as a variable followed by a full stop.

## 2. Reading terms from the keyboard: `read/1` (≈ `input()`)

`read(X)` waits for you to type **one term with a full stop at the end**. While it waits, Prolog
shows the prompt `|:`.

```prolog
?- read(X).
|: letter(coco, rosie, 'Hi Granny').

X = letter(coco, rosie, 'Hi Granny').
```

Four things to know about `read/1`:

- **The full stop belongs to the term**, just as `;` ends a statement in the `mysql` client.
  Pressing Enter without it only starts a new line, and `read/1` keeps waiting.
- **A bound argument only compares.** `read(coco)` reads a term, then unifies it with `coco`. The
  term is used up either way, like a row that was `FETCH`ed and then failed the `WHERE`:

  ```prolog
  ?- read(coco).
  |: bella.

  false.
  ```

- **No more input gives `end_of_file`.** Press Ctrl-D at the `|:` prompt (Ctrl-Z then Enter on
  Windows). The terminal echoes the key as `^D`, and the answer follows on the same line:

  ```prolog
  ?- read(X).
  |: ^DX = end_of_file.
  ```

- **`read/1` reads; it never runs.** What you type is data, not a goal:

  ```prolog
  ?- read(X).
  |: likes(coco, Food).

  X = likes(coco, _).
  ```

  `likes(coco, Food)` was not looked up. You could run it with `call(X)`, but think twice before
  running terms that strangers typed. It is Prolog's version of SQL injection.

The variable names are lost: the answer shows `_`, not `Food`. `read_term/2` can keep them. This
is how the toplevel itself knows to answer `Who = teddy` rather than `_123 = teddy`:

```prolog
?- read_term(T, [variable_names(Vs)]).
|: likes(Who, honey).

T = likes(_A, honey),
Vs = ['Who'=_A].
```

> **Formally.** Let the waiting input be a text $s \in \Sigma^{*}$, and let $\bot$ stand for
> `end_of_file`. Reading splits off the first term:
> $\operatorname{read}(s) = (t, s')$ when $s = u \cdot \texttt{.} \cdot s'$ and
> $\operatorname{parse}(u) = t$, and $\operatorname{read}(\varepsilon) = (\bot, \varepsilon)$. A call
> `read(P)` behaves like `read(V), V = P`: the input becomes $s'$ **whether or not** $t$ unifies
> with $P$.

## 3. One character at a time (≈ `getchar`, `bufio.Reader.ReadRune`)

Coco's typewriter gives **one character per key**. In Prolog a character is a one-letter atom
(`c`), and its *code* is its number in Unicode (`99`). `char_code/2` turns one into the other:

```prolog
?- char_code(a, Code), char_code(Char, 66).
Code = 97,
Char = 'B'.

?- atom_chars(coco, Chars), atom_codes(coco, Codes).
Chars = [c, o, c, o],
Codes = [99, 111, 99, 111].
```

Older Prolog books use codes and the names `put/1`, `get0/1` and `get/1`. Here are today's ISO
names:

| Job | Old book | ISO, characters | ISO, codes |
| --- | --- | --- | --- |
| take the next character | `get0(C)` | `get_char(C)` | `get_code(C)` |
| take the next character that is not blank | `get(C)` | write it yourself (`next_visible_char/2` below) | |
| look at the next character, but leave it there | | `peek_char(C)` | `peek_code(C)` |
| write one character | `put(C)` | `put_char(C)` | `put_code(C)` |
| what you get at the end | `-1` | `end_of_file` | `-1` |

From the keyboard, `get_char/1` waits for Enter, then hands out the line one character at a time:

```prolog
?- get_char(C1), get_char(C2).
|: co

C1 = c,
C2 = o.

?- put_char(c), put_char(o), put_char(c), put_char(o), nl.
coco
true.
```

Every reading and writing predicate also has a version with **one more argument in front: the
stream** to use. Section 4 explains streams. For now, `open_string/2` turns a string into a
pretend keyboard, like Python's `io.StringIO`, so the examples need no typing. Variables that start
with `_` are not printed by the toplevel. That hides the stream itself, which only shows up as
`<stream>(0x…)`.

```prolog
?- open_string("coco", _In), get_char(_In, C1), peek_char(_In, C2), get_char(_In, C3).
C1 = c,
C2 = C3, C3 = o.

?- open_string("hi", _In), get_char(_In, A), get_char(_In, B), get_char(_In, C).
A = h,
B = i,
C = end_of_file.
```

`peek_char` looked at the `o` without taking it, so the next `get_char` got the same `o`.

Now the loops. `count_vowels/2` counts the vowels in one line:

```prolog
count_vowels(In, Count) :-
    get_char(In, Char),
    count_vowels(Char, In, 0, Count).

count_vowels(Char, _In, Count, Count) :-
    end_of_line(Char),
    !.
count_vowels(Char, In, Count0, Count) :-
    (   vowel(Char)
    ->  Count1 is Count0 + 1
    ;   Count1 = Count0
    ),
    get_char(In, Next),
    count_vowels(Next, In, Count1, Count).

end_of_line('\n').
end_of_line(end_of_file).
```

```prolog
?- open_string("Coco and Rosie", _In), count_vowels(_In, N).
N = 6.
```

Look at its shape. It reads **one character ahead**, before the loop starts, and every round checks
that character before it reads the next. A SQL cursor works the same way: `FETCH`, check for "no
more rows", work, `FETCH` again. So does Go's `for scanner.Scan() { … }`. The loop stops at a
newline **or** at `end_of_file`. Forget the second one, and a file without a final newline makes
the loop spin forever, because `get_char` keeps answering `end_of_file`.

`next_visible_char/2` in `lesson.pl` uses the same idea to skip spaces, tabs and newlines. It is the
old `get/1`:

```prolog
?- open_string("   \n  x", _In), next_visible_char(_In, C).
C = x.
```

> **Formally.** A stream holds a word $s = c_1 c_2 \cdots c_n$ of characters. `get_char` maps
> $s \mapsto (c_1,\ c_2 \cdots c_n)$, and $\varepsilon \mapsto (\bot, \varepsilon)$. `peek_char`
> returns $c_1$ and leaves $s$ unchanged. Let $V = \lbrace a, e, i, o, u \rbrace$ (in either case),
> and let $k$ be the length of the first line ($c_{k+1}$ is a newline, or $k = n$). Then
> `count_vowels` computes $N = \lvert \lbrace i \le k : c_i \in V \rbrace \rvert$.

## 4. Streams: where input comes from and where output goes

A **stream** is a channel that characters flow through: from the keyboard, to the screen, from a
file or into one. It is what Python calls a file object, Java an `InputStream`/`Writer`, and Go an
`io.Reader`/`io.Writer`. Three streams are always ready:

| Alias | What it is | Python |
| --- | --- | --- |
| `user_input` | the keyboard | `sys.stdin` |
| `user_output` | the screen | `sys.stdout` |
| `user_error` | the screen, for warnings and errors | `sys.stderr` |

Prolog also keeps **one current input stream and one current output stream**. `read/1`,
`get_char/1`, `write/1` and `nl/0` use them silently. At the start both are the keyboard and the
screen.

### The old way: switch the current stream (`see`/`tell`)

Older books switch the current streams with these Edinburgh predicates:

| | Input | Output |
| --- | --- | --- |
| switch to a file | `see(File)` | `tell(File)` (start the file afresh), `append(File)` (add to its end) |
| close it, back to the keyboard / screen | `seen` | `told` |
| which one is current? | `seeing(S)` | `telling(S)` |

```prolog
?- seeing(Old), see('lessons/18-io/data/letters.txt'), read(First), read(Second), seen, seeing(Now).
Old = Now, Now = user,
First = letter(coco, rosie, 'Dear Granny, I can type my name now!'),
Second = letter(benny, teddy, 'Race you to the old oak tomorrow?').

?- tell('news_today.txt'), write('Acorn Village News'), nl, told.
true.

?- append('news_today.txt'), write('Coco can type her name now.'), nl, told.
true.

?- read_file_to_string('news_today.txt', Text, []).
Text = "Acorn Village News\nCoco can type her name now.\n".
```

(`user` is the old name for the keyboard and the screen.) This works, but the current stream is
**global state**, like `sys.stdin = open(...)` in Python. Old books therefore give some careful
advice: a predicate that switches the stream should note the old one first and put it back at the
end (`seeing(Old), see(F), …, seen, see(Old)`). Otherwise its caller suddenly reads from the wrong
place. And if an error happens between `see` and `seen`, the switch is never undone.

### The ISO way: hold the stream in a variable

`open(File, Mode, Stream)` opens a file and gives you its stream. `close(Stream)` closes it. Then
pass the stream to every reading or writing predicate as its **first argument**: `read(In, T)`,
`get_char(In, C)`, `write(Out, T)`, `nl(Out)`, `format(Out, Template, Args)`.

```prolog
?- open('lessons/18-io/data/letters.txt', read, In), read(In, First), close(In).
In = <stream>(0x74ff092200),
First = letter(coco, rosie, 'Dear Granny, I can type my name now!').
```

(The number inside `<stream>(…)` is different every time.) A missing file is an error, not a
quiet `false`:

```prolog
?- open('nothere.txt', read, In).
ERROR: source_sink `'nothere.txt'' does not exist (No such file or directory)
...
```

**Always close what you open**, even when something goes wrong in between.
`setup_call_cleanup(Setup, Goal, Cleanup)` does exactly that. It is Python's `with`, Java's
try-with-resources and Go's `defer f.Close()`:

```prolog
?- setup_call_cleanup(open('lessons/18-io/data/letters.txt', read, _In),
                      read(_In, First),
                      close(_In)).
First = letter(coco, rosie, 'Dear Granny, I can type my name now!').
```

| Prolog | Python | Java | Go |
| --- | --- | --- | --- |
| `open(F, read, In)` | `open(f)` | `new FileReader(f)` | `os.Open(f)` |
| `open(F, write, Out)` | `open(f, "w")` | `new FileWriter(f)` | `os.Create(f)` |
| `open(F, append, Out)` | `open(f, "a")` | `new FileWriter(f, true)` | `os.OpenFile(f, os.O_APPEND\|…)` |
| `close(S)` | `f.close()` | `r.close()` | `f.Close()` |
| `setup_call_cleanup(open(…), G, close(S))` | `with open(f) as s: …` | `try (var s = …) { … }` | `defer f.Close()` |

The ISO names for the current streams are `current_input/1`, `current_output/1`, `set_input/1`
and `set_output/1`. They are the same global switch as `see`/`tell`, so this course prefers to
**pass the stream**. That is why every rule in `lesson.pl` takes `In` or `Out`. Then
`count_vowels(In, N)` can read the keyboard (`count_vowels(user_input, N)`), a file, or a string in
a test, without changing a line:

```prolog
?- count_vowels(user_input, N).
|: Mr. Owl is wise
N = 4.
```

> **Formally.** The old style keeps hidden state $(I, O)$, the current input and output.
> `see(F)` sets $I := F$; `seen` closes $I$ and sets $I := \texttt{user}$. So the answer of a
> predicate that calls `read/1` depends on $I$, not only on its arguments. With a stream argument,
> `read(In, T)` depends only on `In`. And for `setup_call_cleanup(S, G, C)`: once $S$ has
> succeeded, $C$ runs **exactly once**, whether $G$ succeeds, fails or throws an error.

## 5. A whole sack of letters (≈ a cursor and `LOAD DATA INFILE`)

Here is the sack, [`data/letters.txt`](data/letters.txt). It holds plain Prolog terms, each ending
with a full stop. There are no rules in it, only data:

```prolog
letter(coco,  rosie,     'Dear Granny, I can type my name now!').
letter(benny, teddy,     'Race you to the old oak tomorrow?').
letter(teddy, benny,     'Yes! Bring apples.').
letter(bella, coco,      'Will you come to my tea party?').
letter(bruno, 'Mr. Owl', 'Please keep a pot of honey for me.').
letter(rosie, coco,      'Well done, little one. Love, Granny').
```

`read_terms/2` takes letters out until it meets the `end_of_file` card. It has the same read-ahead
shape as `count_vowels`:

```prolog
read_terms(In, Terms) :-
    read(In, Term),
    read_terms(Term, In, Terms).

read_terms(Term, _In, []) :-
    Term == end_of_file,
    !.
read_terms(Term, In, [Term|Terms]) :-
    read(In, Next),
    read_terms(Next, In, Terms).
```

```prolog
?- setup_call_cleanup(open('lessons/18-io/data/letters.txt', read, _In),
                      read_terms(_In, _Letters),
                      close(_In)),
   length(_Letters, N).
N = 6.
```

The stop test is `Term == end_of_file`, not a head like `read_terms(end_of_file, _, [])`. A file
may hold the term `X.`, and a variable would *unify* with `end_of_file` and stop the loop early.
SWI-Prolog's library has the same loop ready made: `read_file_to_terms(File, Terms, [])`.

To make the letters queryable, put them into the database. That is **`LOAD DATA INFILE`**:

```sql
TRUNCATE letters;
LOAD DATA INFILE 'letters.txt' INTO TABLE letters;   -- MySQL; the server needs the FILE privilege
```

```prolog
load_letters(File) :-
    setup_call_cleanup(open(File, read, In),
                       read_terms(In, Letters),
                       close(In)),
    retractall(letter(_, _, _)),
    forall(member(Letter, Letters),
           assertz(Letter)).
```

```prolog
?- load_letters('lessons/18-io/data/letters.txt').
true.

?- letter(From, coco, Message).
From = bella,
Message = 'Will you come to my tea party?' ;
From = rosie,
Message = 'Well done, little one. Love, Granny'.
```

Two choices in `load_letters/1` are worth a look:

- **Read everything first, change the database after.** If the file has a syntax error, `read/2`
  throws before any letter is touched, so the old letters stay. It is a small transaction.
- **`retractall` first, like `TRUNCATE`.** Loading twice gives 6 letters, not 12.

Why not simply `consult/1` the file? `consult` loads *program code*. It would also run any
`:- …` directive hidden in the file. Reading with `read/2` keeps a stranger's file as **data**.

> **Formally.** Suppose reading `In` gives the terms $t_1, t_2, \dots, t_n$ and then $\bot$. Then
> `read_terms(In, Ts)` gives $Ts = [t_1, \dots, t_n]$. `load_letters(F)` sets the table to
> $L' = [t_1, \dots, t_n]$, whatever the old table $L$ was. So loading is idempotent:
> $\operatorname{load}_F \circ \operatorname{load}_F = \operatorname{load}_F$.

## 6. Lines of text (≈ `readline`, `bufio.Scanner`)

Not every file holds Prolog terms. Rosie's [`data/news.txt`](data/news.txt) is plain lines of text,
without full stops. Reading it with `read/2` would be a syntax error. We read it **line by line**
instead.

A line reader is easy to build from `get_char`. Collect characters up to the newline, then turn
them into a string:

```prolog
read_line(In, Line) :-
    get_char(In, Char),
    (   Char == end_of_file
    ->  Line = end_of_file
    ;   line_chars(Char, In, Chars),
        string_chars(Line, Chars)
    ).

line_chars(Char, _In, []) :-
    end_of_line(Char),
    !.
line_chars(Char, In, [Char|Chars]) :-
    get_char(In, Next),
    line_chars(Next, In, Chars).
```

```prolog
?- open_string("line one\nline two\n", _In), read_line(_In, L1), read_line(_In, L2), read_line(_In, L3).
L1 = "line one",
L2 = "line two",
L3 = end_of_file.
```

SWI-Prolog's library has two ready-made versions. `read_line_to_string/2` gives a string, and
`read_line_to_codes/2` gives a list of codes. Both give `end_of_file` when nothing is left.

```prolog
?- setup_call_cleanup(open('lessons/18-io/data/news.txt', read, _In),
                      ( read_line_to_string(_In, L1),
                        read_line_to_string(_In, L2) ),
                      close(_In)).
L1 = "Acorn Village News",
L2 = "The bridge will be painted on Saturday.".

?- read_line_to_string(user_input, Line).
|: Dear Mr. Owl, thank you!
Line = "Dear Mr. Owl, thank you!".
```

That last query is Python's `input()`: a whole line from the keyboard, with no full stop needed.

Once you have a line, lesson 14's tools take it apart. If the line holds a term written as text,
`term_string/2` or `read_term_from_atom/3` parse it, just as `read/1` would:

```prolog
?- split_string("coco, rosie, Dear Granny", ",", " ", Fields).
Fields = ["coco", "rosie", "Dear Granny"].

?- term_string(T, "letter(coco, rosie, 'Hi')").
T = letter(coco, rosie, 'Hi').

?- read_term_from_atom('likes(Who, honey)', T, []).
T = likes(_, honey).

?- term_to_atom(letter(coco, 'Mr. Owl', hi), A).
A = 'letter(coco,\'Mr. Owl\',hi)'.
```

The last one goes the other way, and you can see it uses `writeq`: the quotes around `'Mr. Owl'`
survive.

> **Formally.** Let $\nu$ be the newline character. A text is a sequence of lines,
> $s = \ell_1 \nu \ell_2 \nu \cdots \ell_m$, where no $\ell_i$ contains $\nu$ (the last $\nu$ is
> optional). `read_line` maps $s \mapsto (\ell_1,\ \ell_2 \nu \cdots \ell_m)$, and
> $\varepsilon \mapsto (\bot, \varepsilon)$.

## 7. Writing files: the newsletter and saving the table (≈ `INTO OUTFILE`, `mysqldump`)

Rosie's newsletter is printed by `print_news/3`. It writes to whatever stream `Out` it is given:

```prolog
print_news(Out, Headline, Items) :-
    format(Out, "~w~n", [Headline]),
    string_length(Headline, Width),
    forall(between(1, Width, _), put_char(Out, '-')),
    nl(Out),
    forall(member(Item, Items),
           format(Out, "* ~w~n", [Item])).
```

First to the screen:

```prolog
?- print_news(user_output, 'Acorn Village News',
              ['Coco can type her name now.', 'The bridge gets new paint on Saturday.']).
Acorn Village News
------------------
* Coco can type her name now.
* The bridge gets new paint on Saturday.
true.
```

Then into a file, with the very same predicate. Mode `write` creates the file, or empties it if it
is already there. Mode `append` adds to the end:

```prolog
?- setup_call_cleanup(open('news_today.txt', write, _Out),
                      print_news(_Out, 'Acorn Village News', ['Coco can type her name now.']),
                      close(_Out)).
true.

?- setup_call_cleanup(open('news_today.txt', append, _Out),
                      format(_Out, "* Teddy found a giant apple.~n", []),
                      close(_Out)).
true.

?- read_file_to_string('news_today.txt', Text, []).
Text = "Acorn Village News\n------------------\n* Coco can type her name now.\n* Teddy found a giant apple.\n".
```

| Mode | File missing | File already there | Python |
| --- | --- | --- | --- |
| `read` | error | read from the start | `"r"` |
| `write` | created | **emptied**, then written | `"w"` |
| `append` | created | written after the old text | `"a"` |

**Saving the table** is `SELECT … INTO OUTFILE`, or `mysqldump`. To load it back later, write each
letter with `writeq` (`~q`) and a full stop. Then `read/2` gets back exactly what was saved:

```prolog
write_terms(Out, Terms) :-
    forall(member(Term, Terms),
           format(Out, "~q.~n", [Term])).

save_letters(File) :-
    findall(letter(From, To, Message), letter(From, To, Message), Letters),
    setup_call_cleanup(open(File, write, Out),
                       write_terms(Out, Letters),
                       close(Out)).
```

```prolog
?- load_letters('lessons/18-io/data/letters.txt'),
   assertz(letter(lily, rosie, 'Coco typed her own name!')),
   save_letters('letters_saved.txt').
true.
```

```console
$ tail -3 letters_saved.txt
letter(bruno,'Mr. Owl','Please keep a pot of honey for me.').
letter(rosie,coco,'Well done, little one. Love, Granny').
letter(lily,rosie,'Coco typed her own name!').
```

```prolog
?- load_letters('letters_saved.txt'), letter(lily, To, Message).
To = rosie,
Message = 'Coco typed her own name!'.
```

The SQL twins:

```sql
SELECT * FROM letters INTO OUTFILE '/tmp/letters.txt';   -- MySQL, needs the FILE privilege
-- or, in the shell:  mysqldump village letters > letters.sql   (a file of INSERT statements)
```

SQLite's shell has `.mode insert`, which prints each row as an `INSERT` statement. It is
[`queries.sql`](queries.sql)'s version of `write_terms/2`. Lesson 13 saved facts with
`portray_clause/2`, which does the same job with nicer spacing, and names variables `A`, `B`, ….

These examples leave `news_today.txt` and `letters_saved.txt` in the folder where you started
Prolog. Delete them when you are done.

> **Formally.** Let $\operatorname{content}(F)$ be the text of file $F$. Writing $u$ in mode
> `write` gives $\operatorname{content}'(F) = u$; in mode `append` it gives
> $\operatorname{content}'(F) = \operatorname{content}(F) \cdot u$. `save_letters` writes
> $q(t) \cdot \texttt{.} \cdot \nu$ for each letter $t$, so section 1's round trip gives
> $\operatorname{load} \circ \operatorname{save} = \operatorname{id}$ on a table of letters without
> variables.

## 8. Testing input and output without a keyboard

A test cannot type, and it cannot look at the screen. Because every rule here takes its stream as
an argument, a test can give it a **string instead of a keyboard** and catch its output **in a
string instead of on the screen**:

| Need | Prolog | Python | Java | Go |
| --- | --- | --- | --- | --- |
| text to read from | `open_string(Text, In)` | `io.StringIO(text)` | `new StringReader(text)` | `strings.NewReader(text)` |
| catch what is written | `with_output_to(string(S), Goal)` | `redirect_stdout(io.StringIO())` | `new StringWriter()` | `bytes.Buffer` |
| a real file, thrown away later | `tmp_file_stream(text, File, S)` | `tempfile.NamedTemporaryFile` | `Files.createTempFile` | `os.CreateTemp` |

```prolog
?- with_output_to(string(S),
                  ( current_output(_Out),
                    print_news(_Out, 'News', [apples, honey]) )).
S = "News\n----\n* apples\n* honey\n".
```

A test from [`tests.pl`](tests.pl) is just as short:

```prolog
test(count_vowels_in_a_line, N == 6) :-
    open_string("Coco and Rosie\nzzz", In),
    count_vowels(In, N).
```

This is the course's usual rule about edges. Keep the work in predicates that take `In` and `Out`,
and let only a thin layer touch the real keyboard and screen (`count_vowels(user_input, N)`). A
predicate that calls `read/1` deep inside is awkward to test: the test must first switch the global
current input with `see/1` or `set_input/1`, and remember to switch it back.

> **Formally.** A predicate with stream arguments behaves like a function
> $f : \Sigma^{*} \to \Sigma^{*}$ from the text it reads to the text it writes. A test picks one
> input $s$ and checks $f(s)$: `open_string/2` supplies $s$, and `with_output_to/2` captures
> $f(s)$. Hidden current streams would make $f$ depend on state outside its arguments, and then
> no such test could pin it down.

---

## Common mistakes

- **No full stop for `read/1`.** It keeps waiting. Type `.` and press Enter.
- **Typing `Mr. Owl.` without quotes.** `read/1` stops at the first full stop and returns the
  variable `Mr`. The rest, `Owl.`, is then run as your next query, and you get
  `Arguments are not sufficiently instantiated`. Type `'Mr. Owl'.`
- **Saving with `write` and loading with `read`.** The quotes are lost on the way out. Save with
  `writeq` / `~q`, and end each term with `.` and a newline.
- **A loop that never checks for `end_of_file`.** At the end, `get_char` and `read` keep answering
  `end_of_file`, so a loop that only waits for a newline or a marker never stops.
- **Testing for the end with `=` or a clause head.** A term that is just a variable unifies with
  `end_of_file`. Use `==`.
- **Forgetting `close/1`.** Output may still sit in a buffer and never reach the file. Use
  `setup_call_cleanup/3`.
- **Mode `write` when you meant `append`.** `write` empties the file first.
- **Paths are relative to where you started Prolog**, not to the lesson folder.
  `working_directory(D, D)` shows the current folder.
- **`see`/`tell` inside a rule without putting the old stream back.** The caller then reads from,
  or writes to, the wrong place. Prefer stream arguments.
- **`get_code` and `get_char` disagree at the end:** `get_code` gives `-1`, `get_char` gives
  `end_of_file`.

## Summary

| Idea | SQL | Prolog | Java/JS/Go/Python | Math |
| --- | --- | --- | --- | --- |
| write for people | `SELECT name` | `write/1`, `~w` | `print(x)`, `str(x)` | $w(t)$ |
| write to read back | `SELECT quote(name)` (SQLite) | `writeq/1`, `print/1`, `~q` | `repr(x)` | $\operatorname{parse}(q(t)) = t$ |
| read one term | the client reads one statement up to `;` | `read/1`, `read(In, T)` | `input()` + a parser | $\operatorname{read}(s) = (t, s')$ |
| one character | | `get_char/2`, `peek_char/2`, `put_char/2` | `getchar()`, `ReadRune` | $c_1 s \mapsto (c_1, s)$ |
| end of the input | "no more rows" | `end_of_file` (`-1` for codes) | `EOF`, `StopIteration` | $\bot$ |
| open, then always close | | `setup_call_cleanup(open(…), G, close(S))` | `with open(…)`, `defer f.Close()` | $C$ runs once |
| a whole file of facts | `LOAD DATA INFILE` | `read_terms/2` + `assertz/1`, `read_file_to_terms/3` | `for row in reader:` | $[t_1, \dots, t_n]$ |
| one line of text | | `read_line_to_string/2` | `readline()`, `bufio.Scanner` | $\ell_1$ |
| save the table | `SELECT … INTO OUTFILE`, `mysqldump` | `save_letters/1`, `portray_clause/2` | `json.dump` | $\operatorname{load} \circ \operatorname{save} = \operatorname{id}$ |
| add to a file | | `open(F, append, S)` | `open(f, "a")` | $\operatorname{content} \cdot u$ |
| test input and output | | `open_string/2`, `with_output_to/2` | `io.StringIO` | $f(s)$ |

---

## Exercises

<a id="exercise-illustration"></a>

### Mr. Owl sorts the letters for red_house

Benny comes to the counter: *"Any letters for red_house?"* Mr. Owl takes the letters out of the sack
one at a time and asks `animal/4` where each addressee lives. Only the `red_house` letters go into
the `red_house` pigeonhole, which is `Out`. Which letters will Benny take home? That is
exercise 18.6.

![Mr. Owl sorts the letters for red_house](images/sorting-letters.svg)

The labels follow the steps. **1. read a letter** from **letters.txt (In)**. **2. who lives
where?** is Mr. Owl's `animal/4` question. **3. write it to Out** fills the highlighted `red_house`
hole, tagged **Out**. Benny's paper shows what `Out` holds. Letters for other animals land on the
**skipped** pile, including the one for Mr. Owl, who has no house in `animal/4`.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/18-io/exercises.pl
```

`exercises.pl` also loads [`lesson.pl`](lesson.pl), so `read_terms/2`, `write_terms/2`,
`read_line/2`, `count_vowels/2` and `load_letters/1` are ready to use. The tests feed your
predicates strings and temporary files, so you never have to type. Stuck? Compare with
[`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 18.1 | ★ | `postcard/3`: write `To: 'Mr. Owl'` (read-back quotes) and then the message (no quotes) to a stream. |
| 18.2 | ★ | `count_char/3`: how many times did Coco press one key in one line? |
| 18.3 | ★★ | `read_until_end/2`: read terms until the marker `end` or the end of the stream. |
| 18.4 | ★★ | `load_parcels/1`: `TRUNCATE` + `LOAD DATA` for [`data/parcels.txt`](data/parcels.txt); then who sent coco a parcel? |
| 18.5 | ★★ | `log_delivery/2`: add a line `From -> To` to Mr. Owl's log file, in append mode, always closing it. |
| 18.6 | ★★★ | `copy_letters_for_house/3`: copy only one house's letters from `In` to `Out`, so `read/1` can read them back. |

**Next:** [Lesson 19 — Loops: repeat, fail and menus (≈ REPEAT … UNTIL)](../19-loops/README.md)
