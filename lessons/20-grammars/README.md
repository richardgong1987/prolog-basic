# Lesson 20 — Grammar rules: reading sentences (DCG)

> **Part V · Talking to the world** — lesson 20 of 22
> **SQL you already know:** `LIKE` and `REGEXP` (they only say yes or no), the parser inside every
> database that turns the text `SELECT …` into a query plan, the syntax diagrams in the SQL manual
> **From Java / JS / Go / Python:** regular expressions, a hand-written recursive-descent parser,
> parser libraries (`pyparsing`, `lark`, ANTLR), an AST (abstract syntax tree)
> **You will learn:** how to write grammar rules with `-->`; how `phrase/2` checks, completes and
> makes up sentences; what Prolog turns a grammar rule into; how arguments make words agree and build
> a tree; how `{ }` looks words up in the village; how to cut text into words; and how to build a small
> machine that answers questions.

This lesson uses lists (lesson 09), recursion and its left-recursion trap (lesson 08), atoms and
strings (lesson 14) and streams (lesson 18).

---

## The story

Mr. Owl runs the little village school, and today's lesson is *sentences*. On the
chalkboard he writes his rule book: *“A sentence is a naming part, then a doing word, then another
naming part.”* Coco pins her sentence on the string, one card per word: *the little rabbit likes the
red apple*. Does it follow the rules?

Teddy giggles and asks about *“the apple likes the bear”*. “It follows the rules,” says Mr. Owl.
“It is silly, but it is a sentence.” By the end of the day Coco wants more. She wants a machine
that *understands* sentences: you ask *“does coco like apples?”* and it answers from the village.

<a id="story-illustration"></a>

### Coco checks her sentence against Mr. Owl's rule book

![Coco checks her sentence against Mr. Owl's rule book](images/owls-rule-book.svg)

The yellow captions point at the chalkboard (the grammar), the word cards and the spare cards on the
desk. The cards are coloured by kind of word (see the *word kinds* key). Each bracket names the rule
that covers its cards, and the dashed slot waits for Coco's last card, a noun. The name tags `coco`
and `teddy` are atoms from the knowledge base; Mr. Owl's grey italic tag means he is not in it.
Load the lesson's rules:

```console
$ swipl lessons/20-grammars/lesson.pl
```

---

## 1. A sentence is a list of words

In Prolog, Coco's sentence is a **list of atoms**, one atom per word:
`[the, little, rabbit, likes, the, red, apple]`. How do we check its shape? A first idea is a list pattern, as in lesson 09. Each `_` stands for
exactly **one** word:

```prolog
?- Words = [the, rabbit, likes, the, apple], Words = [the, _, likes, the, _].
Words = [the, rabbit, likes, the, apple].

?- Words = [the, little, rabbit, likes, the, red, apple], Words = [the, _, likes, the, _].
false.
```

Too strict: *little* and *red* do not fit. SQL's `LIKE` has the opposite problem. Its `%` swallows
any letters at all, nonsense included:

```sql
SELECT 'the little rabbit likes the red apple' LIKE 'the % likes the %';   -- 1
SELECT 'the rabbit red likes the the'          LIKE 'the % likes the %';   -- 1
```

Neither knows what a *word kind* is, and neither does a regular expression. Mr. Owl's rule book
does: “a naming part” is *the* or *a*, then any number of describing words, then a thing. A rule
book like that is a **grammar**, and Prolog has a notation for writing one.

> **Formally.** Let $\Sigma$ be the set of words (the *vocabulary*). A word list is
> $w = w_1 w_2 \cdots w_k \in \Sigma^{*}$. A grammar describes a *language* $L \subseteq \Sigma^{*}$,
> and checking a sentence means deciding whether $w \in L$.

## 2. Grammar rules and `phrase/2`

Here is Mr. Owl's rule book, from Part 1 of [`lesson.pl`](lesson.pl):

```prolog
sentence --> noun_phrase, verb, noun_phrase.
noun_phrase --> determiner, adjectives, noun.

adjectives --> [].
adjectives --> adjective, adjectives.

determiner --> [the].
determiner --> [a].

adjective --> [little].      adjective --> [big].      adjective --> [red].     adjective --> [sweet].
noun --> [rabbit].   noun --> [bear].   noun --> [owl].   noun --> [apple].   noun --> [carrot].
verb --> [likes].    verb --> [sees].   verb --> [eats].  verb --> [will_like].
```

Read it aloud:

- `-->` means **“is made of”**, and a comma means **“then”**.
- A word in square brackets, `[the]`, must appear **exactly**. It is called a *terminal*.
- A plain name, `noun_phrase`, means “a piece that another rule describes”: a *non-terminal*.
- Two rules with the same head mean **“or”**. `[]` means **“nothing at all”**.
- `will_like` is one word. The underscore glues *will* and *like* into a single atom.

Rules written with `-->` are called a **definite clause grammar** (DCG), because each one becomes
an ordinary Prolog clause (section 4). To check a word list, ask `phrase/2`:

```prolog
?- phrase(sentence, [the, little, rabbit, likes, the, red, apple]).
true ;
false.

?- phrase(sentence, [little, the, rabbit, likes, apple]).
false.

?- phrase(sentence, [the, bear, will_like, a, sweet, carrot]).
true ;
false.
```

You have seen this notation before. The SQL manual describes `SELECT` with the same kind of rules
(EBNF, or the railroad-track diagrams). Parser libraries in other languages use it too:

| Idea | Prolog DCG | EBNF in a SQL manual | Python `lark` | regex |
| --- | --- | --- | --- | --- |
| is made of | `sentence --> …` | `sentence ::= …` | `sentence: …` | — |
| then | `a, b` | `a b` | `a b` | `ab` |
| or | a second rule | `a \| b` | `a \| b` | `a\|b` |
| an exact word | `[the]` | `'the'` | `"the"` | `the` |
| nothing | `[]` | `ε` or `[ … ]` | `[ … ]` | `?` |

> **Formally.** A grammar is $G = (N, \Sigma, P, s)$: non-terminals $N$, words $\Sigma$, rules
> $P$ of the form $A \to \alpha$ with $A \in N$ and $\alpha \in (N \cup \Sigma)^{*}$, and a start
> symbol $s$. Write $s \Rightarrow^{*} w$ when the rules can rewrite $s$ into $w$. Then
> $$\mathit{phrase}(s, w) \text{ succeeds} \iff s \Rightarrow^{*} w \iff w \in L(G).$$

## 3. Asking backwards: fill in blanks, make up sentences

A grammar is a Prolog relation, so it runs in every direction (lesson 05). Leave a **blank** and
Prolog fills it:

```prolog
?- phrase(sentence, [the, little, rabbit, likes, the, X]).
X = rabbit ;
X = bear ;
X = owl ;
X = apple ;
X = carrot ;
false.
```

Leave **all** the words blank and the grammar *makes up* sentences. Fix the length first, so
Prolog knows when to stop:

```prolog
?- length(Words, 5), phrase(sentence, Words).
Words = [the, rabbit, likes, the, rabbit] ;
Words = [the, rabbit, likes, the, bear] ;
Words = [the, rabbit, likes, the, owl] .

?- aggregate_all(count, (length(Words, 5), phrase(sentence, Words)), N).
N = 400.
```

Many of these are silly: *the rabbit likes the rabbit*, *the apple likes the bear*. That is
Teddy's question, and Mr. Owl's answer. A grammar like this checks the **form** of a sentence, never
its **meaning**. Each rule looks only at its own words, not at what is around them. Grammars of this
kind are called **context-free**. Meaning comes later, from the knowledge base (section 9).

> **Formally.** A five-word sentence has no adjectives: determiner, noun, verb, determiner, noun.
> With $D$, $N$, $V$ the sets of determiners, nouns and verbs that are one word long,
> $$\lvert L \cap \Sigma^{5} \rvert = \lvert D \rvert \cdot \lvert N \rvert \cdot \lvert V \rvert \cdot \lvert D \rvert \cdot \lvert N \rvert = 2 \cdot 5 \cdot 4 \cdot 2 \cdot 5 = 400.$$

## 4. How it works: the words before and the words after

There is no magic inside `-->`. When Prolog loads a grammar rule, it turns it into an **ordinary
clause** with two extra arguments. `listing/1` shows what it made:

```prolog
?- listing(sentence//0).
sentence(A, B) :-
    noun_phrase(A, C),
    verb(C, D),
    noun_phrase(D, B).

true.

?- listing(determiner//0).
determiner([the|A], A) :-
    A=A.
determiner([a|A], A) :-
    A=A.

true.
```

(`sentence//0` means “the grammar rule `sentence` with no arguments of its own”. The `A=A` is a
harmless leftover of the translation.)

The two arguments are **the words before** the rule reads, and **the words left after** it:

- `determiner([the|A], A)`: if the words start with `the`, take it off; `A` is what is left.
- `sentence(A, B)`: `noun_phrase` reads from `A` and leaves `C`, `verb` reads from `C` and leaves
  `D`, the second `noun_phrase` reads from `D` and leaves `B`.

The words are handed along from rule to rule, like a baton in a relay race. You can call the
translated rule yourself:

```prolog
?- noun_phrase([the, sweet, carrot, is, orange], Rest).
Rest = [is, orange] ;
false.
```

`phrase(Rule, Words)` is just `Rule(Words, [])`: “read everything, leave nothing”. Its sister
`phrase/3` returns what is left, like a parser that reads the start of a file and hands you the rest:

```prolog
?- phrase(noun_phrase, [the, red, apple, is, sweet], Rest).
Rest = [is, sweet] ;
false.
```

The pair *words before, words after* is called a **difference list**. It plays the part of the
position `i` in a hand-written Python or Java parser, `def noun_phrase(words, i): … return j`, or of
a cursor moving through rows in SQL. So `-->` is **syntactic sugar**: a shorter way to write clauses
you could have written by hand.

> **Formally.** The translation $\tau$ adds two list arguments. A rule body $B_1, \dots, B_n$
> becomes a chain:
> $$\tau(A \to B_1, \dots, B_n) \;=\; A(S_0, S_n) \leftarrow B_1(S_0, S_1) \wedge \dots \wedge B_n(S_{n-1}, S_n)$$
> A terminal $[w]$ becomes $S_{i-1} = [w \mid S_i]$. The pair $(S_0, S_n)$ stands for the words
> $S_0$ with the tail $S_n$ removed, and $\mathit{phrase}(A, L) \equiv A(L, [\,])$.

## 5. Arguments: words that agree, and a tree for every sentence

Grammar rules can carry arguments of their own, just like other rules. Part 2 of
[`lesson.pl`](lesson.pl) uses two kinds.

**Agreement.** One bear *likes*, many bears *like*. Give `noun_phrase` and `verb` a `Number`
argument, and use the **same variable** for both:

```prolog
sentence(s(Subject, VerbPhrase)) -->
    noun_phrase(Number, Subject),
    verb_phrase(Number, VerbPhrase).

verb(singular, like)      --> [likes].
verb(plural,   like)      --> [like].
verb(_,        will_like) --> [will_like].      % the same for one or many

noun(singular, bear) --> [bear].
noun(plural,   bear) --> [bears].

determiner(_,        the)  --> [the].           % one or many
determiner(singular, a)    --> [a].             % only one
determiner(_,        none) --> [].              % "bears like honey"
```

```prolog
?- phrase(sentence(Tree), [the, bears, like, honey]).
Tree = s(np(the, [], bear), vp(like, np(none, [], honey))) ;
false.

?- phrase(sentence(Tree), [the, bears, likes, honey]).
false.
```

**A tree.** The other argument, `Tree`, records **how** the sentence was built. That is the
*parse tree*, or AST:

```
s
├── np(the, [], bear)            the subject: determiner, adjectives, noun
└── vp(like, np(none, [], honey))  the verb phrase: verb, then the object
```

The tree holds **dictionary words**: *likes* and *like* both become `like`, and *bears* becomes
`bear`. Those are the atoms the knowledge base uses, which matters in section 9. SQL shows you the
same kind of tree when you ask it how it understood a query: `EXPLAIN QUERY PLAN` prints the plan as
a tree. In Java or Python the tree would be objects such as `Sentence(subject, verbPhrase)`.

> **Formally.** Agreement adds an attribute $n \in \lbrace \mathit{sg}, \mathit{pl} \rbrace$ to the
> non-terminals, and one shared variable forces the two values to be equal:
> $$\mathit{sentence} \to \mathit{np}_{n}\; \mathit{vp}_{n} \qquad \mathit{vp}_{n} \to \mathit{verb}_{n}\; \mathit{np}_{m} \qquad n, m \in \lbrace \mathit{sg}, \mathit{pl} \rbrace$$
> A variable such as the `_` in `verb(_, will_like)` means “any $n$”.

## 6. `{ }`: plain Prolog inside a grammar rule

Typing every food and every name as a grammar rule is boring, and the lists would drift away from
the village. Inside a grammar rule, curly braces `{ … }` hold **ordinary Prolog goals**. They read no
words. They only test or compute:

```prolog
adjective(Word)   --> [Word], { member(Word, [little, big, sweet, happy]) }.
adjective(Colour) --> [Colour], { colour(Colour) }.           % a food colour from food/2

noun(singular, Food) --> [Food], { food(Food, _) }.
noun(plural,   Food) --> [Word], { plural(Food, Word), food(Food, _) }.

animal_name(Name) --> [Name], { animal(Name, _, _, _) }.
```

Read `[Word], { food(Word, _) }` as “take one word, **then check** that it is a food”. It is SQL's
`WHERE word IN (SELECT name FROM foods)`. Now the grammar knows exactly the words the village knows:

```prolog
?- findall(A, phrase(adjective(A), [A]), Adjectives).
Adjectives = [little, big, sweet, happy, orange, red, yellow, green].

?- phrase(sentence(Tree), [coco, likes, the, purple, apple]).
false.

?- phrase(sentence(Tree), [daisy, likes, honey]).
false.
```

No food in the village is purple, and Daisy is not in `animal/4` yet. Ask which names fit
*“… likes honey”*, and every villager fits. Remember: the grammar checks form, not truth.

```prolog
?- findall(Who, phrase(sentence(s(name(Who), _)), [Who, likes, honey]), Names).
Names = [rosie, tom, lily, benny, bella, coco, bruno, teddy].
```

**Be careful with side effects in `{ }`.** The braces can run any goal, `assertz/1` included, and
it is tempting to note down every word a rule meets. But when a parse fails and Prolog backtracks,
variable bindings are undone; **database changes are not** (lesson 13):

```prolog
?- phrase(([Word], {assertz(heard(Word))}, [likes]), [rosie, sees]).
false.

?- heard(Who).
Who = rosie.
```

The parse failed, yet the note about `rosie` stays. The cure is the one sections 5 and 9 use:
**return** what you found in an argument (a tree), and decide what to keep once the parse has
succeeded.

> **Formally.** A braced goal reads no words: $\tau(\lbrace G \rbrace) = G \wedge S_{i-1} = S_i$.
> So a rule like `noun(singular, F) --> [F], {food(F, _)}` describes the set
> $L(\mathit{noun}_{\mathit{sg}}) \supseteq \lbrace f \mid \exists c.\ \mathit{food}(f, c) \rbrace$, taken straight from the database.

## 7. Recursion: any number of words

How does `adjectives` accept *any* number of adjectives? It calls itself, like `ancestor/2` in
lesson 08:

```prolog
adjectives --> [].                          % no more adjectives
adjectives --> adjective, adjectives.       % one adjective, then more
```

The recursive call comes **after** `adjective` has eaten a word, so every call has fewer words to
read and the search must end. The same trick gives a list of names. *“rosie and lily and coco”* is a
name, then `and`, then another naming part:

```prolog
?- phrase(sentence(T), [rosie, and, lily, and, coco, like, carrots]).
T = s(and(name(rosie), and(name(lily), name(coco))), vp(like, np(none, [], carrot))) ;
false.
```

Two names make many, so the rule says `plural`, and the verb must be *like*.

**Left recursion loops**, exactly as in lesson 08. `adjectives_left` in
[`lesson.pl`](lesson.pl) calls itself *before* eating a word:

```prolog
adjectives_left --> [].
adjectives_left --> adjectives_left, adjective.

?- phrase(adjectives_left, [big, red]).
true ;
ERROR: Stack limit (1.0Gb) exceeded
ERROR:   Stack sizes: local: 0.9Gb, global: 84.2Mb, trail: 0Kb
ERROR:   Stack depth: 11,030,750, last-call: 0%, Choice points: 5
ERROR:   Probable infinite recursion (cycle):
ERROR:     [11,030,749] user:adjectives_left([length:2], _22066808)
ERROR:     [11,030,748] user:adjectives_left([length:2], _22066834)
```

Look at the cycle: the list still has length 2 on every call. Nothing was eaten, so nothing
shrinks. Rule of thumb: **in a grammar, eat a word before you call yourself.** The right-recursive
`adjectives` is the grammar's `*` from a regex, or Python's `while words[i] in ADJECTIVES: i += 1`.

> **Formally.** `adjectives` describes $A^{*}$ through $A^{*} = \varepsilon \mid A \cdot A^{*}$. With
> right recursion the measure $\lvert S_0 \rvert$ (the number of unread words) drops by at least one
> before every recursive call, so the search is finite. With left recursion the call
> $\mathit{adj}(S_0, S)$ calls $\mathit{adj}(S_0, S')$ with the same $S_0$, and the measure never drops.

## 8. From text to words

People do not type lists. Coco writes *“The little rabbit likes the red apple.”*, with a capital
letter, spaces and a full stop. Before a grammar can read it, the text must be cut into words. This
step is called **tokenizing** (lexing), and `words/2` in [`lesson.pl`](lesson.pl) does it:

```prolog
?- words("The little rabbit likes the red apple.", Words).
Words = [the, little, rabbit, likes, the, red, apple, '.'].

?- words("Teddy's honey: sweet, golden!", Words).
Words = ['teddy\'s', honey, sweet, golden, !].
```

Its rules are the ones Mr. Owl uses when he reads aloud:

- Everything becomes lower case, so *The* and *the* are the same word.
- Spaces, commas, colons and semicolons **separate** words, then disappear.
- `.`, `!` and `?` **end** a sentence and stay, as words of their own.
- Everything else belongs to a word, apostrophes too: `'teddy\'s'` is one word.

And the nice part: the cutting is done by **another grammar**, one that reads characters instead of
words. `words/2` lower-cases the text, turns it into a list of characters with `string_chars/2`, and
hands that list to `tokens//1`:

```prolog
tokens([])           --> [].
tokens(Words)        --> [Char], { separator(Char) }, tokens(Words).
tokens([Mark|Words]) --> [Mark], { end_mark(Mark) }, tokens(Words).
tokens([Word|Words]) --> word_chars(Chars), { atom_chars(Word, Chars) }, tokens(Words).

word_chars([Char|Chars]) --> [Char], { word_char(Char) }, word_chars(Chars).
word_chars([Char])       --> [Char], { word_char(Char) }.
```

A word could end after any of its letters (`ro` + `sie`), so the grammar alone has many readings.
`once/1` keeps the first, which is the one with the longest words.

Now Coco can check a whole page of homework. [`data/cocos-homework.txt`](data/cocos-homework.txt)
has one sentence per line. `check_homework(In, Out)` reads lines from the stream `In` with
`read_line_to_string/2` until `end_of_file`, and writes its verdict to the stream `Out`. Streams are
arguments, as in lesson 18, so a test can hand it a string instead of a file.

```prolog
?- check_homework_file('lessons/20-grammars/data/cocos-homework.txt').
ok    The little rabbit likes the red apple.
      s(np(the,[little],rabbit),vp(like,np(the,[red],apple)))
ok    The apple likes the bear!
      s(np(the,[],apple),vp(like,np(the,[],bear)))
ok    Rosie and Lily like carrots.
      s(and(name(rosie),name(lily)),vp(like,np(none,[],carrot)))
oops  The bears likes honey.
ok    Teddy eats the sweet, red strawberries
      s(name(teddy),vp(eat,np(the,[sweet,red],strawberry)))
oops  Likes the bear honey?
true.
```

SWI-Prolog also ships ready-made pieces for grammars over character codes, in
`library(dcg/basics)`: `blanks//0`, `integer//1`, `string_without//2` and more.

```prolog
?- use_module(library(dcg/basics)), phrase((blanks, integer(Age), blanks), `  70 `).
Age = 70.
```

> **Formally.** With $C$ the characters, $\mathit{Sep} = \lbrace \text{space}, \texttt{,}, \texttt{:}, \texttt{;} \rbrace$
> and $E = \lbrace \texttt{.}, \texttt{!}, \texttt{?} \rbrace$, tokenizing is a function
> $\mathit{words} : C^{*} \to \Sigma^{*}$. It splits the lower-cased text at $\mathit{Sep}$, keeps each
> mark in $E$ as a word, and turns each maximal run of other characters into one word.

## 9. The question machine

Now Coco builds her machine. It reads a question, turns it into a **query term**, and runs the query
against the village. Three kinds of question are enough to start:

```prolog
question(yes_no(likes(Name, Food))) -->
    [does], animal_name(Name), [like], food_word(Food), optional_question_mark.
question(all(Name, likes(Name, Food))) -->
    [who, likes], food_word(Food), optional_question_mark.
question(one(Age, animal(Name, _, Age, _))) -->
    [how, old, is], animal_name(Name), optional_question_mark.

reply(yes_no(Goal), Reply) :- ( call(Goal) -> Reply = yes ; Reply = no ).
reply(all(X, Goal), Xs)    :- findall(X, Goal, Xs).
reply(one(X, Goal), X)     :- once(Goal).

answer(Text, Reply) :-
    words(Text, Words),
    once(phrase(question(Query), Words)),
    reply(Query, Reply).
```

The grammar's tree **is** the query. `food_word//1` uses `noun//2` from section 6, so *apples*
becomes the village atom `apple`, and *does coco like apples?* becomes
`yes_no(likes(coco, apple))`:

```prolog
?- answer("Does Coco like apples?", Reply).
Reply = yes.

?- answer("Who likes honey?", Reply).
Reply = [bruno, teddy].

?- answer("How old is Rosie?", Reply).
Reply = 70.

?- answer("What is the time?", Reply).
false.
```

This is what a database does with every query you type. It **parses** the text into a tree, turns
the tree into a plan, and **runs** the plan:

| Coco asks | Query term | SQL twin | Reply |
| --- | --- | --- | --- |
| does coco like apples? | `yes_no(likes(coco, apple))` | `SELECT EXISTS (SELECT 1 FROM likes WHERE animal = 'coco' AND food = 'apple');` | `yes` (SQL: `1`) |
| who likes honey? | `all(N, likes(N, honey))` | `SELECT animal FROM likes WHERE food = 'honey';` | `[bruno, teddy]` |
| how old is rosie? | `one(A, animal(rosie, _, A, _))` | `SELECT age FROM animals WHERE name = 'rosie';` | `70` |

`ask/1` is the machine's loudspeaker. It prints the reply, or admits that it is puzzled:

```prolog
?- ask("Where does Teddy live?").
Hmm, I do not understand that question.
true.
```

Teaching it *where* is exercise 20.6.

> **Formally.** The machine is a composition of three functions. The middle one is partial, because
> it fails on questions it does not know:
> $$\mathit{answer} = \mathit{reply} \circ \mathit{parse} \circ \mathit{words} \qquad \mathit{words} : C^{*} \to \Sigma^{*}, \quad \mathit{parse} : \Sigma^{*} \rightharpoonup Q, \quad \mathit{reply} : Q \to R$$
> Here $Q$ is the set of query terms and $R$ the set of replies.

---

## Common mistakes

- **Forgetting the brackets around a word.** `determiner --> the.` calls a rule named `the`:
  `Unknown procedure: the/2`. Words go in a list: `determiner --> [the].`
- **Calling a grammar rule like a predicate.** `sentence([the, bear, eats, a, carrot])` gives
  `Unknown procedure: sentence/1`; there are only `sentence//0` and `sentence//1`. Use `phrase/2`.
- **Passing text instead of words.** `phrase(sentence, "the rabbit likes the apple")` raises
  ``Type error: `list' expected``. Cut the text into words first, with `words/2`.
- **Left recursion.** `a --> a, b.` loops forever. Eat a word before the recursive call.
- **Generating without a length.** `phrase(sentence, Words)` never ends: it keeps adding *little*
  to the last noun phrase. Fix the length first with `length(Words, N)`.
- **Side effects in `{ }`.** `assertz/1` is not undone when a parse fails. Return trees instead.
- **Expecting the grammar to know the truth.** *The apple likes the bear* is a sentence. Truth comes
  from the knowledge base, after parsing.
- **A full stop inside a word.** `words("Mr. Owl", W)` gives `[mr, '.', owl]`. A tokenizer has no
  idea what an abbreviation is unless you teach it.

## Summary

| Idea | SQL | Prolog | Java/JS/Go/Python | Math |
| --- | --- | --- | --- | --- |
| a sentence | a query's text | a word list `[the, bear, …]` | `list[str]` of tokens | $w \in \Sigma^{*}$ |
| a grammar rule | an EBNF rule in the manual | `noun_phrase --> determiner, adjectives, noun.` | a parser function, a `lark` rule | $A \to \alpha$ |
| check a sentence | the parser says “syntax error” or not | `phrase(sentence, Words)` | `parser.parse(text)` | $w \in L(G)$ |
| what `-->` becomes | — | two extra arguments: words before, words after | a position `i` in and out | $A(S_0, S_n)$ |
| words that agree | — | a shared argument `Number` | a check in the parser | $\mathit{np}_{n}\,\mathit{vp}_{n}$ |
| a parse tree | `EXPLAIN QUERY PLAN` | an argument `s(np(…), vp(…))` | an AST object | a derivation tree |
| Prolog inside a rule | `WHERE word IN (SELECT …)` | `[W], { food(W, _) }` | a semantic action | $\tau(\lbrace G \rbrace) = G$ |
| any number of words | `%` in `LIKE` | right recursion | `while` loop, `*` in a regex | $A^{*} = \varepsilon \mid A A^{*}$ |
| text to words | — | `words/2`, a grammar over characters | a lexer, `str.split` | $C^{*} \to \Sigma^{*}$ |
| a question machine | parse, plan, run | `answer/2` | parser + interpreter | $\mathit{reply} \circ \mathit{parse} \circ \mathit{words}$ |

---

## Exercises

<a id="exercise-illustration"></a>

### Coco's question machine learns a new question

Teddy wants the machine to know where everybody lives. Coco says *“where does teddy live?”* into the
horn. Which query term must the machine build, so that the card `green_house` slides out?

![Coco's question machine turns "where does teddy live?" into words, a query and the answer green_house](images/question-machine.svg)

The numbered captions follow the question through the machine: 1. the text goes in, 2. it becomes
words, 3. the words become a query term, 4. the query finds a fact in `village.pl`, 5. the reply
comes out. The tags `coco`, `teddy` and `green_house` are atoms of the knowledge base.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/20-grammars/exercises.pl
```

`exercises.pl` also loads [`lesson.pl`](lesson.pl), so `sentence//0`, `noun//2`, `adjective_list//1`,
`animal_name//1`, `words/2`, `statement//1`, `question//1` and `reply/2` are ready to use.
Stuck? Compare with [`solutions.pl`](solutions.pl).

| # | Level | Task |
| --- | --- | --- |
| 20.1 | ★ | `adverb_sentence//0`: a sentence, then at most one *how* word (`well`, `slowly`, `quickly`, `happily`). |
| 20.2 | ★ | `sentences_only/2`: keep the word lists that are sentences. |
| 20.3 | ★★ | `amount//2`: *“three red apples”* → `3`, `apple`; *one* needs a singular food, *two* … *five* a plural. |
| 20.4 | ★★ | `np_tree//1`: *the big red apple* → `np(det(the), [adj(big), adj(red)], n(apple))`, and back again. |
| 20.5 | ★★ | `homework_score/3`: read a stream line by line and count the right and wrong sentences. |
| 20.6 | ★★★ | `answer_plus/2`: teach the machine *“where does teddy live?”* and *“what does lily like?”*, and keep the old questions. |

**Next:** [Lesson 21 — Capstone: a robot that obeys commands](../21-robot/README.md)
