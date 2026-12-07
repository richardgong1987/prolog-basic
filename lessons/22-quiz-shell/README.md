# Lesson 22 — Capstone: a quiz shell

> **Part V · Talking to the world** — lesson 22 of 22
> **SQL you already know:** an application whose content lives in tables (`quiz_questions`,
> `quiz_answers`, `quiz_feedback`); `TRUNCATE` + `LOAD DATA`; `MAX … GROUP BY`;
> `JOIN … ON score BETWEEN low AND high`; `CHECK` constraints
> **From Java / JS / Go / Python:** a config-driven app; a template engine or a rules engine, where
> the engine is code and the content is data; `reduce`; injecting a `Reader` / `io.Reader` / `StringIO`
> **You will learn:** how to build a *shell*, one general program that runs any quiz written as a
> data file. It has a setup phase that reads terms and asserts facts, and an execution phase that
> holds a conversation driven by those facts. You will also learn about files with end markers, a
> running maximum, keeping a score with an accumulator or with `assert`/`retract`, and checking the
> data before anyone plays.

This capstone uses almost the whole course: facts as rows (01), accumulators (08), lists (09),
negation and `forall` (10), cut and if-then-else (11), collecting answers (12), `assert`/`retract`
(13), text and `format` (14), streams and files (18), and loops that ask again (19).

---

## The story

It is fair day again in Acorn Village, and Mr. Owl runs the quiz stand. Last year he wrote a new
program for every quiz. He copied the old one, pasted it, and changed the questions. Every copy grew
its own little bugs. One quiz forgot to add up the points. Another asked the same question twice.

This year Mr. Owl has a better idea. He builds **one** quiz machine and keeps the quizzes in **card
boxes**. The machine never changes; only the cards do. Teddy is first in line, and the first card
asks him who lives in the green house.

<a id="story-illustration"></a>

### Mr. Owl's quiz stand at the fair

![Mr. Owl's quiz stand at the fair](images/quiz-stand.svg)

The white name tags show the exact atoms (`teddy`, `lily`, `bruno`). Mr. Owl's grey italic tag
means he is not in the knowledge base. The yellow labels name each thing in the picture:

- the two **card boxes** (`village.txt` and `snacks.txt`);
- the **facts in memory** that the cards become;
- the **chalkboard** where the shell asks;
- the **score counter**;
- the **feedback ranges**.

They also number the four steps along the arrows:

1. read the cards;
2. ask, and read a line;
3. add the points;
4. find the range.

The rules are in [`lesson.pl`](lesson.pl). Load them with:

```console
$ swipl lessons/22-quiz-shell/lesson.pl
```

---

## 1. A shell: one engine, many quizzes

A **shell** is a program that knows *how* to run something but not *what* to run. The what comes
from data. You already use shells every day:

| Shell (the same every time) | Content (changes) |
| --- | --- |
| a database server | the tables and rows |
| a template engine (Jinja, Handlebars) | the templates |
| a rules engine (Drools) | the rules |
| a web browser | the web pages |
| **Mr. Owl's quiz machine** | **the card boxes in `quizzes/`** |

Old *expert systems* were built the same way: a general "expert system shell" plus a file of
knowledge about one subject. Our shell works in two phases:

| Phase | When | What happens | SQL cousin |
| --- | --- | --- | --- |
| **setup** | once, before playing | read the card box, store it as facts | `TRUNCATE` + `LOAD DATA` |
| **execution** | while playing | ask each question, read the answer, add up, give feedback | `SELECT … JOIN …` |

The rule that keeps a shell a shell is simple: **no quiz text in the code**. `lesson.pl` never says
"Bruno" or "honey". If it did, a second quiz would need new code.

> **Formally.** Let $\mathcal{F}$ be card files, $\mathcal{D}$ sets of facts, $\mathcal{L}$ lines of text. Setup and play are two functions, and a quiz is their composition. The same code works for every file $f$:
> $$\mathit{setup} : \mathcal{F} \to \mathcal{D} \qquad \mathit{play} : \mathcal{D} \times \mathcal{L}^{*} \to \mathcal{L}^{*} \times \mathbb{N} \qquad \mathit{quiz}(f, \iota) = \mathit{play}(\mathit{setup}(f), \iota)$$

## 2. The card box: a file of terms with end markers

A card box is a text file of Prolog terms. Each term ends with a full stop, so `read/2` (lesson 18)
can read them one at a time. Here is [`quizzes/village.txt`](quizzes/village.txt), without its
comments:

```prolog
'How well do you know Acorn Village?'.

'Who lives in the green house with Teddy?'.
    tom. 0.   lily. 0.   bruno. 10.   end.

'How old is Grandma Rosie?'.
    7. 0.   40. 3.   70. 10.   end.

'Which snack does nobody like?'.
    honey. 0.   carrot. 0.   broccoli. 10.   end.

'What kind of animal is Bruno?'.
    rabbit. 0.   bear. 10.   owl. 0.   end.

endquestions.

0.  15. 'Come and visit Acorn Village more often!'.
16. 30. 'You know the village quite well.'.
31. 40. 'You are a true Acorn villager!'.

endmarkscheme.
```

The first term is the title. Then each question is its text, followed by answer–points pairs. Three
**marker** atoms tell the reader where each part stops:

| Marker | Ends | Cousin |
| --- | --- | --- |
| `end` | the answers of one question | `\0` at the end of a C string |
| `endquestions` | the list of questions | the `\.` line that ends `COPY … FROM STDIN` data in PostgreSQL |
| `endmarkscheme` | the feedback ranges | Go's `io.EOF`, Python's `StopIteration` |

Points need not be all-or-nothing. Tom is 40, so "40" for Grandma Rosie's age earns 3 points for
being close.

Text with capitals or spaces sits in single quotes, and an apostrophe inside it is doubled:
`'Who is Teddy''s papa?'`. That is the same rule as in SQL strings.

> **Formally.** A card box is a word of this grammar. The markers are what make it readable left to right, one term at a time:
> $$\begin{aligned} \mathit{box} &::= \mathit{title}\;\; \mathit{question}^{*}\;\; \texttt{endquestions}\;\; \mathit{range}^{*}\;\; \texttt{endmarkscheme} \\ \mathit{question} &::= \mathit{text}\;\; (\mathit{answer}\;\; \mathit{points})^{*}\;\; \texttt{end} \\ \mathit{range} &::= \mathit{low}\;\; \mathit{high}\;\; \mathit{message} \end{aligned}$$

## 3. The setup phase: read, then assert

Setup turns the cards into three dynamic tables: `quiz_title/1`, `question/3` and `feedback/3`.

```prolog
load_quiz(Spec) :-
    absolute_file_name(Spec, File, [access(read)]),
    setup_call_cleanup(open(File, read, In),
                       read_quiz(In),
                       close(In)).

read_quiz(In) :-
    clear_quiz,                     % TRUNCATE: forget the previous box
    read(In, Title),
    assertz(quiz_title(Title)),
    read_questions(In),
    read_feedback(In).
```

`clear_quiz/0` is three `retractall/1` calls (lesson 13), one for each table. Without it, loading a
second box would *add* its questions to the first one's. `setup_call_cleanup/3` closes the file even
if reading goes wrong. It is the `try … finally` of lesson 18.

`quizzes('village.txt')` is a **path alias**, a named folder. `lesson.pl` registers `quizzes` as its
own `quizzes/` folder, so the call works from any directory:

```prolog
?- load_quiz(quizzes('village.txt')).
true.

?- quiz_title(T).
T = 'How well do you know Acorn Village?'.

?- question(T, Answers, Max).
T = 'Who lives in the green house with Teddy?',
Answers = [ans(tom, 0), ans(lily, 0), ans(bruno, 10)],
Max = 10 ;
T = 'How old is Grandma Rosie?',
Answers = [ans(7, 0), ans(40, 3), ans(70, 10)],
Max = 10 ;
...
```

The questions are read with a **repeat loop** (lesson 19). Read a text, store its question, and stop
once the text is the marker:

```prolog
read_questions(In) :-
    repeat,
        read(In, Text),
        store_question(In, Text),
        Text == endquestions,
    !.

store_question(_, endquestions) :- !.
store_question(_, end_of_file) :- !,
    throw(quiz_error(missing_marker(endquestions))).
store_question(In, Text) :-
    read_answers(In, -inf, Answers, Max),
    assertz(question(Text, Answers, Max)).
```

This loop only works because `read/2` and `assertz/1` are side effects. Backtracking into `repeat`
does not un-read a term or un-assert a fact. Notice the `end_of_file` clause: a box that forgets
`endquestions` stops with a clear error instead of looping forever.

| | SQL | Prolog |
| --- | --- | --- |
| empty the tables | `TRUNCATE quiz_answers;` | `retractall(question(_, _, _))` |
| bulk load | `LOAD DATA INFILE 'village.txt' …` | `read/2` + `assertz/1` in a loop |
| one row per answer | `quiz_answers(question_id, answer, points)` | `ans(Answer, Points)` in a list |

> **Formally.** Loading replaces the state, whatever it was. So loading is idempotent, and the last load wins. Here $D$ is any state and $D_f$ the facts in file $f$:
> $$\mathit{load}_f(D) = D_f \qquad\Longrightarrow\qquad \mathit{load}_f \circ \mathit{load}_f = \mathit{load}_f, \quad \mathit{load}_f \circ \mathit{load}_g = \mathit{load}_f$$

## 4. A running maximum while reading

Each question remembers its best points (`Max`), so the shell can say "3 points out of 10". The
answers are read by plain recursion. The best value so far travels along as an accumulator:

```prolog
read_answers(In, MaxSoFar, Answers, Max) :-
    read(In, Answer),
    (   Answer == end
    ->  Answers = [],
        Max = MaxSoFar
    ;   Answer == end_of_file
    ->  throw(quiz_error(missing_marker(end)))
    ;   read(In, Points),
        Max1 is max(MaxSoFar, Points),
        Answers = [ans(Answer, Points) | Rest],
        read_answers(In, Max1, Rest, Max)
    ).
```

Where should a running maximum start? Not at 0: a quiz might give *negative* points for silly
answers. Older programs start at a very small number such as −9999 and hope. `-inf` needs no hope.
It is smaller than every number, so the first answer always wins:

```prolog
?- X is max(-inf, 3), Y is max(X, 10), Z is max(Y, 0).
X = 3,
Y = 10,
Z = 10.
```

You have seen this before: `Integer.MIN_VALUE` in Java, `math.MinInt` in Go, `float('-inf')` in
Python, `-Infinity` in JavaScript. In SQL you never see the start value, because `MAX(points)` takes
care of it:

```sql
SELECT q.id, q.text, MAX(a.points) AS max_points
FROM quiz_questions AS q
JOIN quiz_answers AS a ON a.question_id = q.id
GROUP BY q.id, q.text;
```

The best possible total is the sum of the maxima. That is one `aggregate_all/3` (lesson 12):

```prolog
?- total_points(Total).
Total = 40.
```

> **Formally.** With points $p_1, \dots, p_n$, the running maximum starts at the identity element of $\max$. The total is a sum over the questions $Q$:
> $$m_0 = -\infty, \quad m_k = \max(m_{k-1}, p_k) \quad\Longrightarrow\quad m_n = \max\lbrace p_1, \dots, p_n \rbrace \qquad T = \sum_{q \in Q} m(q)$$

## 5. Check the cards before you play (≈ `CHECK` constraints)

A database refuses a row that breaks a `CHECK` constraint. Our shell reads any file, so it checks the
cards itself. `quiz_problem/1` has one clause per rule, and each answer is a broken row:

```prolog
quiz_problem(too_few_answers(Text)) :-          % a question needs a choice
    question(Text, Answers, _),
    length(Answers, N),
    N < 2.
quiz_problem(no_feedback_for(Score)) :-         % every score needs a message ...
    total_points(Total),
    between(0, Total, Score),
    \+ feedback_covers(Score).
quiz_problem(two_feedbacks_for(Score)) :-       % ... and only one
    total_points(Total),
    between(0, Total, Score),
    aggregate_all(count, feedback_covers(Score), N),
    N > 1.

valid_quiz :- \+ quiz_problem(_).               % NOT EXISTS (lesson 10)
```

The village box is fine. Mr. Owl's first draft of a bear quiz, [`quizzes/draft.txt`](quizzes/draft.txt),
is not:

```prolog
?- load_quiz(quizzes('village.txt')), findall(P, quiz_problem(P), Problems).
Problems = [].

?- load_quiz(quizzes('draft.txt')), findall(P, quiz_problem(P), Problems).
Problems = [too_few_answers('Who is Teddy\'s papa?'), two_feedbacks_for(10)].
```

The draft offers only one answer to Teddy's question. Its ranges `0–10` and `10–20` overlap: a
score of exactly 10 would get two messages. The same first rule reads even more like a `CHECK`
written with `forall/2`: *for every question, at least two answers*.

```prolog
every_question_has_choices :-
    forall(question(_, Answers, _),
           ( length(Answers, N), N >= 2 )).
```

```prolog
?- load_quiz(quizzes('draft.txt')), every_question_has_choices.
false.
```

In SQL, the checks are queries that should return no rows:

```sql
SELECT q.text                                   -- too few answers
FROM quiz_questions AS q
JOIN quiz_answers AS a ON a.question_id = q.id
GROUP BY q.id, q.text
HAVING COUNT(*) < 2;

WITH RECURSIVE scores (score) AS (               -- between(0, 40, Score)
    SELECT 0 UNION ALL SELECT score + 1 FROM scores WHERE score < 40
)
SELECT s.score, COUNT(f.low) AS ranges           -- not exactly one feedback
FROM scores AS s
LEFT JOIN quiz_feedback AS f ON s.score BETWEEN f.low AND f.high
GROUP BY s.score
HAVING COUNT(f.low) <> 1;
```

> **Formally.** With $Q$ the questions, $A_q$ the answers of $q$, $R$ the ranges and $T$ the best total, a box is valid when the ranges *partition* the possible scores:
> $$\mathit{valid} \iff \bigl(\forall q \in Q.\; \lvert A_q \rvert \ge 2\bigr) \;\wedge\; \bigl(\forall s \in \lbrace 0, \dots, T \rbrace.\; \lvert \lbrace (l, h, m) \in R \mid l \le s \le h \rbrace \rvert = 1\bigr)$$

## 6. Asking one question: whole lines, asked again until valid

Why not read the player's answer with `read/1`? Because a player would have to type `bruno.` with a
full stop. And if they typed `Bruno.`, `read/1` would see a **variable** and accept anything. So the
shell reads **whole lines** (lesson 18) and tidies them: no outer spaces, lower case.

```prolog
ask_choice(In, Out, Allowed, Choice) :-
    format(Out, "Your answer?~n", []),
    read_line_to_string(In, Line),
    (   Line == end_of_file
    ->  throw(quiz_error(no_more_input))
    ;   tidy_line(Line, Word),
        memberchk(Word, Allowed)
    ->  Choice = Word
    ;   format(Out, "Hmm, \"~w\" is not one of the answers. Try again!~n", [Line]),
        ask_choice(In, Out, Allowed, Choice)
    ).
```

This is **REPEAT … UNTIL** from lesson 19, written as recursion: ask until the reply is allowed.
The `end_of_file` branch matters. Without it, a player who closes the input would be asked
forever.

The allowed words come from the answers. Numbers become words too, because a player types the
characters `7` and `0`, not the number 70:

```prolog
?- tidy_line("  Bruno ", W).
W = bruno.

?- answer_word(70, W).
W = '70'.
```

`ask_question/4` prints the question and its answers, then lets `score_answer/5` read the choice and
say what it was worth. A string stream plays the part of the player (lesson 18). The first line is
wrong, and the second has stray spaces:

```prolog
?- load_quiz(quizzes('village.txt')),
   Q = question('How old is Grandma Rosie?', _, _), call(Q),
   open_string("seventy\n  70 \n", In),
   ask_question(In, user_output, Q, Points).
How old is Grandma Rosie?
Possible answers: 7, 40, 70
Your answer?
Hmm, "seventy" is not one of the answers. Try again!
Your answer?
You chose 70: 10 points out of 10.

Q = question('How old is Grandma Rosie?', [ans(7, 0), ans(40, 3), ans(70, 10)], 10),
In = <stream>(0x783520a100),
Points = 10.
```

> **Formally.** With $\ell_1, \ell_2, \dots$ the lines typed, $\tau$ the tidying function and $W$ the allowed words, the choice is the first line that tidies into $W$:
> $$c = \tau(\ell_j) \quad\text{where}\quad j = \min \lbrace i \mid \tau(\ell_i) \in W \rbrace \qquad (\text{error if no such } j)$$

## 7. Keeping the score: two ways

The shell must add up the points across all questions. There are two ways, and you should know both.

**The scoreboard way.** Keep the running score in a dynamic fact, the way older programs (and many
textbooks) do. A failure-driven loop (lesson 19) visits each question. After each one, it takes the
old score off the board and writes the new score up:

```prolog
:- dynamic scoreboard/1.

play_quiz_scoreboard(In, Out) :-
    retractall(scoreboard(_)),
    assertz(scoreboard(0)),
    ...
    ask_every_question(In, Out),
    scoreboard(Score),
    finish(Out, Score).

ask_every_question(In, Out) :-
    question(Text, Answers, Max),
    ask_question(In, Out, question(Text, Answers, Max), Points),
    retract(scoreboard(Old)),
    New is Old + Points,
    assertz(scoreboard(New)),
    fail.
ask_every_question(_, _).
```

Why the database? A failure-driven loop forgets every variable each time it fails back. The only
thing that survives backtracking is the database. This is `UPDATE scoreboard SET score = score + ?`
in SQL, or a global counter in Java.

**The accumulator way.** Collect the questions into a list, then *fold* over it. The score is passed
from one question to the next, like the accumulators of lesson 08:

```prolog
play_quiz(In, Out, Score) :-
    quiz_title(Title),
    format(Out, "~w~n~n", [Title]),
    findall(question(Text, Answers, Max), question(Text, Answers, Max), Questions),
    foldl(add_question_points(In, Out), Questions, 0, Score),
    finish(Out, Score).

add_question_points(In, Out, Question, Score0, Score) :-
    ask_question(In, Out, Question, Points),
    Score is Score0 + Points.
```

`foldl/4` is `reduce` in JavaScript, Python's `functools.reduce` and Java's
`stream().reduce(0, …)`.

**Prefer the accumulator.** Both print the same game (a test checks it), but the accumulator has
real advantages:

- The score is a value that `play_quiz/3` returns, so a test can compare it.
- Nothing global needs resetting, so two games can never share a scoreboard.
- A crash halfway leaves no half-finished score behind.

Use the database for knowledge that should outlive one call, like the quiz itself. Do not use it for
a loop counter.

> **Formally.** Both compute the same sum. The fold is a pure function of the points; the scoreboard is a mutation of a global $s$:
> $$\mathit{score} = \sum_{i=1}^{n} p_i = \operatorname{foldl}(+,\, 0,\, [p_1, \dots, p_n]) \qquad\text{vs.}\qquad s \leftarrow 0;\;\; s \leftarrow s + p_1;\; \dots;\; s \leftarrow s + p_n$$

## 8. The feedback, and the whole game

The last step looks the total up in the feedback ranges. This is a **range join**: the row whose
`low … high` holds the score.

```prolog
finish(Out, Score) :-
    total_points(Total),
    format(Out, "Your total is ~w points out of ~w.~n", [Score, Total]),
    (   feedback(Low, High, Message),
        between(Low, High, Score)
    ->  format(Out, "~w~n", [Message])
    ;   throw(quiz_error(no_feedback_for(Score)))
    ).
```

```prolog
?- finish(user_output, 23).
Your total is 23 points out of 40.
You know the village quite well.
true.
```

```sql
SELECT t.score, f.message
FROM (SELECT SUM(a.points) AS score
      FROM player_answers AS p
      JOIN quiz_answers AS a ON a.question_id = p.question_id AND a.answer = p.answer) AS t
JOIN quiz_feedback AS f ON t.score BETWEEN f.low AND f.high;
-- 23|You know the village quite well.
```

`quiz/1` puts everything together. It loads the box, refuses broken cards, and plays at the keyboard.
It is the **only** predicate that names `user_input` and `user_output`:

```prolog
quiz(File) :-
    load_quiz(File),
    (   quiz_problem(Problem)
    ->  throw(quiz_error(Problem))
    ;   play_quiz(user_input, user_output, _)
    ).
```

Here is Teddy's whole game. His answers are piped in, so they do not appear on the screen. At the
keyboard you would see each one after `Your answer?`:

```console
$ printf 'Bruno\nseventy\n70\nhoney\nbear\n' | swipl -q -g "quiz(quizzes('village.txt'))" -t halt lessons/22-quiz-shell/lesson.pl
How well do you know Acorn Village?

Who lives in the green house with Teddy?
Possible answers: tom, lily, bruno
Your answer?
You chose bruno: 10 points out of 10.

How old is Grandma Rosie?
Possible answers: 7, 40, 70
Your answer?
Hmm, "seventy" is not one of the answers. Try again!
Your answer?
You chose 70: 10 points out of 10.

Which snack does nobody like?
Possible answers: honey, carrot, broccoli
Your answer?
You chose honey: 0 points out of 10.

What kind of animal is Bruno?
Possible answers: rabbit, bear, owl
Your answer?
You chose bear: 10 points out of 10.

Your total is 30 points out of 40.
You know the village quite well.
```

Now the moment Mr. Owl was waiting for. Lily brings the **second** card box,
[`quizzes/snacks.txt`](quizzes/snacks.txt). Nobody touches `lesson.pl`:

```console
$ printf 'orange\nhoney\n2\n' | swipl -q -g "quiz(quizzes('snacks.txt'))" -t halt lessons/22-quiz-shell/lesson.pl
The snack quiz

What colour is a carrot?
Possible answers: red, orange, green
Your answer?
You chose orange: 10 points out of 10.

...
Your total is 25 points out of 30.
Nicely done!
```

A broken box never starts. A `prolog:message//1` rule in `lesson.pl` turns the error into one
readable line:

```console
$ swipl -q -g "quiz(quizzes('draft.txt'))" -t halt lessons/22-quiz-shell/lesson.pl
ERROR: [Thread main] -g quiz(quizzes('draft.txt')): Quiz problem: too_few_answers('Who is Teddy\'s papa?')
```

> **Formally.** The feedback is a function of the score, because the ranges partition $\lbrace 0, \dots, T \rbrace$ (section 5):
> $$\mathit{feedback}(s) = m \quad\text{for the unique } (l, h, m) \in R \text{ with } l \le s \le h$$

## 9. Testing a conversation

Every predicate that talks takes its streams as arguments: `In` to read from, `Out` to write to.
That one habit makes a whole conversation testable. A test feeds the answers from a string and
catches everything the shell says in another string. No keyboard is needed. The helper in
[`tests.pl`](tests.pl):

```prolog
played(Input, In, Out, Goal, Output) :-
    setup_call_cleanup(open_string(Input, In),
                       with_output_to(string(Output),
                                      ( current_output(Out), Goal )),
                       close(In)).
```

A test then reads like the story:

```prolog
test(a_wrong_word_is_asked_again, Score == 30) :-
    load_quiz(quizzes('village.txt')),
    played(" Bruno\nseventy\n70\nhoney\nbear\n", In, Out, play_quiz(In, Out, Score), Output),
    contains(Output, "Hmm, \"seventy\" is not one of the answers. Try again!"),
    contains(Output, "You know the village quite well.").
```

You know this trick from other languages:

| Language | Feed input | Catch output |
| --- | --- | --- |
| Java | `new StringReader("bruno\n")` | `new StringWriter()` |
| Go | `strings.NewReader("bruno\n")` | `bytes.Buffer` |
| Python | `io.StringIO("bruno\n")` | `io.StringIO()` |
| Prolog | `open_string("bruno\n", In)` | `with_output_to(string(S), …)` |

> **Formally.** Because $\mathit{play}$ reads only its arguments, the same lines always give the same transcript. A test is just one equation:
> $$\mathit{play}\bigl(D_{\mathrm{village}},\; [\texttt{bruno}, \texttt{70}, \texttt{broccoli}, \texttt{bear}]\bigr) = (\mathit{transcript},\; 40)$$

## 10. How the whole course fits together

| What the quiz shell does | Technique | Lesson |
| --- | --- | --- |
| store questions and feedback | facts as rows | [01](../01-facts/README.md) |
| read answers up to `end`, add up | recursion, accumulators | [08](../08-recursion/README.md) |
| hold the answers of a question | lists, `member/2` | [09](../09-lists/README.md) |
| check the cards | `\+`, `forall/2` | [10](../10-negation/README.md) |
| choose one branch, stop a loop | `->`, `!` | [11](../11-control/README.md) |
| best total, count overlaps | `aggregate_all/3`, `findall/3` | [12](../12-aggregation/README.md) |
| load and replace a quiz | `assertz/1`, `retractall/1` | [13](../13-updates/README.md) |
| tidy and print text | `format/2`, `downcase_atom/2` | [14](../14-text/README.md) |
| read the cards and the lines | `read/2`, `read_line_to_string/2` | [18](../18-io/README.md) |
| read until a marker, ask again | `repeat`, failure-driven loops | [19](../19-loops/README.md) |

---

## Common mistakes

- **Reading the player's answer with `read/1`.** Players forget the full stop, and `Bruno` would be
  read as a variable that matches every answer. Read lines.
- **Forgetting `retractall` before loading.** The second box is added to the first, and every
  question of the first quiz is asked again.
- **A marker that is also an answer.** If a question had the answer `end`, the reader would stop
  there. Pick marker names no card will ever use.
- **Starting a running maximum at 0.** It works until somebody gives negative points. Start at
  `-inf`.
- **Carrying a variable across `fail`.** In a failure-driven loop, `Score` is unbound again on every
  pass. Use a fold, or (if you must) a dynamic fact.
- **An ask-again loop without an `end_of_file` case.** When the input runs out, the shell asks
  forever.
- **Ranges that touch, like `0–10` and `10–20`.** If-then-else silently takes the first. Check the
  cards so the mistake is loud.
- **One apostrophe in quoted text.** `'Who is Teddy's papa?'` is a syntax error. Double it:
  `'Teddy''s'`.

## Summary

| Idea | SQL | Prolog | Math |
| --- | --- | --- | --- |
| shell + content | one server, many databases | `lesson.pl` + `quizzes/*.txt` | $\mathit{quiz} = \mathit{play} \circ \mathit{setup}$ |
| reload a quiz | `TRUNCATE` + `LOAD DATA` | `retractall/1` + `read/2` + `assertz/1` | $\mathit{load}_f(D) = D_f$ |
| file sections | `\.` ends `COPY` data | `end`, `endquestions`, `endmarkscheme` | a grammar |
| best points | `MAX(points) GROUP BY` | running max from `-inf` | $m_k = \max(m_{k-1}, p_k)$ |
| data checks | `CHECK`, `HAVING COUNT(*) < 2` | `quiz_problem/1`, `forall/2`, `\+` | ranges partition $\lbrace 0..T \rbrace$ |
| read a reply | — | `read_line_to_string/2`, ask again | first $\tau(\ell_i) \in W$ |
| keep the score | `UPDATE … SET score = score + ?` | `foldl/4` (preferred) or `retract`/`assertz` | $\sum p_i$ |
| feedback | `JOIN … ON s BETWEEN low AND high` | `feedback/3` + `between/3` | $l \le s \le h$ |
| testable dialogue | — | `In`/`Out` arguments, `open_string/2` | $\mathit{play}$ is a function |

---

## Exercises

<a id="exercise-illustration"></a>

### Guess the villager

After the quiz, Coco has a game of her own. She thinks of a villager, and Mr. Owl's shell has to
guess who it is by asking only yes/no questions. Exercise 22.6 builds that guesser from the same
idea. The questions are data, and the engine skips any question that would not split the animals
who are still possible.

![Coco thinks of a villager while the shell asks yes/no questions; picture cards of all eight villagers sit below, with every one but teddy greyed out](images/guess-the-villager.svg)

The tags on the picture cards are the `animal/4` atoms, in table order. Coco's tag is white and
Mr. Owl's is grey italic. The yellow labels explain the game:

- the **question board** shows what the shell asked;
- "bear? yes" greys out the six rabbits;
- "Meadow Lane?" is skipped, because both bears answer it the same way;
- "older than 10? no" greys out `bruno`;
- `teddy` is the only one left.

Open [`exercises.pl`](exercises.pl), replace each `TODO`, then check your work:

```console
$ swipl -g run_tests -t halt lessons/22-quiz-shell/exercises.pl
```

`exercises.pl` loads [`lesson.pl`](lesson.pl), so these are ready to use:

- `load_quiz/1`, `question/3`, `feedback/3`, `clear_quiz/0`;
- `ask_choice/4`, `score_answer/5`, `answer_words/2`, `finish/2`;
- the guesser's data, `guess_question/2` and `trait_of/2`.

Stuck? Compare with [`solutions.pl`](solutions.pl), after a real attempt.

| # | Level | Task |
| --- | --- | --- |
| 22.1 | ★ | `best_answer/2`: the answer key, the answer that earns each question's best points. |
| 22.2 | ★ | `answers_text/2`: list answers the way people say them, `'7, 40 and 70'`. |
| 22.3 | ★★ | `load_cards/1`: read Teddy's marker-free format ([`quizzes/village-cards.txt`](quizzes/village-cards.txt)), one whole term per card, into the same facts. |
| 22.4 | ★★ | `play_numbered/3`: play with numbered questions, `Question 1. …`, and answers listed by 22.2. |
| 22.5 | ★★ | `save_quiz/1`: the setup phase in reverse, so that saving and loading gives back the same facts. |
| 22.6 | ★★★ | `guess/3`: [guess the villager](#exercise-illustration) with yes/no questions read from data. |

You have now seen the whole journey. Facts became tables, rules became views, and search became
backtracking. In Part V, Prolog learned to talk: it read files, held conversations and obeyed
commands. The quiz shell shows the idea that ties it together. Keep the knowledge in data, keep the
engine small, and keep input and output at the edges.

You have finished the course. **Back to:** [the course overview](../../README.md)
